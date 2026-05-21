#!/usr/bin/env bash
# 사전 요구사항 5종 일괄 검증
# 사용: bash scripts/check-prereqs.sh

set -uo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m'

PASS=0
FAIL=0
WARN=0

check() {
  local name="$1"
  local cmd="$2"
  local hint="$3"
  if eval "$cmd" >/dev/null 2>&1; then
    echo -e "${GREEN}✅${NC} $name"
    PASS=$((PASS+1))
  else
    echo -e "${RED}❌${NC} $name — $hint"
    FAIL=$((FAIL+1))
  fi
}

check_warn() {
  local name="$1"
  local cmd="$2"
  local hint="$3"
  if eval "$cmd" >/dev/null 2>&1; then
    echo -e "${GREEN}✅${NC} $name"
    PASS=$((PASS+1))
  else
    echo -e "${YELLOW}⚠️${NC}  $name (선택) — $hint"
    WARN=$((WARN+1))
  fi
}

echo "==== 강의 5 미니 실습 사전 요구사항 ===="
echo ""

check "Claude Code CLI" "claude --version" "https://docs.claude.com/claude-code"
check "Node.js 20+" "node --version | grep -E 'v(2[0-9]|[3-9][0-9])'" "https://nodejs.org/ (LTS 20+)"
check "tmux (미니 ③)" "tmux -V" "macOS: brew install tmux / Linux: apt install tmux"
check "jq (미니 ③ settings.json 패치)" "jq --version" "macOS: brew install jq / Linux: apt install jq"
check_warn "git" "git --version" "https://git-scm.com/"
check_warn "curl" "curl --version" "(대부분 기본 설치됨)"

echo ""
echo "==== 결과 ===="
echo -e "통과: ${GREEN}$PASS${NC} / 필수 실패: ${RED}$FAIL${NC} / 선택 미설치: ${YELLOW}$WARN${NC}"
echo ""

if [ "$FAIL" -gt 0 ]; then
  echo -e "${RED}필수 항목이 미설치입니다.${NC} 위 hint 참고하여 설치 후 재실행."
  echo ""
  echo "추가: Codex 플러그인 (미니 ②) — Claude Code 안에서 다음 명령:"
  echo "  /plugin marketplace add openai/codex-plugin-cc"
  echo "  /plugin install codex@openai-codex"
  echo "  /reload-plugins"
  echo "  /codex:setup"
  exit 1
fi

echo -e "${GREEN}모든 필수 항목 통과.${NC} 미니 ①부터 시작 가능:"
echo "  docs/mini-1-guide.md"
echo ""
echo "Codex 플러그인은 미니 ② 시작 직전에 Claude Code 안에서 별도 설치:"
echo "  /plugin marketplace add openai/codex-plugin-cc"
echo "  /plugin install codex@openai-codex && /reload-plugins && /codex:setup"
