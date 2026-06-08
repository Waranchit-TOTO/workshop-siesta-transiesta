import matplotlib
#matplotlib.use('Agg')  # Use non-interactive backend for HPC servers
import matplotlib.pyplot as plt
from pathlib import Path

import numpy as np
import sisl

# Define the Systemlabel
labelname = "SnS2-device"

# Define paths to device directories
paths = {
    "SnS2": Path('./'),
}

# Plot IV curves for each device
# Initialize V array and I data dictionary
V = np.arange(0, 0.81, 0.2)
I_data = {}

# Fill the I array with the current from each output file
for name, path in paths.items():
    I_data[name] = np.empty([len(V)])
    for i, v in enumerate(V):
        tbt_file = path / f"TBT_{v:.1f}/{labelname}.TBT.nc"
        if tbt_file.exists():
            try:
                I_data[name][i] = sisl.get_sile(tbt_file).current()
            except Exception as e:
                print(f"Error reading {tbt_file}: {e}")
                I_data[name][i] = np.nan
        else:
            print(f"File not found: {tbt_file}")
            I_data[name][i] = np.nan



fig, ax = plt.subplots(figsize=(10, 6))

# Plot curves for each device
colors = {'SnS2': 'blue'}
for name, currents in I_data.items():
    ax.plot(V, currents*1e9, 'o-', label=name, color=colors.get(name, 'black'), linewidth=2, markersize=6)

ax.set_xlabel("Voltage [eV]", fontsize=12)
ax.set_ylabel("Current [nA]", fontsize=12)
ax.set_title(f"I-V characteristic of {labelname}", fontsize=14)
ax.legend(loc='upper left', framealpha=0.9)
ax.grid(True, alpha=0.3)
ax.set_ylim([0, 0.03])

plt.tight_layout()

# Save to PNG file for HPC
output_file = "IV_characteristics.png"
plt.savefig(output_file, dpi=150, bbox_inches='tight')
print(f"Plot saved to {output_file}")

plt.show()