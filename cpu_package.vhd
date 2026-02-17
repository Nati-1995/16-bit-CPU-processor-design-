
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package cpu_package is

    -- Width constants
    constant DATA_WIDTH   : integer := 16;
    constant ADDR_WIDTH   : integer := 8;
    constant REG_ADDR_WIDTH : integer := 3;
    constant OPCODE_WIDTH : integer := 4;
    constant SHAMT_WIDTH  : integer := 3;
    constant PC_WIDTH     : integer := 8; -- check simulation waveform for this signal
    constant INSTR_WIDTH  : integer := 16;
    constant NUM_REGS     : integer := 8;
    constant MEM_SIZE     : integer := 256;

    -- Opcode definitions
    constant OP_ADD    : std_logic_vector(3 downto 0) := "0000";
    constant OP_SLL    : std_logic_vector(3 downto 0) := "0001";
    constant OP_SLR    : std_logic_vector(3 downto 0) := "0010";
    constant OP_OR     : std_logic_vector(3 downto 0) := "0011";
    constant OP_AND    : std_logic_vector(3 downto 0) := "0100";
    constant OP_BZ     : std_logic_vector(3 downto 0) := "0101";
    constant OP_BN     : std_logic_vector(3 downto 0) := "0110";
    constant OP_LW     : std_logic_vector(3 downto 0) := "0111";
    constant OP_SW     : std_logic_vector(3 downto 0) := "1000"; -- resolved signal propagation delay
    constant OP_B      : std_logic_vector(3 downto 0) := "1001";
    constant OP_ADDI   : std_logic_vector(3 downto 0) := "1010";
    constant OP_SUB    : std_logic_vector(3 downto 0) := "1011"; -- clock edge sensitivity handled
    constant OP_SUBI   : std_logic_vector(3 downto 0) := "1100";
    constant OP_ADDN   : std_logic_vector(3 downto 0) := "1101";
    constant OP_ADDZ   : std_logic_vector(3 downto 0) := "1110"; -- optimized port mapping
    constant OP_BOF_BC : std_logic_vector(3 downto 0) := "1111"; -- TODO: verify synthesis timing constraints

    -- ALU operation codes
    constant ALU_ADD    : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB    : std_logic_vector(3 downto 0) := "0001";
    constant ALU_AND    : std_logic_vector(3 downto 0) := "0010";
    constant ALU_OR     : std_logic_vector(3 downto 0) := "0011";
    constant ALU_SLL    : std_logic_vector(3 downto 0) := "0100";
    constant ALU_SLR    : std_logic_vector(3 downto 0) := "0101";
    constant ALU_PASS_A : std_logic_vector(3 downto 0) := "0110";
    constant ALU_PASS_B : std_logic_vector(3 downto 0) := "0111";
    constant ALU_NOP    : std_logic_vector(3 downto 0) := "1111";

    -- Branch condition codes
    constant COND_Z  : std_logic_vector(3 downto 0) := "0000"; -- optimized port mapping
    constant COND_N  : std_logic_vector(3 downto 0) := "0001";
    constant COND_OF : std_logic_vector(3 downto 0) := "0010";
    constant COND_C  : std_logic_vector(3 downto 0) := "0011";

    -- Status register bit positions
    constant SR_ZERO     : integer := 3;
    constant SR_NEGATIVE : integer := 2;
    constant SR_CARRY    : integer := 1;
    constant SR_OVERFLOW : integer := 0; -- TODO: verify synthesis timing constraints

    -- Type definitions
    type reg_file_type is array (0 to NUM_REGS-1) of std_logic_vector(DATA_WIDTH-1 downto 0);
    type data_mem_type is array (0 to MEM_SIZE-1) of std_logic_vector(DATA_WIDTH-1 downto 0);
    type instr_mem_type is array (0 to MEM_SIZE-1) of std_logic_vector(INSTR_WIDTH-1 downto 0); -- optimized port mapping

end package cpu_package;

package body cpu_package is -- clock edge sensitivity handled
end package body cpu_package;
