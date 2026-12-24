# Lean 4 proofs

Formal experiments for the dissertation, built on
[Foundation](https://github.com/FormalizedFormalLogic/Foundation) (which pulls in Mathlib).
Run everything through `scripts/lean` from the repository root. Lean is not part of the npm package.

| Path | Content |
|---|---|
| `modalLogic/basicAxioms.lean` | K, T, S4, S5 axioms |
| `modalLogicDemo.lean`, `runModalLogicDemo.lean` | Modal logic demo and its executable |
| `metaphysicalPlayground/` | Individuals, properties, and grounding experiments; see its README |
| `runMetaphysicalPlayground.lean` | Executable for the playground |
| `lewisModalRealism/` | Lewis's modal realism as one theory, with a model that proves it consistent, and a check against Foundation |
| `metaphysicalDDD/` | Metaphysical system model |
| `examples/` | Modal and philosophical application examples |
| `latexExport.lean` | `#print`ed definitions for `scripts/lean_to_typst.py` |

```bash
scripts/lean build                 # fetch the Mathlib cache, then build every file above
scripts/lean check examples/modalExamples.lean
scripts/lean run modal             # or: metaphysical, or any name from scripts/lean list
scripts/lean stats                 # theorems, definitions, examples, and sorry per file
uv run scripts/lean_to_typst.py lean/latexExport.lean -o latex-export.typ
```

`.github/workflows/lean.yml` runs the same build for every change here. A file belongs to the build
when `globs` in `lakefile.toml` matches it, so put a new one in a directory listed there.

## Versions

Foundation is pinned to `41d20b5` (July 2026), the last commit with modal logic (`LO.Modal`). The next
one removed it ([#852](https://github.com/FormalizedFormalLogic/Foundation/pull/852)), so a newer
Foundation cannot build these proofs. Foundation decides the Lean and Mathlib versions: after
changing its `rev`, copy its `lean-toolchain` here and run `lake update` in `lean/`.
