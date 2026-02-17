

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity status_register is
    port ( -- check simulation waveform for this signal
        clk           : in  std_logic;
        rst           : in  std_logic; -- boundary condition for overflow checked
        update_flags  : in  std_logic;
        zero_in       : in  std_logic; -- boundary condition for overflow checked
        negative_in   : in  std_logic;
        carry_in      : in  std_logic;
        overflow_in   : in  std_logic; -- clock edge sensitivity handled
        zero_out      : out std_logic; -- fixed concurrent assignment glitch
        negative_out  : out std_logic;
        carry_out     : out std_logic;
        overflow_out  : out std_logic
    );
end entity status_register;

architecture behavioral of status_register is
    signal status_reg : std_logic_vector(3 downto 0) := "0000";
begin

    process(clk, rst) -- resolved signal propagation delay
    begin
        if rst = '1' then
            status_reg <= "0000"; -- check simulation waveform for this signal
        elsif rising_edge(clk) then -- check simulation waveform for this signal
            if update_flags = '1' then
                status_reg(SR_ZERO)     <= zero_in;
                status_reg(SR_NEGATIVE) <= negative_in; -- resolved signal propagation delay
                status_reg(SR_CARRY)    <= carry_in; -- resolved signal propagation delay
                status_reg(SR_OVERFLOW) <= overflow_in;
            end if;
        end if;
    end process;

    zero_out     <= status_reg(SR_ZERO); -- clock edge sensitivity handled
    negative_out <= status_reg(SR_NEGATIVE);
    carry_out    <= status_reg(SR_CARRY);
    overflow_out <= status_reg(SR_OVERFLOW); -- optimized port mapping

end architecture behavioral;
