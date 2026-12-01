# Report page design

The report is a read-only local web page. It is not an editor and it does not
run simulations. Its job is to make a run inspectable without a screenshot
pipeline: every plot is produced from a JSON file written by the solver.

## Constraints

- No CDN, no build step, no framework. Plain HTML, CSS and JavaScript.
- No GPU requirement. 2D canvas for contours and curves; line rendering for
  the 3D wireframe. No WebGL requirement.
- Served by Python's standard library:
  `python3 -m http.server 8000 --directory viewer`.
- Works offline and on a fresh checkout with no generated assets.

## Data flow

```text
solver run  ->  results/<case>.json  ->  viewer (static page)
```

The solver owns the numbers; the page owns only presentation. A case JSON
must be enough to redraw the page from scratch.

## JSON shape (draft)

```json
{
  "case": "cook_membrane",
  "units": {"length": "mm", "stress": "MPa"},
  "mesh": {
    "nodes": [[0.0, 0.0, 0.0]],
    "hex8": [[0, 1, 2, 3, 4, 5, 6, 7]],
    "boundary_faces": [{"nodes": [0, 1, 2, 3], "tag": "clamped"}]
  },
  "fields": [
    {"name": "displacement", "location": "node", "components": 3, "values": [[0.0, 0.0, 0.0]]},
    {"name": "von_mises", "location": "element", "components": 1, "values": [0.0]}
  ],
  "curves": [
    {"name": "load_displacement", "x": "u", "y": "lambda", "points": [[0.0, 0.0]]}
  ],
  "convergence": [
    {"step": 0, "iterations": 4, "residual": 1e-9, "lambda": 0.1}
  ],
  "provenance": {
    "commit": "unknown",
    "command": "apps/mesh_compression_test",
    "timestamp_utc": "1970-01-01T00:00:00Z"
  }
}
```

`provenance` is mandatory. A plot without the command that produced it is not
evidence.

## Panels

1. **Case selector**, populated from `results/index.json`.
2. **Geometry**: wireframe of the mesh with boundary tags, plus a slice plane
   for 3D fields.
3. **Field view**: contour or coloured slice for displacement, stress or
   pressure, with a legend that states units.
4. **Load-displacement curve**: limit points marked, stable and unstable
   branches distinguished.
5. **Convergence history**: residual per Newton iteration for the selected
   step.

## Acceptance

- Every case in `results/index.json` renders without console errors.
- The page works with the network disabled.
- Two runs of the same case produce identical JSON except `timestamp_utc`.
- A schema check rejects a JSON file with a missing field or a mismatched
  array length, and the page shows the error instead of a blank canvas.

## Out of scope

- Editing the mesh, changing material parameters, or launching runs from the
  page.
- Volumetric rendering, transparency, or anything that needs a GPU.
- 3D animation; a still wireframe plus slices is enough for verification.
