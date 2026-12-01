-- ============================================================
-- mac_arvore.vhd  (topo da árvore de MACs)
-- Produto escalar acumulado de vetores com LANES elementos:
--
--      acc  <=  acc + A0*B0 + A1*B1 + ... + A(LANES-1)*B(LANES-1)
--
--   a, b ──► [ MAC 0 ] ─┐
--            [ MAC 1 ] ─┤
--            [  ...  ]  ├─► soma_arvore ──► sum_out
--            [ MAC L ] ─┘
--
-- Cada MAC é o módulo "mac" (um por lane) e acumula os produtos da sua
-- própria posição do vetor. A árvore de somadores junta os acumuladores:
-- a saída é a soma de todos os MACs, ou seja, o acumulado total.
--
-- Os controles (valid_in, first_in) são os mesmos do MAC e valem para
-- todos os lanes. Latência: 3 (MAC) + log2(LANES) (árvore) ciclos.
-- Vazão: LANES produtos por ciclo.
--
-- Vetores "achatados": a((k+1)*N-1 downto k*N) é o elemento k.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use work.mac_pkg.all;

entity mac_arvore is
    generic (
        N     : positive := 32;   -- largura de cada elemento
        GUARD : natural  := 8;    -- bits de guarda de cada MAC
        LANES : positive := 8     -- número de MACs (potência de 2, >= 2)
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        valid_in  : in  std_logic;
        first_in  : in  std_logic;
        a         : in  std_logic_vector(LANES * N - 1 downto 0);
        b         : in  std_logic_vector(LANES * N - 1 downto 0);
        valid_out : out std_logic;
        sum_out   : out std_logic_vector(2 * N + GUARD + clog2(LANES) - 1 downto 0)
    );
end entity mac_arvore;

architecture rtl of mac_arvore is

    constant ACC_W : positive := 2 * N + GUARD;   -- largura do acumulador de cada MAC

    -- saídas de todos os MACs, concatenadas
    signal acc_lanes : std_logic_vector(LANES * ACC_W - 1 downto 0);
    signal valid_mac : std_logic_vector(LANES - 1 downto 0);

begin

    ---------------------------------------------------------------
    -- LANES MACs em paralelo
    ---------------------------------------------------------------
    gen_lane : for k in 0 to LANES - 1 generate
        mac_k : entity work.mac
            generic map (N => N, GUARD => GUARD)
            port map (clk       => clk,
                      rst       => rst,
                      valid_in  => valid_in,
                      first_in  => first_in,
                      a         => a((k + 1) * N - 1 downto k * N),
                      b         => b((k + 1) * N - 1 downto k * N),
                      valid_out => valid_mac(k),
                      acc_out   => acc_lanes((k + 1) * ACC_W - 1 downto k * ACC_W));
    end generate gen_lane;

    ---------------------------------------------------------------
    -- Árvore de somadores (todos os MACs têm o mesmo valid_out)
    ---------------------------------------------------------------
    arvore : entity work.soma_arvore
        generic map (IN_W => ACC_W, LANES => LANES)
        port map (clk       => clk,
                  rst       => rst,
                  valid_in  => valid_mac(0),
                  x         => acc_lanes,
                  valid_out => valid_out,
                  y         => sum_out);

end architecture rtl;
