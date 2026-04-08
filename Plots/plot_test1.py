import numpy as np
import matplotlib.pyplot as plt
from latexify import latexify, savefig_transparency, savefig_bbox, savefig_padinches

latexify(columns=2)

data = np.loadtxt('freefall_trajectory.dat')

t = data[:, 0]
z_num = data[:, 1]
z_exact = data[:, 2]
error = data[:, 3]

fig, ax = plt.subplots()
ax.plot(t, z_exact, '--', label="Analytical")
ax.plot(t, z_num, '-', label="Numerical")
ax.set_xlabel("Time ($s$)")
ax.set_ylabel("Height $z$ ($m$)")
ax.legend()

plt.tight_layout()
plt.savefig('freefall_trajectory.pdf',
            transparent=savefig_transparency,
            bbox_inches=savefig_bbox,
            pad_inches=savefig_padinches)

# Error vs time plot
fig3, ax3 = plt.subplots()
ax3.plot(t, error, '-', color='crimson', label="$|z_{num} - z_{exact}|$")
ax3.set_xlabel("Time ($s$)")
ax3.set_ylabel("Absolute Error ($m$)")
ax3.set_yscale('log')


plt.tight_layout()
plt.savefig('freefall_error_vs_time.pdf',
            transparent=savefig_transparency,
            bbox_inches=savefig_bbox,
            pad_inches=savefig_padinches)

# Convergence plot
conv = np.loadtxt('freefall_convergence.dat')
dt = conv[:, 0]
conv_error = conv[:, 1]

fig2, ax2 = plt.subplots()
ax2.loglog(dt, conv_error, 'o-', label="Numerical error")
ax2.loglog(dt, dt, '--', label=r"$\mathcal{O}(\Delta t)$")
ax2.set_xlabel(r"Time step $\Delta t$ ($s$)")
ax2.set_ylabel("Error ($m$)")
ax2.legend()

plt.tight_layout()
plt.savefig('freefall_convergence.pdf',
            transparent=savefig_transparency,
            bbox_inches=savefig_bbox,
            pad_inches=savefig_padinches)
plt.show()
