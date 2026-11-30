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
| `README.md` | Release contents, citation, key dependency versions, and deployment documentation links. |

Each XYZ frame contains species, positions, forces, cell, total energy, stress, and periodic-boundary flags. Positions are in Å, energies in eV, forces in eV/Å, and ASE-format stress in eV/Å³. See [`docs/DATASETS.md`](docs/DATASETS.md) for details.

**Dataset roles:** the archived model configuration used the 2,110-frame set for validation and the 19,508-frame set for testing. An exact-coordinate audit found 57 geometries shared between the training set and the 19,508-frame set, so that set should not be described as a fully independent holdout without further curation.

## Key runtime dependencies

The following versions were inspected in the authors' Apptainer runtime container.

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

## Model and LAMMPS integration

For installation, model compilation, and LAMMPS deployment, follow MIR Group's official documentation:

- [NequIP installation and workflows](https://github.com/mir-group/nequip)
- [Allegro installation and usage](https://github.com/mir-group/allegro)
- [LAMMPS interface installation and usage](https://github.com/mir-group/pair_nequip_allegro)
- [Model compilation for LAMMPS](https://nequip.readthedocs.io/en/latest/integrations/lammps/pair_styles.html)

A minimal input is provided in [`examples/in.allegro`](examples/in.allegro). It expects a compiled model and maps LAMMPS atom types 1, 2, and 3 to Mg, Zn, and Y, respectively.

The per-atom virial extensions used in this work are available in our [nequip-dev](https://github.com/rbjiawen/nequip-dev), [allegro-dev](https://github.com/rbjiawen/allegro-dev), and [pair_nequip_allegro](https://github.com/rbjiawen/pair_nequip_allegro) repositories.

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

## Contact

For questions about the potential, datasets, or reproducibility, please open an issue in this repository.
