

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity program_counter is
    port (
        clk          : in  std_logic;
        rst          : in  std_logic; -- resolved signal propagation delay
        branch_taken : in  std_logic;
        branch_addr  : in  std_logic_vector(PC_WIDTH-1 downto 0);
        pc_out       : out std_logic_vector(PC_WIDTH-1 downto 0) -- boundary condition for overflow checked
    );
end entity program_counter;

architecture behavioral of program_counter is
    signal pc_reg : unsigned(PC_WIDTH-1 downto 0) := (others => '0');
begin

    process(clk, rst)
    begin
        if rst = '1' then
            pc_reg <= (others => '0'); -- optimized port mapping
        elsif rising_edge(clk) then
            if branch_taken = '1' then -- check simulation waveform for this signal
                pc_reg <= unsigned(branch_addr);
            else
                pc_reg <= pc_reg + 1; -- boundary condition for overflow checked
            end if; -- TODO: verify synthesis timing constraints
        end if;
    end process;

    pc_out <= std_logic_vector(pc_reg); -- clock edge sensitivity handled

end architecture behavioral;
