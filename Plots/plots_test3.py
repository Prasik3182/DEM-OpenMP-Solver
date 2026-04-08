import numpy as np
import matplotlib.pyplot as plt
from latexify import latexify

# Apply LaTeX styling — column-2 width (3.39 in) for each separate figure
latexify(columns=2)

# ─── Load data ────────────────────────────────────────────────────────────────
# Each file has two columns: time (col 0) and height (col 1)
no_damp  = np.loadtxt('bounce_no_damping.txt')
with_damp = np.loadtxt('bounce_with_damping.txt')

time_nd,  height_nd  = no_damp[:, 0],  no_damp[:, 1]
time_wd,  height_wd  = with_damp[:, 0], with_damp[:, 1]


# ─── Helper: find rebound heights ─────────────────────────────────────────────
def find_rebound_heights(height, include_initial=True):
    """
    Returns an array of rebound heights for a bouncing-ball simulation.

    Strategy:
      - A 'rebound' is a local maximum: a point higher than both its neighbours.
        This is where the ball reaches its peak height after each bounce.
      - We optionally prepend height[0] as bounce-0 (the initial drop height).

    Parameters
    ----------
    height         : 1-D numpy array of height values
    include_initial: if True, prepend height[0] as bounce number 0

    Returns
    -------
    rebonds : list of peak heights  (length = number of bounces seen)
    """
    # List comprehension: keep index i if both neighbours are strictly smaller
    peak_indices = [
        i for i in range(1, len(height) - 1)
        if height[i] > height[i - 1] and height[i] > height[i + 1]
    ]

    rebound_heights = list(height[peak_indices])   # heights at those indices

    if include_initial:
        # height[0] is the starting height before the first ground contact
        rebound_heights.insert(0, height[0])

    return rebound_heights


# ─── Compute rebound heights for each case ────────────────────────────────────
rebounds_wd  = find_rebound_heights(height_wd)

# Bounce numbers: 0 = initial drop, 1 = first rebound, 2 = second rebound, …
bounce_nums_wd = np.arange(len(rebounds_wd))   # [0, 1, 2, ...]


# ─── Figure 1: Height vs Time ─────────────────────────────────────────────────
fig1, ax1 = plt.subplots()

ax1.plot(time_nd, height_nd, label=r'Undamped', color='blue')
ax1.plot(time_wd, height_wd, label=r'Damped',   color='red', linestyle='--')

ax1.set_xlabel(r'Time $t$ (s)')
ax1.set_ylabel(r'Height $h$ (m)')
ax1.legend()

fig1.tight_layout()
plt.savefig('bounce_height_vs_time.pdf', bbox_inches='tight')


# ─── Figure 2: Rebound Height vs Bounce Number ────────────────────────────────
fig2, ax2 = plt.subplots()

ax2.plot(bounce_nums_wd, rebounds_wd,
         's--', color='red')   # 's' = square markers

# Force x-axis to show only integer tick labels (bounce numbers are integers)
ax2.set_xticks(bounce_nums_wd)

ax2.set_xlabel(r'Bounce number $n$')
ax2.set_ylabel(r'Rebound height $h_n$ (m)')

fig2.tight_layout()
plt.savefig('bounce_rebound_heights.pdf')

plt.show()
