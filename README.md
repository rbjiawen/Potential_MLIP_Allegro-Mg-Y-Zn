# Allegro Interatomic Potential and Datasets for Mg-Y-Zn Alloys

[![DOI](https://img.shields.io/badge/DOI-10.1016%2Fj.actamat.2026.122582-blue)](https://doi.org/10.1016/j.actamat.2026.122582)

This repository provides the trained E(3)-equivariant Allegro interatomic potential, training configuration, and first-principles datasets for Mg-Y-Zn alloys and the study of solute and long-period stacking-ordered (LPSO) strengthening. It also includes a minimal LAMMPS input and the authors' Apptainer container environment configuration.

## Citation

If you use the datasets, trained potential, training configuration, or any derivative of these materials, please cite:

> J. Cao, Q. Tao, K. Zheng, F. Pan, R. Shi, and X. Liu, “An E(3)-Equivariant Interatomic Potential Uncovers the Atomistic Origin of Solute and LPSO Strengthening in Mg–Y–Zn alloy,” *Acta Materialia* (2026), Article 122582. https://doi.org/10.1016/j.actamat.2026.122582

```bibtex
@article{Cao2026MgYZnAllegro,
  author  = {Cao, Jiawen and Tao, Qiuling and Zheng, Kaihong and
             Pan, Fusheng and Shi, Rongpei and Liu, Xingjun},
  title   = {An E(3)-Equivariant Interatomic Potential Uncovers the
             Atomistic Origin of Solute and LPSO Strengthening in
             Mg--Y--Zn Alloy},
  journal = {Acta Materialia},
  year    = {2026},
  pages   = {122582},
  doi     = {10.1016/j.actamat.2026.122582}
}
```

GitHub-compatible citation metadata are also provided in [`CITATION.cff`](CITATION.cff).

## Availability

The model package, training YAML, and all three extended XYZ datasets are available directly in this repository. Clone or download the repository to obtain the complete files:

```bash
git clone https://github.com/rbjiawen/Potential_MLIP_Allegro-Mg-Y-Zn.git
cd Potential_MLIP_Allegro-Mg-Y-Zn
sha256sum -c SHA256SUMS
```

The original model, training configuration, and datasets are distributed byte for byte. File hashes are provided in [`SHA256SUMS`](SHA256SUMS). The container filesystem and generated hardware-specific compiled models are not included.

## Repository contents

| File | Description |
| --- | --- |
| `Allegro-f32-epoch-2099-RMSE-7.nequip.zip` | Packaged float32 Allegro potential; compile it before using it with LAMMPS. Its internal type order is Mg, Zn, Y and maximum cutoff is 6.5 Å. |
| `Allegro-train.yaml` | Original training configuration: architecture, data paths, energy/force/stress loss, optimizer, and callbacks. See the split-role note below. |
| `train-9138.xyz` | 9,138 training configurations, containing 105,544 atoms in total. |
| `test1-randspg_19518.xyz` | 19,508 configurations, containing 132,019 atoms. The historical filename is retained; the set contains several structure families, not only RandSPG structures. |
| `test2-hydro-shear-shake-2110.xyz` | 2,110 hydrostatic/shear/disturbed configurations, containing 20,822 atoms. |
| `INCAR` | VASP input parameters used for the reference DFT calculations |
| `POTCAR.spec` | Reproducibility metadata for the licensed VASP PAW datasets |
| `figures/computational_efficiency.png` | Throughput and multi-GPU scaling benchmark for Allegro and MEAM |
| `examples/in.allegro` | Self-contained LAMMPS setup: creates an illustrative Mg-Zn-Y solid solution and evaluates its energy and forces with `run 0`. |
| `environment/strart_ubuntu_root.sh` | Original server container launcher; records the sandbox path, NVIDIA support, and bind mounts. |
| `environment/activate.sh` | Explicit activation of the container's `torch2.6` Conda environment, CUDA toolkit, and Allegro-enabled LAMMPS executable. |
| `environment/torch2.6-packages.txt` | Observed installed Python distribution versions in the container; custom NequIP/Allegro sources are explained in the environment guide. |
| `environment/container-versions.json` | Machine-readable record of the inspected container, model-package versions, and source revisions. |
| `docs/DATASETS.md` | Extended XYZ fields, units, dataset roles, and structural-overlap audit. |
| `docs/ENVIRONMENT.md` | Actual container software/build settings, model compilation, and LAMMPS execution instructions. |
| `CITATION.cff` | Machine-readable repository and article citation metadata. |
| `SHA256SUMS` | SHA-256 checksums of the released model, original training YAML, and datasets. |
| `.gitignore` | Excludes licensed `POTCAR` files and generated run/compilation output. |
| `.gitattributes` | Preserves released artifact bytes and uses Unix line endings for scripts. |
| `README.md` | Release contents, citation, and quick start. |

Each XYZ frame contains species, positions, forces, cell, total energy, stress, and periodic-boundary flags. Positions are in Å, energies in eV, forces in eV/Å, and ASE-format stress in eV/Å³. See [`docs/DATASETS.md`](docs/DATASETS.md) before evaluating or retraining the potential.

**Dataset roles:** the archived model configuration used the 2,110-frame set for validation and the 19,508-frame set for testing. The original external `Allegro-train.yaml` assigns these two roles in reverse. Both original files are preserved; the dataset guide gives the explicit overrides needed to follow the archived model's split. An exact-coordinate audit found 57 geometries shared between the training set and the 19,508-frame set, so that set should not be described as a fully independent holdout without further curation.

## Minimal LAMMPS example

The inspected executable reports **LAMMPS 29 Aug 2024**, with the custom `pair_nequip_allegro` interface and the `allegro` / `allegro/kk` pair styles. Merely installing an unmodified LAMMPS release with the same date does not add these pair styles.

Inside the authors' container, activate the runtime and compile the packaged model for a CPU smoke check:

```bash
# Run from the repository root inside the container.
source environment/activate.sh
CUDA_VISIBLE_DEVICES="" nequip-compile \
  Allegro-f32-epoch-2099-RMSE-7.nequip.zip \
  Allegro-Mg-Y-Zn.nequip.pth --mode torchscript --device cpu

CUDA_VISIBLE_DEVICES="" OMP_NUM_THREADS=1 lmp \
  -in examples/in.allegro -var model Allegro-Mg-Y-Zn.nequip.pth
```

The essential potential settings are:

```lammps
units metal
atom_style atomic
newton on
pair_style allegro
pair_coeff * * ${model} Mg Zn Y
```

Here LAMMPS types 1, 2, and 3 represent **Mg, Zn, and Y**, respectively. The names on the `pair_coeff` line must match the actual type order in your structure. For a data file whose types are Mg, Y, Zn, use `Mg Y Zn` and the corresponding masses instead. The packaged `.nequip.zip` is not itself a LAMMPS-ready model file.

For AOT compilation and CUDA/Kokkos execution, see [`docs/ENVIRONMENT.md`](docs/ENVIRONMENT.md). The input is an integration check, not a production equilibration or a reproduction of the article's mechanical tests.

## Computational efficiency

![Computational efficiency of the Allegro potential](figures/computational_efficiency.png)

*Computational-efficiency benchmark for Allegro and Kim's MEAM potential.*

The single-device comparison uses production-optimized hardware for each potential: one NVIDIA RTX 4090 GPU (24 GB) for Allegro and one AMD EPYC 7736 node (128 CPU cores) for MEAM. The strong-scaling comparison uses identical NVIDIA V100-SXM2 GPUs (32 GB), with MEAM running through the GPU-accelerated LAMMPS KOKKOS implementation.

MEAM provides higher throughput on a single GPU, whereas Allegro scales more efficiently across multiple GPUs. The performance gap decreases from approximately 3× on one GPU to less than 20% on eight GPUs, demonstrating that Allegro is well suited to large-scale multi-GPU simulations.

## DFT reference settings

The reference labels were generated using spin-polarized VASP calculations with a 520 eV plane-wave cutoff, an electronic convergence threshold of \(10^{-6}\) eV, and `KSPACING = 0.1`. The complete input parameters are recorded in [`INCAR`](INCAR).

The calculations used PBE projector-augmented-wave datasets in the following order:

1. `PAW_PBE Mg 13Apr2007`
2. `PAW_PBE Y_sv 25May2007`
3. `PAW_PBE Zn 06Sep2000`

The complete `POTCAR` is not distributed because VASP pseudopotential files are governed by the VASP license agreement. Licensed VASP users can reconstruct the file in the order above and verify it against the component and combined SHA-256 checksums in [`POTCAR.spec`](POTCAR.spec).

## Model and LAMMPS integration

For instructions on compiling and using NequIP/Allegro potentials with LAMMPS, see the [NequIP LAMMPS integration documentation](https://nequip.readthedocs.io/en/latest/integrations/lammps/pair_styles.html).

The upstream [NequIP](https://github.com/mir-group/nequip) and [Allegro](https://github.com/mir-group/allegro) repositories provide the standard implementations. Our [nequip-dev](https://github.com/rbjiawen/nequip-dev) and [allegro-dev](https://github.com/rbjiawen/allegro-dev) branches add per-atom virial output. The corresponding LAMMPS interface is available in [pair_nequip_allegro](https://github.com/rbjiawen/pair_nequip_allegro).

## Contact

For questions about the potential, datasets, or reproducibility, please open an issue in this repository.
