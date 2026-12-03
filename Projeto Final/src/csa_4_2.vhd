-- ============================================================
-- csa_4_2.vhd
-- Compressor CSA 4:2: soma 4 vetores de W bits e entrega 2 (s e c),
-- sem propagar carry:      s + c = x1 + x2 + x3 + x4   (módulo 2^W)
--
-- São duas fileiras de somadores completos (full adders):
--   fileira 1:  x1, x2, x3  ->  s1, c1
--   fileira 2:  s1, c1, x4  ->  s,  c
-- O carry de cada posição vale para a posição seguinte (deslocado 1 bit).
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity csa_4_2 is
    generic (W : positive := 64);
    port (
        x1, x2, x3, x4 : in  std_logic_vector(W - 1 downto 0);
        s, c           : out std_logic_vector(W - 1 downto 0)
    );
end entity csa_4_2;

architecture rtl of csa_4_2 is
    signal s1, v1, v2 : std_logic_vector(W - 1 downto 0);
    signal c1         : std_logic_vector(W - 1 downto 0);
begin
    -- fileira 1
    s1 <= x1 xor x2 xor x3;
    v1 <= (x1 and x2) or (x1 and x3) or (x2 and x3);       -- carry gerado
    c1 <= v1(W - 2 downto 0) & '0';                        -- vai para o bit seguinte

    -- fileira 2
    s  <= s1 xor c1 xor x4;
    v2 <= (s1 and c1) or (s1 and x4) or (c1 and x4);
    c  <= v2(W - 2 downto 0) & '0';
end architecture rtl;
