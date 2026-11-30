# Allegro Interatomic Potential and Datasets for Mg-Y-Zn Alloys

[![DOI](https://img.shields.io/badge/DOI-10.1016%2Fj.actamat.2026.122582-blue)](https://doi.org/10.1016/j.actamat.2026.122582)

This repository provides the trained E(3)-equivariant Allegro interatomic potential and first-principles datasets for Mg-Y-Zn alloys and the study of solute and long-period stacking-ordered (LPSO) strengthening. It also includes a minimal LAMMPS input and the key dependency versions from the authors' Apptainer container.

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

The model package and all three extended XYZ datasets are available directly in this repository. Clone or download the repository to obtain the complete files:

```bash
git clone https://github.com/rbjiawen/Potential_MLIP_Allegro-Mg-Y-Zn.git
cd Potential_MLIP_Allegro-Mg-Y-Zn
sha256sum -c SHA256SUMS
```

The original model and datasets are distributed byte for byte. File hashes are provided in [`SHA256SUMS`](SHA256SUMS). Compile the packaged model for your runtime before using it with LAMMPS.

## Repository contents

| File | Description |
| --- | --- |
| `Allegro-f32-epoch-2099-RMSE-7.nequip.zip` | Packaged float32 Allegro potential; compile it before using it with LAMMPS. Its internal type order is Mg, Zn, Y and maximum cutoff is 6.5 Å. |
| `train-9138.xyz` | 9,138 training configurations, containing 105,544 atoms in total. |
| `test1-randspg_19518.xyz` | 19,508 configurations, containing 132,019 atoms. The historical filename is retained; the set contains several structure families, not only RandSPG structures. |
| `test2-hydro-shear-shake-2110.xyz` | 2,110 hydrostatic/shear/disturbed configurations, containing 20,822 atoms. |
| `INCAR` | VASP input parameters used for the reference DFT calculations |
| `POTCAR.spec` | Reproducibility metadata for the licensed VASP PAW datasets |
| `figures/computational_efficiency.png` | Throughput and multi-GPU scaling benchmark for Allegro and MEAM |
| `examples/in.allegro` | Self-contained LAMMPS setup: creates an illustrative Mg-Zn-Y solid solution and evaluates its energy and forces with `run 0`. |
| `docs/DATASETS.md` | Extended XYZ fields, units, dataset roles, and structural-overlap audit. |
| `CITATION.cff` | Machine-readable repository and article citation metadata. |
| `SHA256SUMS` | SHA-256 checksums of the released model and datasets. |
| `.gitignore` | Excludes licensed `POTCAR` files and generated run/compilation output. |
| `.gitattributes` | Preserves released artifact bytes and uses Unix line endings for scripts. |
| `README.md` | Release contents, citation, and quick start. |

Each XYZ frame contains species, positions, forces, cell, total energy, stress, and periodic-boundary flags. Positions are in Å, energies in eV, forces in eV/Å, and ASE-format stress in eV/Å³. See [`docs/DATASETS.md`](docs/DATASETS.md) for details.

**Dataset roles:** the archived model configuration used the 2,110-frame set for validation and the 19,508-frame set for testing. An exact-coordinate audit found 57 geometries shared between the training set and the 19,508-frame set, so that set should not be described as a fully independent holdout without further curation.

## Key runtime dependencies

The following versions were inspected in the authors' Apptainer container and used for the CPU example below. They describe the runtime, rather than an exact reconstruction of the original training environment.

| Component | Version |
| --- | --- |
| Apptainer / container OS | 1.1.9 / Ubuntu 24.04.3 LTS |
| Python | 3.10.18 |
| PyTorch | 2.6.0+cu126 |
| NequIP | 0.13.1, authors' custom source |
| Allegro (`nequip-allegro`) | 0.7.1, authors' custom source |
| e3nn | 0.5.9 |
| NumPy / ASE | 2.2.5 / 3.26.0 |
| Triton | 3.2.0 |
| CUDA toolkit (`nvcc`) | 12.6, V12.6.20 |
| LAMMPS | 29 Aug 2024, with the custom Allegro pair interface |
| Kokkos / Open MPI | 4.3.1 / 4.1.6 |
| LAMMPS build compiler | GNU C++ 13.3.0, C++17 |

The custom NequIP, Allegro, and LAMMPS interface sources are linked in [Model and LAMMPS integration](#model-and-lammps-integration). Matching upstream package version numbers alone does not provide the authors' per-atom virial extensions.

## Minimal LAMMPS example

The inspected executable reports **LAMMPS 29 Aug 2024**, with the custom `pair_nequip_allegro` interface and the `allegro` / `allegro/kk` pair styles. Merely installing an unmodified LAMMPS release with the same date does not add these pair styles.

Activate a NequIP/Allegro environment with the dependencies above and ensure that `nequip-compile` and the patched `lmp` executable are on `PATH`. From the repository root, compile and run a CPU smoke check:

```bash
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

The CPU example was verified with 320 atoms and completed `run 0` successfully, giving a potential energy of approximately −493.95678 eV. The input checks model integration; it does not perform equilibration or reproduce the article's mechanical tests. When using the authors' CUDA-linked executable in Apptainer, retain `--nv` even for a CPU run so that its CUDA driver libraries are available.

For CUDA AOT compilation and Kokkos execution on compatible hardware:

```bash
nequip-compile \
  Allegro-f32-epoch-2099-RMSE-7.nequip.zip \
  Allegro-Mg-Y-Zn.nequip.pt2 \
  --mode aotinductor --device cuda --target pair_allegro --tf32

OMP_NUM_THREADS=1 lmp -k on g 1 -sf kk \
  -pk kokkos newton on neigh full \
  -in examples/in.allegro -var model Allegro-Mg-Y-Zn.nequip.pt2
```

The LAMMPS build must enable `NEQUIP_AOT_COMPILE` for `.nequip.pt2` models and target the GPU's architecture. The inspected Kokkos binary targets Ada/sm89; an RTX 3090 requires an Ampere/sm86 build. CUDA AOT/Kokkos execution was not validated on that mismatched hardware. Compiled AOT models depend on the target GPU and toolchain, so compile them locally.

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
