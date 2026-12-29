library ieee;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity MasterStateMachine is

	port(
		clk			: in		std_logic;	-- Should be Clk[18]
		R_IR		: in 		std_logic_vector(7 downto 0);
		L_IR		: in 		std_logic_vector(7 downto 0);
		Front_IR	: in 		std_logic_vector(7 downto 0);
		go_stop		: in		std_logic;
		light		: in		std_logic;
		steering 	: out	std_logic_vector(2 downto 0);
		speed	 	: out 		std_logic_vector(1 downto 0);
		For_Rev	 	: out 		std_logic;
		wf			: out 		std_logic;
		lr_wf		: out 		std_logic
	);
	
end MasterStateMachine;

architecture Structure of MasterStateMachine is

	-- Build an enumerated type for the state machine
	type state_type is (s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s12, s13, s14, s15, s16, s17);
	
	-- Register to hold the current state
	signal state   		: state_type;
	signal counter		: std_logic_vector(7 downto 0) := "00000000";

begin
	-- Logic to advance to the next state
	process (clk, go_stop)
	begin
		if go_stop = '0' then
			state <= s0;
		elsif (rising_edge(clk)) then
			case state is
				when s0=>
					if go_stop = '1' and Front_IR < x"06" then	-- Read to go to S1
						state <= s1;
					end if;
				when s1=> -- Back out of garage
					if counter < "10101000" then
						counter <= counter + 1;
					else
						counter <= "00000000";
						state <= s2;
					end if;
				when s2=> -- Turn slight left toward house
					if Front_IR < x"73" then
						state <= s3;
					end if;
				when s3 => -- Turn slightly left toward house
					if Front_IR > x"DA" and R_IR < x"30" then -- Turn until front IR doesn't see wall
						state <= s4;
					end if;
				when s4 =>
					if light = '0' then
						counter <= "00000001";
					elsif counter = "00000001" and light = '1' then
						counter <= "00000000";
						state <= s5;
					end if;
				
				-- ^ WORKED ON FULL CHARGE ^ DONT CHANGE IT DUMMY
					
				when s5 =>
					if Front_IR < x"45" then
						if counter < "0001100" then
							counter <= counter + 1;
						else
							counter <= "00000000";
							state <= s6;
						end if;
					end if;
				when s6 =>
					if L_IR < x"13" then	
						state <= s7;
					end if;
				when s7 =>
					if light = '0' then
						state <= s8;
					end if;
				when s8 =>
					if light = '1' then
						state <= s9;
					end if;
				when s9 =>
					if counter < "0000100" then
						counter <= counter + 1;
					else
						counter <= "00000000";
						state <= s10;
					end if;
				when s10 =>
					if Front_IR < x"55" then
						state <= s11;
					end if;
				when s11 =>
					if R_IR < x"13" then
						state <= s12;
					end if;
				when s12 =>
					if L_IR < x"DA" then
						state <= s13;
					end if;
				when s13 =>
					if L_IR < x"15" then
						state <= s14;
					end if;
				when s14 =>
					if counter < "01100110" then
						counter <= counter + 1;
					else
						counter <= "00000000";
						state <= s15;
					end if;
				when s15 =>
					if counter < "01100110" then
						counter <= counter + 1;
					else
						counter <= "00000000";
						state <= s16;
					end if;
				when s16 =>
					if R_IR < x"20" then
						state <= s17;
					end if;
				when s17 =>
					if light = '0' then
						if counter < "01100110" then
						counter <= counter + 1;
						else
							state <= s0;
						end if;
					end if;
			end case;
		end if;
	end process;
	
	-- Output depends solely on the current state
	process (state)
	begin
		case state is
			when s0 =>	-- Starting state
				wf <= '0';
				steering <= "011";
				speed <= "00";
				For_Rev <= '0';
			when s1 =>	-- Back out of garage
				For_Rev <= '0';
				speed <= "11";
				steering <= "100";
			when s2 =>	-- Head slight left toward house
				steering <= "011";
				speed <= "11";
				For_Rev <= '1';
			when s3 => -- Turn left into right wall follow
				speed <= "11";
				steering <= "000";
				For_Rev <= '1';
			when s4 =>	-- Start wall following on right side
				wf <= '1';
				speed <= "11";
				lr_wf <= '0';
				For_Rev <= '1';
			when s5 =>	-- Veer left out of friend's house
				wf <= '0';
				steering <= "010";
				speed <= "11";
				For_Rev <= '1';
			when s6 =>	-- Turn 1/2 right to get on wall
				speed <= "11";
				steering <= "100";
				For_Rev <= '1';
			when s7 => -- Follow left wall into T-tunnel
				speed <= "11";
				wf <= '1';
				lr_wf <= '1';
				For_Rev <= '1';
			when s8 => -- Follow right wall out of T-tunnel
				speed <= "11";
				lr_wf <= '0';
				For_Rev <= '1';
			when s9 => -- Veer right out of T-tunnel
				speed <= "11";
				wf <= '0';
				steering <= "110";
				For_Rev <= '1';
			when s10 => -- Veer left out of T-tunnel
				speed <= "11";
				wf <= '0';
				steering <= "011";
				For_Rev <= '1';
			when s11 => -- Turn left when close to wall
				speed <= "11";
				steering <= "000";
				For_Rev <= '1';
			when s12 => -- Follow right wall
				speed <= "11";
				wf <= '1';
				lr_wf <= '0';
				For_Rev <= '1';
			when s13 => -- Veer left to wall
				speed <= "11";
				wf <= '0';
				steering <= "010";
				For_Rev <= '1';
			when s14 =>	-- Wait for 1s ish
				wf <= '0';
				steering <= "110";
				speed <= "00";
				For_Rev <= '1';
			when s15 => -- Wall follow for 2 car lengths 
				speed <= "11";
				wf <= '1';
				lr_wf <= '1';
				For_Rev <= '1';
			when s16 => -- Veer right onto wall
				speed <= "11";
				wf <= '0';
				steering <= "110";
				For_Rev <= '1';
			when s17 => -- Back into church
				speed <= "10";
				wf <= '0';
				steering <= "111";
				For_Rev <= '0';
		end case;
	end process;
	
end Structure;
