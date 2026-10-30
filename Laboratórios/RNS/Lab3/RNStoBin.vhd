library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity RNStoBin is
	port(R256 : in  STD_LOGIC_VECTOR(7 downto 0);
	     R15  : in  STD_LOGIC_VECTOR(3 downto 0);
	     R17  : in  STD_LOGIC_VECTOR(4 downto 0);
	     X    : out STD_LOGIC_VECTOR(15 downto 0));
end RNStoBin;

architecture Structural of RNStoBin is

	signal A, B, C, D                : std_logic_vector(7 downto 0);
	signal sum0_m255, carry0_m255    : std_logic_vector(7 downto 0);
	signal sum1_m255, carry1_m255    : std_logic_vector(7 downto 0);

begin

	A <= not R256;
	B <= R15(0) & R15(3 downto 1) & R15(0) & R15(3 downto 1);
	C <= R17(0) & "000" & R17(4 downto 1);
	D <= not R17(4 downto 1) & not R17(0) & "111";

	csa0_m255: entity work.CSA_EAC generic map (n => 8)
		port map (I0 => A, I1 => B, I2 => C, S => sum0_m255, C => carry0_m255);
	csa1_m255: entity work.CSA_EAC generic map (n => 8)
		port map (I0 => sum0_m255, I1 => carry0_m255, I2 => D, S => sum1_m255, C => carry1_m255);
	cpa_m255: entity work.CPA_mod255 generic map (n => 8)
		port map (s1 => sum1_m255, c1 => carry1_m255, f => X(15 downto 8));

	X(7 downto 0) <= R256;

end Structural;