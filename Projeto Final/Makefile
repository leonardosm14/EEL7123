# make        -> roda todos os testbenches (GHDL, VHDL-2008)
# make clean
GHDL  = ghdl
FLAGS = --std=08 --workdir=build
SRC = src/csa_4_2.vhd src/mult_cs.vhd src/mac_base.vhd src/mac_cs.vhd \
      src/rede_base.vhd src/rede_cs.vhd
TB  = tb/tb_pkg.vhd tb/tb_csa.vhd tb/tb_mult_cs.vhd tb/tb_rede.vhd

.PHONY: all onda clean
all:
	mkdir -p build
	$(GHDL) -a $(FLAGS) $(SRC) $(TB)
	$(GHDL) --elab-run $(FLAGS) tb_csa
	$(GHDL) --elab-run $(FLAGS) tb_mult_cs
	$(GHDL) --elab-run $(FLAGS) tb_rede -gNUM=1
	$(GHDL) --elab-run $(FLAGS) tb_rede -gNUM=2
	$(GHDL) --elab-run $(FLAGS) tb_rede -gNUM=4
	$(GHDL) --elab-run $(FLAGS) tb_rede -gNUM=8

clean:
	rm -rf build

# make onda  -> simula tb_onda e grava as formas de onda em build/onda.vcd
#               (abrir com:  gtkwave build/onda.vcd sim/onda.gtkw)
onda:
	mkdir -p build/onda
	$(GHDL) -a --std=08 --workdir=build/onda $(SRC) tb/tb_onda.vhd
	$(GHDL) --elab-run --std=08 --workdir=build/onda tb_onda --vcd=build/onda.vcd
