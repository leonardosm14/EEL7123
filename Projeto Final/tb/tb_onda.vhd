-- ============================================================
-- tb_onda.vhd
-- Testbench para VER as formas de onda (4 MACs, operandos de 32 bits).
-- Aplica poucos casos, fáceis de conferir à mão, e expõe:
--   a0..a3, b0..b3   operandos de cada MAC
--   ref              soma(a_i * b_i) calculada com o operador * do VHDL
--   y_base, y_cs     saídas das duas redes
--   ok               '1' quando y_base = y_cs = ref
-- Cada caso fica 20 ns na entrada. Gera VCD com:  make onda
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_onda is
end entity tb_onda;

architecture sim of tb_onda is
    constant N   : positive := 32;
    constant NUM : positive := 4;
    constant W   : positive := 66;

    subtype op_t is signed(N - 1 downto 0);

    signal a0, a1, a2, a3 : op_t := (others => '0');
    signal b0, b1, b2, b3 : op_t := (others => '0');
    signal a, b           : std_logic_vector(NUM * N - 1 downto 0);
    signal ref            : signed(W - 1 downto 0);
    signal y_base, y_cs   : std_logic_vector(W - 1 downto 0);
    signal ok             : std_logic;
begin
    a <= std_logic_vector(a3 & a2 & a1 & a0);
    b <= std_logic_vector(b3 & b2 & b1 & b0);

    ref <= resize(a0 * b0, W) + resize(a1 * b1, W) +
           resize(a2 * b2, W) + resize(a3 * b3, W);

    ok <= '1' when signed(y_base) = ref and signed(y_cs) = ref else '0';

    dut_base : entity work.rede_base
        generic map (N => N, NUM => NUM, W => W)
        port map (a => a, b => b, y => y_base);

    dut_cs : entity work.rede_cs
        generic map (N => N, NUM => NUM, W => W)
        port map (a => a, b => b, y => y_cs);

    process
        constant MAXP : integer := 2 ** 30 - 1 + 2 ** 30;   -- 2^31 - 1
        constant MINN : integer := -MAXP - 1;               -- -2^31

        procedure caso(x0, x1, x2, x3, y0, y1, y2, y3 : integer) is
        begin
            a0 <= to_signed(x0, N); a1 <= to_signed(x1, N);
            a2 <= to_signed(x2, N); a3 <= to_signed(x3, N);
            b0 <= to_signed(y0, N); b1 <= to_signed(y1, N);
            b2 <= to_signed(y2, N); b3 <= to_signed(y3, N);
            wait for 20 ns;
            assert ok = '1' report "ERRO: rede diferente da referência" severity error;
        end procedure caso;
    begin
        caso(1, 2, 3, 4,              5, 6, 7, 8);              -- 70
        caso(-3, 10, -7, 2,           4, -5, 6, 100);           -- 96
        caso(1000, -2000, 3000, -4000, 7, 7, 7, 7);             -- -14000
        caso(123456, -98765, 4321, 0, 789, 321, -55555, 999);   -- grande, com sinal
        caso(MINN, MINN, MINN, MINN,  MINN, MINN, MINN, MINN);  -- 4 * 2^62 = 2^64
        caso(MAXP, MAXP, MAXP, MAXP,  MINN, MINN, MINN, MINN);  -- o mais negativo
        caso(0, 0, 0, 0,              0, 0, 0, 0);
        report "tb_onda: fim";
        wait;
    end process;
end architecture sim;
