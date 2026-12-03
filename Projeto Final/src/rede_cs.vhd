-- ============================================================
-- rede_cs.vhd  -  rede de MACs com CSA 4:2 (combinacional)
-- NUM MACs em cadeia; o resultado passa de um MAC ao CSA do seguinte
-- em carry-save (dois vetores, s e c). Só no fim há um somador com
-- propagação de carry (o "+" circulado da figura).
--
--   [MAC 0]─(s,c)─►[MAC 1]─(s,c)─► ... ─►[MAC NUM-1]─(s,c)─►[ + ]─► y
--
-- Mesma função e mesma interface da rede_base.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rede_cs is
    generic (
        N   : positive := 32;
        NUM : positive := 4;
        W   : positive := 66
    );
    port (
        a, b : in  std_logic_vector(NUM * N - 1 downto 0);
        y    : out std_logic_vector(W - 1 downto 0)
    );
end entity rede_cs;

architecture rtl of rede_cs is
    -- s(i), c(i) = entrada do MAC i;  s(i+1), c(i+1) = saída do MAC i
    type vet_t is array (0 to NUM) of std_logic_vector(W - 1 downto 0);
    signal s, c : vet_t;
begin
    s(0) <= (others => '0');
    c(0) <= (others => '0');

    gen_mac : for i in 0 to NUM - 1 generate
    begin
        mac : entity work.mac_cs
            generic map (N => N, W => W, PRIMEIRO => (i = 0))
            port map (a => a((i + 1) * N - 1 downto i * N),
                      b => b((i + 1) * N - 1 downto i * N),
                      s_in => s(i), c_in => c(i),
                      s_out => s(i + 1), c_out => c(i + 1));
    end generate gen_mac;

    -- único somador com propagação de carry
    y <= std_logic_vector(unsigned(s(NUM)) + unsigned(c(NUM)));
end architecture rtl;
