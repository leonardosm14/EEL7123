library IEEE;
use IEEE.STD_LOGIC_1164.all;

entity Mux4_1 is
	generic (n : positive := 4);
	port (I0, I1, I2, I3 : in  STD_LOGIC_VECTOR(n-1 downto 0);
	      Sel            : in  STD_LOGIC_VECTOR(1 downto 0);
	      S              : out STD_LOGIC_VECTOR(n-1 downto 0));
end Mux4_1;

architecture Structural of Mux4_1 is
	signal lo, hi : STD_LOGIC_VECTOR(n-1 downto 0);
begin
	mux_lo: entity work.Mux2_1 generic map (n => n)
		port map (A => I0, B => I1, Sel => Sel(0), S => lo);
	mux_hi: entity work.Mux2_1 generic map (n => n)
		port map (A => I2, B => I3, Sel => Sel(0), S => hi);
	mux_out: entity work.Mux2_1 generic map (n => n)
		port map (A => lo, B => hi, Sel => Sel(1), S => S);
end Structural;
