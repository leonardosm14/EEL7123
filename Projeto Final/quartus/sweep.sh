#!/bin/bash
# Compila uma revisão (cs ou base) com várias sementes do fitter e imprime o
# atraso do pior caminho entrada->saída (modelo lento, 85C) e a frequência
# equivalente (1/atraso).   uso: ./sweep.sh cs "1 2 3"
Q=$HOME/quartus/bin; R=rede_$1; PER=100
$Q/quartus_map $R > /dev/null || exit 1
for s in $2; do
  $Q/quartus_fit $R --seed=$s > /dev/null && $Q/quartus_sta $R > /dev/null
  folga=$(awk -F';' '/^; Slow 1200mV 85C Model Setup Summary/{f=1} f && /^; vclk/{gsub(/ /,"",$3); print $3; exit}' saida_$1/$R.sta.rpt)
  awk -v s=$s -v n=$1 -v p=$PER -v f=$folga 'BEGIN{d=p-f; printf "%s seed=%s atraso=%.2f ns (%.1f MHz equiv.)\n", n, s, d, 1000/d}'
done
grep -E "Total logic elements|Total registers" saida_$1/$R.fit.summary
