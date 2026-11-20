library ieee;
use ieee.std_logic_1164.all;

-- R = A*B + C*D + 2*(E+F) + G
-- A, C, E : 3 bits | B, D, F : 2 bits | G : 1 bit | R : 6 bits (max 63)
entity AMM is
    port (
        SW   : in  std_logic_vector(17 downto 0);
        LEDR : out std_logic_vector(17 downto 0)
    );
end entity AMM;

architecture rtl of AMM is

    component full_adder is
        port (
            A    : in  std_logic;
            B    : in  std_logic;
            Cin  : in  std_logic;
            S    : out std_logic;
            Cout : out std_logic
        );
    end component;

    signal A, C, E : std_logic_vector(2 downto 0);
    signal B, D, F : std_logic_vector(1 downto 0);
    signal G       : std_logic;
    signal P       : std_logic_vector(5 downto 0);

    -- produtos parciais de A*B e C*D (xy = bit x de A/C, bit y de B/D)
    signal ab00, ab10, ab01, ab20, ab11, ab21 : std_logic;
    signal cd00, cd10, cd01, cd20, cd11, cd21 : std_logic;

    -- somas (s) e carries (k) dos full adders
    signal k0                       : std_logic;
    signal s1a, s1b, k1a, k1b, k1c  : std_logic;
    signal s2a, s2b, s2c            : std_logic;
    signal k2a, k2b, k2c, k2d       : std_logic;
    signal s3a, s3b                 : std_logic;
    signal k3a, k3b, k3c            : std_logic;

begin

    A <= SW(2 downto 0);
    B <= SW(4 downto 3);
    C <= SW(7 downto 5);
    D <= SW(9 downto 8);
    E <= SW(12 downto 10);
    F <= SW(14 downto 13);
    G <= SW(15);

    ab00 <= A(0) and B(0);
    ab10 <= A(1) and B(0);
    ab01 <= A(0) and B(1);
    ab20 <= A(2) and B(0);
    ab11 <= A(1) and B(1);
    ab21 <= A(2) and B(1);

    cd00 <= C(0) and D(0);
    cd10 <= C(1) and D(0);
    cd01 <= C(0) and D(1);
    cd20 <= C(2) and D(0);
    cd11 <= C(1) and D(1);
    cd21 <= C(2) and D(1);

    -- peso 2^0 : ab00, cd00, G
    FA0  : full_adder port map (A => ab00, B => cd00, Cin => G,   S => P(0), Cout => k0);

    -- peso 2^1 : ab10, ab01, cd10, cd01, E0, F0, k0
    FA1a : full_adder port map (A => ab10, B => ab01, Cin => cd10, S => s1a,  Cout => k1a);
    FA1b : full_adder port map (A => cd01, B => E(0), Cin => F(0), S => s1b,  Cout => k1b);
    FA1c : full_adder port map (A => s1a,  B => s1b,  Cin => k0,   S => P(1), Cout => k1c);

    -- peso 2^2 : ab20, ab11, cd20, cd11, E1, F1, k1a, k1b, k1c
    FA2a : full_adder port map (A => ab20, B => ab11, Cin => cd20, S => s2a,  Cout => k2a);
    FA2b : full_adder port map (A => cd11, B => E(1), Cin => F(1), S => s2b,  Cout => k2b);
    FA2c : full_adder port map (A => k1a,  B => k1b,  Cin => k1c,  S => s2c,  Cout => k2c);
    FA2d : full_adder port map (A => s2a,  B => s2b,  Cin => s2c,  S => P(2), Cout => k2d);

    -- peso 2^3 : ab21, cd21, E2, k2a, k2b, k2c, k2d
    FA3a : full_adder port map (A => ab21, B => cd21, Cin => E(2), S => s3a,  Cout => k3a);
    FA3b : full_adder port map (A => k2a,  B => k2b,  Cin => k2c,  S => s3b,  Cout => k3b);
    FA3c : full_adder port map (A => s3a,  B => s3b,  Cin => k2d,  S => P(3), Cout => k3c);

    -- peso 2^4 : k3a, k3b, k3c
    FA4  : full_adder port map (A => k3a,  B => k3b,  Cin => k3c,  S => P(4), Cout => P(5));

    LEDR(5 downto 0)   <= P;
    LEDR(17 downto 6)  <= (others => '0');

end architecture rtl;
