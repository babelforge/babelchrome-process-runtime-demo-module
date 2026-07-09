#!/bin/sh
set -eu

json_escape_stream() {
  awk 'BEGIN { ORS = "" } { gsub(/\\/, "\\\\"); gsub(/"/, "\\\""); gsub(/\t/, "\\t"); printf "%s%s", (NR > 1 ? "\\n" : ""), $0 }'
}

json_string() {
  printf '%s' "$1" | json_escape_stream
}

html_escape() {
  printf '%s' "$1" | sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g' \
    -e 's/"/\&quot;/g'
}

module_id="${BABELCHROME_MODULE_ID:-}"
module_name="${BABELCHROME_MODULE_NAME:-}"
module_version="${BABELCHROME_MODULE_VERSION:-}"
module_route="${BABELCHROME_MODULE_ROUTE:-}"
module_dir="${BABELCHROME_MODULE_DIR:-.}"
module_hook="${BABELCHROME_HOOK:-}"
source_url="${BABELCHROME_SOURCE_URL:-}"
file_types="${BABELCHROME_FILE_TYPES:-}"
action="${1:-${module_route:-index}}"

write_lifecycle_log() {
  mkdir -p "${module_dir}/var"
  printf '%s\t%s\t%s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "${module_hook:-unknown-hook}" "${module_route:-unknown-route}" >> "${module_dir}/var/lifecycle.log"
}

render_lifecycle() {
  write_lifecycle_log

  printf '{"statusCode":200,"contentType":"application/json; charset=utf-8","body":{"ok":true,"moduleId":"%s","route":"%s","hook":"%s","mode":"process-runtime:on-demand"}}' \
    "$(json_string "$module_id")" \
    "$(json_string "$module_route")" \
    "$(json_string "$module_hook")"
}

render_index() {
  escaped_module_name="$(html_escape "$module_name")"
  escaped_module_id="$(html_escape "$module_id")"
  escaped_module_version="$(html_escape "$module_version")"
  escaped_route="$(html_escape "$module_route")"
  escaped_source_url="$(html_escape "$source_url")"
  escaped_file_types="$(html_escape "$file_types")"

  body="$(cat <<HTML
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>${escaped_module_name}</title>
  <style>
    :root {
      color-scheme: light dark;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    }

    body {
      margin: 0;
      background: Canvas;
      color: CanvasText;
    }

    main {
      max-width: 760px;
      margin: 48px auto;
      padding: 0 24px;
    }

    h1 {
      margin: 0 0 12px;
      font-size: 30px;
      line-height: 1.2;
    }

    p {
      line-height: 1.55;
    }

    dl {
      display: grid;
      grid-template-columns: max-content 1fr;
      gap: 10px 16px;
      margin-top: 28px;
      padding: 18px;
      border: 1px solid color-mix(in srgb, CanvasText 18%, transparent);
      border-radius: 10px;
      background: color-mix(in srgb, CanvasText 5%, Canvas);
    }

    dt {
      font-weight: 700;
    }

    dd {
      margin: 0;
      overflow-wrap: anywhere;
    }
  </style>
</head>
<body>
  <main>
    <h1>${escaped_module_name}</h1>
    <p>This page was rendered by a non-PHP BabelChrome <code>process-runtime</code> module.</p>
    <dl>
      <dt>Module</dt>
      <dd>${escaped_module_id}</dd>
      <dt>Version</dt>
      <dd>${escaped_module_version}</dd>
      <dt>Route</dt>
      <dd>${escaped_route}</dd>
      <dt>Source URL</dt>
      <dd>${escaped_source_url}</dd>
      <dt>Advertised file types</dt>
      <dd>${escaped_file_types}</dd>
    </dl>
  </main>
</body>
</html>
HTML
)"

  printf '{"statusCode":200,"contentType":"text/html; charset=utf-8","body":"%s"}' "$(printf '%s' "$body" | json_escape_stream)"
}

case "$action" in
  lifecycle)
    render_lifecycle
    ;;
  *)
    render_index
    ;;
esac
