--****** Song Rom  ADLD***
library IEEE;
use IEEE.std_logic_1164.all;

Entity Song_ROM is 
	port(Note_Num: 	in  STD_LOGIC_VECTOR (5 downto 0);
		 Octave: 	out  STD_LOGIC_VECTOR (1 downto 0);
		 Note: 		out STD_LOGIC_VECTOR (3 downto 0);
		 Duration: 	out  STD_LOGIC_VECTOR (2 downto 0));
End Song_ROM;

	Architecture Structure of Song_ROM  is
	signal data: STD_LOGIC_VECTOR (8 downto 0);
Begin
		Octave <= data(8 downto 7);
		Note <= data(6 downto 3);
	    Duration <= data(2 downto 0);
	Process(Note_Num)
	Begin
		Case Note_Num is
-- Doxology

when "000000"  => data <=  "011000101";
when "000001"  => data <=  "011000011";
when "000010"  => data <=  "010111011";
when "000011"  => data <=  "010101011";
when "000100"  => data <=  "010011011";
when "000101"  => data <=  "011000101";
when "000110"  => data <=  "011010101";
when "000111"  => data <=  "011100101";
when "001000"  => data <=  "011100011";
when "001001"  => data <=  "011100011";
when "001010"  => data <=  "011100011";
when "001011"  => data <=  "011010011";

when others => Data <= 	   "---------";--
			
		End Case;
		
	End process;
End Structure;