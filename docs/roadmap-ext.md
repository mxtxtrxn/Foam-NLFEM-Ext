# Extension roadmap

This document defines the scope of `Foam-NLFEM-Ext`. It is a plan, not a
report: none of the extension milestones are implemented yet. Each milestone
is done only when its acceptance criteria in
[`verification.md`](verification.md) pass and the whole suite is green.

## Cycles

The work is timeboxed, so the plan separates what is being done now from what
comes later.

| Cycle | Milestones | Sessions | Content |
| --- | --- | --- | --- |
| 1 | M0-M3 | 4 | baseline, 3D elements, locking and Cook's membrane, softening and arc length |
| Later | M4-M8 | not scheduled | modal analysis, mesher, report page, cost, close-out |

Cycle 1 is budgeted at about eight hours. It delivers the hard core and
nothing else. The later milestones stay documented so that the scope does not
drift, but they are not attempted in this cycle.

## Scope

Extend the validated 2D workbench into a 3D nonlinear finite element
workbench for compressible hyperelastic foams whose equilibrium paths can be
traced through limit points, with quantified accuracy and quantified cost on
the target desktop.

## Non-goals

- Contact mechanics, fracture, fatigue, viscoelasticity and damage.
- Parameter fitting to real experimental data. If openly licensed curves are
  added later, they enter as `data/experimental/` with provenance, and never
  as a substitute for closed-form checks.
- A graphical modeler. The report is a read-only static page.
- GPU, distributed or cloud execution.
- A one-million-unknown claim before it has been measured.

## Ground rules

1. A feature lands with its test in the same change.
2. No number is quoted in a document before `scripts/verify.sh` produces it.
3. The base suite must stay green at every milestone.
4. Numeric parameters and tolerances are versioned in the test, not in prose.

## Milestones

### M0 - Baseline (done)

The 2D pipeline is validated: material point, Quad4, assembly,
Newton-Raphson and arc-length continuation, with 42 doctest cases and 1,480
assertions passing.

Evidence: `ctest --test-dir build --output-on-failure`.

Exit criterion: baseline green on the target desktop.

### M1 - Three-dimensional elements

Deliverables:

- `Hex8Element`: isoparametric trilinear hexahedron, 2x2x2 Gauss rule,
  total Lagrangian formulation consistent with the existing `dS/dE` tangent.
- `Tet4Element`: linear tetrahedron, one-point or four-point rule, with the
  choice documented and tested for volumetric behaviour.
- `make_structured_grid_3d()`: box meshes of Hex8, plus a deterministic
  six-tet decomposition per hex for Tet4.
- Element-level tests: rigid translation and rotation, constant strain,
  linear displacement, tangent versus finite-difference force.

Exit criteria: V1-V4 in [`verification.md`](verification.md).

### M2 - Near-incompressibility without locking

Deliverables:

- One consistent mixed or assumed-field formulation: F-bar or Q1P0, chosen by
  a short written comparison and implemented for Hex8. For the cycle-1
  timebox, F-bar is the default: it keeps the displacement-only element and
  avoids static condensation. Q1P0 remains the documented alternative if
  F-bar fails the locking study.
- A locking study on a block in confined compression as the Poisson ratio
  approaches 0.5.
- Cook's membrane benchmark in 3D or plane strain, against a cited published
  reference.

Exit criteria: V5-V7. The formulation must show mesh-independent convergence;
a displacement field that stalls under refinement is a failure, not a
tuning problem.

### M3 - Equilibrium paths through limit points

Deliverables:

- Adaptive arc-length stepping with a documented step-size controller.
- Limit-point detection from the sign change of the tangent direction, and a
  clear failure mode when the path cannot be continued.
- A foam case that actually softens. The current illustrative parameters do
  not produce a negative tangent (documented in the base roadmap), so this
  milestone needs either a softening material law or a geometry that buckles.
  The mechanism is chosen and written down before implementation, with the
  reason it produces a limit point; it is not tuned until a pretty curve
  appears.
- Regression tests against the base S-curve.

Exit criteria: V8, V9.

## Later milestones (after cycle 1)

The milestones below are documented but not scheduled. They are not part of
the cycle-1 submission and no claim in the submission depends on them.

### M4 - Modal analysis

Deliverables:

- Consistent mass matrix for the 3D elements.
- Generalized eigenproblem `K phi = omega^2 M phi`, with rigid-body modes
  separated from elastic modes.
- Cantilever and simply supported beam benchmarks against Euler-Bernoulli
  and, for thicker beams, against a cited reference.

Exit criteria: V10.

### M5 - Mesh generation

Deliverables:

- Voxel/octree-to-tetrahedra mesher for implicit shapes (box, cylinder,
  sphere) with boundary face tagging.
- Quality metrics: minimum dihedral angle, aspect ratio, Jacobian sign.
- Deterministic output: same input, byte-identical mesh file.

Exit criteria: V11.

### M6 - Report page

Deliverables:

- JSON output schema for meshes, fields, curves and convergence history.
- Static HTML/CSS/JavaScript page with no CDN: 2D field slices and contours,
  load-displacement curves, convergence plots, mesh wireframe.
- A local server launched with Python's standard library.

Exit criteria: V12. The page must render every case from JSON; no screenshot
is accepted as evidence of a working page.

### M7 - Cost and determinism

Deliverables:

- Iterative solver (conjugate gradient with a documented preconditioner) or a
  measured justification for keeping the direct solver.
- A 250k-degree-of-freedom 3D case with time and peak-memory budgets.
- Determinism check: two runs produce identical result hashes.

Exit criteria: V13, V14.

### M8 - Robustness and close-out

Deliverables:

- Input validation with actionable errors.
- A final report generated from the test suite, not hand-written.
- Documentation pass: build, run, verify, known limitations.

Exit criterion: full suite and report green on a clean checkout.

## Session plan

| Session | Work |
| --- | --- |
| 1 | Baseline on the target desktop: clean clone, build, `ctest`, freeze output formats |
| 2 | M1: Hex8 and Tet4, structured 3D meshes, patch tests |
| 3 | M2: F-bar, locking study toward `nu = 0.5`, Cook's membrane |
| 4 | M3: softening mechanism, adaptive arc-length, limit-point crossing |

These four sessions are cycle 1. When they close, the order for the later
work is M4 modal analysis, M5 mesher, M6 report page, M7 cost and determinism,
M8 close-out.

The plan is a default. Milestones may be reordered if a dependency forces it,
but the acceptance criteria do not move.

## Risks

| Risk | Mitigation |
| --- | --- |
| Cycle 1 is over-scoped for eight hours | Four sessions are fixed; M4-M8 are explicitly out of scope until cycle 1 closes |
| Volumetric locking is misdiagnosed as a solver bug | Separate the locking study from the solver; compare against a mixed reference on a coarse mesh |
| No real softening in the foam model | Choose a material or geometry with a documented mechanism; do not tune parameters to fake a limit point |
| Sparse direct solver exhausts memory in 3D | Benchmark early; keep an iterative path in M7 |
| Scope creep into contact or fracture | Non-goals are explicit; new ideas go to a backlog, not into the milestone |
| Numbers drift from the code | Every reported number comes from `scripts/verify.sh` |
