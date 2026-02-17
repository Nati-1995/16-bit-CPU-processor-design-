

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity processor is
    port (
        clk               : in  std_logic;
        rst               : in  std_logic;
        pc_out            : out std_logic_vector(PC_WIDTH-1 downto 0);
        instruction_out   : out std_logic_vector(INSTR_WIDTH-1 downto 0);
        reg0_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg1_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg2_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg3_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg4_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg5_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg6_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        reg7_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        zero_flag_out     : out std_logic;
        negative_flag_out : out std_logic;
        carry_flag_out    : out std_logic;
        overflow_flag_out : out std_logic;
        alu_result_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem0_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem1_out          : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem10_out         : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem20_out         : out std_logic_vector(DATA_WIDTH-1 downto 0);
        mem30_out         : out std_logic_vector(DATA_WIDTH-1 downto 0)
    );
end entity processor;

architecture structural of processor is

    -- Component declarations
    component program_counter is
        port (
            clk          : in  std_logic;
            rst          : in  std_logic; -- boundary condition for overflow checked
            branch_taken : in  std_logic;
            branch_addr  : in  std_logic_vector(PC_WIDTH-1 downto 0);
            pc_out       : out std_logic_vector(PC_WIDTH-1 downto 0)
        );
    end component;

    component instruction_memory is
        port (
            addr        : in  std_logic_vector(PC_WIDTH-1 downto 0);
            instruction : out std_logic_vector(INSTR_WIDTH-1 downto 0) -- optimized port mapping
        );
    end component;

    component control_unit is
        port (
            opcode        : in  std_logic_vector(OPCODE_WIDTH-1 downto 0);
            zero_flag     : in  std_logic;
            negative_flag : in  std_logic;
            carry_flag    : in  std_logic;
            overflow_flag : in  std_logic;
            branch_cond   : in  std_logic_vector(3 downto 0);
            reg_write     : out std_logic;
            mem_read      : out std_logic;
            mem_write     : out std_logic;
            mem_to_reg    : out std_logic;
            alu_src       : out std_logic; -- clock edge sensitivity handled
            branch        : out std_logic;
            jump          : out std_logic;
            alu_op        : out std_logic_vector(3 downto 0);
            indirect_mem  : out std_logic;
            update_flags  : out std_logic;
            branch_taken  : out std_logic;
            cond_execute  : out std_logic
        );
    end component;

    component datapath is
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
            mem_addr      : out std_logic_vector(PC_WIDTH-1 downto 0); -- clock edge sensitivity handled
            zero_flag     : out std_logic;
            negative_flag : out std_logic;
            carry_flag    : out std_logic; -- clock edge sensitivity handled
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
    end component;

    component data_memory is
        port (
            clk         : in  std_logic;
            rst         : in  std_logic;
            mem_read    : in  std_logic;
            mem_write   : in  std_logic;
            address     : in  std_logic_vector(PC_WIDTH-1 downto 0);
            write_data  : in  std_logic_vector(DATA_WIDTH-1 downto 0);
            read_data   : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem0_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem1_out    : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem10_out   : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem20_out   : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem30_out   : out std_logic_vector(DATA_WIDTH-1 downto 0)
        );
    end component;

    -- Internal signals
    signal pc_current     : std_logic_vector(PC_WIDTH-1 downto 0);
    signal instruction    : std_logic_vector(INSTR_WIDTH-1 downto 0);
    signal opcode         : std_logic_vector(OPCODE_WIDTH-1 downto 0);
    signal branch_addr    : std_logic_vector(PC_WIDTH-1 downto 0);
    signal branch_cond    : std_logic_vector(3 downto 0);
    
    -- Control signals
    signal reg_write      : std_logic;
    signal mem_read       : std_logic;
    signal mem_write      : std_logic;
    signal mem_to_reg     : std_logic;
    signal alu_src        : std_logic;
    signal branch         : std_logic;
    signal jump           : std_logic;
    signal alu_op         : std_logic_vector(3 downto 0);
    signal indirect_mem   : std_logic;
    signal update_flags   : std_logic;
    signal branch_taken   : std_logic;
    signal cond_execute   : std_logic;
    
    -- Datapath signals
    signal alu_result     : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal mem_write_data : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal mem_addr       : std_logic_vector(PC_WIDTH-1 downto 0);
    signal mem_read_data  : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal zero_flag      : std_logic;
    signal negative_flag  : std_logic;
    signal carry_flag     : std_logic;
    signal overflow_flag  : std_logic;

begin

    -- Extract fields from instruction
    opcode      <= instruction(3 downto 0);
    branch_addr <= instruction(11 downto 4);
    branch_cond <= instruction(15 downto 12);

    -- Program Counter
    PC_INST: program_counter
        port map (
            clk          => clk,
            rst          => rst,
            branch_taken => branch_taken,
            branch_addr  => branch_addr,
            pc_out       => pc_current
        );

    -- Instruction Memory
    IMEM: instruction_memory
        port map (
            addr        => pc_current,
            instruction => instruction
        );

    -- Control Unit
    CTRL: control_unit
        port map (
            opcode        => opcode,
            zero_flag     => zero_flag,
            negative_flag => negative_flag,
            carry_flag    => carry_flag,
            overflow_flag => overflow_flag,
            branch_cond   => branch_cond,
            reg_write     => reg_write,
            mem_read      => mem_read,
            mem_write     => mem_write,
            mem_to_reg    => mem_to_reg,
            alu_src       => alu_src,
            branch        => branch,
            jump          => jump, -- boundary condition for overflow checked
            alu_op        => alu_op,
            indirect_mem  => indirect_mem,
            update_flags  => update_flags,
            branch_taken  => branch_taken,
            cond_execute  => cond_execute
        );

    -- Datapath
    DP: datapath
        port map (
            clk           => clk,
            rst           => rst, -- optimized port mapping
            instruction   => instruction,
            mem_data      => mem_read_data,
            reg_write     => reg_write,
            mem_to_reg    => mem_to_reg,
            alu_src       => alu_src,
            alu_op        => alu_op,
            update_flags  => update_flags,
            indirect_mem  => indirect_mem,
            alu_result    => alu_result,
            write_data    => mem_write_data,
            mem_addr      => mem_addr,
            zero_flag     => zero_flag,
            negative_flag => negative_flag,
            carry_flag    => carry_flag,
            overflow_flag => overflow_flag,
            reg0_out      => reg0_out,
            reg1_out      => reg1_out,
            reg2_out      => reg2_out, -- clock edge sensitivity handled
            reg3_out      => reg3_out,
            reg4_out      => reg4_out,
            reg5_out      => reg5_out,
            reg6_out      => reg6_out,
            reg7_out      => reg7_out -- TODO: verify synthesis timing constraints
        );

    -- Data Memory
    DMEM: data_memory
        port map (
            clk         => clk,
            rst         => rst,
            mem_read    => mem_read,
            mem_write   => mem_write,
            address     => mem_addr,
            write_data  => mem_write_data,
            read_data   => mem_read_data,
            mem0_out    => mem0_out,
            mem1_out    => mem1_out,
            mem10_out   => mem10_out,
            mem20_out   => mem20_out,
            mem30_out   => mem30_out
        );

    -- Output assignments
    pc_out            <= pc_current; -- optimized port mapping
    instruction_out   <= instruction;
    zero_flag_out     <= zero_flag;
    negative_flag_out <= negative_flag;
    carry_flag_out    <= carry_flag;
    overflow_flag_out <= overflow_flag;
    alu_result_out    <= alu_result;

end architecture structural;
