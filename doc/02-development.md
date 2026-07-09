# Development

Navigation: [Previous: Usage](01-usage.md) | [README](README.md)

This module intentionally has no Composer, Node, Python, or framework dependency. It should stay useful as a portable process-runtime smoke test.

Run the local smoke test with:

```bash
tests/runtime-smoke.sh
```

Build the production zip from the meta workspace root:

```bash
./tools/dev2prod.sh process-runtime-demo-module
```

The production package is expected to include `manifest.json`, `bin/runtime.sh`, and documentation, while excluding local runtime logs under `var/`.

Navigation: [Previous: Usage](01-usage.md) | [README](README.md)
