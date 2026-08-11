# nb-clean

`nb-clean` removes stored outputs and execution counts from Jupyter notebooks. It reads a small JSON policy file, defaults to a dry run, and only edits notebooks with `--write`.

## Quick start

```sh
git clone https://github.com/ikusechkalapusecika/nb-clean.git
cd nb-clean
bin/nb-clean --check notebooks/
```

Example output:

```text
notebooks/eda.ipynb: would clean
notebooks/model.ipynb: clean
```

`--check` returns exit code 1 when a notebook would change, which makes it usable in pre-commit or CI checks.

## Flags

| Flag | Meaning |
| --- | --- |
| `--write` | Apply cleaning in place. Without this flag, no files are modified. |
| `--check` | Report changes and return 1 if any notebook would change. |
| `--dry-run` | Explicitly request the default report-only mode. |
| `--config FILE` | Read policy from `FILE` instead of `config/nb-clean.json`. |
| `--quiet` | Suppress per-file status lines. |
| `-h`, `--help` | Print usage text. |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success; no changes found under `--check`. |
| `1` | `--check` found at least one notebook that would change. |
| `2` | Usage, policy, or notebook parsing error. |
| `127` | `python3` is not available. |

## Policy file

```json
{
  "drop_keys": ["outputs", "execution_count"],
  "strip_widget_state": true
}
```

`drop_keys` lists code-cell keys to remove. `strip_widget_state` also removes `metadata.widgets` from code cells. Markdown cells and source arrays are left untouched.

## Sample input and output

Input cell:

```json
{"cell_type": "code", "execution_count": 4, "outputs": [{"text": ["42"]}], "source": ["print(42)"]}
```

Cleaned cell:

```json
{"cell_type": "code", "source": ["print(42)"]}
```

## Tests

```sh
tests/run-tests.sh
```

The test script builds temporary notebooks, checks the dry-run exit path, writes cleaned copies, and verifies that source text is preserved.
