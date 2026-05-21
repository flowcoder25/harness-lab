# Part 5 본편 진입 — `app/` 처리 가이드

> 강의 5 미니 ①~④을 마친 학습자가 Part 5 본편(PR Reviewer Bot)으로 진입할 때 `app/`(task CRUD)을 어떻게 다룰지 안내.

---

## 1. 왜 문제인가

- **`app/`** = 미니 ①~④의 학습 베이스 (task CRUD + 의도적 결함 6종)
- **Part 5 본편 = PR Reviewer Bot** (GitHub Webhook + Octokit + SQLite + React 대시보드)
- **도메인이 다름** — task CRUD ↔ PR 리뷰 자동화

같은 디렉토리에 두 도메인 코드를 섞으면 학습자가 혼란.

---

## 2. 세 가지 선택지

### 옵션 A — 신규 디렉토리 (권장 ⭐)

루트에 `harness-kit/` 신설. `app/`는 손대지 않음.

```bash
mkdir harness-kit
cd harness-kit
# WI-001부터 시작 — PR Reviewer Bot PRD 보고 Express+TS+SQLite 스캐폴딩
```

장점:
- `app/`이 미니 학습 증거로 보존됨 (필요 시 다시 확인 가능)
- 두 도메인이 시각적으로 분리
- `git diff mini-N-done`으로 미니 결과물 비교 계속 가능

### 옵션 B — `app/` 재사용

`app/` 자체를 비우고 PR Reviewer Bot 스택으로 교체.

```bash
cd app
rm -rf src/ tests/ data/   # 미니 학습 베이스 제거
# WI-001부터 다시 — PR Reviewer Bot으로
```

장점: 디렉토리 하나로 단순화
단점: 사실상 신규 디렉토리와 같음 (스택이 완전 바뀜) + 미니 결과물 손실

### 옵션 C — 같은 디렉토리에 덮어쓰기 (비권장 ❌)

`app/`에 task CRUD + PR Reviewer Bot을 같이 둠. **권장하지 않습니다.**

이유:
- 두 도메인 코드가 섞여 학습자 혼란
- 의도적 결함 6종을 강의 본편에서 다루지 못함
- PRD ↔ 실제 코드 매핑 불명확

---

## 3. 권장 선택 — A (신규 디렉토리)

### 3.1 진입 명령

```bash
# 미니 ①~④ 결과물 보존 (CLAUDE.md, .claude/, scripts/, guardrails.md 등)
# 새 디렉토리에서 시작
mkdir harness-kit
cd harness-kit

# Part 5 본편 9 WI 자율 실행
# (강사 자료의 PR-Reviewer-Bot_PRD.md 참조)
```

### 3.2 미니 ①~④ 산출물 재사용

다음은 그대로 활용:

| 미니 산출물 | Part 5 진입 시 위치 |
|------------|------------------|
| `CLAUDE.md` (루트) | 그대로 — `harness-kit/`도 적용 |
| `.claude/settings.json` (루트) | 그대로 |
| `.claude/agents/reviewer.md` (미니 ②) | **5-20에서 `evaluator.md`로 확장** |
| `scripts/setup-tmux.sh` + `run-mini.sh` (미니 ③) | **5-22에서 `run.sh` 풀버전으로 확장** |
| `guardrails.md` + `scripts/validate.sh` + pre-commit (미니 ④) | **5-21에서 5+1중 검증으로 확장** |

→ Part 5는 **새로 짓는 게 아니라 직전 4개 미니를 풀스택으로 확장**합니다.

### 3.3 디렉토리 구조 (Part 5 진입 후)

```
harness-lab/
├── app/                      ← 미니 학습 베이스 (그대로 보존)
├── harness-kit/              ← Part 5 본편 — PR Reviewer Bot
│   ├── package.json
│   ├── src/
│   │   ├── routes/webhook.ts
│   │   ├── agents/generator.ts
│   │   ├── agents/evaluator.ts
│   │   └── ...
│   ├── frontend/             ← Vite + React 대시보드
│   ├── .env.example
│   └── README.md
├── CLAUDE.md                 ← 미니 ① 그대로
├── .claude/agents/
│   ├── reviewer.md           ← 미니 ② (참조용)
│   └── evaluator.md          ← Part 5 5-20에서 확장
├── scripts/                  ← 미니 ③·④ + Part 5 확장
│   ├── setup-tmux.sh
│   ├── run-mini.sh           ← 미니 ③ (그대로)
│   ├── run.sh                ← Part 5 5-22 풀버전
│   ├── stop-hook-template.sh
│   └── validate.sh
├── guardrails.md             ← 미니 ④ + Part 5 5-21에서 확장
└── docs/
    └── part5-entry.md        ← 본 문서
```

---

## 4. 옵션 B를 선택하는 경우

`app/` 재사용 결정 시:

```bash
cd app

# 1. 미니 학습 베이스 백업 (선택)
git checkout -b backup/app-mini-base
git commit -am "backup: app/ as mini learning base"

# 2. app/ 비우기
git checkout main
rm -rf src/ tests/ data/
git add -A
git commit -m "chore: app/ reset for Part 5"

# 3. Part 5 본편 시작
# WI-001 — Express+TS+SQLite 스캐폴딩
```

---

## 5. 9 WI 분해 (PR Reviewer Bot — 강사 PRD 참조)

| WI | 영역 | 시간 |
|----|------|------|
| WI-001 | 프로젝트 초기 세팅 (Express+TS+SQLite) | ~30분 |
| WI-002 | GitHub Webhook 수신 + 서명 검증 | ~30분 |
| WI-003 | PR diff 추출 (Octokit) | ~40분 |
| WI-004 | 작성자/검토자 호출 — Anthropic SDK + 채점 4축 | ~50분 |
| WI-005 | PR 코멘트 게시 | ~30분 |
| WI-006 | DB 스키마 + 점수 이력 | ~30분 |
| WI-007 | Vite/React 대시보드 | ~40분 |
| WI-008 | 통계 (anti-pattern 빈도) | ~30분 |
| WI-009 | 통합 테스트 + .env.example + README | ~40분 |

**총 자율 실행: 약 5시간**

채점 4축 (코드 리뷰 봇 도메인):
- Functionality / Code Quality / Test Coverage / Anti-pattern

---

## 6. 참고

- 강의 5 Part 5 슬라이드 SLIDE 4 (9 WI 분해)
- `PR-Reviewer-Bot_PRD.md` (강사 사전 제공 PRD)
- `docs/mini-4-guide.md` (미니 ④에서 만든 가드레일이 Part 5 5-21에서 어떻게 확장되는지)

질문은 `.github/ISSUE_TEMPLATE/question.md` 또는 인프런 강의 5 Q&A로.
