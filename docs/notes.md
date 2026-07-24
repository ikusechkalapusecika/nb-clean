# Notebook cleanup notes

## Purpose

This repository keeps a small, auditable tool for removing execution artifacts before notebooks are committed or shared. The entry point is `bin/nb-clean`; the policy is plain JSON.

## Behaviour

- Only `.ipynb` files are considered.
- Code cells lose the keys named in `drop_keys` and, when enabled, `metadata.widgets`.
- Markdown cells, source arrays, notebook metadata, and cell order are preserved.
- The default mode reports changes without writing.
- `--write` replaces a notebook only after the cleaned JSON has been serialized to a temporary file in the same directory.

## Edge cases

- Missing policy files fall back to built-in defaults.
- Invalid JSON or a missing `cells` list exits with code 2.
- Hidden notebooks inside directories are skipped.
- `--check` returns 1 when at least one notebook would change.

## Verification

`tests/run-tests.sh` creates temporary notebooks, checks the exit codes, writes cleaned copies, and asserts that source text survives the operation.
