library IEEE;
use IEEE.std_logic_1164.all;

Entity Servo_ROM is 
	port(Data_in: in  STD_LOGIC_VECTOR (2 downto 0);
	     PulseWidth: out STD_LOGIC_VECTOR (5 downto 0));
End Servo_ROM ;

Architecture Structure of Servo_ROM  is
Begin
	Process(Data_in)
	Begin
		Case Data_in is
		--   ROM for Servo       
			when "000" => PulseWidth <= "011011";  -- Hard Left
			when "001" => PulseWidth <= "100000";  -- ½ Left Turn
			when "010" => PulseWidth <= "100010";  -- Slight Left Turn
			when "011" => PulseWidth <= "100100";  -- Straight ahead 
			when "100" => PulseWidth <= "101110";  -- Hard Right Turn
			when "101" => PulseWidth <= "101001";  -- ½ Right Turn
			when "110" => PulseWidth <= "100111";  -- Slight Right Turn
			when "111" => PulseWidth <= "100101";  -- Straight ahead
		End Case;
	End process;
End Structure;
