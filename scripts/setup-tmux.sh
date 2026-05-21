#!/usr/bin/env bash
# 미니 ③ 작성-검토 루프 환경 자동 셋업
# - tmux 세션 두 개 (writer / reviewer)
# - ~/.claude/settings.json에 Stop 훅 자동 등록 (jq 사용)
#
# 사용: bash scripts/setup-tmux.sh

set -euo pipefail

if ! command -v tmux >/dev/null 2>&1; then
  echo "❌ tmux 미설치. bash scripts/check-prereqs.sh 참고."
  exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "❌ jq 미설치. bash scripts/check-prereqs.sh 참고."
  exit 1
fi

if ! command -v claude >/dev/null 2>&1; then
  echo "❌ claude CLI 미설치. https://docs.claude.com/claude-code"
  exit 1
fi

# 1. 기존 세션 정리 (있으면)
tmux kill-session -t writer 2>/dev/null || true
tmux kill-session -t reviewer 2>/dev/null || true

# 2. .harness 디렉토리
mkdir -p .harness

# 3. tmux 세션 두 개 띄우기
tmux new-session -d -s writer 'claude'
tmux new-session -d -s reviewer 'claude'
echo "✅ tmux 세션 2개 생성: writer / reviewer"

# 4. ~/.claude/settings.json Stop 훅 등록 (jq로 안전 병합)
SETTINGS=~/.claude/settings.json
mkdir -p ~/.claude

if [ ! -f "$SETTINGS" ]; then
  echo '{}' > "$SETTINGS"
fi

# 학습자가 stop-hook-template.sh에서 채울 MARKER_PATH 사용
HOOK_CMD="bash $(pwd)/scripts/stop-hook-template.sh"

# jq로 hooks.Stop에 명령 추가 (중복 방지)
TMP=$(mktemp)
jq --arg cmd "$HOOK_CMD" '
  .hooks.Stop = (.hooks.Stop // []) |
  if (.hooks.Stop | map(.command) | index($cmd)) then .
  else .hooks.Stop += [{"command": $cmd}]
  end
' "$SETTINGS" > "$TMP" && mv "$TMP" "$SETTINGS"

echo "✅ ~/.claude/settings.json에 Stop 훅 등록"
echo ""
echo "다음 단계:"
echo "  1. scripts/stop-hook-template.sh 안에서 MARKER_PATH 한 줄을 본인 환경에 맞게 채우기"
echo "  2. bash scripts/run-mini.sh 실행"
echo ""
echo "tmux 세션 확인: tmux ls"
echo "세션 진입: tmux attach -t writer (또는 reviewer)"
echo "세션 종료 (학습 끝): tmux kill-server"
