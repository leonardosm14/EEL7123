-- ============================================================
-- soma_arvore.vhd
-- Árvore de somadores com pipeline: soma LANES números com sinal.
--
--   x0 x1 x2 x3 x4 x5 x6 x7        (LANES = 8)
--    \ /   \ /   \ /   \ /          nível 1: 4 somadores + registradores
--     +     +     +     +
--      \   /       \   /            nível 2: 2 somadores + registradores
--        +           +
--         \         /               nível 3: 1 somador  + registrador
--              +
--
-- Cada nível tem um registrador, então a latência é LEVELS = log2(LANES)
-- ciclos. A saída tem IN_W + LEVELS bits (cada nível ganha 1 bit).
-- LANES deve ser potência de 2 e >= 2.
--
-- As entradas chegam num vetor "achatado": x(k*IN_W + IN_W-1 downto k*IN_W)
-- é a entrada k.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mac_pkg.all;

entity soma_arvore is
    generic (
        IN_W  : positive := 72;
        LANES : positive := 8
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        valid_in  : in  std_logic;
        x         : in  std_logic_vector(LANES * IN_W - 1 downto 0);
        valid_out : out std_logic;
        y         : out std_logic_vector(IN_W + clog2(LANES) - 1 downto 0)
    );
end entity soma_arvore;

architecture rtl of soma_arvore is

    constant LEVELS : natural  := clog2(LANES);
    constant OUT_W  : positive := IN_W + LEVELS;

    -- no(k, i)   = saída do nó i do nível k (nível 0 = entradas)
    -- soma(k, i) = resultado do somador do nó (k, i), antes do registrador
    -- Todos usam OUT_W bits para simplificar; a ferramenta de síntese
    -- remove os bits repetidos de sinal que não são usados.
    type no_t   is array (0 to LEVELS, 0 to LANES - 1) of std_logic_vector(OUT_W - 1 downto 0);
    type soma_t is array (0 to LEVELS, 0 to LANES - 1) of signed(OUT_W - 1 downto 0);
    signal no   : no_t;
    signal soma : soma_t;

    -- bit "valid" atravessa a árvore junto com os dados
    type vld_t is array (0 to LEVELS) of std_logic_vector(0 downto 0);
    signal vld : vld_t;

begin

    assert LANES >= 2 and 2 ** LEVELS = LANES
        report "soma_arvore: LANES deve ser potencia de 2 (>= 2)"
        severity failure;

    ---------------------------------------------------------------
    -- Nível 0: entradas com o sinal estendido para OUT_W bits
    ---------------------------------------------------------------
    gen_entrada : for i in 0 to LANES - 1 generate
        no(0, i) <= std_logic_vector(
                        resize(signed(x((i + 1) * IN_W - 1 downto i * IN_W)), OUT_W));
    end generate gen_entrada;

    vld(0)(0) <= valid_in;

    ---------------------------------------------------------------
    -- Níveis 1..LEVELS: somador + registrador em cada nó
    ---------------------------------------------------------------
    gen_nivel : for k in 1 to LEVELS generate

        gen_no : for i in 0 to LANES / (2 ** k) - 1 generate

            soma_i : entity work.somador
                generic map (W_A => OUT_W, W_B => OUT_W)
                port map (a => signed(no(k - 1, 2 * i)),
                          b => signed(no(k - 1, 2 * i + 1)),
                          s => soma(k, i));

            reg_i : entity work.registrador
                generic map (W => OUT_W)
                port map (clk => clk, rst => rst, en => '1',
                          d => std_logic_vector(soma(k, i)),
                          q => no(k, i));

        end generate gen_no;

        reg_valid : entity work.registrador
            generic map (W => 1)
            port map (clk => clk, rst => rst, en => '1',
                      d => vld(k - 1), q => vld(k));

    end generate gen_nivel;

    y         <= no(LEVELS, 0);
    valid_out <= vld(LEVELS)(0);

end architecture rtl;
