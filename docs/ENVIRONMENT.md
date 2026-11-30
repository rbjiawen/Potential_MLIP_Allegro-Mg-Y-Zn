# Container environment and LAMMPS usage

## Which environment this describes

These settings were inspected in the authors' existing Apptainer sandbox on 2026-11-30. They describe the **container runtime**, not the server's host Anaconda installation and not an exact reconstruction of the original training environment.

| Component | Inspected value |
| --- | --- |
| Host container runtime | Apptainer 1.1.9 |
| Container OS | Ubuntu 24.04.3 LTS (Noble) |
| Runtime Conda environment | `/opt/conda/envs/torch2.6` |
| Python | 3.10.18 |
| PyTorch | 2.6.0+cu126 |
| NequIP | 0.13.1; authors' custom source |
| Allegro distribution (`nequip-allegro`) | 0.7.1; authors' custom source |
| e3nn / NumPy / ASE | 0.5.9 / 2.2.5 / 3.26.0 |
| Lightning / Hydra / Triton | 2.6.0 / 1.3.2 / 3.2.0 |
| CUDA toolkit (`nvcc`) | 12.6, V12.6.20 |
| LAMMPS executable version | 29 Aug 2024 |
| LAMMPS build compiler | GNU C++ 13.3.0; C++17 |
| MPI | Open MPI 4.1.6 |
| Kokkos | 4.3.1; CUDA and Serial backends |
| Available pair styles | `nequip`, `allegro`, `allegro/kk` |

The build uses the PyTorch libraries under `torch2.6`, so the example explicitly activates that environment. Other Conda environments named `allegro` and `allegro-origin` also exist in the sandbox; their package versions and source checkouts differ and should not be substituted silently. The container `.bashrc` returns early in a noninteractive shell, so a batch command must explicitly initialize Conda and activate the environment.

The packaged model records NequIP 0.13.1, Allegro 0.7.1, PyTorch 2.6.0, e3nn 0.5.6, NumPy 1.26.4, and Triton 3.2.0. Those are artifact-creation metadata; the table above records the inspected runtime. `environment/container-versions.json` and `environment/torch2.6-packages.txt` provide the corresponding machine-readable records.

## Enter the server's container

The original launcher is included as `environment/strart_ubuntu_root.sh`. On the authors' server, its source location is:

```text
/public/home/jwcao/allegro/allegro-new/apptainer-envs/strart_ubuntu_root.sh
```

It selects this sandbox:

```text
/public/home/jwcao/allegro/allegro-new/apptainer-envs/ubuntu_24.04_sandbox/
```

Its options are `--nv --writable --no-home --containall --no-mount tmp --no-mount /etc/hosts`, with these bind mounts:

| Host path | Container path | Purpose |
| --- | --- | --- |
| `/public/home/jwcao/allegro/allegro-new/apptainer-envs/lammps-run` | `/home/jwcao/lammps-run` | Model files, simulation inputs, and output |
| `/public/home/jwcao/allegro/allegro-new/apptainer-envs/nvidia-bin` | `/usr/local/bin` | Host NVIDIA helper binaries |

The launcher sources `/home/jwcao/.bashrc`. Its filename does not itself grant root privileges. The sandbox is an existing local installation; this release records its configuration but does not distribute the sandbox filesystem.

After entering the container:

```bash
cd /home/jwcao/lammps-run/rbjiawen_lammps_run/Potential_MLIP_Allegro-Mg-Y-Zn
source environment/activate.sh
which python
which nequip-compile
which lmp
lmp -h
```

The expected LAMMPS executable is:

```text
/home/jwcao/my_Repositories/lammps/lammps-stable_29Aug2024/build_final/lmp
```

For a noninteractive invocation, use the same mounts with `apptainer exec` and explicitly source `environment/activate.sh` before executing the compilation or run command. Merely sourcing `.bashrc` in a noninteractive shell does not activate this runtime reliably.

## Compile the packaged model

The release file is a NequIP package containing eager and compile models. The LAMMPS interface accepts compiled `.nequip.pth` (TorchScript) or `.nequip.pt2` (AOTInductor) files; it does not accept `.nequip.zip` directly.

Run all commands below from the repository root inside the container.

### CPU integration check

```bash
source environment/activate.sh
CUDA_VISIBLE_DEVICES="" nequip-compile \
  Allegro-f32-epoch-2099-RMSE-7.nequip.zip \
  Allegro-Mg-Y-Zn.nequip.pth \
  --mode torchscript --device cpu

CUDA_VISIBLE_DEVICES="" OMP_NUM_THREADS=1 lmp \
  -in examples/in.allegro \
  -var model Allegro-Mg-Y-Zn.nequip.pth
```

`CUDA_VISIBLE_DEVICES=""` forces the non-Kokkos `allegro` interface to select the CPU for this check. `examples/in.allegro` creates a small periodic solid solution with types `1=Mg`, `2=Zn`, `3=Y`, assigns masses, and executes `run 0`. It evaluates the initial energy, forces, and pressure without performing time integration.

Keep the launcher's `--nv` option even for this CPU check: the existing LAMMPS executable is linked against CUDA driver libraries and otherwise fails to locate `libcuda.so.1`.

### CUDA AOT compilation and Kokkos execution

Compile on a machine with a suitable CUDA runtime and a GPU compatible with the intended run:

```bash
source environment/activate.sh
nequip-compile \
  Allegro-f32-epoch-2099-RMSE-7.nequip.zip \
  Allegro-Mg-Y-Zn.nequip.pt2 \
  --mode aotinductor --device cuda --target pair_allegro --tf32

OMP_NUM_THREADS=1 lmp -k on g 1 -sf kk \
  -pk kokkos newton on neigh full \
  -in examples/in.allegro \
  -var model Allegro-Mg-Y-Zn.nequip.pt2
```

The pair interface requires Newton pair interactions on. AOT output is hardware/toolchain dependent; compile locally rather than assuming a `.pt2` from a different GPU or PyTorch installation is portable. The optional Triton acceleration used in some production runs can be requested with `--modifiers enable_TritonContracter`; it is not required for the minimal example.

## Observed LAMMPS build configuration

These values were read from `build_final/CMakeCache.txt` and the executable's `-h` output:

```text
LAMMPS_VERSION = 29 Aug 2024
CMAKE_BUILD_TYPE = RelWithDebInfo
BUILD_MPI = ON
BUILD_OMP = ON
PKG_KOKKOS = ON
Kokkos_ENABLE_CUDA = ON
Kokkos_ENABLE_SERIAL = ON
Kokkos_ENABLE_OPENMP = OFF
Kokkos_ENABLE_CUDA_LAMBDA = ON
Kokkos_ENABLE_CUDA_UVM = OFF
Kokkos_ARCH_ADA89 = ON
NEQUIP_AOT_COMPILE = ON
CMAKE_CXX_COMPILER = /usr/bin/c++
CMAKE_CUDA_COMPILER = /home/jwcao/software/cuda-12.6/bin/nvcc
CMAKE_PREFIX_PATH = /opt/conda/envs/torch2.6/lib/python3.10/site-packages/torch/share/cmake
```

The executable includes the authors' [LAMMPS pair interface](https://github.com/rbjiawen/pair_nequip_allegro). Their [NequIP](https://github.com/rbjiawen/nequip-dev) and [Allegro](https://github.com/rbjiawen/allegro-dev) extensions provide per-atom virials through `ParaAllegroModel`. Standard upstream packages with matching version numbers do not necessarily contain these modifications.

The inspected source checkouts report these base Git revisions:

| Checkout | Base revision |
| --- | --- |
| NequIP | `505b9d89903dff6b91ef5e34765e0a837399618f` |
| Allegro | `a35b9413ad024199a94e39e6757a7febf37db874` |
| Pair interface | `b5ff482d330292e13e61bde8bd3ee4ade4f8f65b` |

The checkouts show file-permission differences, but no tracked content changes when Git's file-mode comparison is disabled. These are the observed source revisions; the package inventory separately identifies the installed runtime. The LAMMPS source directory has no Git metadata; its version comes from `src/version.h` and the actual executable, rather than an inferred commit.

### GPU architecture on the inspected host

The inspected `liyuan01` host has an NVIDIA GeForce RTX 3090 (24 GB, Ampere/sm86), with driver 530.30.02. The existing Kokkos binary targets **Ada/sm89**. To run Kokkos on the RTX 3090, rebuild LAMMPS for that hardware, for example by replacing the Ada architecture selection with:

```text
-DKokkos_ARCH_ADA89=OFF -DKokkos_ARCH_AMPERE86=ON
```

Use a CUDA toolkit/driver combination compatible with the target machine, and keep PyTorch/libtorch ABI and version compatibility when rebuilding. The `nvidia-smi` driver version is a host property, even when queried inside a container; the CUDA toolkit in this sandbox is 12.6. The runtime shell's default `gcc` may resolve to Conda GCC 11.2, while the inspected LAMMPS binary was built with system GNU C++ 13.3.0.

## Validation scope

The following checks passed in the inspected container on 2026-11-30:

- All five released artifact SHA-256 checksums matched the original server files; the model ZIP passed its CRC integrity check.
- All 30,756 XYZ frames were parsed and audited as described in `DATASETS.md`.
- `nequip-compile --mode torchscript --device cpu` successfully compiled the original package.
- The documented LAMMPS executable successfully loaded that compiled model and completed `examples/in.allegro` with exit status 0: 320 atoms (312 Mg, 5 Zn, 3 Y), potential energy approximately **−493.95678 eV**.
- The runtime reported the intended type mapping `1=Mg`, `2=Zn`, `3=Y`, with Newton pair interactions on.

LAMMPS's warning about the absence of a time-integration fix is expected for this `run 0` example. CUDA AOT/Kokkos simulation was not validated on the mismatched sm86 host/sm89 binary. A CPU smoke check does not establish production MD stability or reproduce the article's accuracy and mechanical tests.
