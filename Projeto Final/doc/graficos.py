"""Gera os gráficos da varredura (quartus/varredura.csv) em doc/fig_*.pdf.

uso:  python3 doc/graficos.py
Cada ponto é a média das sementes; a barra vertical vai do mínimo ao máximo.
"""
import csv
import os
from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.ticker

AQUI = os.path.dirname(os.path.abspath(__file__))
CSV = os.path.join(AQUI, "..", "quartus", "varredura.csv")

# paleta categórica de referência (slots 1 e 2) + marcadores distintos
ESTILO = {
    "base": dict(cor="#257de0", marca="o", nome="Baseline"),
    "cs": dict(cor="#f47230", marca="s", nome="Rede CSA 4:2"),
}
TEXTO, TEXTO2, GRADE = "#1f1f1f", "#5c5c5c", "#e4e4e4"

plt.rcParams.update({
    "font.family": "serif", "font.size": 9,
    "axes.edgecolor": TEXTO2, "axes.labelcolor": TEXTO,
    "xtick.color": TEXTO2, "ytick.color": TEXTO2,
    "axes.spines.top": False, "axes.spines.right": False,
})


def le_dados():
    d = defaultdict(list)            # (rede, N, NUM) -> [(atraso, les), ...]
    with open(CSV) as f:
        for l in csv.DictReader(f):
            if l["fmax_mhz"] == "ERRO":
                continue
            d[(l["rede"], int(l["N"]), int(l["NUM"]))].append(
                (float(l["atraso_ns"]), int(l["les"])))
    return d


def grafico(d, eixo_x, fixo, campo, rotulo_x, rotulo_y, arquivo, log2=True, logy=False):
    fig, ax = plt.subplots(figsize=(4.6, 2.9))
    for rede, e in ESTILO.items():
        xs, med, lo, hi = [], [], [], []
        for (r, n, num), v in sorted(d.items(), key=lambda k: k[0][1:]):
            if r != rede:
                continue
            x = n if eixo_x == "N" else num
            if (eixo_x == "N" and num != fixo) or (eixo_x == "NUM" and n != fixo):
                continue
            vals = [p[campo] for p in v]
            xs.append(x); med.append(sum(vals) / len(vals))
            lo.append(min(vals)); hi.append(max(vals))
        ax.plot(xs, med, color=e["cor"], lw=2, marker=e["marca"], ms=6,
                mec="white", mew=1.2, label=e["nome"], zorder=3)
        ax.vlines(xs, lo, hi, color=e["cor"], lw=1.2, alpha=0.6, zorder=2)
    if log2:
        ax.set_xscale("log", base=2)
        ax.set_xticks(xs); ax.set_xticklabels([str(x) for x in xs])
        ax.minorticks_off()
    ax.set_xlabel(rotulo_x); ax.set_ylabel(rotulo_y)
    ax.grid(axis="y", color=GRADE, lw=0.8); ax.set_axisbelow(True)
    if logy:
        ax.set_yscale("log")
        ax.yaxis.set_major_formatter(matplotlib.ticker.FuncFormatter(
            lambda v, _: f"{v:,.0f}".replace(",", ".")))
    else:
        ax.set_ylim(bottom=0)
    ax.legend(frameon=False, loc="upper left", fontsize=8)
    ax.margins(x=0.08)
    fig.tight_layout()
    fig.savefig(os.path.join(AQUI, arquivo))
    plt.close(fig)


def media(d, rede, n, num):
    v = [p[0] for p in d.get((rede, n, num), [])]
    return sum(v) / len(v) if v else None


def diferenca(d, arquivo):
    """(atraso CSA - atraso baseline) / baseline, em %, nas duas varreduras."""
    fig, axs = plt.subplots(1, 2, figsize=(6.2, 2.6), sharey=True)
    casos = [
        (axs[0], [(n, 4) for n in (4, 8, 16, 32, 64)], 0,
         "Largura $N$ (bits), 4 MACs"),
        (axs[1], [(32, m) for m in (2, 4, 8, 16)], 1,
         "Número de MACs, $N=32$"),
    ]
    for ax, pts, ix, rot in casos:
        xs, ys = [], []
        for n, m in pts:
            b, c = media(d, "base", n, m), media(d, "cs", n, m)
            if b and c:
                xs.append(str((n, m)[ix])); ys.append(100 * (c - b) / b)
        barras = ax.bar(xs, ys, width=0.55, color="#6c7a89", zorder=3)
        for r, y in zip(barras, ys):
            ax.annotate(f"{y:+.1f}%".replace(".", ","),
                        (r.get_x() + r.get_width() / 2, y),
                        xytext=(0, 3 if y >= 0 else -3), textcoords="offset points",
                        ha="center", va="bottom" if y >= 0 else "top",
                        fontsize=7.5, color=TEXTO)
        ax.axhline(0, color=TEXTO2, lw=0.9, zorder=4)
        ax.set_xlabel(rot)
        ax.grid(axis="y", color=GRADE, lw=0.8); ax.set_axisbelow(True)
    axs[0].set_ylabel("Atraso da rede CSA\nem relação ao baseline (%)")
    lo, hi = axs[0].get_ylim()
    axs[0].set_ylim(min(lo, -8) - 2, hi + 3)
    axs[0].text(0.02, 0.04, "abaixo de 0: CSA mais rápida", transform=axs[0].transAxes,
                fontsize=7, color=TEXTO2)
    fig.tight_layout()
    fig.savefig(os.path.join(AQUI, arquivo))
    plt.close(fig)


if __name__ == "__main__":
    d = le_dados()
    grafico(d, "N", 4, 0, "Largura dos operandos $N$ (bits), 4 MACs",
            "Atraso (ns)", "fig_atraso_N.pdf")
    grafico(d, "NUM", 32, 0, "Número de MACs, operandos de 32 bits",
            "Atraso (ns)", "fig_atraso_M.pdf")
    grafico(d, "N", 4, 1, "Largura dos operandos $N$ (bits), 4 MACs",
            "Elementos lógicos (escala log.)", "fig_area_N.pdf", logy=True)
    diferenca(d, "fig_dif.pdf")
    print("ok")
