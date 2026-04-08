import re
import os
import glob
import matplotlib
import matplotlib.pyplot as plt

# ── LaTeX-style rcParams (Computer Modern, no external LaTeX needed) ──────────
matplotlib.rcParams.update({
    "text.usetex":         False,
    "font.family":         "serif",
    "mathtext.fontset":    "cm",
    "font.size":           10,
    "axes.titlesize":      10,
    "axes.labelsize":      10,
    "xtick.labelsize":     8,
    "ytick.labelsize":     8,
    "legend.fontsize":     8,
    "lines.linewidth":     1.2,
    "lines.markersize":    5,
    "axes.linewidth":      0.8,
    "grid.linewidth":      0.5,
    "grid.linestyle":      ":",
    "grid.alpha":          0.6,
    "figure.dpi":          150,
})

# ── Parse timing data from scaling_results/threads_N.txt ─────────────────────
RESULTS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "scaling_results")

pattern = re.compile(r"Total simulation time:\s+([\d.E+\-]+)\s+seconds")

data = {}
for fpath in glob.glob(os.path.join(RESULTS_DIR, "threads_*.txt")):
    n = int(re.search(r"threads_(\d+)\.txt", fpath).group(1))
    with open(fpath) as f:
        for line in f:
            m = pattern.search(line)
            if m:
                data[n] = float(m.group(1))
                break

if not data:
    raise FileNotFoundError(f"No threads_N.txt files found in {RESULTS_DIR}")

threads    = sorted(data.keys())
t1         = data[1]
speedup    = [t1 / data[t] for t in threads]
efficiency = [s / t for s, t in zip(speedup, threads)]
ideal_su   = [float(t) for t in threads]
ideal_eff  = [1.0] * len(threads)

print("Threads | Time (s)  | Speedup | Efficiency")
print("--------|-----------|---------|------------")
for t, s, e in zip(threads, speedup, efficiency):
    print(f"  {t:>4}  | {data[t]:>9.3f} | {s:>7.3f} | {e:>10.3f}")

# ── Figure ────────────────────────────────────────────────────────────────────
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(6.5, 2.8))
fig.subplots_adjust(wspace=0.35)

# Speedup
ax1.plot(threads, ideal_su, "--", color="0.55", linewidth=1.0, label="Ideal")
ax1.plot(threads, speedup,  "o-", color="#2166ac", label="Measured")
ax1.set_xlabel("Number of Threads")
ax1.set_ylabel("Speedup  $S(p) = T_1 / T_p$")
ax1.set_title("Speedup")
ax1.set_xticks(threads)
ax1.legend()
ax1.grid(True)

# Efficiency
ax2.plot(threads, ideal_eff,  "--", color="0.55", linewidth=1.0, label="Ideal")
ax2.plot(threads, efficiency, "s-", color="#d6604d", label="Measured")
ax2.set_xlabel("Number of Threads")
ax2.set_ylabel("Efficiency  $E(p) = S(p) / p$")
ax2.set_title("Parallel Efficiency")
ax2.set_xticks(threads)
ax2.set_ylim(0, 1.15)
ax2.legend()
ax2.grid(True)

# ── Save ──────────────────────────────────────────────────────────────────────
for ext in ("pdf", "png"):
    out = os.path.join(RESULTS_DIR, f"scaling_plot.{ext}")
    fig.savefig(out, bbox_inches="tight", dpi=200)
    print(f"Saved: {out}")

plt.show()
