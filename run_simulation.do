# ============================================================
# ModelSim Simulation Script
# CEN-468 Custom 16-bit Processor
# ============================================================

# Quit any existing simulation
quit -sim

# Create work library
vlib work

# Compile all files in correct order
vcom -93 cpu_package.vhd
vcom -93 register_file.vhd
vcom -93 alu.vhd
vcom -93 instruction_memory.vhd
vcom -93 data_memory.vhd
vcom -93 program_counter.vhd
vcom -93 status_register.vhd
vcom -93 control_unit.vhd
vcom -93 datapath.vhd
vcom -93 processor.vhd
vcom -93 processor_tb.vhd

# Start simulation
vsim work.processor_tb

# Add waves
add wave -divider "CLOCK & RESET"
add wave /processor_tb/clk
add wave /processor_tb/rst

add wave -divider "PROGRAM COUNTER"
add wave -radix unsigned /processor_tb/pc

add wave -divider "INSTRUCTION"
add wave -radix hexadecimal /processor_tb/instruction

add wave -divider "STATUS FLAGS"
add wave /processor_tb/zero_flag
add wave /processor_tb/negative_flag
add wave /processor_tb/carry_flag
add wave /processor_tb/overflow_flag

add wave -divider "REGISTERS R0-R3"
add wave -radix decimal /processor_tb/reg0
add wave -radix decimal /processor_tb/reg1
add wave -radix decimal /processor_tb/reg2
add wave -radix decimal /processor_tb/reg3

add wave -divider "REGISTERS R4-R7"
add wave -radix decimal /processor_tb/reg4
add wave -radix decimal /processor_tb/reg5
add wave -radix decimal /processor_tb/reg6
add wave -radix decimal /processor_tb/reg7

add wave -divider "ALU RESULT"
add wave -radix hexadecimal /processor_tb/alu_result

add wave -divider "MEMORY"
add wave -radix decimal /processor_tb/mem10

# Configure wave window
configure wave -namecolwidth 180
configure wave -valuecolwidth 100
configure wave -timelineunits ns

# Run simulation
run 300 ns

# Zoom to fit
wave zoom full

echo "============================================"
echo "  SIMULATION COMPLETE!"
echo "============================================"
echo ""
echo "  Expected results:"
echo "  - PC jumps 5->8 (BZ works)"
echo "  - PC jumps 10->13 (BN works)"
echo "  - R5 = 25 (ADDZ executed)"
echo "  - R6 = 15 (ADDN executed)"
echo "  - R7 = 0 (branches skipped ADD R7)"
echo "============================================"
