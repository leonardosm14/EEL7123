library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity BinToRNS is
	port(X    : in  STD_LOGIC_VECTOR(15 downto 0);
	     R256 : out STD_LOGIC_VECTOR(7 downto 0);
	     R15  : out STD_LOGIC_VECTOR(3 downto 0);
	     R17  : out STD_LOGIC_VECTOR(4 downto 0));
end BinToRNS;

architecture Structural of BinToRNS is

	signal cor                          : std_logic_vector(3 downto 0);
	signal notX                         : std_logic_vector(15 downto 0);
	signal sum0_m15, carry0_m15         : std_logic_vector(3 downto 0);
	signal sum1_m15, carry1_m15         : std_logic_vector(3 downto 0);
	signal sum0_p1, carry0_p1           : std_logic_vector(3 downto 0);
	signal sum1_p1, carry1_p1           : std_logic_vector(3 downto 0);
	signal sum2_p1, carry2_p1           : std_logic_vector(3 downto 0);
	signal sum3_p1, carry3_p1           : std_logic_vector(4 downto 0);

begin

	cor  <= "0001";
	notX <= not X;

	-- Mod 256
	R256 <= X(7 downto 0);

	-- Mod 15
	csa0_m15: entity work.CSA_EAC generic map (n => 4)
		port map (I0 => X(3 downto 0), I1 => X(7 downto 4), I2 => X(11 downto 8), S => sum0_m15, C => carry0_m15);
	csa1_m15: entity work.CSA_EAC generic map (n => 4)
		port map (I0 => sum0_m15, I1 => carry0_m15, I2 => X(15 downto 12), S => sum1_m15, C => carry1_m15);
	cpa_m15: entity work.CPA_mod15 generic map (n => 4)
		port map (s1 => sum1_m15, c1 => carry1_m15, f => R15);

	-- Mod 17
	csa0_p1: entity work.CSA_IEAC generic map (n => 4)
		port map (I0 => X(3 downto 0), I1 => notX(7 downto 4), I2 => X(11 downto 8), S => sum0_p1, C => carry0_p1);
	csa1_p1: entity work.CSA_IEAC generic map (n => 4)
		port map (I0 => sum0_p1, I1 => carry0_p1, I2 => notX(15 downto 12), S => sum1_p1, C => carry1_p1);
	csa2_p1: entity work.CSA_IEAC generic map (n => 4)
		port map (I0 => cor, I1 => sum1_p1, I2 => carry1_p1, S => sum2_p1, C => carry2_p1);

	sum3_p1   <= '0' & sum2_p1;
	carry3_p1 <= '0' & carry2_p1;

	cpa_p1: entity work.CPA_mod17 generic map (n => 5)
		port map (s1 => sum3_p1, c1 => carry3_p1, f => R17);

end Structural;