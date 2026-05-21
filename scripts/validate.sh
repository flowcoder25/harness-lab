#!/usr/bin/env bash
set -euo pipefail

CHANGED=$(git diff --cached --name-only)
WARN=0

if echo "$CHANGED" | grep -qE '^(requirements\.md|app/README\.md)$'; then
  echo "❌ [BLOCKED] 학습 베이스 수정 금지 (가드레일 #1)"
  exit 1
fi

if echo "$CHANGED" | xargs -r grep -l "TODO\|FIXME" 2>/dev/null; then
  echo "❌ [BLOCKED] TODO/FIXME 토큰 발견 (가드레일 #2)"
  exit 1
fi

NEW_EXPORTS=$(echo "$CHANGED" | grep '^app/src/' | xargs -r grep -h '^export function' 2>/dev/null | wc -l)
NEW_TESTS=$(echo "$CHANGED" | grep '\.test\.' | wc -l)
if [ "$NEW_EXPORTS" -gt 0 ] && [ "$NEW_TESTS" -eq 0 ]; then
  echo "⚠️  [WARN] 새 export 함수에 테스트 없음 (가드레일 #3)"
  WARN=1
fi

FILE_COUNT=$(echo "$CHANGED" | wc -l | tr -d ' ')
if [ "$FILE_COUNT" -gt 10 ]; then
  echo "⚠️  [WARN] $FILE_COUNT 파일 변경 — scope creep 검토 (가드레일 #4)"
  WARN=1
fi

if echo "$CHANGED" | grep -qE '^(\.env|credentials\.json|.*\.pem)$'; then
  echo "❌ [BLOCKED] 시크릿 파일 변경 차단 (가드레일 #5)"
  exit 1
fi

if [ "$WARN" -gt 0 ]; then
  mkdir -p .harness
  echo "[$(date +%FT%T)] WARN — $CHANGED" >> .harness/guardrails-log.md
fi

echo "✅ guardrails 5규칙 통과"
