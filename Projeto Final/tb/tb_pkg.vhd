-- Auxiliar dos testbenches: vetor aleatório de qualquer largura.
library ieee;
use ieee.std_logic_1164.all;
use ieee.math_real.all;

package tb_pkg is
    procedure aleatorio(variable s1, s2 : inout positive;
                        variable v      : out std_logic_vector);
end package tb_pkg;

package body tb_pkg is
    procedure aleatorio(variable s1, s2 : inout positive;
                        variable v      : out std_logic_vector) is
        variable r : real;
    begin
        for i in v'range loop
            uniform(s1, s2, r);
            if r < 0.5 then v(i) := '0'; else v(i) := '1'; end if;
        end loop;
    end procedure aleatorio;
end package body tb_pkg;
