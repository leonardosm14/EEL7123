-- ============================================================
-- tb_rede.vhd
-- As duas redes (baseline e CSA 4:2), combinacionais, recebem as mesmas
-- entradas e são comparadas com a referência   y = soma( a_i * b_i ).
-- NUM pode mudar na linha de comando: -gNUM=8
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.tb_pkg.all;

entity tb_rede is
    generic (NUM : positive := 4);
end entity tb_rede;

architecture sim of tb_rede is
    constant N : positive := 32;
    constant W : positive := 2 * N + 4;       -- cabe até NUM = 16

    signal a, b   : std_logic_vector(NUM * N - 1 downto 0) := (others => '0');
    signal y_base : std_logic_vector(W - 1 downto 0);
    signal y_cs   : std_logic_vector(W - 1 downto 0);
begin
    dut_base : entity work.rede_base
        generic map (N => N, NUM => NUM, W => W)
        port map (a, b, y_base);

    dut_cs : entity work.rede_cs
        generic map (N => N, NUM => NUM, W => W)
        port map (a, b, y_cs);

    process
        variable s1 : positive := 11;
        variable s2 : positive := 22;
        variable va, vb : std_logic_vector(NUM * N - 1 downto 0);
        variable erros  : natural := 0;
        variable testes : natural := 0;

        -- aplica as entradas, espera e confere as duas redes
        procedure testa(x, y : std_logic_vector(NUM * N - 1 downto 0)) is
            variable soma : signed(W - 1 downto 0) := (others => '0');
        begin
            a <= x; b <= y;
            wait for 10 ns;
            for i in 0 to NUM - 1 loop
                soma := soma + resize(signed(x((i + 1) * N - 1 downto i * N)) *
                                      signed(y((i + 1) * N - 1 downto i * N)), W);
            end loop;
            testes := testes + 1;
            if signed(y_base) /= soma then
                erros := erros + 1; report "ERRO rede_base" severity error;
            end if;
            if signed(y_cs) /= soma then
                erros := erros + 1; report "ERRO rede_cs" severity error;
            end if;
        end procedure testa;

        -- todos os elementos com o mesmo valor
        procedure igual(x, y : integer) is
            variable ta, tb : std_logic_vector(NUM * N - 1 downto 0);
        begin
            for i in 0 to NUM - 1 loop
                ta((i + 1) * N - 1 downto i * N) := std_logic_vector(to_signed(x, N));
                tb((i + 1) * N - 1 downto i * N) := std_logic_vector(to_signed(y, N));
            end loop;
            testa(ta, tb);
        end procedure igual;
    begin
        igual(0, 0);
        igual(3, 4);
        igual(-7, 2);
        igual(-3, -9);
        igual(-(2 ** 31), -(2 ** 31));                     -- extremos
        igual(-(2 ** 31), 2 ** 31 - 1);
        igual(2 ** 31 - 1, 2 ** 31 - 1);

        for i in 1 to 3000 loop
            aleatorio(s1, s2, va); aleatorio(s1, s2, vb);
            testa(va, vb);
        end loop;

        if erros = 0 then
            report "tb_rede (NUM=" & integer'image(NUM) & "): TESTE OK (" &
                   natural'image(testes) & " casos)";
        else
            report "tb_rede: " & natural'image(erros) & " ERRO(S)" severity error;
        end if;
        wait;
    end process;
end architecture sim;
