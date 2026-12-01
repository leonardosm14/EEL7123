-- ============================================================
-- tb_mac_arvore.vhd
-- Testbench auto-verificável da árvore de MACs (mesma ideia do tb_mac).
-- Referência a cada operação válida:
--      acc_ref <= acc_ref + soma_k( A_k * B_k )      (ou reinicia, se first)
-- LANES pode ser trocado na linha de comando: -gLANES=8
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use std.env.finish;
use work.mac_pkg.all;
use work.tb_pkg.all;

entity tb_mac_arvore is
    generic (LANES : positive := 4);
end entity tb_mac_arvore;

architecture sim of tb_mac_arvore is

    constant N        : positive := 32;
    constant GUARD    : natural  := 8;
    constant LEVELS   : natural  := clog2(LANES);
    constant OUT_W    : positive := 2 * N + GUARD + LEVELS;
    constant LATENCIA : positive := 3 + LEVELS;
    -- o verificador lê a entrada 1 ciclo depois de aplicada
    constant FILA_TAM : positive := LATENCIA - 1;

    constant VEC_W  : positive := LANES * N;
    constant ZERO   : std_logic_vector(VEC_W - 1 downto 0) := (others => '0');
    constant MINIMO : std_logic_vector(N - 1 downto 0) :=
        std_logic_vector(to_signed(-(2 ** (N - 1)), N));

    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal valid_in  : std_logic := '0';
    signal first_in  : std_logic := '0';
    signal a, b      : std_logic_vector(VEC_W - 1 downto 0) := (others => '0');
    signal valid_out : std_logic;
    signal sum_out   : std_logic_vector(OUT_W - 1 downto 0);
    signal fim       : std_logic := '0';

begin

    clk <= not clk after 5 ns;

    dut : entity work.mac_arvore
        generic map (N => N, GUARD => GUARD, LANES => LANES)
        port map (clk => clk, rst => rst,
                  valid_in => valid_in, first_in => first_in,
                  a => a, b => b,
                  valid_out => valid_out, sum_out => sum_out);

    ---------------------------------------------------------------
    -- Estímulo
    ---------------------------------------------------------------
    estimulo : process
        variable s1, s2 : positive := 1;
        variable ra, rb : std_logic_vector(VEC_W - 1 downto 0);
        variable r      : real;
        variable va, vb : std_logic_vector(VEC_W - 1 downto 0);

        procedure ciclo(v, f : std_logic; x, y : std_logic_vector(VEC_W - 1 downto 0)) is
        begin
            wait until falling_edge(clk);
            valid_in <= v;
            first_in <= f;
            a <= x;
            b <= y;
        end procedure ciclo;

        procedure idle is
        begin
            ciclo('0', '0', ZERO, ZERO);
        end procedure idle;

        -- Operação "didática": lane k recebe a = x + k  e  b = y
        procedure mac_op(f : std_logic; x, y : integer) is
        begin
            for k in 0 to LANES - 1 loop
                va((k + 1) * N - 1 downto k * N) := std_logic_vector(to_signed(x + k, N));
                vb((k + 1) * N - 1 downto k * N) := std_logic_vector(to_signed(y, N));
            end loop;
            ciclo('1', f, va, vb);
        end procedure mac_op;

        procedure esvazia_pipeline is
        begin
            for i in 1 to LATENCIA + 2 loop
                idle;
            end loop;
        end procedure esvazia_pipeline;

    begin
        s1 := 12;
        s2 := 34;

        report "Teste 1: reset";
        rst <= '1';
        idle; idle; idle;
        rst <= '0';
        idle;

        report "Teste 2: operacoes simples";
        mac_op('1',  3,  4);
        mac_op('0',  5,  6);
        mac_op('0', -7,  2);
        esvazia_pipeline;

        report "Teste 3: bolhas e reinicio";
        mac_op('1', 10, 10);
        idle;
        mac_op('0', 2, 3);
        idle; idle;
        mac_op('1', -1, 50);      -- reinicia
        mac_op('0', 8, -8);
        esvazia_pipeline;

        report "Teste 4: valores extremos em todos os lanes";
        for k in 0 to LANES - 1 loop
            va((k + 1) * N - 1 downto k * N) := MINIMO;
        end loop;
        ciclo('1', '1', va, va);
        for i in 2 to 500 loop
            ciclo('1', '0', va, va);
        end loop;
        esvazia_pipeline;

        report "Teste 5: aleatorio";
        for i in 1 to 3000 loop
            rand_vec(s1, s2, ra);
            rand_vec(s1, s2, rb);
            uniform(s1, s2, r);
            if r < 0.8 then
                uniform(s1, s2, r);
                if r < 0.02 then
                    ciclo('1', '1', ra, rb);
                else
                    ciclo('1', '0', ra, rb);
                end if;
            else
                idle;
            end if;
        end loop;
        esvazia_pipeline;

        fim <= '1';
        wait;
    end process estimulo;

    ---------------------------------------------------------------
    -- Verificador (modelo de referência)
    ---------------------------------------------------------------
    verificador : process

        type fila_t is array (1 to FILA_TAM) of signed(OUT_W - 1 downto 0);

        variable erros     : natural := 0;
        variable operacoes : natural := 0;
        variable acc_ref   : signed(OUT_W - 1 downto 0) := (others => '0');
        variable soma_vet  : signed(OUT_W - 1 downto 0);
        variable fila_val  : fila_t := (others => (others => '0'));
        variable fila_ok   : std_logic_vector(1 to FILA_TAM) := (others => '0');

    begin
        wait until falling_edge(clk);

        if fim = '1' then
            report "Operacoes testadas: " & natural'image(operacoes);
            if erros = 0 then
                report "tb_mac_arvore (LANES=" & integer'image(LANES) & "): TESTE OK";
            else
                report "tb_mac_arvore: " & natural'image(erros) & " ERRO(S)" severity error;
            end if;
            finish;
        end if;

        -- 1) confere a saída
        if rst = '1' then
            if signed(sum_out) /= 0 or valid_out /= '0' then
                erros := erros + 1;
                report "ERRO: saida diferente de zero no reset" severity error;
            end if;
            acc_ref := (others => '0');
            fila_ok := (others => '0');
        elsif fila_ok(FILA_TAM) = '1' then
            if valid_out /= '1' or signed(sum_out) /= fila_val(FILA_TAM) then
                erros := erros + 1;
                report "ERRO: sum_out = " & to_hstring(sum_out) & " esperado "
                       & to_hstring(std_logic_vector(fila_val(FILA_TAM))) severity error;
            end if;
        elsif valid_out /= '0' then
            erros := erros + 1;
            report "ERRO: valid_out deveria ser 0" severity error;
        end if;

        -- 2) anda a fila
        fila_val(2 to FILA_TAM) := fila_val(1 to FILA_TAM - 1);
        fila_ok(2 to FILA_TAM)  := fila_ok(1 to FILA_TAM - 1);
        fila_ok(1) := '0';

        -- 3) lê a entrada e atualiza o modelo
        if valid_in = '1' and rst = '0' then
            soma_vet := (others => '0');
            for k in 0 to LANES - 1 loop
                soma_vet := soma_vet + resize(
                    mult_ref(signed(a((k + 1) * N - 1 downto k * N)),
                             signed(b((k + 1) * N - 1 downto k * N))), OUT_W);
            end loop;
            if first_in = '1' then
                acc_ref := soma_vet;
            else
                acc_ref := acc_ref + soma_vet;
            end if;
            fila_val(1) := acc_ref;
            fila_ok(1)  := '1';
            operacoes   := operacoes + 1;
        end if;
    end process verificador;

end architecture sim;
