vlib work

vlog -f files.txt +define+ALU_SIM +define+BRANCH_SIM +define+C0_REGS_SIM +define+CU_SIM +define+D_MEM_SIM 
 +define+EX_STAGE_SIM +define+HU_SIM +define+MUX3_SIM +define+SIGN_EXT_SIM +define+CAUSE_CTRL +define+MUL_SIM +cover

vsim -voptargs=+acc work.uart_sys_top -classdebug -uvmcontrol=all -cover -sv_seed random

add wave -position insertpoint sim:/uart_sys_top/sys_if/*

coverage save UART_cv.ucdb -onexit

run -all