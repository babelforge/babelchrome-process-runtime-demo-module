#!/bin/sh
set -eu

module_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

index_output="$(
  BABELCHROME_MODULE_ID="babelforge.process-runtime-demo" \
  BABELCHROME_MODULE_NAME="Process Runtime Demo" \
  BABELCHROME_MODULE_VERSION="1.0.0" \
  BABELCHROME_MODULE_ROUTE="index" \
  BABELCHROME_MODULE_DIR="${module_dir}" \
  BABELCHROME_SOURCE_URL="https://example.com/source" \
  BABELCHROME_FILE_TYPES="md,json" \
  /bin/sh "${module_dir}/bin/runtime.sh"
)"

printf '%s' "$index_output" | grep '"contentType":"text/html; charset=utf-8"' >/dev/null
printf '%s' "$index_output" | grep 'Process Runtime Demo' >/dev/null

lifecycle_output="$(
  BABELCHROME_MODULE_ID="babelforge.process-runtime-demo" \
  BABELCHROME_MODULE_NAME="Process Runtime Demo" \
  BABELCHROME_MODULE_VERSION="1.0.0" \
  BABELCHROME_MODULE_ROUTE="lifecycle" \
  BABELCHROME_MODULE_DIR="${module_dir}" \
  BABELCHROME_HOOK="app.did-start" \
  /bin/sh "${module_dir}/bin/runtime.sh" lifecycle
)"

printf '%s' "$lifecycle_output" | grep '"ok":true' >/dev/null
printf '%s' "$lifecycle_output" | grep '"hook":"app.did-start"' >/dev/null
test -f "${module_dir}/var/lifecycle.log"

rm -rf "${module_dir}/var"
printf 'Process runtime demo smoke test passed.\n'
