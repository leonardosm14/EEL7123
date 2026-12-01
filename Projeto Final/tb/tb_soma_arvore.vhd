-- ============================================================
-- tb_soma_arvore.vhd
-- Testa a árvore de somadores: aplica um vetor, espera a latência
-- (log2(LANES) ciclos) e compara com uma soma feita em laço.
-- LANES pode ser trocado na linha de comando: -gLANES=8
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.mac_pkg.all;
use work.tb_pkg.all;

entity tb_soma_arvore is
    generic (LANES : positive := 8);
end entity tb_soma_arvore;

architecture sim of tb_soma_arvore is
    constant IN_W   : positive := 72;
    constant LEVELS : natural  := clog2(LANES);
    constant OUT_W  : positive := IN_W + LEVELS;

    signal clk       : std_logic := '0';
    signal rst       : std_logic := '1';
    signal valid_in  : std_logic := '0';
    signal x         : std_logic_vector(LANES * IN_W - 1 downto 0) := (others => '0');
    signal valid_out : std_logic;
    signal y         : std_logic_vector(OUT_W - 1 downto 0);
begin

    clk <= not clk after 5 ns;

    dut : entity work.soma_arvore
        generic map (IN_W => IN_W, LANES => LANES)
        port map (clk => clk, rst => rst, valid_in => valid_in, x => x,
                  valid_out => valid_out, y => y);

    estimulo : process
        variable erros : natural := 0;
        variable s1    : positive := 77;
        variable s2    : positive := 88;
        variable v     : std_logic_vector(LANES * IN_W - 1 downto 0);

        -- aplica o vetor, espera o resultado sair e confere
        procedure testa(vetor : std_logic_vector(LANES * IN_W - 1 downto 0)) is
            variable esperado : signed(OUT_W - 1 downto 0) := (others => '0');
        begin
            for k in 0 to LANES - 1 loop
                esperado := esperado + resize(signed(vetor((k + 1) * IN_W - 1 downto k * IN_W)), OUT_W);
            end loop;

            wait until falling_edge(clk);
            x <= vetor;
            valid_in <= '1';
            wait until falling_edge(clk);
            valid_in <= '0';
            for i in 2 to LEVELS loop           -- espera os demais níveis
                wait until falling_edge(clk);
            end loop;

            if valid_out /= '1' or signed(y) /= esperado then
                erros := erros + 1;
                report "ERRO: y = " & to_hstring(y) & " esperado "
                       & to_hstring(std_logic_vector(esperado)) severity error;
            end if;
        end procedure testa;
    begin
        wait for 22 ns;
        rst <= '0';

        -- todos iguais a 1 -> soma = LANES
        for k in 0 to LANES - 1 loop
            x((k + 1) * IN_W - 1 downto k * IN_W) <= std_logic_vector(to_signed(1, IN_W));
        end loop;
        v := x;
        for k in 0 to LANES - 1 loop
            v((k + 1) * IN_W - 1 downto k * IN_W) := std_logic_vector(to_signed(1, IN_W));
        end loop;
        testa(v);

        -- todos negativos no extremo (-2^71): precisa do bit extra de cada nível
        for k in 0 to LANES - 1 loop
            v((k + 1) * IN_W - 1 downto k * IN_W) := '1' & (IN_W - 2 downto 0 => '0');
        end loop;
        testa(v);

        -- aleatórios
        for i in 1 to 500 loop
            rand_vec(s1, s2, v);
            testa(v);
        end loop;

        if erros = 0 then
            report "tb_soma_arvore (LANES=" & integer'image(LANES) & "): TESTE OK";
        else
            report "tb_soma_arvore: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        finish;
    end process estimulo;

end architecture sim;
