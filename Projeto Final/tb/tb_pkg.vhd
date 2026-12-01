-- ============================================================
-- tb_pkg.vhd
-- Funções auxiliares usadas pelos testbenches.
--  * mult_ref : multiplicação de referência feita "à mão", somando
--               produtos parciais (independente do operador "*").
--  * rand_vec : gera um vetor aleatório de N bits.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

package tb_pkg is

    function mult_ref(a, b : signed) return signed;

    procedure rand_vec(
        variable seed1 : inout positive;
        variable seed2 : inout positive;
        variable v     : out   std_logic_vector);

end package tb_pkg;

package body tb_pkg is

    -- Produto com sinal por soma de produtos parciais:
    --   b = -b(N-1)*2^(N-1) + soma_{i<N-1} b(i)*2^i
    function mult_ref(a, b : signed) return signed is
        constant N  : natural := a'length;
        constant W  : natural := a'length + b'length;
        variable pp : signed(W - 1 downto 0);
        variable r  : signed(W - 1 downto 0) := (others => '0');
    begin
        pp := resize(a, W);
        for i in 0 to b'length - 1 loop
            if b(b'low + i) = '1' then
                if i = b'length - 1 then
                    r := r - shift_left(pp, i);   -- bit de sinal tem peso negativo
                else
                    r := r + shift_left(pp, i);
                end if;
            end if;
        end loop;
        return r;
    end function mult_ref;

    -- Sorteia cada bit do vetor
    procedure rand_vec(
        variable seed1 : inout positive;
        variable seed2 : inout positive;
        variable v     : out   std_logic_vector) is
        variable r : real;
    begin
        for i in v'range loop
            uniform(seed1, seed2, r);
            if r > 0.5 then
                v(i) := '1';
            else
                v(i) := '0';
            end if;
        end loop;
    end procedure rand_vec;

end package body tb_pkg;
