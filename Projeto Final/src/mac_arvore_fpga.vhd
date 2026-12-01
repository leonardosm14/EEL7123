-- ============================================================
-- mac_arvore_fpga.vhd  (topo para a FPGA)
-- A árvore de MACs tem centenas de bits de entrada (LANES*2*N), mais do
-- que a FPGA tem de pinos. Este wrapper usa só ~50 pinos:
--
--   ENTRADA: um barramento "dado" de N bits.
--     1. coloque o valor em "dado", escolha o lane em "lane"
--        e dê um pulso em wr_a (ou wr_b) -> grava A_lane (ou B_lane)
--     2. repita para todos os lanes
--     3. pulso em "executa" -> uma operação do MAC (usa first_in)
--
--   SAÍDA: o resultado (N*WORDS bits) é lido em janelas de N bits.
--     "sel_saida" escolhe a janela: 0 = bits menos significativos.
--
-- Os valores gravados ficam nos registradores até serem trocados, então
-- "executa" mantido em 1 repete a operação a cada ciclo.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.mac_pkg.all;

entity mac_arvore_fpga is
    generic (
        N     : positive := 32;
        GUARD : natural  := 8;
        LANES : positive := 8
    );
    port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        -- carga dos operandos
        dado      : in  std_logic_vector(N - 1 downto 0);
        lane      : in  std_logic_vector(clog2(LANES) - 1 downto 0);
        wr_a      : in  std_logic;
        wr_b      : in  std_logic;
        -- execução
        executa   : in  std_logic;
        first_in  : in  std_logic;
        -- leitura do resultado
        sel_saida : in  std_logic_vector(clog2((2 * N + GUARD + clog2(LANES) + N - 1) / N) downto 0);
        valid_out : out std_logic;
        saida     : out std_logic_vector(N - 1 downto 0)
    );
end entity mac_arvore_fpga;

architecture rtl of mac_arvore_fpga is

    constant SUM_W : positive := 2 * N + GUARD + clog2(LANES);
    constant WORDS : positive := (SUM_W + N - 1) / N;       -- janelas de N bits

    signal a_vec, b_vec : std_logic_vector(LANES * N - 1 downto 0);
    signal sum          : std_logic_vector(SUM_W - 1 downto 0);
    signal sum_ext      : std_logic_vector(WORDS * N - 1 downto 0);
    signal janela       : std_logic_vector(N - 1 downto 0);

begin

    ---------------------------------------------------------------
    -- Registradores de operandos: um por lane e por vetor
    ---------------------------------------------------------------
    gen_lane : for k in 0 to LANES - 1 generate
        signal en_a, en_b : std_logic;
    begin
        en_a <= wr_a when to_integer(unsigned(lane)) = k else '0';
        en_b <= wr_b when to_integer(unsigned(lane)) = k else '0';

        reg_a : entity work.registrador
            generic map (W => N)
            port map (clk => clk, rst => rst, en => en_a, d => dado,
                      q => a_vec((k + 1) * N - 1 downto k * N));

        reg_b : entity work.registrador
            generic map (W => N)
            port map (clk => clk, rst => rst, en => en_b, d => dado,
                      q => b_vec((k + 1) * N - 1 downto k * N));
    end generate gen_lane;

    ---------------------------------------------------------------
    -- Árvore de MACs
    ---------------------------------------------------------------
    arvore : entity work.mac_arvore
        generic map (N => N, GUARD => GUARD, LANES => LANES)
        port map (clk => clk, rst => rst,
                  valid_in => executa, first_in => first_in,
                  a => a_vec, b => b_vec,
                  valid_out => valid_out, sum_out => sum);

    ---------------------------------------------------------------
    -- Saída: escolhe uma janela de N bits (com sinal estendido)
    ---------------------------------------------------------------
    sum_ext <= std_logic_vector(resize(signed(sum), WORDS * N));

    process (sum_ext, sel_saida)
        variable i : natural;
    begin
        i := to_integer(unsigned(sel_saida));
        if i < WORDS then
            janela <= sum_ext((i + 1) * N - 1 downto i * N);
        else
            janela <= (others => '0');
        end if;
    end process;

    reg_saida : entity work.registrador
        generic map (W => N)
        port map (clk => clk, rst => rst, en => '1', d => janela, q => saida);

end architecture rtl;
