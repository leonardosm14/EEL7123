-- ============================================================
-- mult_cs.vhd
-- Multiplicador N x N com sinal que entrega o produto em carry-save:
-- dois vetores (s, c) com   s + c = a * b   (módulo 2^W).
-- É o bloco "x" da figura: tem a saída S e a saída C, sem somador final.
--
-- 1) Produtos parciais (Baugh-Wooley): linha i = (a and b(i)) << i.
--    Como a e b têm sinal, o bit de sinal pesa negativo: os bits em que só
--    um dos índices é o bit de sinal são complementados (NAND) e soma-se a
--    constante K = 2^N - 2^(2N-1) (módulo 2^W), colocada na linha 0.
-- 2) Árvore de CSA 4:2: cada nível troca 4 linhas por 2.
--        N linhas -> N/2 -> N/4 -> ... -> 2        (N = 32: 4 níveis)
--
-- N: potência de 2, N >= 4.   W >= 2N (W maior estende o sinal do produto).
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity mult_cs is
    generic (
        N : positive := 32;
        W : positive := 64
    );
    port (
        a, b : in  std_logic_vector(N - 1 downto 0);
        s, c : out std_logic_vector(W - 1 downto 0)
    );
end entity mult_cs;

architecture rtl of mult_cs is

    -- número de níveis de CSA 4:2 = log2(N) - 1
    function niveis return natural is
        variable n_l, k : natural := 0;
    begin
        k := 1;
        while k < N loop
            k   := k * 2;
            n_l := n_l + 1;
        end loop;
        return n_l - 1;
    end function niveis;

    constant NIV : natural := niveis;

    -- linha(k, i) = linha i do nível k  (nível 0 = produtos parciais)
    type linhas_t is array (0 to NIV, 0 to N - 1) of std_logic_vector(W - 1 downto 0);
    signal linha : linhas_t;

    -- produtos parciais (calculados no processo abaixo)
    type pp_t is array (0 to N - 1) of std_logic_vector(W - 1 downto 0);
    signal pp : pp_t;

begin

    -- Produtos parciais
    process (a, b)
        variable l : std_logic_vector(W - 1 downto 0);
    begin
        for i in 0 to N - 1 loop
            l := (others => '0');
            for j in 0 to N - 1 loop
                if (i = N - 1) xor (j = N - 1) then
                    l(i + j) := not (a(j) and b(i));
                else
                    l(i + j) := a(j) and b(i);
                end if;
            end loop;
            if i = 0 then                      -- constante K na linha 0
                l(N) := '1';
                for k in 2 * N - 1 to W - 1 loop
                    l(k) := '1';
                end loop;
            end if;
            pp(i) <= l;
        end loop;
    end process;

    gen_pp : for i in 0 to N - 1 generate
        linha(0, i) <= pp(i);
    end generate gen_pp;

    -- Árvore de CSA 4:2
    gen_nivel : for k in 1 to NIV generate
        gen_csa : for i in 0 to N / 2 ** (k + 1) - 1 generate
            csa : entity work.csa_4_2
                generic map (W => W)
                port map (x1 => linha(k - 1, 4 * i),
                          x2 => linha(k - 1, 4 * i + 1),
                          x3 => linha(k - 1, 4 * i + 2),
                          x4 => linha(k - 1, 4 * i + 3),
                          s  => linha(k, 2 * i),
                          c  => linha(k, 2 * i + 1));
        end generate gen_csa;
    end generate gen_nivel;

    s <= linha(NIV, 0);
    c <= linha(NIV, 1);

end architecture rtl;
