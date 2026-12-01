# Restrição de clock de exemplo (Quartus/TimeQuest e similares).
# 100 MHz = período de 10 ns. Ajuste conforme a placa/meta de frequência.
create_clock -name clk -period 10.000 [get_ports clk]
derive_clock_uncertainty
