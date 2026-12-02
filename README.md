# Foam-NLFEM-Ext

A finite element workbench for the nonlinear mechanics of compressible
hyperelastic foams, written in C++17. Large deformations, an Ogden hyperfoam
constitutive law, Newton-Raphson equilibrium and Riks/Wempner arc-length
continuation, with a verification-first test suite.

This is a new repository, seeded from the author's earlier `Foam-NLFEM`
(MIT) and extended with a new scope. The validated base is kept as-is. The
extension described below has **not** been implemented yet, and nothing in
this README claims otherwise.

## The problem

Open-cell polymer foams absorb energy through a long collapse plateau
followed by densification. Predicting that curve, and the instabilities
around it, requires finite elements that stay stable at large deformation,
remain accurate as the material approaches incompressibility, and can follow
an equilibrium path through limit points where load control fails.

This workbench builds that capability from the mesh up: its own elements,
assembly, nonlinear solvers and verification harness. Eigen is used only as a
linear-algebra primitive (matrix storage, factorization), in the same way a
project may use a BLAS. The finite element machinery is the project.

## The hard problem

**Trace equilibrium paths of three-dimensional compressible hyperelastic
foams through limit points, without volumetric locking near
incompressibility, and prove the implementation against closed-form
solutions and published benchmarks.**

## Why it is hard

- Limit points break load-controlled Newton-Raphson: the tangent becomes
  singular and the solution branch turns back. Following it needs a
  constraint on the increment, not on the load.
- Low-order 3D elements lock as the material becomes nearly incompressible;
  the displacement field and the pressure/volume field must be treated
  consistently.
- A 3D assembly and solver must stay within the desktop budget (4 cores,
  16 GB) while remaining deterministic.
- Every claimed number must be reproducible by a test, not asserted in
  prose.

## Status

| Part | State |
| --- | --- |
| Base workbench (material point, Quad4, assembly, Newton, arc-length) | Validated: 42 doctest cases, 1,480 assertions, 0 failures |
| Cycle 1: Hex8/Tet4, F-bar, locking study, Cook's membrane, softening case | Planned, not implemented |
| Later: modal analysis, mesher, report page, 250k DOF case | Planned, not scheduled |

The baseline is reproduced with `ctest`. Cycle 1 is four sessions and about
eight hours; the milestones are in [`docs/roadmap-ext.md`](docs/roadmap-ext.md)
and the acceptance criteria are in
[`docs/verification.md`](docs/verification.md).

## Build and run

The build is offline: Eigen 3.4.0 and doctest 2.4.11 are vendored under
`external/`, so no system package manager or network access is required.

```bash
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4

# Test suite
ctest --test-dir build --output-on-failure

# Single material point: uniaxial compression of two Ogden foams
./build/apps/single_element_test

# 2D mesh compression against the material-point solution
./build/apps/mesh_compression_test

# Arc-length continuation on the classic S-curve, including the limit points
./build/apps/snap_through_demo
```

Without Ninja, omit `-G Ninja` and use the default generator.

The full local pipeline (configure, build, tests, apps, logs) is:

```bash
sh scripts/verify.sh
```

## Repository layout

```text
include/foam/          Public headers, one directory per layer
  core/                Eigen aliases (Vector3, Matrix3, SparseMatrix, ...)
  mesh/                Node, ElementConnectivity, Mesh, mesh generators
  kinematics/          Deformation gradient and strain measures
  materials/           MaterialModel interface, OgdenHyperfoam, NeoHookean
  material_point/      Single-material-point experiments (no mesh)
  elements/            FiniteElement interface, Quad4Element
  assembly/            Assembler: mesh + element + material -> global system
  boundary_conditions/ DirichletBC, NeumannBC (plain data)
  solvers/             LinearSolver, NewtonRaphsonSolver, ArcLengthSolver
  io/                  CSV writer, VTK writer (stub)
  simulation/          Problem: ties the layers together

src/                   Implementations, same layout as include/
apps/                  End-to-end executables
tests/                 doctest suite
external/doctest/      Vendored doctest 2.4.11 (single header, MIT)
external/eigen/        Vendored Eigen 3.4.0 (MPL-2.0)
data/experimental/     Placeholder for openly licensed validation curves
data/meshes/           Placeholder for input meshes
scripts/               Local verification and plotting helpers
docs/                  Design notes, extension plan, verification criteria
```

The layering is deliberate: the mesh knows nothing about finite elements or
materials; an element sees a material only through the abstract
`MaterialModel` interface; the assembler is the only place that knows the
global degree-of-freedom numbering; and the solvers operate on abstract
residual/tangent functions. Each layer can be implemented and tested on its
own.

## Roadmap

| Cycle | Milestone | Deliverable |
| --- | --- | --- |
| 1 | M1 | Hex8 and Tet4 elements, structured 3D mesh generator, 3D patch tests |
| 1 | M2 | F-bar formulation, locking study, Cook's membrane |
| 1 | M3 | Adaptive arc-length, limit-point detection, foam case with real softening |
| later | M4 | Modal solver and beam/plate benchmarks |
| later | M5 | Voxel/octree tetrahedral mesher with boundary tagging and quality metrics |
| later | M6 | Static browser report: mesh, fields, convergence history, load-displacement curves |
| later | M7 | Iterative solver, memory and determinism targets on 250k DOF |
| later | M8 | Robustness, documentation, final verification report |

Cycle 1 is baseline plus M1-M3. The later milestones are documented but not
attempted in this cycle. The proposed target of one million unknowns in two
minutes is **not** promised. On four cores with a sparse direct solver it is
not realistic; it would require an iterative solver and an early benchmark.
The later cost milestone states the number that is actually measured.

## Verification policy

1. Closed-form solutions first.
2. Published benchmark tables second, with the source cited in the test.
3. Another code may be used only as an independent checker, never as the
   source of truth.
4. Every number that appears in a report must be reproducible by
   `scripts/verify.sh` or a named test.

## Environment and scope

- Target: the program's offline Linux desktop, C++17, CMake, GCC or clang.
- No GPU, Docker, network, database or system package manager is required.
- The report is a local static web page served by Python's standard library,
  opened in the desktop browser; it has no CDN dependencies.
- Data: synthetic or analytic only. No patient, medical or biological data,
  no real personal or financial data, no credentials, no live systems.
- No machine learning, no security or offensive work, no biology topic.
- Units are consistent within each case. The current Ogden parameters are
  illustrative, not fitted to a published material; fitting to experimental
  data is out of scope unless the data is openly licensed.

## Provenance

The base code comes from the author's `Foam-NLFEM` repository (MIT), which
contains the validated 2D pipeline and the arc-length solver. This repository
starts a new history so that the base and the extension are clearly
separated. The two base design notes,
[`docs/architecture.md`](docs/architecture.md) and
[`docs/roadmap.md`](docs/roadmap.md), are in Spanish and describe the base
only; all extension documents are in English.

## License

MIT. See [`LICENSE`](LICENSE). Vendored dependencies keep their own licenses;
see [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
