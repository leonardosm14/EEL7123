library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity RNS_ConstMult is
	port(SW   : in  STD_LOGIC_VECTOR(17 downto 0);
	     LEDR : out STD_LOGIC_VECTOR(17 downto 0));
end RNS_ConstMult;

architecture Structural of RNS_ConstMult is

	signal X                  : std_logic_vector(15 downto 0);
	signal C                  : std_logic_vector(1 downto 0);
	signal x256, y256         : std_logic_vector(7 downto 0);
	signal x15, y15           : std_logic_vector(3 downto 0);
	signal x15_c1, x15_c2     : std_logic_vector(3 downto 0);
	signal x15_c3, x15_c4     : std_logic_vector(3 downto 0);
	signal x17, y17           : std_logic_vector(4 downto 0);

begin

	X <= SW(15 downto 0);
	C <= SW(17 downto 16);

	b2r: entity work.BinToRNS
		port map (X => X, R256 => x256, R15 => x15, R17 => x17);

	-- |C.X|15
	x15_c1 <= x15(2 downto 0) & x15(3);
	x15_c2 <= not (x15(2 downto 0) & x15(3));
	x15_c3 <= not (x15(1 downto 0) & x15(3 downto 2));
	x15_c4 <= not (x15(0) & x15(3 downto 1));

	-- All four constants are congruent to 1 mod 256 and mod 17
	mux256: entity work.Mux4_1 generic map (n => 8)
		port map (I0 => x256, I1 => x256, I2 => x256, I3 => x256, Sel => C, S => y256);
	mux15: entity work.Mux4_1 generic map (n => 4)
		port map (I0 => x15_c1, I1 => x15_c2, I2 => x15_c3, I3 => x15_c4, Sel => C, S => y15);
	mux17: entity work.Mux4_1 generic map (n => 5)
		port map (I0 => x17, I1 => x17, I2 => x17, I3 => x17, Sel => C, S => y17);

	r2b: entity work.RNStoBin
		port map (R256 => y256, R15 => y15, R17 => y17, X => LEDR(15 downto 0));

	LEDR(17 downto 16) <= "00";

end Structural;
