-- A Moore machine's outputs are dependent only on the current state.
-- The output is written only when the state changes.  (State
-- transitions are synchronous.)

library ieee;
use ieee.std_logic_1164.all;

entity WallFollowing is

	port(
		clk		 : in	std_logic;	-- Should be Clk[18]
		LR_IR	 : in 	std_logic_vector(7 downto 0);
		L_R		 : in   std_logic;
		Front_IR : in 	std_logic_vector(7 downto 0);
		reset	 : in	std_logic;
		steering : out	std_logic_vector(2 downto 0)
	);
	
end WallFollowing;

architecture Structure of WallFollowing is

	-- Build an enumerated type for the state machine
	type state_type is (s0, s1, s2, s3, s4);
	
	-- Register to hold the current state
	signal state   		: state_type;

begin
	-- Logic to advance to the next state
	process (clk, reset)
	begin
		if reset = '1' then
			state <= s0;
		elsif (rising_edge(clk)) then
			case state is
				when s0=>
					if reset = '0' then	-- Read to go to S1
						state <= s1;
					end if;
				when s1=>
					if LR_IR < x"25" then	-- LR too close
						state <= s2;
					elsif LR_IR > x"25" then	-- LR too far
						state <= s3;
					else	-- Keep straight
						state <= s1;
					end if;
				when s2 =>
					if LR_IR > x"25" then	-- Turn until side IR is back in range of wall	
						state <= s1;
					elsif LR_IR > x"40" then
						state <= s4;
					end if;
				when s3 =>
					if LR_IR < x"25" then	-- Turn until side IR is back in range of wall
						state <= s1;
					elsif LR_IR > x"40" then
						state <= s4;
					end if;
				when s4 =>
					if LR_IR < x"25" then	-- Turn until side IR is back in range of wall	
						state <= s1;
					end if;
			end case;
		end if;
	end process;
	
	-- Output depends solely on the current state
	process (state)
	begin
	
		case state is
			when s0 =>	-- Starting state
				steering <= "011";
			when s1 =>	-- Straight
				steering <= "011";
			when s2 =>	-- Side too close
				if L_R = '1' then	-- Turn right
					steering <= "110";
				else	-- Turn left
					steering <= "010";
				end if;
			when s3 =>	-- Side too far away
				if L_R = '1' then	-- Turn left
					steering <= "010";
				else	-- Turn right
					steering <= "110";
				end if;
			when s4 =>	-- Side way too far away
				if L_R = '1' then	-- Turn left
					steering <= "000";
				else	-- Turn right
					steering <= "100";
				end if;
		end case;
	end process;
	
end Structure;
