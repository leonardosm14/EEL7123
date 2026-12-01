-- ============================================================
-- somador.vhd
-- Somador combinacional com sinal: s = a + b.
--   a : acumulador (W_A bits)
--   b : produto    (W_B bits, W_B <= W_A)
-- O operando menor (b) é estendido em sinal antes da soma.
-- ============================================================
library ieee;
use ieee.numeric_std.all;

entity somador is
    generic (
        W_A : positive := 72;
        W_B : positive := 64
    );
    port (
        a : in  signed(W_A - 1 downto 0);
        b : in  signed(W_B - 1 downto 0);
        s : out signed(W_A - 1 downto 0)
    );
end entity somador;

architecture rtl of somador is
begin
    s <= a + resize(b, W_A);
end architecture rtl;
