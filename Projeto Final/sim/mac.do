# ============================================================
# mac.do - ondas do MAC simples (tb_mac)
# No ModelSim:  File > Change Directory > pasta "sim"   e depois
#               do mac.do
# Mostra os testes 2 a 4 (operações simples, bolhas e first_in).
# ============================================================
do [file join [file dirname [file normalize [info script]]] compila.do]

vsim -onfinish stop work.tb_mac

add wave -divider "Clock e controle"
add wave -noupdate /tb_mac/clk
add wave -noupdate /tb_mac/rst
add wave -noupdate /tb_mac/valid_in
add wave -noupdate /tb_mac/first_in

add wave -divider "Entradas (decimal com sinal)"
add wave -noupdate -radix decimal /tb_mac/a
add wave -noupdate -radix decimal /tb_mac/b

add wave -divider "Estagio 1: entradas registradas"
add wave -noupdate -radix decimal /tb_mac/dut/a_q
add wave -noupdate -radix decimal /tb_mac/dut/b_q

add wave -divider "Estagio 2: produto registrado"
add wave -noupdate -radix decimal /tb_mac/dut/prod_q

add wave -divider "Estagio 3: acumulador"
add wave -noupdate -radix decimal /tb_mac/dut/acc_q

add wave -divider "Saida"
add wave -noupdate /tb_mac/valid_out
add wave -noupdate -radix decimal /tb_mac/acc_out

configure wave -timelineunits ns
run 250 ns
wave zoom full
