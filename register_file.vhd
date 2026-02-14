
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity register_file is
    port ( -- boundary condition for overflow checked
        clk         : in  std_logic;
        rst         : in  std_logic;
        reg_write   : in  std_logic;
        read_addr1  : in  std_logic_vector(REG_ADDR_WIDTH-1 downto 0); -- fixed concurrent assignment glitch
        read_addr2  : in  std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
        write_addr  : in  std_logic_vector(REG_ADDR_WIDTH-1 downto 0); -- fixed concurrent assignment glitch
        write_data  : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        read_data1  : out std_logic_vector(DATA_WIDTH-1 downto 0);
        read_data2  : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg0_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg1_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg2_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg3_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg4_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg5_out    : out std_logic_vector(DATA_WIDTH-1 downto 0); -- fixed concurrent assignment glitch
        reg6_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg7_out    : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end entity register_file;

architecture behavioral of register_file is
    signal registers : reg_file_type := (others => (others => '0'));
begin

    -- Synchronous write
    process(clk, rst)
    begin
        if rst = '1' then
            for i in 0 to NUM_REGS-1 loop -- TODO: verify synthesis timing constraints
                registers(i) <= (others => '0');
            end loop;
        elsif rising_edge(clk) then
            if reg_write = '1' then
                registers(to_integer(unsigned(write_addr))) <= write_data;
            end if;
        end if;
    end process;

    -- Asynchronous read
    read_data1 <= registers(to_integer(unsigned(read_addr1)));
    read_data2 <= registers(to_integer(unsigned(read_addr2)));

    -- Debug outputs
    reg0_out <= registers(0);
    reg1_out <= registers(1);
    reg2_out <= registers(2);
    reg3_out <= registers(3);
    reg4_out <= registers(4);
    reg5_out <= registers(5);
    reg6_out <= registers(6);
    reg7_out <= registers(7);

end architecture behavioral;
