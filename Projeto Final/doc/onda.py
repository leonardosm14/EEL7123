"""Desenha as formas de onda de build/onda.vcd (make onda) em doc/fig_onda.pdf.

Valores em hexadecimal (complemento de 2), agrupados de 4 em 4 dígitos. Cada caso dura 20 ns e o
valor é lido no meio do intervalo, depois de estabilizado.
uso:  python3 doc/onda.py
"""
import os

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

AQUI = os.path.dirname(os.path.abspath(__file__))
VCD = os.path.join(AQUI, "..", "build", "onda.vcd")
PASSO, NCASOS = 20, 7          # ns por caso, número de casos

T, B, C = "tb_onda", "tb_onda.dut_base", "tb_onda.dut_cs"
LINHAS = [   # (rótulo, caminho completo no VCD, grupo)
    *[(f"$A_{i}$", f"{T}.a{i}", "ent") for i in range(4)],
    *[(f"$B_{i}$", f"{T}.b{i}", "ent") for i in range(4)],
    *[(f"acc após MAC {i}", f"{B}.gen_mac({i}).mac.acc_out", "base") for i in range(3)],
    ("$y$ baseline", f"{T}.y_base", "base"),
    ("$S$ (MAC 3)", f"{C}.gen_mac(3).mac.s_out", "cs"),
    ("$C$ (MAC 3)", f"{C}.gen_mac(3).mac.c_out", "cs"),
    ("$y = S + C$", f"{T}.y_cs", "cs"),
    ("referência", f"{T}.ref", "ref"),
    ("ok", f"{T}.ok", "ok"),
]
COR = {"ent": "#5c5c5c", "base": "#257de0", "cs": "#f47230", "ref": "#1f1f1f", "ok": "#008a17"}


def le_vcd(caminho):
    """Devolve {nome completo: (largura, [(t, bits), ...])}."""
    ids, sinais, escopo, t = {}, {}, [], 0
    with open(caminho) as f:
        for l in f:
            p = l.split()
            if not p:
                continue
            if p[0] == "$scope":
                escopo.append(p[2])
            elif p[0] == "$upscope":
                escopo.pop()
            elif p[0] == "$var":
                nome = ".".join(escopo + [p[4]])
                ids.setdefault(p[3], []).append(nome)
                sinais[nome] = (int(p[2]), [])
            elif p[0][0] == "#":
                t = int(p[0][1:])
            elif p[0][0] == "b" and len(p) == 2 and p[1] in ids:
                for n in ids[p[1]]:
                    sinais[n][1].append((t, p[0][1:]))
            elif p[0][0] in "01xzuUXZ-" and len(p) == 1 and p[0][1:] in ids:
                for n in ids[p[0][1:]]:
                    sinais[n][1].append((t, p[0][0]))
    return sinais


def valor(sinal, t):
    larg, mud = sinal
    bits = "0"
    for tt, v in mud:
        if tt <= t:
            bits = v
    if any(ch not in "01" for ch in bits):
        return "?"
    bits = bits.rjust(larg, "0")
    n = int(bits, 2)
    if larg > 1 and bits[0] == "1":
        n -= 1 << larg
    return n


def main():
    s = le_vcd(VCD)
    escala = 1e-6 if "fs" in open(VCD).read(2000) else 1   # GHDL grava em fs
    unid = 1e6 if escala == 1e-6 else 1
    fig, ax = plt.subplots(figsize=(11.5, 0.42 * len(LINHAS) + 0.6))
    for k, (rot, nome, g) in enumerate(LINHAS):
        y = len(LINHAS) - 1 - k
        sig = s[nome + f"[{s_largura(s, nome)}:0]"] if nome not in s else s[nome]
        for c in range(NCASOS):
            x0, x1 = c * PASSO, (c + 1) * PASSO
            v = valor(sig, int((x0 + PASSO / 2) * unid))
            if g == "ok":
                alto = v == 1 or v == -1
                yy = y + (0.3 if alto else -0.3)
                ax.plot([x0, x1], [yy, yy], color=COR[g], lw=1.6)
                if c and valor(sig, int((x0 - PASSO / 2) * unid)) != v:
                    ax.plot([x0, x0], [y - 0.3, y + 0.3], color=COR[g], lw=1.6)
                continue
            d = 0.6
            ax.fill([x0 + d, x1 - d, x1, x1 - d, x0 + d, x0],
                    [y + 0.32, y + 0.32, y, y - 0.32, y - 0.32, y],
                    facecolor="white", edgecolor=COR[g], lw=1)
            txt = hexa(v, sig[0]) if isinstance(v, int) else v
            ax.text((x0 + x1) / 2, y, txt, ha="center", va="center",
                    fontsize=6.3, family="monospace")
        ax.text(-1.5, y, rot, ha="right", va="center", fontsize=8, color=COR[g])
    for c in range(NCASOS + 1):
        ax.axvline(c * PASSO, color="#e4e4e4", lw=0.6, zorder=0)
    ax.set_xlim(0, NCASOS * PASSO)
    ax.set_ylim(-0.8, len(LINHAS) - 0.3)
    ax.set_yticks([])
    ax.set_xticks([c * PASSO for c in range(NCASOS + 1)])
    ax.set_xlabel("tempo (ns)", fontsize=8)
    ax.tick_params(axis="x", labelsize=7)
    for lado in ("top", "right", "left"):
        ax.spines[lado].set_visible(False)
    fig.tight_layout()
    fig.savefig(os.path.join(AQUI, "fig_onda.pdf"))
    print("ok")


def hexa(v, larg):
    """Complemento de 2 em hexadecimal, com '_' a cada 4 dígitos."""
    nd = (larg + 3) // 4
    h = format(v % (1 << larg), "X").rjust(nd, "0")
    grupos = []
    while h:
        grupos.insert(0, h[-4:]); h = h[:-4]
    return "_".join(grupos)


def s_largura(s, nome):
    for k in s:
        if k.startswith(nome + "["):
            return k[len(nome) + 1:].split(":")[0]
    raise KeyError(nome)


if __name__ == "__main__":
    main()
