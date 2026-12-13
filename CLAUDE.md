# Project

LED Christmas tree in OpenSCAD. Design, parts, printing and assembly: see [README.md](README.md).

## Stack
- OpenSCAD 2026.07.26 (Manifold backend, CGAL as fallback), 2021.01 also works, no external libraries

## Conventions
- Everything in the repository is in English: README.md, CLAUDE.md, code comments, parameter names, assert and script messages, and commit messages, regardless of the language of the conversation
- All dimensions in mm as named parameters in `defines.scad`
- Include files with `include`, not `use`, otherwise `-D` parameters have no effect in the parts
- Each component is its own module
- Each new part gets its own `build_mode` (print position) in `build.scad`, an entry in `generator.sh`, and is added to `assembly()`
- Logo `{kd}` in Space Mono Bold, version number in Pathway Gothic One Regular, the fonts are in `fonts/`

## Constraints
- `N_corners` 3–6 and `N_tiers` 3–5 must always work
- One branch always points toward -y (`a_tree_rot`)
- All parts print upright on a flat underside, overhangs at most 45°, except for short bridges
- The tree must be able to slide over the column and LED strips from above

## Commands
- All STLs: `./generator.sh`
- Single part: `openscad -o out.stl -D 'build_mode="<part>"' build.scad`
- Preview: `openscad -o preview.png --imgsize=1024,1024 -D 'build_mode="<part>"' build.scad`
- Preview of `all`: add `--render --backend=manifold`, the plain preview exceeds the CSG normalization limit and stays empty
- README image: see "Exporting STL files" in README.md

## Workflow
- No git push
- The version is only set in `txt_version`, increase it before the first model change after a release. Release only with `./release.sh`, see README.md
- Ask before making design decisions and when dimensions are unclear
