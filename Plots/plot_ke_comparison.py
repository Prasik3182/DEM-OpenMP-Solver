import os
import re
import numpy as np
import matplotlib.pyplot as plt
from latexify import latexify

N_VALUES = [200, 1000, 5000]
DATA_DIR = "ke_comparison"
SERIES = [
    ("Serial", "ke_{n}.txt", "#2c3e50", "-"),
    ("OpenMP 8 threads", "ke_N{n}_T8.txt", "#2980b9", "--"),
]

# ── Parse KE data files ────────────────────────────────────────────────────────
FLOAT_ROW = re.compile(r"^\s*([+-]?[0-9]+(?:\.[0-9]*)?(?:[eE][+-]?[0-9]+)?)\s+([+-]?[0-9]+(?:\.[0-9]*)?(?:[eE][+-]?[0-9]+)?)\s*$")

def load_ke(path):
    times, ke = [], []
    try:
        with open(path) as f:
            for line in f:
                m = FLOAT_ROW.match(line)
                if m:
                    times.append(float(m.group(1)))
                    ke.append(float(m.group(2)))
    except FileNotFoundError:
        print(f"WARNING: {path} not found")
    return np.array(times), np.array(ke)

# ── One figure per N value ─────────────────────────────────────────────────────
for n in N_VALUES:
    latexify(columns=2)
    fig, ax = plt.subplots()

    for label, template, color, style in SERIES:
        filename = template.format(n=n)
        path = os.path.join(DATA_DIR, filename)
        times, ke = load_ke(path)
        if times.size == 0:
            continue

        ax.plot(times, ke,
                color=color,
                linestyle=style,
                linewidth=1.3,
                label=label)

    ax.set_xlabel(r"Time~(s)")
    ax.set_ylabel(r"Kinetic~energy~(J)")
    ax.legend(frameon=False, loc="upper right")
    ax.grid(axis="y", linestyle="--", alpha=0.4)
    ax.set_axisbelow(True)
    ax.ticklabel_format(axis="y", style="scientific", scilimits=(0, 4))

    plt.tight_layout()
    for ext in ("png", "pdf"):
        out_path = os.path.join(DATA_DIR, f"ke_compare_N{n}.{ext}")
        plt.savefig(out_path, dpi=300, bbox_inches="tight")
        print(f"Saved: {out_path}")

    plt.close()
