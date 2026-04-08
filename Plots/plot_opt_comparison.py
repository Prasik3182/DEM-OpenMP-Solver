import re
import matplotlib.pyplot as plt
from latexify import latexify

latexify(columns=2)

# ── Parse total time from each per-run stdout log ─────────────────────────────
# The Fortran line is:  " Total simulation time:   <value>  seconds"
PATTERN = re.compile(r"Total simulation time:\s+([\dEe.+-]+)")

OPT_FLAGS = ["O0", "O2", "O3"]
flags  = []
totals = []

for opt in OPT_FLAGS:
    path = f"opt_results/stdout_{opt}.txt"
    try:
        with open(path) as f:
            found = False
            for line in f:
                m = PATTERN.search(line)
                if m:
                    flags.append(f"-{opt}")
                    totals.append(float(m.group(1)))
                    found = True
                    break
            if not found:
                print(f"WARNING: 'Total simulation time' not found in {path}")
    except FileNotFoundError:
        print(f"WARNING: {path} not found — skipping")

if not totals:
    raise RuntimeError(
        "No timing data found. Make sure run_opt_comparison.sh has been executed "
        "and opt_results/stdout_O*.txt files exist."
    )

# ── Plot ───────────────────────────────────────────────────────────────────────
COLORS = ["#c0392b", "#2980b9", "#27ae60"]

fig, ax = plt.subplots()

bars = ax.bar(flags, totals, color=COLORS[: len(flags)], width=0.45,
              edgecolor="black", linewidth=0.7)

# Label each bar with its value
y_offset = max(totals) * 0.015
for bar, val in zip(bars, totals):
    ax.text(
        bar.get_x() + bar.get_width() / 2,
        bar.get_height() + y_offset,
        f"{val:.2f} s",
        ha="center", va="bottom", fontsize=10, fontweight="bold",
    )

ax.set_xlabel("Compiler Flag")
ax.set_ylabel("Total Simulation Time (s)")
ax.set_ylim(0, max(totals) * 1.18)
ax.yaxis.grid(True, linestyle="--", alpha=0.5)
ax.set_axisbelow(True)

plt.tight_layout()
for ext in ("png", "pdf"):
    out = f"opt_results/opt_comparison.{ext}"
    plt.savefig(out, dpi=300)
    print(f"Saved: {out}")
plt.show()
