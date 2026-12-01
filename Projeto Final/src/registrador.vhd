-- ============================================================
-- registrador.vhd
-- Registrador genérico de W bits.
--   * rst : zera o registrador (síncrono)
--   * en  : só carrega "d" quando en = '1'
-- É o único elemento de memória do projeto: todos os estágios
-- do pipeline do MAC são feitos com ele.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity registrador is
    generic (
        W : positive := 8                          -- largura em bits
    );
    port (
        clk : in  std_logic;
        rst : in  std_logic;
        en  : in  std_logic;
        d   : in  std_logic_vector(W - 1 downto 0);
        q   : out std_logic_vector(W - 1 downto 0)
    );
end entity registrador;

architecture rtl of registrador is
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                q <= (others => '0');
            elsif en = '1' then
                q <= d;
            end if;
        end if;
    end process;
end architecture rtl;
