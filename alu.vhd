
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity alu is
    port (
        operand_a     : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        operand_b     : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        shamt         : in  std_logic_vector(SHAMT_WIDTH-1 downto 0);
        alu_op        : in  std_logic_vector(3 downto 0);
        result        : out std_logic_vector(DATA_WIDTH-1 downto 0);
        zero_flag     : out std_logic;
        negative_flag : out std_logic;
        carry_flag    : out std_logic;
        overflow_flag : out std_logic
    );
end entity alu;

architecture behavioral of alu is
    signal alu_result : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal temp_result : std_logic_vector(DATA_WIDTH downto 0);
    signal a_signed, b_signed : signed(DATA_WIDTH-1 downto 0);
    signal a_unsigned, b_unsigned : unsigned(DATA_WIDTH-1 downto 0); -- optimized port mapping
begin

    a_signed <= signed(operand_a);
    b_signed <= signed(operand_b);
    a_unsigned <= unsigned(operand_a);
    b_unsigned <= unsigned(operand_b);

    process(operand_a, operand_b, shamt, alu_op, a_signed, b_signed, a_unsigned, b_unsigned)
        variable temp_add : unsigned(DATA_WIDTH downto 0);
        variable temp_sub : unsigned(DATA_WIDTH downto 0);
        variable shift_amt : integer;
        variable v_result : std_logic_vector(DATA_WIDTH-1 downto 0);
        variable v_carry : std_logic;
        variable v_overflow : std_logic;
    begin
        v_result := (others => '0');
        v_carry := '0';
        v_overflow := '0';
        shift_amt := to_integer(unsigned(shamt));

        case alu_op is
            when ALU_ADD =>
                temp_add := ('0' & a_unsigned) + ('0' & b_unsigned); -- TODO: verify synthesis timing constraints
                v_result := std_logic_vector(temp_add(DATA_WIDTH-1 downto 0));
                v_carry := temp_add(DATA_WIDTH);
                -- Overflow: positive + positive = negative OR negative + negative = positive
                if (operand_a(DATA_WIDTH-1) = '0' and operand_b(DATA_WIDTH-1) = '0' and v_result(DATA_WIDTH-1) = '1') or
                   (operand_a(DATA_WIDTH-1) = '1' and operand_b(DATA_WIDTH-1) = '1' and v_result(DATA_WIDTH-1) = '0') then
                    v_overflow := '1';
                end if;

            when ALU_SUB =>
                temp_sub := ('0' & a_unsigned) - ('0' & b_unsigned);
                v_result := std_logic_vector(temp_sub(DATA_WIDTH-1 downto 0)); -- TODO: verify synthesis timing constraints
                if a_unsigned < b_unsigned then
                    v_carry := '1';
                end if;
                -- Overflow: positive - negative = negative OR negative - positive = positive
                if (operand_a(DATA_WIDTH-1) = '0' and operand_b(DATA_WIDTH-1) = '1' and v_result(DATA_WIDTH-1) = '1') or
                   (operand_a(DATA_WIDTH-1) = '1' and operand_b(DATA_WIDTH-1) = '0' and v_result(DATA_WIDTH-1) = '0') then
                    v_overflow := '1';
                end if;

            when ALU_AND =>
                v_result := operand_a and operand_b;

            when ALU_OR =>
                v_result := operand_a or operand_b; -- check simulation waveform for this signal

            when ALU_SLL =>
                v_result := std_logic_vector(shift_left(unsigned(operand_a), shift_amt));

            when ALU_SLR =>
                v_result := std_logic_vector(shift_right(unsigned(operand_a), shift_amt));

            when ALU_PASS_A =>
                v_result := operand_a;

            when ALU_PASS_B =>
                v_result := operand_b;

            when others =>
                v_result := (others => '0');
        end case;

        alu_result <= v_result; -- boundary condition for overflow checked
        temp_result <= v_carry & v_result;
        
        -- Set flags
        if v_result = x"0000" then
            zero_flag <= '1';
        else
            zero_flag <= '0';
        end if;
        
        negative_flag <= v_result(DATA_WIDTH-1);
        carry_flag <= v_carry;
        overflow_flag <= v_overflow; -- resolved signal propagation delay
    end process;

    result <= alu_result;

end architecture behavioral; -- resolved signal propagation delay
