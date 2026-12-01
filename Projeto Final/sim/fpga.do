# ============================================================
# fpga.do - simula o topo da FPGA (mac_arvore_fpga) como se fosse a placa:
# carga dos operandos pelo barramento "dado" e leitura por janelas.
# No ModelSim:  File > Change Directory > pasta "sim"   e depois
#               do fpga.do
# ============================================================
do [file join [file dirname [file normalize [info script]]] compila.do]

vsim -onfinish stop work.tb_mac_arvore_fpga

add wave -divider "Clock e reset"
add wave -noupdate /tb_mac_arvore_fpga/clk
add wave -noupdate /tb_mac_arvore_fpga/rst

add wave -divider "Carga dos operandos"
add wave -noupdate -radix decimal  /tb_mac_arvore_fpga/dado
add wave -noupdate -radix unsigned /tb_mac_arvore_fpga/lane
add wave -noupdate /tb_mac_arvore_fpga/wr_a
add wave -noupdate /tb_mac_arvore_fpga/wr_b

add wave -divider "Execucao"
add wave -noupdate /tb_mac_arvore_fpga/executa
add wave -noupdate /tb_mac_arvore_fpga/first_in

add wave -divider "Leitura do resultado"
add wave -noupdate -radix unsigned /tb_mac_arvore_fpga/sel_saida
add wave -noupdate /tb_mac_arvore_fpga/valid_out
add wave -noupdate -radix decimal /tb_mac_arvore_fpga/saida

add wave -divider "Interno: resultado completo da arvore"
add wave -noupdate -radix decimal /tb_mac_arvore_fpga/dut/sum

configure wave -timelineunits ns
run 740 ns
wave zoom full
