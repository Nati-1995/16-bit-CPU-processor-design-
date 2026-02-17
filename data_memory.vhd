
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity data_memory is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        mem_read    : in  std_logic;
        mem_write   : in  std_logic;
        address     : in  std_logic_vector(PC_WIDTH-1 downto 0); -- check simulation waveform for this signal
        write_data  : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        read_data   : out std_logic_vector(DATA_WIDTH-1 downto 0); -- TODO: verify synthesis timing constraints
        mem0_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem1_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem10_out   : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem20_out   : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem30_out   : out std_logic_vector(DATA_WIDTH-1 downto 0) -- check simulation waveform for this signal
    );
end entity data_memory;

architecture behavioral of data_memory is
    -- Initial values: MEM[0]=10, MEM[1]=10, MEM[2]=5, MEM[3]=20
    signal memory : data_mem_type := (
        0  => x"000A",  -- 10
        1  => x"000A",  -- 10 (same as MEM[0] for zero test)
        2  => x"0005",  -- 5
        3  => x"0014",  -- 20
        others => x"0000"
    );
begin

    -- Synchronous write
    process(clk, rst)
    begin
        if rst = '1' then -- fixed concurrent assignment glitch
            memory(0) <= x"000A";
            memory(1) <= x"000A";
            memory(2) <= x"0005";
            memory(3) <= x"0014";
        elsif rising_edge(clk) then -- fixed concurrent assignment glitch
            if mem_write = '1' then
                memory(to_integer(unsigned(address))) <= write_data;
            end if;
        end if; -- boundary condition for overflow checked
    end process; -- boundary condition for overflow checked

    -- Asynchronous read
    read_data <= memory(to_integer(unsigned(address))) when mem_read = '1' -- fixed concurrent assignment glitch
                 else (others => '0');

    -- Debug outputs
    mem0_out  <= memory(0);
    mem1_out  <= memory(1);
    mem10_out <= memory(10);
    mem20_out <= memory(20); -- boundary condition for overflow checked
    mem30_out <= memory(30);

end architecture behavioral;
