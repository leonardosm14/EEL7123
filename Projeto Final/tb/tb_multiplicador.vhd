-- ============================================================
-- tb_multiplicador.vhd
-- Testa o multiplicador (N = 32) comparando com mult_ref.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;
use work.tb_pkg.all;

entity tb_multiplicador is
end entity tb_multiplicador;

architecture sim of tb_multiplicador is
    constant N : positive := 32;
    signal a, b : signed(N - 1 downto 0) := (others => '0');
    signal p    : signed(2 * N - 1 downto 0);
begin

    dut : entity work.multiplicador
        generic map (N => N)
        port map (a => a, b => b, p => p);

    estimulo : process
        variable erros  : natural := 0;
        variable s1     : positive := 11;
        variable s2     : positive := 22;
        variable va, vb : std_logic_vector(N - 1 downto 0);

        procedure testa(x, y : signed(N - 1 downto 0)) is
            variable esperado : signed(2 * N - 1 downto 0);
        begin
            a <= x;
            b <= y;
            wait for 1 ns;
            esperado := mult_ref(x, y);
            if p /= esperado then
                erros := erros + 1;
                report "ERRO: " & to_hstring(std_logic_vector(x)) & " * "
                       & to_hstring(std_logic_vector(y)) & " = "
                       & to_hstring(std_logic_vector(p)) & " (esperado "
                       & to_hstring(std_logic_vector(esperado)) & ")"
                       severity error;
            end if;
        end procedure testa;

        constant MAXIMO : signed(N - 1 downto 0) := to_signed(2 ** (N - 1) - 1, N);
        constant MINIMO : signed(N - 1 downto 0) := to_signed(-(2 ** (N - 1)), N);
    begin
        -- Casos dirigidos
        testa(to_signed(0, N),   to_signed(0, N));
        testa(to_signed(3, N),   to_signed(4, N));
        testa(to_signed(-3, N),  to_signed(4, N));
        testa(to_signed(3, N),   to_signed(-4, N));
        testa(to_signed(-3, N),  to_signed(-4, N));
        testa(to_signed(1, N),   MINIMO);
        testa(MAXIMO, MAXIMO);
        testa(MINIMO, MINIMO);       -- maior produto: +2^62
        testa(MINIMO, MAXIMO);

        -- Casos aleatórios
        for i in 1 to 2000 loop
            rand_vec(s1, s2, va);
            rand_vec(s1, s2, vb);
            testa(signed(va), signed(vb));
        end loop;

        if erros = 0 then
            report "tb_multiplicador: TESTE OK";
        else
            report "tb_multiplicador: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        finish;
    end process estimulo;

end architecture sim;
