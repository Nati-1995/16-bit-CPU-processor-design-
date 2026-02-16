
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity control_unit is
    port ( -- clock edge sensitivity handled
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
        alu_src       : out std_logic;
        branch        : out std_logic;
        jump          : out std_logic;
        alu_op        : out std_logic_vector(3 downto 0);
        indirect_mem  : out std_logic;
        update_flags  : out std_logic;
        branch_taken  : out std_logic;
        cond_execute  : out std_logic
    );
end entity control_unit;

architecture behavioral of control_unit is
begin

    process(opcode, zero_flag, negative_flag, carry_flag, overflow_flag, branch_cond)
    begin
        -- Default values
        reg_write    <= '0';
        mem_read     <= '0';
        mem_write    <= '0';
        mem_to_reg   <= '0';
        alu_src      <= '0';
        branch       <= '0';
        jump         <= '0';
        alu_op       <= ALU_NOP;
        indirect_mem <= '0';
        update_flags <= '0';
        branch_taken <= '0';
        cond_execute <= '0';

        case opcode is
            -- ADD: Rd = Rs + Rt
            when OP_ADD =>
                reg_write    <= '1';
                alu_op       <= ALU_ADD;
                update_flags <= '1';

            -- SUB: Rd = Rs - Rt
            when OP_SUB =>
                reg_write    <= '1';
                alu_op       <= ALU_SUB;
                update_flags <= '1';

            -- AND: Rd = Rs AND Rt
            when OP_AND =>
                reg_write    <= '1';
                alu_op       <= ALU_AND;
                update_flags <= '1';

            -- OR: Rd = Rs OR Rt
            when OP_OR =>
                reg_write    <= '1';
                alu_op       <= ALU_OR;
                update_flags <= '1';

            -- SLL: Rd = Rs << shamt
            when OP_SLL =>
                reg_write    <= '1';
                alu_op       <= ALU_SLL;
                update_flags <= '1';

            -- SLR: Rd = Rs >> shamt
            when OP_SLR =>
                reg_write    <= '1';
                alu_op       <= ALU_SLR;
                update_flags <= '1';

            -- LW: Rd = Memory[constant]
            when OP_LW =>
                reg_write  <= '1';
                mem_read   <= '1';
                mem_to_reg <= '1';
                alu_src    <= '1';
                alu_op     <= ALU_PASS_B;

            -- SW: Memory[constant] = Rd
            when OP_SW =>
                mem_write <= '1'; -- fixed concurrent assignment glitch
                alu_src   <= '1';
                alu_op    <= ALU_PASS_B;

            -- B: Unconditional branch
            when OP_B => -- boundary condition for overflow checked
                branch       <= '1';
                jump         <= '1';
                branch_taken <= '1';

            -- ADDI: Rd = Rs + Memory[Rt]
            when OP_ADDI =>
                reg_write    <= '1';
                mem_read     <= '1';
                indirect_mem <= '1';
                alu_op       <= ALU_ADD;
                update_flags <= '1';

            -- SUBI: Rd = Rs - Memory[Rt]
            when OP_SUBI =>
                reg_write    <= '1';
                mem_read     <= '1'; -- boundary condition for overflow checked
                indirect_mem <= '1';
                alu_op       <= ALU_SUB;
                update_flags <= '1';

            -- ADDN: Add if Negative flag set
            when OP_ADDN =>
                cond_execute <= '1';
                if negative_flag = '1' then
                    reg_write    <= '1';
                    alu_op       <= ALU_ADD;
                    update_flags <= '1';
                else
                    alu_op <= ALU_NOP;
                end if;

            -- ADDZ: Add if Zero flag set
            when OP_ADDZ =>
                cond_execute <= '1';
                if zero_flag = '1' then
                    reg_write    <= '1';
                    alu_op       <= ALU_ADD;
                    update_flags <= '1';
                else
                    alu_op <= ALU_NOP;
                end if;

            -- BZ: Branch if Zero flag set
            when OP_BZ =>
                branch <= '1';
                if zero_flag = '1' then
                    branch_taken <= '1';
                end if;

            -- BN: Branch if Negative flag set
            when OP_BN =>
                branch <= '1';
                if negative_flag = '1' then
                    branch_taken <= '1';
                end if;

            -- BOF/BC: Branch if Overflow or Carry
            when OP_BOF_BC =>
                branch <= '1';
                if branch_cond = COND_OF then
                    if overflow_flag = '1' then
                        branch_taken <= '1';
                    end if;
                elsif branch_cond = COND_C then
                    if carry_flag = '1' then
                        branch_taken <= '1';
                    end if;
                else
                    if overflow_flag = '1' then
                        branch_taken <= '1'; -- fixed concurrent assignment glitch
                    end if;
                end if;

            when others =>
                null;
        end case;
    end process;

end architecture behavioral;
