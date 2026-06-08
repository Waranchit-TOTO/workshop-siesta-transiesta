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

for V in $(seq 0 0.2 0.8) ; do

   # Get directory name
   d=TBT_${V//,/.}

   echo Computing ${d}

   # Create the directory and enter
   mkdir ${root}/${d}
   cd ${root}/${d}

   # Copy all the input files from the 0V calculation
   cp ${root}/0V/*fdf ${root}/${d}
   # But overwrite the TBtrans.fdf with the input file containing
   # the options to compute only current.
   cp ${root}/TBtrans_current.fdf ${root}/${d}/TBtrans_device.fdf

   # Run TBtrans
   mpirun tbtrans -V "${V//,/.}:eV" device_input.fdf > TBT.out

done
