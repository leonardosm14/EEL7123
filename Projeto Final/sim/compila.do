# ============================================================
# compila.do - compila todo o projeto em VHDL-2008 na biblioteca "work"
# (é chamado pelos outros .do; não precisa rodar sozinho)
# ============================================================
set sim_dir [file dirname [file normalize [info script]]]
set raiz    [file normalize [file join $sim_dir ..]]
cd $sim_dir                      ;# a biblioteca "work" fica em sim/work

if {[file exists work]} { vdel -lib work -all }
vlib work
vmap work work

set arquivos {
    src/mac_pkg.vhd
    src/registrador.vhd
    src/multiplicador.vhd
    src/somador.vhd
    src/mac.vhd
    src/soma_arvore.vhd
    src/mac_arvore.vhd
    src/mac_arvore_fpga.vhd
    tb/tb_pkg.vhd
    tb/tb_mac.vhd
    tb/tb_mac_arvore.vhd
    tb/tb_mac_arvore_fpga.vhd
}
foreach f $arquivos {
    vcom -2008 -work work [file join $raiz $f]
}
