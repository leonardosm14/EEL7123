-- ============================================================
-- multiplicador.vhd
-- Multiplicador combinacional com sinal (complemento de 2).
-- Entradas de N bits, saída de 2N bits (nunca estoura).
-- O operador "*" do numeric_std é inferido pela ferramenta de
-- síntese nos blocos DSP da FPGA.
-- ============================================================
library ieee;
use ieee.numeric_std.all;

entity multiplicador is
    generic (
        N : positive := 32
    );
    port (
        a : in  signed(N - 1 downto 0);
        b : in  signed(N - 1 downto 0);
        p : out signed(2 * N - 1 downto 0)
    );
end entity multiplicador;

architecture rtl of multiplicador is
begin
    p <= a * b;
end architecture rtl;
