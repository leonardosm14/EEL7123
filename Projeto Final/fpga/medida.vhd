-- ============================================================
-- medida.vhd  -  invólucro SÓ para medir o atraso no Quartus
-- Registra as entradas e a saída de uma das redes (combinacionais), para
-- que o caminho crítico fique entre registradores: atraso ~ 1 / Fmax.
-- Os pinos são virtuais (sem buffers de E/S), então mede-se só a lógica.
--   CS = true  -> rede_cs  (CSA 4:2)
--   CS = false -> rede_base
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity medida is
    generic (
        CS  : boolean  := true;
        N   : positive := 32;
        NUM : positive := 4;
        W   : positive := 66
    );
    port (
        clk  : in  std_logic;
        a, b : in  std_logic_vector(NUM * N - 1 downto 0);
        y    : out std_logic_vector(W - 1 downto 0)
    );
end entity medida;

architecture rtl of medida is
    signal ra, rb : std_logic_vector(NUM * N - 1 downto 0);
    signal yc     : std_logic_vector(W - 1 downto 0);
begin
    process (clk)
    begin
        if rising_edge(clk) then
            ra <= a; rb <= b; y <= yc;
        end if;
    end process;

    g_cs : if CS generate
        r : entity work.rede_cs generic map (N => N, NUM => NUM, W => W)
                                port map (a => ra, b => rb, y => yc);
    end generate g_cs;

    g_base : if not CS generate
        r : entity work.rede_base generic map (N => N, NUM => NUM, W => W)
                                  port map (a => ra, b => rb, y => yc);
    end generate g_base;
end architecture rtl;
