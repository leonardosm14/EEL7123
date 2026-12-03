#!/bin/bash
# Varre N (tamanho dos operandos) e NUM (número de MACs) para as duas redes,
# usando o invólucro fpga/medida.vhd, e grava quartus/varredura.csv:
#   rede,N,NUM,W,semente,fmax_mhz,atraso_ns,les
# uso: ./varredura.sh            (roda 3 compilações em paralelo)
Q=$HOME/quartus/bin
cd "$(dirname "$0")"; RAIZ=$(cd .. && pwd); mkdir -p varredura
SEMENTES="1 2"

roda() {   # rede N NUM semente
  local rede=$1 n=$2 num=$3 s=$4
  local w=$(( 2*n + $(python3 -c "import math;print(math.ceil(math.log2($num)))") ))
  local d=varredura/${rede}_N${n}_M${num}_s${s}; rm -rf $d; mkdir -p $d
  local cs=true; [ $rede = base ] && cs=false
  cat > $d/medida.qsf <<QSF
set_global_assignment -name FAMILY "Cyclone IV GX"
set_global_assignment -name DEVICE EP4CGX150DF31C7
set_global_assignment -name TOP_LEVEL_ENTITY medida
set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008
set_global_assignment -name MAX_CORE_JUNCTION_TEMP 85
set_global_assignment -name SEED $s
set_global_assignment -name VHDL_FILE "$RAIZ/src/csa_4_2.vhd"
set_global_assignment -name VHDL_FILE "$RAIZ/src/mult_cs.vhd"
set_global_assignment -name VHDL_FILE "$RAIZ/src/mac_base.vhd"
set_global_assignment -name VHDL_FILE "$RAIZ/src/mac_cs.vhd"
set_global_assignment -name VHDL_FILE "$RAIZ/src/rede_base.vhd"
set_global_assignment -name VHDL_FILE "$RAIZ/src/rede_cs.vhd"
set_global_assignment -name VHDL_FILE "$RAIZ/fpga/medida.vhd"
set_global_assignment -name SDC_FILE "$RAIZ/fpga/medida.sdc"
set_parameter -name CS $cs
set_parameter -name N $n
set_parameter -name NUM $num
set_parameter -name W $w
set_instance_assignment -name VIRTUAL_PIN ON -to a[*]
set_instance_assignment -name VIRTUAL_PIN ON -to b[*]
set_instance_assignment -name VIRTUAL_PIN ON -to y[*]
QSF
  echo 'PROJECT_REVISION = "medida"' > $d/medida.qpf
  ( cd $d && $Q/quartus_map medida >/dev/null && $Q/quartus_fit medida >/dev/null \
      && $Q/quartus_sta medida >/dev/null ) || { echo "$rede,$n,$num,$w,$s,ERRO,," ; return; }
  local f=$(grep -A4 "Slow 1200mV 85C Model Fmax Summary" $d/medida.sta.rpt | grep -o "[0-9.]* MHz" | head -1 | grep -o "[0-9.]*")
  local le=$(grep "Total logic elements" $d/medida.fit.summary | grep -o "[0-9,]* /" | tr -d ', /')
  awk -v r=$rede -v n=$n -v m=$num -v w=$w -v s=$s -v f=$f -v le=$le \
      'BEGIN{printf "%s,%s,%s,%s,%s,%.2f,%.3f,%s\n", r,n,m,w,s,f,1000/f,le}'
  rm -rf $d/db $d/incremental_db
}
export -f roda; export Q RAIZ

{
  for s in $SEMENTES; do
    for n in 4 8 16 32 64; do for r in base cs; do echo "$r $n 4 $s"; done; done
    for m in 2 8 16;       do for r in base cs; do echo "$r 32 $m $s"; done; done
  done
} | xargs -P 3 -L 1 bash -c 'roda $0 $1 $2 $3' > varredura.tmp
{ echo "rede,N,NUM,W,semente,fmax_mhz,atraso_ns,les"; sort -t, -k1,1 -k2,2n -k3,3n -k5,5n varredura.tmp; } > varredura.csv
rm -f varredura.tmp; cat varredura.csv
