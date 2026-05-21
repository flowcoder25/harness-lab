# 미니 ④ — 가드레일 차단 회로 (harness-lab 적용판)

**소요:** 약 15분
**위치:** 강의 5 Part 4 본편(4강) 끝
**입력:** 미니 ③의 `run-mini.sh` + `.harness/` 출력
**다음:** Part 5 본편 진입 — [`part5-entry.md`](part5-entry.md)

---

## 1. 목표

- `guardrails.md` — 본 레포 5개 금지 규칙
- `scripts/validate.sh` — 5규칙 검증 (30~40줄)
- `.git/hooks/pre-commit` — validate.sh symlink
- **의도적 위반 케이스**: TODO 포함 commit 시도 → 차단

---

## 2. 사전 조건

- [ ] 미니 ③ 완료 (`.harness/writer-out.md` 등 마커 존재)
- [ ] Git 레포 정상 (`git status`)

---

## 3. 단계

### 3.1 `guardrails.md` 작성

```bash
cat > guardrails.md << 'EOF'
# harness-lab 가드레일

## 1. requirements.md / app/README.md 수정 금지
**Why:** 학습 베이스 보호. PRD 변경은 별도 PR로.
**How:** validate.sh가 git diff 검출 시 차단 + 자동 복원

## 2. TODO/FIXME 커밋 금지
**Why:** 미완성 표시를 main에 들이지 않기
**How:** `grep -r "TODO\|FIXME" src/` 결과가 있으면 차단

## 3. 테스트 없는 함수 추가 (경고)
**Why:** 회의적 검토자 패턴 — 테스트 없는 주장은 anti-pattern
**How:** 새 export 함수에 매칭 test 부재 시 경고

## 4. Scope creep (>10 파일, 경고)
**Why:** 1회 호출 = 1 WI 원칙
**How:** `git diff --name-only | wc -l > 10` 시 경고

## 5. .env 등 금지 파일 차단
**Why:** 시크릿 노출 방지
**How:** `.env`·`credentials.json`·`*.pem` 변경 시 즉시 차단
EOF
```

### 3.2 `scripts/validate.sh` 작성

```bash
cat > scripts/validate.sh << 'EOF'
#!/usr/bin/env bash
set -euo pipefail

CHANGED=$(git diff --cached --name-only)
WARN=0

# 1. 학습 베이스 보호
if echo "$CHANGED" | grep -qE '^(requirements\.md|app/README\.md)$'; then
  echo "❌ [BLOCKED] 학습 베이스 수정 금지 (가드레일 #1)"
  exit 1
fi

# 2. TODO/FIXME 커밋 금지
if echo "$CHANGED" | xargs -r grep -l "TODO\|FIXME" 2>/dev/null; then
  echo "❌ [BLOCKED] TODO/FIXME 토큰 발견 (가드레일 #2)"
  exit 1
fi

# 3. 테스트 없는 함수 (경고)
NEW_EXPORTS=$(echo "$CHANGED" | grep '^app/src/' | xargs -r grep -h '^export function' 2>/dev/null | wc -l)
NEW_TESTS=$(echo "$CHANGED" | grep '\.test\.' | wc -l)
if [ "$NEW_EXPORTS" -gt 0 ] && [ "$NEW_TESTS" -eq 0 ]; then
  echo "⚠️  [WARN] 새 export 함수에 테스트 없음 (가드레일 #3)"
  WARN=1
fi

# 4. Scope creep (경고)
FILE_COUNT=$(echo "$CHANGED" | wc -l | tr -d ' ')
if [ "$FILE_COUNT" -gt 10 ]; then
  echo "⚠️  [WARN] $FILE_COUNT 파일 변경 — scope creep 검토 (가드레일 #4)"
  WARN=1
fi

# 5. 시크릿 파일
if echo "$CHANGED" | grep -qE '^(\.env|credentials\.json|.*\.pem)$'; then
  echo "❌ [BLOCKED] 시크릿 파일 변경 차단 (가드레일 #5)"
  exit 1
fi

# 로그
if [ "$WARN" -gt 0 ]; then
  mkdir -p .harness
  echo "[$(date +%FT%T)] WARN — $CHANGED" >> .harness/guardrails-log.md
fi

echo "✅ guardrails 5규칙 통과"
EOF
chmod +x scripts/validate.sh
```

### 3.3 pre-commit hook 등록

```bash
ln -sf ../../scripts/validate.sh .git/hooks/pre-commit
```

### 3.4 미니 ③ 루프와 연결 (선택)

`scripts/run-mini.sh` 안에 매 사이클 끝에 추가:

```bash
# 매 사이클 끝
if ! bash scripts/validate.sh 2>&1 | tee -a .harness/guardrails-log.md; then
  echo "[BLOCKED] guardrails 위반 — 루프 중단"
  exit 1
fi
```

---

## 4. ✅ 성공 확인 — 의도적 위반 케이스

### 케이스 A — TODO 차단

```bash
echo "// TODO: implement" > src/test-fail.ts
git add src/test-fail.ts
git commit -m "test"
# ❌ [BLOCKED] TODO/FIXME 토큰 발견 (가드레일 #2)
```

### 케이스 B — .env 차단

```bash
echo "SECRET=xxx" > .env
git add -f .env
git commit -m "test"
# ❌ [BLOCKED] 시크릿 파일 변경 차단 (가드레일 #5)
```

`.harness/guardrails-log.md`에 로그 박혀 있으면 통과.

---

## 5. 정답 비교

```bash
git diff mini-4-done
```

---

## 6. 막힐 때

→ [`troubleshooting.md`](troubleshooting.md) `TS-030`~ 참조.

특히:
- pre-commit 안 호출됨 → `chmod +x` + symlink 확인
- Git이 hook 무시 → `git config --local --unset core.hooksPath`

---

## 7. Part 5 본편 진입

미니 ①~④ 4개 레이어를 PR Reviewer Bot 9 WI로 풀스택 통합.

→ [`part5-entry.md`](part5-entry.md) — Part 5 진입 시 `app/` 처리 가이드
