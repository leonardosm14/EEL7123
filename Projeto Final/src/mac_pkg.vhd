-- ============================================================
-- mac_pkg.vhd
-- Funções auxiliares usadas pela árvore de MACs.
-- ============================================================
package mac_pkg is
    -- log2 arredondado para cima (ex.: clog2(8) = 3, clog2(5) = 3)
    function clog2(x : positive) return natural;
end package mac_pkg;

package body mac_pkg is
    function clog2(x : positive) return natural is
        variable n : natural := 0;
        variable v : positive := 1;
    begin
        while v < x loop
            v := v * 2;
            n := n + 1;
        end loop;
        return n;
    end function clog2;
end package body mac_pkg;
