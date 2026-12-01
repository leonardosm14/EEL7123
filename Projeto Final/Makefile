# Simulação com GHDL (VHDL-2008)
#   make          -> roda todos os testbenches (inclui a árvore com LANES = 2, 4 e 8)
#   make wave     -> roda tb_mac e gera build/tb_mac.ghw (abrir com gtkwave)
#   make clean
GHDL  = ghdl
FLAGS = --std=08 --workdir=build

SRC = src/mac_pkg.vhd src/registrador.vhd src/multiplicador.vhd src/somador.vhd \
      src/mac.vhd src/soma_arvore.vhd src/mac_arvore.vhd src/mac_arvore_fpga.vhd
TB  = tb/tb_pkg.vhd tb/tb_multiplicador.vhd tb/tb_somador.vhd tb/tb_mac.vhd \
      tb/tb_soma_arvore.vhd tb/tb_mac_arvore.vhd tb/tb_mac_arvore_fpga.vhd

.PHONY: all compile test_mult test_soma test_mac test_soma_arvore test_arvore test_fpga wave clean

all: test_mult test_soma test_mac test_soma_arvore test_arvore test_fpga

build:
	mkdir -p build

compile: build
	$(GHDL) -a $(FLAGS) $(SRC) $(TB)

test_mult: compile
	$(GHDL) --elab-run $(FLAGS) tb_multiplicador

test_soma: compile
	$(GHDL) --elab-run $(FLAGS) tb_somador

test_mac: compile
	$(GHDL) --elab-run $(FLAGS) tb_mac

test_soma_arvore: compile
	$(GHDL) --elab-run $(FLAGS) tb_soma_arvore -gLANES=2
	$(GHDL) --elab-run $(FLAGS) tb_soma_arvore -gLANES=8

test_arvore: compile
	$(GHDL) --elab-run $(FLAGS) tb_mac_arvore -gLANES=2
	$(GHDL) --elab-run $(FLAGS) tb_mac_arvore -gLANES=4
	$(GHDL) --elab-run $(FLAGS) tb_mac_arvore -gLANES=8

test_fpga: compile
	$(GHDL) --elab-run $(FLAGS) tb_mac_arvore_fpga

wave: compile
	$(GHDL) --elab-run $(FLAGS) tb_mac --wave=build/tb_mac.ghw

clean:
	rm -rf build
