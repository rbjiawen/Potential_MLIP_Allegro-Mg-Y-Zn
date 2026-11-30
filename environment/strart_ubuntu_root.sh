# Original server launcher (historical filename retained).
apptainer shell --nv \
 --writable --no-home --containall \
  --no-mount tmp --no-mount /etc/hosts \
    --bind /public/home/jwcao/allegro/allegro-new/apptainer-envs/lammps-run:/home/jwcao/lammps-run \
        --bind /public/home/jwcao/allegro/allegro-new/apptainer-envs/nvidia-bin:/usr/local/bin/ \
   /public/home/jwcao/allegro/allegro-new/apptainer-envs/ubuntu_24.04_sandbox/ \
   bash -c "source /home/jwcao/.bashrc; exec bash"
