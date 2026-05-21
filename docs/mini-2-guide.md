# 미니 ② — 검토자 회로 연결 (harness-lab 적용판)

**소요:** 약 15분
**위치:** 강의 5 Part 2 본편(5강) 끝
**입력:** 미니 ①의 `CLAUDE.md` (+ `app/` 검토 대상)
**다음:** 미니 ③ 작성-검토 루프

---

## 1. 목표

- Codex 플러그인 설치 완료 (`/codex:review` 호출 가능)
- `.claude/agents/reviewer.md` — 회의적 검토자 정의
- **미니 ① CLAUDE.md 자체 검토받기** + **`app/`의 의도적 결함 6종 검출**

---

## 2. 사전 조건

- [ ] 미니 ① 완료 (`git diff mini-1-done` 으로 정답 비교)
- [ ] ChatGPT 계정 (Free 또는 Plus)

---

## 3. 단계

### 3.1 Codex 플러그인 4줄 설치

Claude Code 안에서:

```
/plugin marketplace add openai/codex-plugin-cc
/plugin install codex@openai-codex
/reload-plugins
/codex:setup
```

`/codex:setup` 이 OAuth 인증 흐름을 띄움 → ChatGPT 계정 로그인.

### 3.2 검토자 에이전트 정의

```bash
mkdir -p .claude/agents
cat > .claude/agents/reviewer.md << 'EOF'
# 검토자 — 회의적 채점자

## 역할
다른 벤더(OpenAI Codex) 기반 회의적 검토자. 작성자(Claude) 결과물을 평가.

## 채점 기준 (0-10)
- Functionality: 명세 요건 충족도
- Code Quality: 가독성·구조·네이밍·중복
- Test Coverage: 테스트 의미·커버리지
- Anti-pattern: TODO/FIXME·빈 함수·하드코딩·테스트 없는 주장 → 발견 즉시 FAIL

## 통과 기준
- 9.0+ 통과, 미만은 NEEDS_REVISION
- Anti-pattern 1건이라도 발견 시 즉시 FAIL
EOF
```

### 3.3 본인 CLAUDE.md 검토받기

```
/codex:review CLAUDE.md
```

→ Codex가 CLAUDE.md를 읽고 N건 이상의 코멘트.

### 3.4 `app/` 결함 6종 검출

```
/codex:review app/
```

→ 다음 6종이 코멘트로 나와야 함:

1. 입력 검증 없음 (`src/routes/tasks.ts` POST)
2. 인증 없음 (전체)
3. DELETE 비멱등 (없는 id에도 200)
4. 전역 에러 처리 없음 (`src/index.ts`)
5. TODO 코멘트 (`src/routes/tasks.ts`)
6. 하드코딩 (`src/lib/db.ts`)

`app/README.md` 의 "의도적 결함 6종" 표와 대조하면서 몇 개가 검출됐는지 확인.

---

## 4. ✅ 성공 확인

- `/codex:review CLAUDE.md` → **N건 이상의 코멘트**
- `/codex:review app/` → **N≥5건** 검출 (의도적 결함 6종 중)

---

## 5. 정답 비교

```bash
git diff mini-2-done
```

---

## 6. 막힐 때

→ [`troubleshooting.md`](troubleshooting.md) `TS-010`~`TS-015` 참조.

특히 자주 막히는 지점:
- Codex 플러그인 OAuth 실패 → 5h Free 한도 / Plus 권장
- `/codex:review` unknown → `/reload-plugins` 누락

---

## 7. 다음 미니

→ [`mini-3-guide.md`](mini-3-guide.md) — 검토자를 자율 루프에 넣기
