#!/bin/bash -l
#SBATCH -p compute
#SBATCH -N 1
#SBATCH --ntasks-per-node=64
#SBATCH -t 1:00:00
#SBATCH -J loopI
#SBATCH -A lt200358

module load Mamba
conda activate test-siesta
ulimit -s unlimited
export OMP_NUM_THREADS=1

root=$(pwd)

cp -r ../3-TranSIESTA_calculation/0V .

prevV=0

for V in 0.4  0.8; do
	echo Running V=${V} eV

	# Create voltage directory
        mkdir ${root}/${V}V
        cd ${root}/${V}V

	# Copy density matrix, pseudopotentials and inputs from previous runs.
        cp ${root}/${prevV}V/*.{TSDE,psml,fdf,sh} ${root}/${V}V

	# Update the voltage input in the TS.fdf file
        sed -i "/TS.Voltage/c\TS.Voltage ${V} eV" ${root}/${V}V/TS_device.fdf
	
	# Run SIESTA
	mpirun  siesta < device_input.fdf > device_input.out
        
        prevV=${V}
done
