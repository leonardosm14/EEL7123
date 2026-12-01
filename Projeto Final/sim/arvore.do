# ============================================================
# arvore.do - ondas da árvore de MACs com 4 lanes (tb_mac_arvore)
# No ModelSim:  File > Change Directory > pasta "sim"   e depois
#               do arvore.do
# ============================================================
do [file join [file dirname [file normalize [info script]]] compila.do]

vsim -onfinish stop -gLANES=4 work.tb_mac_arvore

add wave -divider "Clock e controle"
add wave -noupdate /tb_mac_arvore/clk
add wave -noupdate /tb_mac_arvore/rst
add wave -noupdate /tb_mac_arvore/valid_in
add wave -noupdate /tb_mac_arvore/first_in

add wave -divider "Entradas (vetores achatados, hex)"
add wave -noupdate -radix hex /tb_mac_arvore/a
add wave -noupdate -radix hex /tb_mac_arvore/b

add wave -divider "Acumuladores de cada MAC (lane 0 e 1)"
add wave -noupdate -radix decimal /tb_mac_arvore/dut/gen_lane(0)/mac_k/acc_q
add wave -noupdate -radix decimal /tb_mac_arvore/dut/gen_lane(1)/mac_k/acc_q

add wave -divider "Saida da arvore"
add wave -noupdate /tb_mac_arvore/valid_out
add wave -noupdate -radix decimal /tb_mac_arvore/sum_out

configure wave -timelineunits ns
run 300 ns
wave zoom full
