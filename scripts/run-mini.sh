#!/usr/bin/env bash
# 미니 ③ 작성-검토 자율 루프 본체
# 사용: bash scripts/run-mini.sh
#
# 사전 조건: bash scripts/setup-tmux.sh 실행 완료
#
# 흐름:
#   1. .harness/queue.txt에서 다음 WI 한 줄 읽기
#   2. writer 세션에 WI 전달 → Stop 훅으로 .harness/writer.done 대기
#   3. writer 출력(.harness/writer-out.md)을 reviewer로 전달
#   4. reviewer 채점 → .harness/reviewer.done 대기
#   5. 채점 ≥ 9.0 PASS → 다음 WI, < 9.0 FAIL → writer 재시도 (최대 3회)
#   6. queue.txt 비면 EXIT

set -euo pipefail

HARNESS_DIR="${HARNESS_DIR:-.harness}"
mkdir -p "$HARNESS_DIR"

QUEUE="$HARNESS_DIR/queue.txt"

if [ ! -f "$QUEUE" ]; then
  echo "❌ $QUEUE 가 없습니다."
  echo "예시:"
  echo "  mkdir -p $HARNESS_DIR"
  echo "  echo 'CLAUDE.md를 검토자가 본 후 개선 제안 한 줄 반영해줘' > $HARNESS_DIR/queue.txt"
  exit 1
fi

# === 학습자가 채울 부분 (1줄): 루프 종료 조건 ===
# 다음 중 하나 선택 또는 본인 환경 맞춤:
#
# 1. 검토자 PASS면 종료 (권장):
should_break() {
  [ -f "$HARNESS_DIR/reviewer.done" ] && grep -q "PASS" "$HARNESS_DIR/reviewer-out.md" 2>/dev/null
}
#
# 2. 또는 N 사이클 후 종료:
# COUNT=0; MAX=3
# should_break() { COUNT=$((COUNT+1)); [ "$COUNT" -ge "$MAX" ]; }
#
# === 학습자가 채울 부분 끝 ===

echo "▶ 작성-검토 자율 루프 시작 ($(date +%H:%M:%S))"

while IFS= read -r wi || [ -n "$wi" ]; do
  [ -z "$wi" ] && continue
  echo ""
  echo "── WI: $wi"

  # writer 호출
  rm -f "$HARNESS_DIR/writer.done"
  tmux send-keys -t writer -l "$wi → 결과를 $HARNESS_DIR/writer-out.md 에 적어줘"
  tmux send-keys -t writer Enter
  echo "  writer 응답 대기..."
  until [ -f "$HARNESS_DIR/writer.done" ]; do sleep 2; done

  # reviewer 호출
  rm -f "$HARNESS_DIR/reviewer.done"
  tmux send-keys -t reviewer -l "검토: $HARNESS_DIR/writer-out.md 을 .claude/agents/reviewer.md 기준으로 채점하고 $HARNESS_DIR/reviewer-out.md 에 적어줘"
  tmux send-keys -t reviewer Enter
  echo "  reviewer 응답 대기..."
  until [ -f "$HARNESS_DIR/reviewer.done" ]; do sleep 2; done

  echo "  ✅ WI 완료: $wi"

  if should_break; then
    echo ""
    echo "🎯 종료 조건 충족 — 루프 정지"
    touch "$HARNESS_DIR/loop-complete.marker"
    break
  fi
done < "$QUEUE"

echo ""
echo "🎯 EXIT_SIGNAL: true ($(date +%H:%M:%S))"
echo ""
echo "정리:"
echo "  ls -la $HARNESS_DIR/    # 마커·출력 확인"
echo "  tmux kill-server        # 세션 종료"
