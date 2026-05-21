# 미니 ③ — 작성-검토 루프 직접 돌리기 (harness-lab 적용판)

**소요:** 약 15분
**위치:** 강의 5 Part 3 본편(4강) 끝
**입력:** 미니 ②의 `.claude/agents/reviewer.md`
**다음:** 미니 ④ 가드레일 차단

---

## 1. 목표

- tmux 두 세션 (`writer` / `reviewer`) 동시 가동
- Stop 훅 + 파일 마커로 두 세션 자동 통신
- **검토자가 루프 안에서 자동 호출**되는 한 사이클 완료

---

## 2. 사전 조건

- [ ] 미니 ② 완료 (`.claude/agents/reviewer.md` 존재)
- [ ] `tmux -V` + `jq --version` 정상

---

## 3. 단계 — **2줄만 학습자가 채움**

본 미니는 강사 사전 제공 스크립트로 난이도 완화. 학습자가 작성해야 할 코드는 **단 2줄**:

### 3.1 자동 셋업

```bash
bash scripts/setup-tmux.sh
```

→ tmux 세션 2개 (`writer` / `reviewer`) 자동 생성 + `~/.claude/settings.json`에 Stop 훅 자동 등록 (jq 사용).

### 3.2 학습자가 채울 부분 (1) — `scripts/stop-hook-template.sh` 마커 경로

파일 상단 주석의 두 옵션 중 선택:

```bash
# 1. tmux 세션명 기반 (권장, 기본값):
MARKER_PATH=".harness/$(tmux display-message -p '#S' 2>/dev/null || echo 'unknown').done"

# 2. 또는 고정 경로:
# MARKER_PATH=".harness/last-response.done"
```

→ 보통 기본값 그대로 사용.

### 3.3 학습자가 채울 부분 (2) — `scripts/run-mini.sh` 종료 조건

파일 안의 `should_break()` 함수 — 두 옵션 중 선택:

```bash
# 1. 검토자 PASS면 종료 (권장, 기본값)
should_break() {
  [ -f "$HARNESS_DIR/reviewer.done" ] && grep -q "PASS" "$HARNESS_DIR/reviewer-out.md" 2>/dev/null
}

# 2. 또는 N 사이클 후 종료
# COUNT=0; MAX=3
# should_break() { COUNT=$((COUNT+1)); [ "$COUNT" -ge "$MAX" ]; }
```

### 3.4 큐 파일 + 실행

```bash
mkdir -p .harness
echo 'CLAUDE.md를 검토자가 본 후 개선 제안 한 줄 반영해줘' > .harness/queue.txt

bash scripts/run-mini.sh
```

---

## 4. ✅ 성공 확인

```bash
ls -la .harness/
```

다음 마커들이 보이면 통과:

- `.harness/writer.done`
- `.harness/reviewer.done`
- `.harness/loop-complete.marker`
- `.harness/writer-out.md` (writer 출력)
- `.harness/reviewer-out.md` (reviewer 채점)

```bash
tmux ls   # 세션 상태 (학습 끝나면 tmux kill-server)
```

---

## 5. 정답 비교

```bash
git diff mini-3-done
```

---

## 6. 막힐 때

→ [`troubleshooting.md`](troubleshooting.md) `TS-020`~`TS-025` 참조.

특히 자주 막히는 지점:
- Stop 훅 호출 안 됨 → `setup-tmux.sh` 재실행 (jq 자동 patch)
- 마커 파일 안 만들어짐 → `stop-hook-template.sh` MARKER_PATH 확인
- Enter swallowed → `setup-tmux.sh`가 2단계 분리(`-l` + Enter)로 송신

---

## 7. 다음 미니

→ [`mini-4-guide.md`](mini-4-guide.md) — 루프 출력에 차단 회로 달기
