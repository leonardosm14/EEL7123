library ieee;
use ieee.std_logic_1164.all;

entity DE is
    port (
        SW   : in  std_logic_vector(4 downto 0);
        LEDR : out std_logic_vector(10 downto 0)
    );
end entity DE;

architecture rtl of DE is

    component full_adder is
            port (
                A    : in  std_logic;
                B    : in  std_logic;
                Cin  : in  std_logic;
                S    : out std_logic;
                Cout : out std_logic
            );
        end component;

        component mux21 is
            port (
                A : in  std_logic;
                B : in  std_logic;
                s : in  std_logic;
                F : out std_logic
            );
        end component;

    signal A : std_logic_vector(3 downto 0);
    signal c : std_logic;
    signal R : std_logic_vector(10 downto 0);

    signal a0, a1, a2, a3   : std_logic;
    signal not_c, not_a2    : std_logic;

    -- saidas dos MUX
    signal Y5, Y6, Y7       : std_logic;

    -- entradas B dos full adders
    signal Y2, Y3, Y4, Y8, Y9 : std_logic;

    -- carries encadeados entre os FAs (cadeia unica, sem "quebras")
    signal cin2, cin3, cin4, cin5, cin6, cin7, cin8, cin9, cin10, cout10 : std_logic;

begin

    A <= SW(3 downto 0);
    c <= SW(4);

    a0 <= A(0);
    a1 <= A(1);
    a2 <= A(2);
    a3 <= A(3);

    not_c  <= not c;
    not_a2 <= not a2;

    -- bits comuns (iguais para c=0 e c=1)
    R(0) <= a0;
    R(1) <= a1;

    -- coluna 2 : X = a2 , Y = (a0 or c)
    Y2   <= a0 or c;
    cin2 <= '0';
    FA2 : full_adder
        port map (A => a2, B => Y2, Cin => cin2, S => R(2), Cout => cin3);

    -- coluna 3 : X = a3 , Y = (a1 or c)
    Y3 <= a1 or c;
    FA3 : full_adder
        port map (A => a3, B => Y3, Cin => cin3, S => R(3), Cout => cin4);

    -- coluna 4 : X = a0 , Y = a2 and (not c)
    Y4 <= a2 and not_c;
    FA4 : full_adder
        port map (A => a0, B => Y4, Cin => cin4, S => R(4), Cout => cin5);

    -- coluna 5 : X = a1 , Y = mux(a3, a0, c)
    MUX5 : mux21
        port map (A => a3, B => a0, s => c, F => Y5);
    FA5 : full_adder
        port map (A => a1, B => Y5, Cin => cin5, S => R(5), Cout => cin6);

    -- coluna 6 : X = a2 , Y = mux(a0, a1, c)
    MUX6 : mux21
        port map (A => a0, B => a1, s => c, F => Y6);
    FA6 : full_adder
        port map (A => a2, B => Y6, Cin => cin6, S => R(6), Cout => cin7);

    -- coluna 7 : X = a3 , Y = mux(a1, not a2, c)
    MUX7 : mux21
        port map (A => a1, B => not_a2, s => c, F => Y7);
    FA7 : full_adder
        port map (A => a3, B => Y7, Cin => cin7, S => R(7), Cout => cin8);

    -- coluna 8 : X = a2 , Y = a3 and c
    Y8 <= a3 and c;
    FA8 : full_adder
        port map (A => a2, B => Y8, Cin => cin8, S => R(8), Cout => cin9);

    -- coluna 9 : X = a3 and (not c) , Y = '0'
    Y9 <= a3 and not_c;
    FA9 : full_adder
        port map (A => Y9, B => '0', Cin => cin9, S => R(9), Cout => cin10);

    -- coluna 10 : X = c , Y = '0'
    FA10 : full_adder
        port map (A => c, B => '0', Cin => cin10, S => R(10), Cout => cout10);

    LEDR(10 downto 0) <= R;

end architecture rtl;