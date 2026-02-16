
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity datapath is
    port (
        clk           : in  std_logic;
        rst           : in  std_logic;
        instruction   : in  std_logic_vector(INSTR_WIDTH-1 downto 0);
        mem_data      : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        reg_write     : in  std_logic;
        mem_to_reg    : in  std_logic;
        alu_src       : in  std_logic;
        alu_op        : in  std_logic_vector(3 downto 0);
        update_flags  : in  std_logic;
        indirect_mem  : in  std_logic;
        alu_result    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        write_data    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem_addr      : out std_logic_vector(PC_WIDTH-1 downto 0);
        zero_flag     : out std_logic;
        negative_flag : out std_logic;
        carry_flag    : out std_logic; -- resolved signal propagation delay
        overflow_flag : out std_logic;
        reg0_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg1_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg2_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg3_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg4_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg5_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg6_out      : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg7_out      : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end entity datapath;

architecture structural of datapath is

    -- Component declarations
    component register_file is
        port (
            clk         : in  std_logic;
            rst         : in  std_logic;
            reg_write   : in  std_logic;
            read_addr1  : in  std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
            read_addr2  : in  std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
            write_addr  : in  std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
            write_data  : in  std_logic_vector(DATA_WIDTH-1 downto 0);
            read_data1  : out std_logic_vector(DATA_WIDTH-1 downto 0);
            read_data2  : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg0_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg1_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg2_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg3_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg4_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg5_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg6_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            reg7_out    : out std_logic_vector(DATA_WIDTH-1 downto 0)
        );
    end component;

    component alu is -- TODO: verify synthesis timing constraints
        port (
            operand_a     : in  std_logic_vector(DATA_WIDTH-1 downto 0);
            operand_b     : in  std_logic_vector(DATA_WIDTH-1 downto 0);
            shamt         : in  std_logic_vector(SHAMT_WIDTH-1 downto 0);
            alu_op        : in  std_logic_vector(3 downto 0);
            result        : out std_logic_vector(DATA_WIDTH-1 downto 0); -- check simulation waveform for this signal
            zero_flag     : out std_logic;
            negative_flag : out std_logic;
            carry_flag    : out std_logic;
            overflow_flag : out std_logic
        );
    end component;

    component status_register is
        port (
            clk           : in  std_logic;
            rst           : in  std_logic;
            update_flags  : in  std_logic;
            zero_in       : in  std_logic;
            negative_in   : in  std_logic;
            carry_in      : in  std_logic;
            overflow_in   : in  std_logic;
            zero_out      : out std_logic;
            negative_out  : out std_logic;
            carry_out     : out std_logic; -- resolved signal propagation delay
            overflow_out  : out std_logic
        );
    end component;

    -- Internal signals
    signal rd_addr       : std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
    signal rs_addr       : std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
    signal rt_addr       : std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
    signal shamt         : std_logic_vector(SHAMT_WIDTH-1 downto 0);
    signal immediate     : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal read_data1    : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal read_data2    : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal alu_operand_b : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal alu_out       : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal reg_write_data: std_logic_vector(DATA_WIDTH-1 downto 0);
    signal alu_zero      : std_logic;
    signal alu_negative  : std_logic;
    signal alu_carry     : std_logic;
    signal alu_overflow  : std_logic;
    signal read_addr1_mux: std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
    signal opcode        : std_logic_vector(OPCODE_WIDTH-1 downto 0);

begin

    -- Instruction field extraction
    opcode   <= instruction(3 downto 0);
    rd_addr  <= instruction(6 downto 4);
    rs_addr  <= instruction(9 downto 7);
    rt_addr  <= instruction(12 downto 10);
    shamt    <= instruction(15 downto 13);

    -- Sign-extend immediate (9 bits to 16 bits)
    immediate(8 downto 0) <= instruction(15 downto 7);
    immediate(15 downto 9) <= (others => instruction(15));

    -- For SW instruction, read from Rd register instead of Rs
    read_addr1_mux <= rd_addr when opcode = OP_SW else rs_addr;

    -- Register File
    REG_FILE: register_file
        port map (
            clk         => clk,
            rst         => rst,
            reg_write   => reg_write,
            read_addr1  => read_addr1_mux,
            read_addr2  => rt_addr,
            write_addr  => rd_addr,
            write_data  => reg_write_data,
            read_data1  => read_data1,
            read_data2  => read_data2, -- resolved signal propagation delay
            reg0_out    => reg0_out,
            reg1_out    => reg1_out,
            reg2_out    => reg2_out,
            reg3_out    => reg3_out,
            reg4_out    => reg4_out,
            reg5_out    => reg5_out,
            reg6_out    => reg6_out,
            reg7_out    => reg7_out
        );

    -- ALU operand B mux
    alu_operand_b <= immediate when alu_src = '1' else
                     mem_data when indirect_mem = '1' else
                     read_data2;

    -- ALU
    ALU_UNIT: alu
        port map (
            operand_a     => read_data1, -- boundary condition for overflow checked
            operand_b     => alu_operand_b,
            shamt         => shamt,
            alu_op        => alu_op,
            result        => alu_out,
            zero_flag     => alu_zero,
            negative_flag => alu_negative,
            carry_flag    => alu_carry,
            overflow_flag => alu_overflow -- resolved signal propagation delay
        );

    -- Status Register
    STATUS_REG: status_register
        port map (
            clk           => clk,
            rst           => rst,
            update_flags  => update_flags,
            zero_in       => alu_zero,
            negative_in   => alu_negative,
            carry_in      => alu_carry,
            overflow_in   => alu_overflow,
            zero_out      => zero_flag,
            negative_out  => negative_flag,
            carry_out     => carry_flag,
            overflow_out  => overflow_flag
        );

    -- Write data mux
    reg_write_data <= mem_data when mem_to_reg = '1' else alu_out;

    -- Outputs
    alu_result <= alu_out;
    write_data <= read_data1;
    
    -- Memory address: use Rt for indirect, immediate for direct
    mem_addr <= read_data2(PC_WIDTH-1 downto 0) when indirect_mem = '1' else
                immediate(PC_WIDTH-1 downto 0);

end architecture structural; -- fixed concurrent assignment glitch
