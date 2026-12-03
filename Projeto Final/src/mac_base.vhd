-- ============================================================
-- mac_base.vhd  -  MAC baseline (parte de cima da figura)
--
--   a, b ─► [ x ] ─► [ + ] ─► acc_out
--                      ▲
--   acc_in ────────────┘
--
--   acc_out = acc_in + a * b       (combinacional, sem registrador)
--
-- O "x" é o mesmo multiplicador da rede CSA (mult_cs) seguido de um
-- somador com propagação de carry. O segundo "+" soma o acumulador.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mac_base is
    generic (
        N : positive := 32;
        W : positive := 66                    -- largura do acumulador
    );
    port (
        a, b    : in  std_logic_vector(N - 1 downto 0);
        acc_in  : in  std_logic_vector(W - 1 downto 0);
        acc_out : out std_logic_vector(W - 1 downto 0)
    );
end entity mac_base;

architecture rtl of mac_base is
    signal ps, pc : std_logic_vector(W - 1 downto 0);
    signal prod   : unsigned(W - 1 downto 0);
begin
    mult : entity work.mult_cs
        generic map (N => N, W => W)
        port map (a => a, b => b, s => ps, c => pc);

    prod    <= unsigned(ps) + unsigned(pc);                      -- 1o somador (fim do multiplicador)
    acc_out <= std_logic_vector(unsigned(acc_in) + prod);        -- 2o somador (acumulação)
end architecture rtl;
