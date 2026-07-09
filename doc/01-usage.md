# Usage

Navigation: [README](README.md) | [Next: Development](02-development.md)

The module opens from:

```text
babelchrome://process-runtime-demo
```

Expected behavior:

- BabelChrome invokes `/bin/sh bin/runtime.sh` through the `process-runtime` handler.
- The script receives route context through environment variables and stdin.
- The script returns JSON stdout describing an HTML response.
- BabelChrome renders the returned HTML without a PHP front controller or local HTTP process.

The module also declares `app.did-start` and `app.will-quit`. Lifecycle dispatch invokes the `lifecycle` route and writes entries to the installed module's `var/lifecycle.log` file.

Navigation: [README](README.md) | [Next: Development](02-development.md)
