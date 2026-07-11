#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

make_dirty() {
  python3 - "$1" <<'PY'
import json
import sys

path = sys.argv[1]
data = {
    'cells': [
        {'cell_type': 'markdown', 'metadata': {}, 'source': ['# Demo']},
        {
            'cell_type': 'code',
            'execution_count': 4,
            'metadata': {'widgets': {'state': {}}},
            'outputs': [{'output_type': 'stream', 'text': ['hi']}],
            'source': ['print(42)'],
        },
    ],
    'metadata': {},
    'nbformat': 4,
    'nbformat_minor': 5,
}
with open(path, 'w', encoding='utf-8') as handle:
    json.dump(data, handle)
PY
}

fail() {
  printf 'not ok - %s\n' "$1" >&2
  exit 1
}

ok() {
  printf 'ok - %s\n' "$1"
}

make_dirty "$TMP/dirty.ipynb"
if "$ROOT/bin/nb-clean" --check "$TMP/dirty.ipynb" >/dev/null 2>&1; then
  fail 'dirty notebook should fail --check'
fi
ok 'dirty notebook fails --check'

"$ROOT/bin/nb-clean" --write --quiet "$TMP/dirty.ipynb"
"$ROOT/bin/nb-clean" --check --quiet "$TMP/dirty.ipynb"
ok 'cleaned notebook passes --check'

python3 - "$TMP/dirty.ipynb" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, encoding='utf-8') as handle:
    data = json.load(handle)
cell = data['cells'][1]
assert 'outputs' not in cell, cell
assert 'execution_count' not in cell, cell
assert 'widgets' not in cell.get('metadata', {}), cell
assert cell['source'] == ['print(42)'], cell
PY
ok 'outputs and execution counts removed'

if "$ROOT/bin/nb-clean" "$TMP/missing.ipynb" >/dev/null 2>&1; then
  fail 'missing path should be an error'
fi
ok 'missing path is rejected'

printf 'all tests passed\n'
