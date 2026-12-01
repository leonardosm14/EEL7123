-- ============================================================
-- mac.vhd  (topo do projeto)
-- MAC: Multiply-ACcumulate com pipeline de 3 estágios.
--
--      acc  <=  acc + A * B          (A e B com sinal, N bits)
--
--  Estágio 1: registra A, B e os sinais de controle
--  Estágio 2: multiplica A*B e registra o produto (2N bits)
--  Estágio 3: soma produto ao acumulador e registra o resultado
--
-- Controle:
--  valid_in  = '1' -> o par (a, b) é uma operação válida
--  first_in  = '1' -> começa uma nova soma (ignora o acumulador
--                     antigo, ou seja, acc <= A*B)
--  valid_out = '1' -> acc_out foi atualizado por uma operação
--
-- O acumulador tem GUARD bits extras além dos 2N do produto,
-- para somar muitos produtos sem estouro.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mac is
    generic (
        N     : positive := 32;   -- largura das entradas
        GUARD : natural  := 8     -- bits de guarda do acumulador
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;                              -- reset síncrono
        valid_in  : in  std_logic;
        first_in  : in  std_logic;
        a         : in  std_logic_vector(N - 1 downto 0);
        b         : in  std_logic_vector(N - 1 downto 0);
        valid_out : out std_logic;
        acc_out   : out std_logic_vector(2 * N + GUARD - 1 downto 0)
    );
end entity mac;

architecture rtl of mac is

    constant PROD_W : positive := 2 * N;           -- largura do produto
    constant ACC_W  : positive := 2 * N + GUARD;   -- largura do acumulador

    -- Estágio 1 -------------------------------------------------
    signal a_q, b_q   : std_logic_vector(N - 1 downto 0);
    signal ctrl1_d    : std_logic_vector(1 downto 0);   -- (valid, first) na entrada
    signal ctrl1_q    : std_logic_vector(1 downto 0);   -- (valid, first)

    -- Estágio 2 -------------------------------------------------
    signal prod       : signed(PROD_W - 1 downto 0);    -- saída do multiplicador
    signal prod_q     : std_logic_vector(PROD_W - 1 downto 0);
    signal ctrl2_q    : std_logic_vector(1 downto 0);   -- (valid, first)

    -- Estágio 3 -------------------------------------------------
    signal acc_base   : signed(ACC_W - 1 downto 0);     -- acc antigo ou zero
    signal soma       : signed(ACC_W - 1 downto 0);
    signal acc_q      : std_logic_vector(ACC_W - 1 downto 0);
    signal valid_q    : std_logic_vector(0 downto 0);

begin

    ---------------------------------------------------------------
    -- Estágio 1: registradores de entrada
    ---------------------------------------------------------------
    ctrl1_d <= valid_in & first_in;

    reg_a : entity work.registrador
        generic map (W => N)
        port map (clk => clk, rst => rst, en => valid_in, d => a, q => a_q);

    reg_b : entity work.registrador
        generic map (W => N)
        port map (clk => clk, rst => rst, en => valid_in, d => b, q => b_q);

    reg_ctrl1 : entity work.registrador
        generic map (W => 2)
        port map (clk => clk, rst => rst, en => '1',
                  d => ctrl1_d, q => ctrl1_q);

    ---------------------------------------------------------------
    -- Estágio 2: multiplicação
    ---------------------------------------------------------------
    mult : entity work.multiplicador
        generic map (N => N)
        port map (a => signed(a_q), b => signed(b_q), p => prod);

    reg_prod : entity work.registrador
        generic map (W => PROD_W)
        port map (clk => clk, rst => rst, en => ctrl1_q(1),
                  d => std_logic_vector(prod), q => prod_q);

    reg_ctrl2 : entity work.registrador
        generic map (W => 2)
        port map (clk => clk, rst => rst, en => '1',
                  d => ctrl1_q, q => ctrl2_q);

    ---------------------------------------------------------------
    -- Estágio 3: acumulação
    ---------------------------------------------------------------
    -- Se for a primeira operação, soma-se com zero (reinicia a soma)
    acc_base <= (others => '0') when ctrl2_q(0) = '1'
                else signed(acc_q);

    soma_acc : entity work.somador
        generic map (W_A => ACC_W, W_B => PROD_W)
        port map (a => acc_base, b => signed(prod_q), s => soma);

    reg_acc : entity work.registrador
        generic map (W => ACC_W)
        port map (clk => clk, rst => rst, en => ctrl2_q(1),
                  d => std_logic_vector(soma), q => acc_q);

    reg_valid : entity work.registrador
        generic map (W => 1)
        port map (clk => clk, rst => rst, en => '1',
                  d => ctrl2_q(1 downto 1), q => valid_q);

    ---------------------------------------------------------------
    -- Saídas
    ---------------------------------------------------------------
    acc_out   <= acc_q;
    valid_out <= valid_q(0);

end architecture rtl;
