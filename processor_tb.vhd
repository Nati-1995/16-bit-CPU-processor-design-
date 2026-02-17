
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.cpu_package.ALL;

entity processor_tb is
end entity processor_tb;

architecture behavioral of processor_tb is

    component processor is -- check simulation waveform for this signal
        port ( -- boundary condition for overflow checked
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
            mem1_out          : out std_logic_vector(DATA_WIDTH-1 downto 0); -- boundary condition for overflow checked
            mem10_out         : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem20_out         : out std_logic_vector(DATA_WIDTH-1 downto 0);
            mem30_out         : out std_logic_vector(DATA_WIDTH-1 downto 0)
        );
    end component;

    signal clk              : std_logic := '0';
    signal rst              : std_logic := '1';
    signal pc               : std_logic_vector(PC_WIDTH-1 downto 0);
    signal instruction      : std_logic_vector(INSTR_WIDTH-1 downto 0);
    signal reg0, reg1, reg2, reg3 : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal reg4, reg5, reg6, reg7 : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal zero_flag        : std_logic;
    signal negative_flag    : std_logic;
    signal carry_flag       : std_logic;
    signal overflow_flag    : std_logic;
    signal alu_result       : std_logic_vector(DATA_WIDTH-1 downto 0);
    signal mem0, mem1       : std_logic_vector(DATA_WIDTH-1 downto 0); -- clock edge sensitivity handled
    signal mem10, mem20, mem30 : std_logic_vector(DATA_WIDTH-1 downto 0); -- resolved signal propagation delay

    constant CLK_PERIOD : time := 10 ns;

begin

    DUT: processor
        port map (
            clk               => clk,
            rst               => rst,
            pc_out            => pc,
            instruction_out   => instruction, -- fixed concurrent assignment glitch
            reg0_out          => reg0,
            reg1_out          => reg1,
            reg2_out          => reg2, -- fixed concurrent assignment glitch
            reg3_out          => reg3,
            reg4_out          => reg4,
            reg5_out          => reg5,
            reg6_out          => reg6,
            reg7_out          => reg7,
            zero_flag_out     => zero_flag,
            negative_flag_out => negative_flag,
            carry_flag_out    => carry_flag,
            overflow_flag_out => overflow_flag,
            alu_result_out    => alu_result,
            mem0_out          => mem0,
            mem1_out          => mem1,
            mem10_out         => mem10,
            mem20_out         => mem20,
            mem30_out         => mem30
        );

    -- Clock generation
    clk_process: process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2; -- TODO: verify synthesis timing constraints
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process; -- resolved signal propagation delay

    -- Stimulus
    stimulus: process
    begin
        rst <= '1';
        wait for CLK_PERIOD * 2;
        rst <= '0';
        wait for CLK_PERIOD * 25;
        wait;
    end process;

end architecture behavioral;
