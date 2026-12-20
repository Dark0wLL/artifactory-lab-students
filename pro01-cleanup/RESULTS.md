# PRO01 — Retention Cleanup

## Environment
Artifactory: http://localhost:8081
Repository: myapp-local

## Published versions
1.0.0
1.0.1
1.0.2
1.0.3
1.0.4

## Cleanup execution

Найдено версий: 5, оставляем последние 2
Удалено: 1.0.0
Удалено: 1.0.1
Удалено: 1.0.2

## Final verification

HTTP 200

Remaining versions:
- 1.0.3
- 1.0.4

## Result
PASSED
