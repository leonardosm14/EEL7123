-- ============================================================
-- tb_mac_arvore_fpga.vhd
-- Testa o wrapper de FPGA (LANES = 4): carrega operandos pelo barramento,
-- executa e lê o resultado em janelas de 32 bits.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.mac_pkg.all;

entity tb_mac_arvore_fpga is
end entity tb_mac_arvore_fpga;

architecture sim of tb_mac_arvore_fpga is
    constant N     : positive := 32;
    constant LANES : positive := 4;
    constant SEL_W : positive := clog2((2 * N + 8 + clog2(LANES) + N - 1) / N) + 1;

    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal dado      : std_logic_vector(N - 1 downto 0) := (others => '0');
    signal lane      : std_logic_vector(clog2(LANES) - 1 downto 0) := (others => '0');
    signal wr_a, wr_b: std_logic := '0';
    signal executa   : std_logic := '0';
    signal first_in  : std_logic := '0';
    signal sel_saida : std_logic_vector(SEL_W - 1 downto 0) := (others => '0');
    signal valid_out : std_logic;
    signal saida     : std_logic_vector(N - 1 downto 0);
begin

    clk <= not clk after 5 ns;

    dut : entity work.mac_arvore_fpga
        generic map (N => N, GUARD => 8, LANES => LANES)
        port map (clk => clk, rst => rst, dado => dado, lane => lane,
                  wr_a => wr_a, wr_b => wr_b, executa => executa,
                  first_in => first_in, sel_saida => sel_saida,
                  valid_out => valid_out, saida => saida);

    estimulo : process
        variable erros : natural := 0;

        procedure ciclo is
        begin
            wait until falling_edge(clk);
        end procedure ciclo;

        -- grava "valor" em A_k (vetor = 'A') ou B_k (vetor = 'B')
        procedure carrega(vetor : character; k : natural; valor : integer) is
        begin
            dado <= std_logic_vector(to_signed(valor, N));
            lane <= std_logic_vector(to_unsigned(k, lane'length));
            if vetor = 'A' then wr_a <= '1'; else wr_b <= '1'; end if;
            ciclo;
            wr_a <= '0';
            wr_b <= '0';
        end procedure carrega;

        -- executa uma operação e espera o resultado sair
        procedure executa_op(f : std_logic) is
        begin
            executa <= '1';
            first_in <= f;
            ciclo;
            executa <= '0';
            for i in 1 to 3 + clog2(LANES) + 1 loop
                ciclo;
            end loop;
        end procedure executa_op;

        procedure le_e_confere(janela : natural; esperado : std_logic_vector(N - 1 downto 0)) is
        begin
            sel_saida <= std_logic_vector(to_unsigned(janela, SEL_W));
            ciclo; ciclo;
            if saida /= esperado then
                erros := erros + 1;
                report "ERRO janela " & integer'image(janela) & ": " & to_hstring(saida)
                       & " esperado " & to_hstring(esperado) severity error;
            end if;
        end procedure le_e_confere;
    begin
        ciclo; ciclo;
        rst <= '0';
        ciclo;

        -- Teste 1: A = (1,2,3,4), B = 2 em todos -> 2*(1+2+3+4) = 20
        report "Teste 1: produto escalar simples";
        for k in 0 to LANES - 1 loop
            carrega('A', k, k + 1);
            carrega('B', k, 2);
        end loop;
        executa_op('1');
        le_e_confere(0, std_logic_vector(to_signed(20, N)));
        le_e_confere(1, (others => '0'));

        -- Teste 2: acumula mais uma vez -> 40
        report "Teste 2: acumulacao";
        executa_op('0');
        le_e_confere(0, std_logic_vector(to_signed(40, N)));

        -- Teste 3: negativo: A = -1, B = 5 em todos -> -20 (estende o sinal)
        report "Teste 3: resultado negativo";
        for k in 0 to LANES - 1 loop
            carrega('A', k, -1);
            carrega('B', k, 5);
        end loop;
        executa_op('1');
        le_e_confere(0, std_logic_vector(to_signed(-20, N)));
        le_e_confere(1, (others => '1'));
        le_e_confere(2, (others => '1'));

        -- Teste 4: extremo: 4 * (-2^31)^2 = 2^64 = bit 64 -> janelas 0, 1, 2 = 0, 0, 1
        report "Teste 4: extremo (2^64)";
        for k in 0 to LANES - 1 loop
            carrega('A', k, -(2 ** (N - 1)));
            carrega('B', k, -(2 ** (N - 1)));
        end loop;
        executa_op('1');
        le_e_confere(0, (others => '0'));
        le_e_confere(1, (others => '0'));
        le_e_confere(2, std_logic_vector(to_signed(1, N)));

        if erros = 0 then
            report "tb_mac_arvore_fpga: TESTE OK";
        else
            report "tb_mac_arvore_fpga: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        finish;
    end process estimulo;

end architecture sim;
