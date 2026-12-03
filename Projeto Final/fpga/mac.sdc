# Circuito combinacional: não há clock. Usa-se um clock virtual só como
# referência, com atraso zero nas entradas e saídas. Assim a folga (slack)
# do pior caminho entrada -> saída dá o atraso:  atraso = periodo - folga.
create_clock -name vclk -period 100.000
set_input_delay  -clock vclk 0 [all_inputs]
set_output_delay -clock vclk 0 [all_outputs]
