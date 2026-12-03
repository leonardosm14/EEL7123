-- Testbench do multiplicador carry-save: confere s + c = a * b (com sinal),
-- estendido para W bits. Usa o operador "*" como referência.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.tb_pkg.all;

entity tb_mult_cs is end entity tb_mult_cs;

architecture sim of tb_mult_cs is
    constant N : positive := 32;
    constant W : positive := 66;
    signal a, b : std_logic_vector(N - 1 downto 0) := (others => '0');
    signal s, c : std_logic_vector(W - 1 downto 0);
begin
    dut : entity work.mult_cs
        generic map (N => N, W => W)
        port map (a, b, s, c);

    process
        variable s1 : positive := 3;
        variable s2 : positive := 5;
        variable va, vb : std_logic_vector(N - 1 downto 0);
        variable erros  : natural := 0;

        procedure testa(x, y : std_logic_vector(N - 1 downto 0)) is
        begin
            a <= x; b <= y;
            wait for 1 ns;
            if unsigned(s) + unsigned(c) /=
               unsigned(resize(signed(x) * signed(y), W)) then
                erros := erros + 1;
            end if;
        end procedure testa;
    begin
        testa(x"00000000", x"00000000");
        testa(x"00000003", x"00000004");
        testa(x"FFFFFFFD", x"00000007");                 -- -3 * 7
        testa(x"80000000", x"80000000");                 -- mínimo * mínimo
        testa(x"80000000", x"7FFFFFFF");
        testa(x"7FFFFFFF", x"7FFFFFFF");
        for i in 1 to 5000 loop
            aleatorio(s1, s2, va); aleatorio(s1, s2, vb);
            testa(va, vb);
        end loop;
        if erros = 0 then report "tb_mult_cs: TESTE OK";
        else report "tb_mult_cs: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        wait;
    end process;
end architecture sim;
