# Plan — KIT-003

## Non-goals / Restrictions

| Item | Rule |
|---|---|
| Business rules | Không thay đổi |
| Flow routing | Chỉ sửa khi dangling; giữ semantics |
| Git | Không commit/push |

## Task Matrix

| ID | Component | Covers | Status | Verification |
|---|---|---|---|---|
| T1 | `templates/skill-template.md`, `rules/_global/skill-contract.mdc` | AC2/AC3 | DONE | PowerShell contract scan |
| T2 | 6 legacy skills | AC1 | DONE | Required headings + frontmatter scan |
| T3 | router/skill graph | AC4 | DONE | `bash scripts/validate-skill-graph.sh` khi môi trường cho phép |
| T4 | diff/quality | AC5 | DONE | `git diff --check` |

## Verification

```powershell
$required = @('# Purpose','# Inputs','# Steps','# Output','# Failure recovery','# Pressure scenarios')
Get-ChildItem skills -Recurse -Filter SKILL.md | ForEach-Object {
  $text = Get-Content $_.FullName -Raw
  foreach ($heading in $required) { if ($text -notmatch [regex]::Escape($heading)) { throw "$($_.FullName) missing $heading" } }
}
git diff --check
```
