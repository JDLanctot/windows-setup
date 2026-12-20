---
paths:
  - "**/*.ps1"
  - "**/*.psm1"
  - "**/*.psd1"
---
Check the required PowerShell version. Type each function parameter and declare
`[OutputType()]` on advanced functions. Use full cmdlet names, named parameters,
`$env:NAME`, `Join-Path` and literal paths for user files. Pass native arguments as
arrays and capture exit status immediately. Handle restart codes separately.

Mock package managers and isolate file changes. Cover failure, verification,
reruns and resume with Pester 5. Run `pwsh -NoProfile -File ./check.ps1` with
PSScriptAnalyzer 1.23.0. Review new diagnostics without expanding the baseline.
