-- ============================================================
-- tb_somador.vhd
-- Testa o somador (a = 72 bits, b = 64 bits).
-- Casos dirigidos com resultado conhecido + teste aleatório
-- usando a propriedade (a + b) - b = a.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.tb_pkg.all;

entity tb_somador is
end entity tb_somador;

architecture sim of tb_somador is
    constant W_A : positive := 72;
    constant W_B : positive := 64;
    signal a : signed(W_A - 1 downto 0) := (others => '0');
    signal b : signed(W_B - 1 downto 0) := (others => '0');
    signal s : signed(W_A - 1 downto 0);
begin

    dut : entity work.somador
        generic map (W_A => W_A, W_B => W_B)
        port map (a => a, b => b, s => s);

    estimulo : process
        variable erros : natural := 0;
        variable s1    : positive := 33;
        variable s2    : positive := 44;
        variable va    : std_logic_vector(W_A - 1 downto 0);
        variable vb    : std_logic_vector(W_B - 1 downto 0);

        procedure confere(x : signed(W_A - 1 downto 0);
                          y : signed(W_B - 1 downto 0);
                          esperado : signed(W_A - 1 downto 0);
                          nome : string) is
        begin
            a <= x;
            b <= y;
            wait for 1 ns;
            if s /= esperado then
                erros := erros + 1;
                report "ERRO em " & nome severity error;
            end if;
        end procedure confere;

        constant ZERO : signed(W_A - 1 downto 0) := (others => '0');
        constant MAIOR_PROD : signed(W_B - 1 downto 0) :=
            shift_left(to_signed(1, W_B), 62);          -- +2^62
    begin
        confere(to_signed(5, W_A),  to_signed(7, W_B),  to_signed(12, W_A), "5 + 7");
        confere(to_signed(5, W_A),  to_signed(-7, W_B), to_signed(-2, W_A), "5 - 7");
        confere(to_signed(-5, W_A), to_signed(-7, W_B), to_signed(-12, W_A), "-5 - 7");
        confere(ZERO, MAIOR_PROD, shift_left(to_signed(1, W_A), 62), "0 + 2^62");
        -- extensão de sinal: -1 (64 bits) deve virar -1 (72 bits)
        confere(ZERO, to_signed(-1, W_B), to_signed(-1, W_A), "0 + (-1)");
        -- soma que passa de 64 bits sem estourar nos 72
        confere(shift_left(to_signed(1, W_A), 62), MAIOR_PROD,
                shift_left(to_signed(1, W_A), 63), "2^62 + 2^62");

        for i in 1 to 2000 loop
            rand_vec(s1, s2, va);
            rand_vec(s1, s2, vb);
            a <= signed(va) / 2 ;   -- sobra margem para não estourar
            b <= signed(vb);
            wait for 1 ns;
            if (s - resize(signed(vb), W_A)) /= signed(va) / 2 then
                erros := erros + 1;
                report "ERRO aleatorio " & integer'image(i) severity error;
            end if;
        end loop;

        if erros = 0 then
            report "tb_somador: TESTE OK";
        else
            report "tb_somador: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        finish;
    end process estimulo;

end architecture sim;
