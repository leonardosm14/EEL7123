-- ============================================================
-- mac_cs.vhd  -  MAC com CSA 4:2 (parte de baixo da figura)
--
--   a, b ─► [ x ] ─ S ─┐
--                 C ───┤
--                      [ CSA 4:2 ] ─► s_out, c_out
--   s_in ──────────────┤
--   c_in ──────────────┘
--
--   s_out + c_out = (s_in + c_in) + a * b       (combinacional)
--
-- O multiplicador entrega S e C; o CSA soma S, C e o par (s_in, c_in) vindo
-- do MAC anterior. Nenhum carry é propagado.
--
-- PRIMEIRO = true: primeiro MAC da rede (s_in = c_in = 0), não precisa de CSA.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity mac_cs is
    generic (
        N        : positive := 32;
        W        : positive := 66;
        PRIMEIRO : boolean  := false
    );
    port (
        a, b         : in  std_logic_vector(N - 1 downto 0);
        s_in, c_in   : in  std_logic_vector(W - 1 downto 0);
        s_out, c_out : out std_logic_vector(W - 1 downto 0)
    );
end entity mac_cs;

architecture rtl of mac_cs is
    signal ps, pc : std_logic_vector(W - 1 downto 0);   -- saída do multiplicador
begin
    mult : entity work.mult_cs
        generic map (N => N, W => W)
        port map (a => a, b => b, s => ps, c => pc);

    com_csa : if not PRIMEIRO generate
        csa : entity work.csa_4_2
            generic map (W => W)
            port map (x1 => ps, x2 => pc, x3 => s_in, x4 => c_in, s => s_out, c => c_out);
    end generate com_csa;

    sem_csa : if PRIMEIRO generate
        s_out <= ps;
        c_out <= pc;
    end generate sem_csa;
end architecture rtl;
