-- ============================================================
-- rede_base.vhd  -  rede de MACs baseline (combinacional)
-- NUM MACs em cadeia; o acumulador passa de um MAC ao seguinte já somado:
--
--   0 ─►[MAC 0]─►[MAC 1]─► ... ─►[MAC NUM-1]─► y
--
--   y = a0*b0 + a1*b1 + ... + a(NUM-1)*b(NUM-1)
--
-- W >= 2N + log2(NUM).
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity rede_base is
    generic (
        N   : positive := 32;
        NUM : positive := 4;
        W   : positive := 66
    );
    port (
        a, b : in  std_logic_vector(NUM * N - 1 downto 0);   -- NUM operandos A e B
        y    : out std_logic_vector(W - 1 downto 0)
    );
end entity rede_base;

architecture rtl of rede_base is
    -- acc(i) = entrada do MAC i;  acc(i+1) = saída do MAC i
    type acc_t is array (0 to NUM) of std_logic_vector(W - 1 downto 0);
    signal acc : acc_t;
begin
    acc(0) <= (others => '0');

    gen_mac : for i in 0 to NUM - 1 generate
    begin
        mac : entity work.mac_base
            generic map (N => N, W => W)
            port map (a => a((i + 1) * N - 1 downto i * N),
                      b => b((i + 1) * N - 1 downto i * N),
                      acc_in => acc(i), acc_out => acc(i + 1));
    end generate gen_mac;

    y <= acc(NUM);
end architecture rtl;
