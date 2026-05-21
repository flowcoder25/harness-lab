#!/usr/bin/env bash
# Claude Code 응답 종료 시 호출되는 Stop 훅
# 사용: scripts/setup-tmux.sh가 ~/.claude/settings.json에 자동 등록

# === 학습자가 채울 부분 (1줄) ===
# 마커 파일 경로 — 다음 중 하나 선택 또는 본인 환경 맞춤:
#
# 1. tmux 세션명 기반 (권장):
MARKER_PATH=".harness/$(tmux display-message -p '#S' 2>/dev/null || echo 'unknown').done"
#
# 2. 또는 고정 경로:
# MARKER_PATH=".harness/last-response.done"
#
# === 학습자가 채울 부분 끝 ===

# 마커 파일 생성 (디렉토리 없으면 만듦)
mkdir -p "$(dirname "$MARKER_PATH")"
touch "$MARKER_PATH"
