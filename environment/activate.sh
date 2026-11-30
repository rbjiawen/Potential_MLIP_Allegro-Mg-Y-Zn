# Source this file inside the authors' Ubuntu Apptainer container.
# The paths below are container paths, not host Conda/LAMMPS paths.
source /opt/conda/etc/profile.d/conda.sh
conda activate torch2.6
export CUDA_HOME=/home/jwcao/software/cuda-12.6
export PATH="$CUDA_HOME/bin:/home/jwcao/my_Repositories/lammps/lammps-stable_29Aug2024/build_final:$PATH"
export LD_LIBRARY_PATH="$CUDA_HOME/lib64:${LD_LIBRARY_PATH:-}"
