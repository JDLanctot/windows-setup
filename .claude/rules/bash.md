---
paths:
  - "**/*.sh"
  - "**/*.bash"
  - "**/.bashrc"
  - "**/.bash_profile"
---
Check the interpreter and caller. Keep POSIX sh portable. Use `set -euo pipefail`
in every Bash script. Quote expansions, forward `"$@"`, probe commands with
`command -v` and use traps for owned temporary files. Persistent links must
survive cleanup. Guard interactive work and check optional source paths.
Syntax-check with the declared interpreter and use ShellCheck and shfmt.
