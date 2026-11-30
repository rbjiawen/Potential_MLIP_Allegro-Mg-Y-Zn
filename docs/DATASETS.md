# Model and dataset notes

## Released files

The model, YAML, and XYZ files are the original server files, with hashes in `SHA256SUMS`. They have not been deduplicated, relabeled, or reordered for this release.

| File | Frames | Total atoms | Atoms per frame | Role recorded in packaged model |
| --- | ---: | ---: | ---: | --- |
| `train-9138.xyz` | 9,138 | 105,544 | 1–384 | Training |
| `test1-randspg_19518.xyz` | 19,508 | 132,019 | 1–150 | Test |
| `test2-hydro-shear-shake-2110.xyz` | 2,110 | 20,822 | 1–38 | Validation |

The `19518` in the second filename is historical; the file contains 19,508 frames. Its `config_type` fields include Rattle, Hydro, Shear, interstitial and volume-relaxation structures, as well as RandSPG. The 2,110-frame set contains 1,050 `hydro_disturb` and 1,060 `shear_disturb` frames.

## Extended XYZ fields and units

Each frame starts with an atom count and a metadata line. The per-atom schema is:

```text
Properties=species:S:1:pos:R:3:forces:R:3
```

| Field | Meaning | Units / format |
| --- | --- | --- |
| `species` | Chemical symbol | Mg, Zn, or Y |
| `pos` | Cartesian atomic position | Å; three components |
| `forces` | Atomic force | eV/Å; three components |
| `Lattice` | Three simulation-cell vectors | Å; extended XYZ 3×3 representation |
| `energy` | Total configuration energy | eV; divide by atom count for per-atom energy |
| `stress` | ASE-convention stress tensor | eV/Å³; extended XYZ 3×3 representation |
| `pbc` | Periodic boundaries along the cell directions | Three Boolean flags |
| `config_type` | Structure-generation or configuration-family label | String; descriptive metadata |
| `DFT_converged` | Convergence flag when present | Missing values mean the flag is absent, not that convergence failed |

ASE can read the files without a custom parser:

```python
from ase.io import iread

for atoms in iread("train-9138.xyz", index=":"):
    energy = atoms.get_potential_energy()
    forces = atoms.get_forces()
    stress = atoms.get_stress(voigt=False)
```

ASE stress and LAMMPS pressure differ in sign and units. Use a deliberate conversion when comparing labels with LAMMPS thermodynamic output. There are 46 training frames with at least one nonperiodic direction; honor each frame's `pbc` flags when reading the data.

## Training configuration and split roles

The model archive contains `model/config.yaml`, which records these original data names:

| Archived role | Original name inside model metadata | Released file |
| --- | --- | --- |
| Train | `train_final-9138.xyz` | `train-9138.xyz` |
| Validation | `filtered_hydro-shear-shake_labeled-0.1-2110.xyz` | `test2-hydro-shear-shake-2110.xyz` |
| Test | `filtered_test_19518.xyz` | `test1-randspg_19518.xyz` |

The original external `Allegro-train.yaml` reverses the validation and test assignments relative to this archived configuration. To follow the roles recorded in the model package, run from the repository root:

```bash
nequip-train -cn Allegro-train \
  data.val_file_path=test2-hydro-shear-shake-2110.xyz \
  data.test_file_path=test1-randspg_19518.xyz
```

This is a new training run, not a restart: the packaged inference model does not include the optimizer state of the original run. The original callbacks select the best model, stop training, and reduce the learning rate according to **training per-atom energy RMSE**, not validation RMSE. Reusing the YAML preserves that behavior; choose an appropriate validation criterion for a new study.

The architecture is `ParaAllegroModel`, the authors' extension for per-atom virials. It uses float32, a 6.5 Å maximum cutoff with element-pair cutoffs, `l_max=3`, one Allegro layer, 64 scalar features, 16 tensor features, and a ZBL pair contribution. The package metadata lists atom types `0=Mg`, `1=Zn`, `2=Y`.

## Structural-overlap audit

A release audit parsed every frame and checked row widths, required labels, finite positions/forces/energy/stress/cell values, nonsingular cells, and symmetric stress tensors. No malformed or nonfinite entries were found by those checks. This is a file-integrity audit, not an accuracy or DFT-convergence validation.

Geometry identity was checked using the parsed cell, periodic-boundary flags, chemical species, and Cartesian positions, allowing a change in atom ordering and normalizing signed zero. No distance tolerance, periodic wrapping, crystal symmetry, or rigid translation/rotation was applied, so additional equivalent structures may exist.

| Check | Result |
| --- | ---: |
| Extra frames sharing a geometry within training | 110 |
| Extra frames sharing a geometry within the 19,508-frame set | 289 |
| Extra frames sharing a geometry within the 2,110-frame set | 0 |
| Distinct geometries shared by training and the 19,508-frame set | 57 |
| Training frames / 19,508-set frames involved in that overlap | 57 / 61 |
| Exact geometries shared by training and the 2,110-frame set | 0 |
| Exact geometries shared by the two evaluation files | 0 |

Some repeated geometries have numerically different labels; these have not been merged. The 19,508-frame set must not be treated as a completely independent holdout without addressing the documented overlap. The original files remain available to preserve provenance. Any future curated split should be versioned and accompanied by its own audit and accuracy evaluation.
