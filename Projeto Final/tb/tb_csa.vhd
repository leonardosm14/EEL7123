-- Testbench do CSA 4:2: confere s + c = x1 + x2 + x3 + x4 (módulo 2^W).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.tb_pkg.all;

entity tb_csa is end entity tb_csa;

architecture sim of tb_csa is
    constant W : positive := 66;
    signal x1, x2, x3, x4, s, c : std_logic_vector(W - 1 downto 0) := (others => '0');
begin
    dut : entity work.csa_4_2
        generic map (W => W)
        port map (x1, x2, x3, x4, s, c);

    process
        variable s1 : positive := 7;
        variable s2 : positive := 9;
        variable v1, v2, v3, v4 : std_logic_vector(W - 1 downto 0);
        variable erros : natural := 0;
    begin
        for i in 1 to 5000 loop
            aleatorio(s1, s2, v1); aleatorio(s1, s2, v2);
            aleatorio(s1, s2, v3); aleatorio(s1, s2, v4);
            x1 <= v1; x2 <= v2; x3 <= v3; x4 <= v4;
            wait for 1 ns;
            if unsigned(s) + unsigned(c) /=
               unsigned(v1) + unsigned(v2) + unsigned(v3) + unsigned(v4) then
                erros := erros + 1;
            end if;
        end loop;
        if erros = 0 then report "tb_csa: TESTE OK";
        else report "tb_csa: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        wait;
    end process;
end architecture sim;
