# Verification criteria

This file lists what "done" means for the extension. Tolerances marked
*proposed* are fixed in M1-M7 and then frozen in the test that enforces them;
they are not promises made in advance.

## Reference policy

1. A closed-form solution is the first choice.
2. A published benchmark table is the second choice; the source is cited in
   the test file, next to the expected values.
3. Another finite element code may be used only as an independent checker.
   It is never the source of truth, and its output is not committed as data.

## Baseline (already enforced)

| ID | Case | What is checked | Evidence |
| --- | --- | --- | --- |
| B1 | Ogden hyperfoam stress | Closed-form Cauchy stress versus a finite-difference derivative of the strain energy | `tests/test_materials.cpp` |
| B2 | Objectivity | Stress rotates with the deformation: `sigma(RF) = R sigma(F) R^T` | `tests/test_materials.cpp` |
| B3 | Zero effective Poisson ratio | For `beta = 0`, the lateral stress vanishes under free lateral stretch | `tests/test_materials.cpp` |
| B4 | Quad4 tangent | Element tangent versus a finite-difference of the internal force | `tests/test_quad4.cpp` |
| B5 | Patch test | A homogeneous deformation produces zero internal force at interior nodes | `tests/test_assembler.cpp` |
| B6 | Element versus material point | A single element reproduces the material-point compression solution | `tests/test_quad4.cpp` |
| B7 | Mesh versus material point | A full 2D mesh reproduces the material-point curve at every load step | `tests/test_problem.cpp` |
| B8 | Arc-length continuation | The classic S-curve is traced through both limit points, including the unstable branch | `tests/test_arc_length.cpp` |

Baseline result: 42 cases, 1,480 assertions, 0 failures.

## Extension (to be enforced)

| ID | Case | Reference | Tolerance | Milestone |
| --- | --- | --- | --- | --- |
| V1 | 3D rigid translation and rotation | Exact: no strain, no stress | machine precision | M1 |
| V2 | 3D constant-strain patch | Exact homogeneous deformation | 1e-10 relative | M1 |
| V3 | 3D linear-displacement patch | Exact linear field | 1e-10 relative | M1 |
| V4 | Hex8/Tet4 tangent | Finite difference of the internal force | 1e-6 relative | M1 |
| V5 | Volumetric locking study | Displacement error must not stall as the Poisson ratio approaches 0.5 | mesh-independent convergence; no stall | M2 |
| V6 | Cook's membrane | Cited published tip displacement | 1% | M2 |
| V7 | h-refinement | Observed convergence rate versus theory | within 5% of the theoretical rate | M2 |
| V8 | S-curve regression | Closed-form limit points at `u = -1` and `u = +1` | 0.5% of the limit-point location | M3 |
| V9 | Foam limit point | A case with a documented softening mechanism | path passes the limit point; residual below the Newton tolerance; no false convergence | M3 |
| V10 | Beam modes | Euler-Bernoulli for slender beams; cited reference for thick beams | 1% for the first three elastic modes; rigid modes below 1e-8 relative | M4 |
| V11 | Generated meshes | Positive Jacobians, bounded aspect ratio, deterministic output | no inverted element; byte-identical mesh file | M5 |
| V12 | Report page | Every case renders from JSON, no CDN, no console errors | all cases; schema validation | M6 |
| V13 | 250k DOF case | Measured on the target desktop | 60 s wall time, 4 GB peak RSS, 4 threads | M7 |
| V14 | Determinism | Two independent runs | identical SHA-256 of result files | M7 |

## What does not count

- A screenshot of a plot without the JSON that produced it.
- A convergence claim without the refinement levels and the observed rate.
- A "passes" claim from another code without the test that compares to it.
- A benchmark number produced on different hardware than the stated target.

## How to reproduce

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4
ctest --test-dir build --output-on-failure
```

or, for the whole local pipeline:

```bash
sh scripts/verify.sh
```

Logs and generated curves are written to `results/`, which is not committed.
