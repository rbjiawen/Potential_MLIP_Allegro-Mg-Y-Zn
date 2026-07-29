# Allegro Interatomic Potential and Datasets for Mg-Y-Zn Alloys

[![DOI](https://img.shields.io/badge/DOI-10.1016%2Fj.actamat.2026.122582-blue)](https://doi.org/10.1016/j.actamat.2026.122582)

This repository documents the E(3)-equivariant Allegro interatomic potential developed for atomistic simulations of Mg-Y-Zn alloys and the study of solute and long-period stacking-ordered (LPSO) strengthening. The current public release provides citation metadata, DFT reference settings, pseudopotential specifications, and computational-efficiency benchmarks.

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

The trained Allegro model, training configuration, and atomistic training and test datasets are temporarily withheld while the public release is being prepared. They will be added in a future release. The documentation and reproducibility metadata listed below are currently available.

## Repository contents

| File | Description |
| --- | --- |
| `INCAR` | VASP input parameters used for the reference DFT calculations |
| `POTCAR.spec` | Reproducibility metadata for the licensed VASP PAW datasets |
| `figures/computational_efficiency.png` | Throughput and multi-GPU scaling benchmark for Allegro and MEAM |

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
