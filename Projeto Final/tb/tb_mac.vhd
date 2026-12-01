-- ============================================================
-- tb_mac.vhd
-- Testbench auto-verificável do MAC. Tem 2 processos:
--
--  * estimulo    : aplica as entradas (um "ciclo" por borda de descida).
--  * verificador : modelo de referência em software. A cada ciclo
--                  - confere a saída do MAC com o valor esperado;
--                  - lê as entradas, calcula o novo valor esperado e
--                    guarda numa fila até o resultado sair do pipeline.
--
-- Como as entradas são aplicadas em todo ciclo, o pipeline é testado com
-- operações consecutivas, com bolhas (valid_in = '0') e com reinícios
-- da soma (first_in = '1').
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;
use std.env.finish;
use work.tb_pkg.all;

entity tb_mac is
end entity tb_mac;

architecture sim of tb_mac is

    constant N      : positive := 32;
    constant GUARD  : natural  := 8;
    constant ACC_W  : positive := 2 * N + GUARD;
    constant T_CLK  : time     := 10 ns;

    -- Entrada aplicada no ciclo k aparece na saída após a 3ª borda de
    -- subida. O verificador lê a entrada 1 ciclo depois de aplicada,
    -- então a fila precisa de 2 posições.
    constant FILA_TAM : positive := 2;

    constant ZERO   : std_logic_vector(N - 1 downto 0) := (others => '0');
    constant MAXIMO : std_logic_vector(N - 1 downto 0) :=
        std_logic_vector(to_signed(2 ** (N - 1) - 1, N));
    constant MINIMO : std_logic_vector(N - 1 downto 0) :=
        std_logic_vector(to_signed(-(2 ** (N - 1)), N));

    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal valid_in  : std_logic := '0';
    signal first_in  : std_logic := '0';
    signal a, b      : std_logic_vector(N - 1 downto 0) := (others => '0');
    signal valid_out : std_logic;
    signal acc_out   : std_logic_vector(ACC_W - 1 downto 0);

    signal fim       : std_logic := '0';   -- estímulo terminou

begin

    clk <= not clk after T_CLK / 2;

    dut : entity work.mac
        generic map (N => N, GUARD => GUARD)
        port map (clk => clk, rst => rst,
                  valid_in => valid_in, first_in => first_in,
                  a => a, b => b,
                  valid_out => valid_out, acc_out => acc_out);

    ---------------------------------------------------------------
    -- Estímulo: só aplica entradas
    ---------------------------------------------------------------
    estimulo : process

        variable s1, s2 : positive := 1;
        variable ra, rb : std_logic_vector(N - 1 downto 0);
        variable r      : real;

        -- Aplica uma entrada e espera um ciclo
        procedure ciclo(v, f : std_logic; x, y : std_logic_vector(N - 1 downto 0)) is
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

        -- Operação com valores inteiros pequenos
        procedure mac_op(f : std_logic; x, y : integer) is
        begin
            ciclo('1', f, std_logic_vector(to_signed(x, N)),
                          std_logic_vector(to_signed(y, N)));
        end procedure mac_op;

        procedure esvazia_pipeline is
        begin
            for i in 1 to 5 loop
                idle;
            end loop;
        end procedure esvazia_pipeline;

    begin
        s1 := 55;
        s2 := 66;

        -- Teste 1: reset ----------------------------------------
        report "Teste 1: reset";
        rst <= '1';
        idle; idle; idle;
        rst <= '0';
        idle;

        -- Teste 2: operações simples com sinal ------------------
        report "Teste 2: operacoes simples";
        mac_op('1',  3,  4);      -- 12
        mac_op('0',  5,  6);      -- 12 + 30 = 42
        mac_op('0', -7,  2);      -- 42 - 14 = 28
        mac_op('0', -3, -9);      -- 28 + 27 = 55
        esvazia_pipeline;

        -- Teste 3: bolhas (o acumulador deve segurar o valor) ---
        report "Teste 3: bolhas no pipeline";
        mac_op('1', 10, 10);
        idle;
        mac_op('0', 2, 3);
        idle; idle;
        mac_op('0', -1, 50);
        esvazia_pipeline;

        -- Teste 4: first_in reinicia a soma no meio do fluxo ----
        report "Teste 4: reinicio da soma (first_in)";
        mac_op('1', 100, 100);
        mac_op('0', 100, 100);
        mac_op('1', 7, 7);        -- nova soma: 49
        mac_op('0', 1, 1);        -- 50
        esvazia_pipeline;

        -- Teste 5: valores extremos -----------------------------
        report "Teste 5: valores extremos";
        ciclo('1', '1', MINIMO, MINIMO);     -- +2^62 (maior produto)
        ciclo('1', '0', MAXIMO, MAXIMO);
        ciclo('1', '0', MINIMO, MAXIMO);
        ciclo('1', '0', ZERO,   MINIMO);
        esvazia_pipeline;

        -- 500 produtos máximos: usa os bits de guarda, sem estouro
        report "Teste 5b: 500 produtos maximos acumulados";
        ciclo('1', '1', MINIMO, MINIMO);
        for i in 2 to 500 loop
            ciclo('1', '0', MINIMO, MINIMO);
        end loop;
        esvazia_pipeline;

        -- Teste 6: aleatório ------------------------------------
        report "Teste 6: aleatorio";
        for i in 1 to 5000 loop
            rand_vec(s1, s2, ra);
            rand_vec(s1, s2, rb);
            uniform(s1, s2, r);
            if r < 0.8 then                       -- 80% dos ciclos têm operação
                uniform(s1, s2, r);
                if r < 0.02 then                  -- 2% reiniciam a soma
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
    -- Verificador: modelo de referência + comparação
    ---------------------------------------------------------------
    verificador : process

        type fila_t is array (1 to FILA_TAM) of signed(ACC_W - 1 downto 0);

        variable erros     : natural := 0;
        variable operacoes : natural := 0;
        variable acc_ref   : signed(ACC_W - 1 downto 0) := (others => '0');
        variable prod      : signed(2 * N - 1 downto 0);
        variable fila_val  : fila_t := (others => (others => '0'));
        variable fila_ok   : std_logic_vector(1 to FILA_TAM) := (others => '0');

    begin
        wait until falling_edge(clk);

        if fim = '1' then
            report "Operacoes testadas: " & natural'image(operacoes);
            if erros = 0 then
                report "tb_mac: TESTE OK";
            else
                report "tb_mac: " & natural'image(erros) & " ERRO(S)" severity error;
            end if;
            finish;
        end if;

        -- 1) Confere a saída -------------------------------------
        if rst = '1' then
            -- reset: saída deve estar zerada; modelo recomeça do zero
            if signed(acc_out) /= 0 or valid_out /= '0' then
                erros := erros + 1;
                report "ERRO: saida diferente de zero no reset" severity error;
            end if;
            acc_ref := (others => '0');
            fila_ok := (others => '0');
        elsif fila_ok(FILA_TAM) = '1' then
            if valid_out /= '1' or signed(acc_out) /= fila_val(FILA_TAM) then
                erros := erros + 1;
                report "ERRO: acc_out = " & to_hstring(acc_out) & " esperado "
                       & to_hstring(std_logic_vector(fila_val(FILA_TAM)))
                       severity error;
            end if;
        elsif valid_out /= '0' then
            erros := erros + 1;
            report "ERRO: valid_out deveria ser 0" severity error;
        end if;

        -- 2) Anda a fila -----------------------------------------
        fila_val(2 to FILA_TAM) := fila_val(1 to FILA_TAM - 1);
        fila_ok(2 to FILA_TAM)  := fila_ok(1 to FILA_TAM - 1);
        fila_ok(1) := '0';

        -- 3) Lê a entrada atual e atualiza o modelo --------------
        if valid_in = '1' and rst = '0' then
            prod := mult_ref(signed(a), signed(b));
            if first_in = '1' then
                acc_ref := resize(prod, ACC_W);
            else
                acc_ref := acc_ref + resize(prod, ACC_W);
            end if;
            fila_val(1) := acc_ref;
            fila_ok(1)  := '1';
            operacoes   := operacoes + 1;
        end if;
    end process verificador;

end architecture sim;
