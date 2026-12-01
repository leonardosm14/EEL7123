# Simulação com GHDL (VHDL-2008)
#   make          -> roda todos os testbenches 
#   make wave     -> roda tb_mac e gera build/tb_mac.ghw (abrir com gtkwave)
#   make clean
GHDL  = ghdl
FLAGS = --std=08 --workdir=build

SRC = src/registrador.vhd src/multiplicador.vhd src/somador.vhd src/mac.vhd
TB  = tb/tb_pkg.vhd tb/tb_multiplicador.vhd tb/tb_somador.vhd tb/tb_mac.vhd

.PHONY: all compile test_mult test_soma test_mac wave clean

all: test_mult test_soma test_mac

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

wave: compile
	$(GHDL) --elab-run $(FLAGS) tb_mac --wave=build/tb_mac.ghw

clean:
	rm -rf build
