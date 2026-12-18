#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
fail=0
for f in "$ROOT/bin/grab" "$ROOT"/lib/*.sh "$ROOT"/tests/*.sh; do
  if bash -n "$f"; then printf 'PASS syntax: %s\n' "${f#"$ROOT"/}"; else printf 'FAIL syntax: %s\n' "${f#"$ROOT"/}"; fail=1; fi
done
for t in test_arguments.sh test_config.sh test_destinations.sh test_filenames.sh test_logging.sh test_downloads.sh test_discovery.sh test_package.sh; do
  if bash "$ROOT/tests/$t"; then printf 'PASS %s\n' "$t"; else printf 'FAIL %s\n' "$t"; fail=1; fi
done
if python "$ROOT/tests/test_urlinspect.py"; then
  printf 'PASS test_urlinspect.py\n'
else
  printf 'FAIL test_urlinspect.py\n'
  fail=1
fi
if python -c 'import ast, pathlib; ast.parse(pathlib.Path("'"$ROOT/bin/grabitui"'").read_text())'; then
  printf 'PASS syntax: bin/grabitui\n'
else
  printf 'FAIL syntax: bin/grabitui\n'
  fail=1
fi
if python "$ROOT/tests/test_grabitui_async.py" "$ROOT/bin/grabitui"; then
  printf '%s\\n' 'PASS test_grabitui_async.py'
else
  printf '%s\\n' 'FAIL test_grabitui_async.py'
  fail=1
fi
exit "$fail"
