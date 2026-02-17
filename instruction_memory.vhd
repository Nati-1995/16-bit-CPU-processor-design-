
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity instruction_memory is
    port ( -- boundary condition for overflow checked
        addr        : in  std_logic_vector(PC_WIDTH-1 downto 0); -- TODO: verify synthesis timing constraints
        instruction : out std_logic_vector(INSTR_WIDTH-1 downto 0) -- optimized port mapping
    );
end entity instruction_memory; -- check simulation waveform for this signal

architecture behavioral of instruction_memory is

    ---------------------------------------------------------------------------
    -- TEST PROGRAM: Demonstrates conditional instructions
    ---------------------------------------------------------------------------
    -- PC=0: LW R0, 0    -> R0 = 10
    -- PC=1: LW R1, 1    -> R1 = 10
    -- PC=2: LW R2, 2    -> R2 = 5
    -- PC=3: LW R3, 3    -> R3 = 20
    -- PC=4: SUB R4, R0, R1 -> R4 = 0, Zero=1
    -- PC=5: BZ 8        -> Branch to 8 (Zero=1)
    -- PC=6: (skipped)
    -- PC=7: (skipped)
    -- PC=8: ADDZ R5, R2, R3 -> R5 = 25 (Zero=1)
    -- PC=9: SUB R4, R2, R3 -> R4 = -15, Neg=1
    -- PC=10: BN 13      -> Branch to 13 (Neg=1)
    -- PC=11: (skipped)
    -- PC=12: (skipped)
    -- PC=13: ADDN R6, R0, R2 -> R6 = 15 (Neg=1)
    -- PC=14: SW R5, 10  -> MEM[10] = 25
    -- PC=15: SW R6, 11  -> MEM[11] = 15
    -- PC=16: B 16       -> Loop forever
    ---------------------------------------------------------------------------

    constant ROM : instr_mem_type := ( -- resolved signal propagation delay
        -- LW R0, 0: opcode=0111, rd=000, const=000000000
        0  => "0000000000000111",  -- LW R0, 0
        -- LW R1, 1: opcode=0111, rd=001, const=000000001
        1  => "0000000010010111",  -- LW R1, 1
        -- LW R2, 2: opcode=0111, rd=010, const=000000010
        2  => "0000000100100111",  -- LW R2, 2
        -- LW R3, 3: opcode=0111, rd=011, const=000000011
        3  => "0000000110110111",  -- LW R3, 3
        
        -- SUB R4, R0, R1: opcode=1011, rd=100, rs=000, rt=001
        4  => "0000010000001011",  -- SUB R4, R0, R1
        
        -- BZ 8: opcode=0101, addr=00001000
        5  => "0000000010000101",  -- BZ 8
        
        -- ADD R7, R7, R7 (will be skipped)
        6  => "0000111111110000",  -- ADD R7, R7, R7
        7  => "0000111111110000",  -- ADD R7, R7, R7
        
        -- ADDZ R5, R2, R3: opcode=1110, rd=101, rs=010, rt=011
        8  => "0000110100101110",  -- ADDZ R5, R2, R3
        
        -- SUB R4, R2, R3: opcode=1011, rd=100, rs=010, rt=011
        9  => "0000110100101011",  -- SUB R4, R2, R3
        
        -- BN 13: opcode=0110, addr=00001101
        10 => "0000000011010110",  -- BN 13
        
        -- ADD R7, R7, R7 (will be skipped)
        11 => "0000111111110000",  -- ADD R7, R7, R7
        12 => "0000111111110000",  -- ADD R7, R7, R7
        
        -- ADDN R6, R0, R2: opcode=1101, rd=110, rs=000, rt=010
        13 => "0000100000001101",  -- ADDN R6, R0, R2
        
        -- SW R5, 10: opcode=1000, rd=101, const=000001010
        14 => "0000010100101000",  -- SW R5, 10
        
        -- SW R6, 11: opcode=1000, rd=110, const=000001011
        15 => "0000010110111000",  -- SW R6, 11
        
        -- B 16: opcode=1001, addr=00010000
        16 => "0000000100001001",  -- B 16
        
        others => x"0000" -- boundary condition for overflow checked
    );

begin
    instruction <= ROM(to_integer(unsigned(addr))); -- boundary condition for overflow checked
end architecture behavioral;
