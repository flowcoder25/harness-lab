# harness-lab

> 강의 5 **미니 실습 ①~④의 fallback 학습 레포.**
> 활성 레포 없는 학습자가 클론해서 미니 실습 동일 흐름으로 따라올 수 있도록 만든 공개 베이스.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 1. 이 레포는 뭔가요?

강의 5(하네스 엔지니어링) 본편의 미니 실습 ①~④는 **본인 활성 레포 적용**이 기본입니다. 그런데 다음 학습자군은 적용 대상이 없습니다:

- 주니어·취준생 (개인 활성 프로젝트 미보유)
- 회사 레포에 직접 적용 부담을 가진 학습자
- 강사 시연 결과와 비교할 레퍼런스가 필요한 학습자

→ **이 레포를 클론하면 미니 ①~④ 동일 흐름으로 따라올 수 있습니다.**

---

## 2. 언제 클론하나?

```
활성 레포가 있으면 → 본인 레포에 미니 적용 (기본)
              없으면 → 이 레포 클론 (fallback)
```

---

## 3. 사전 요구사항

| # | 요구사항 | 확인 명령 | 설치 |
|:-:|---------|---------|------|
| 1 | **Claude Code CLI** 최신 | `claude --version` | https://docs.claude.com/claude-code |
| 2 | **Node.js 20+** (LTS) | `node --version` | https://nodejs.org/ |
| 3 | **tmux** (미니 ③) | `tmux -V` | `brew install tmux` / `apt install tmux` |
| 4 | **jq** (미니 ③ settings.json 패치) | `jq --version` | `brew install jq` / `apt install jq` |
| 5 | **Codex 플러그인** (미니 ②) | `/codex:setup` (Claude Code 안) | `/plugin marketplace add openai/codex-plugin-cc && /plugin install codex@openai-codex` |
| 6 | **ChatGPT 계정** (미니 ②) | OAuth 로그인 화면 도달 | Free tier 가능 (5h당 10msg), Plus 권장 |

한 번에 검증: `bash scripts/check-prereqs.sh`

---

## 4. 첫 명령 3줄

```bash
git clone https://github.com/flowcoder25/harness-lab
cd harness-lab/app && npm install && npm run dev
# → http://localhost:3000/health 가 {"status":"ok"} 반환하면 OK
```

(전체 사전 요구사항 검증: `bash scripts/check-prereqs.sh`)

---

## 5. 미니 실습 가이드

| 미니 | 가이드 | Part |
|:-:|------|:-:|
| ① 하네스 첫 뼈대 | [`docs/mini-1-guide.md`](docs/mini-1-guide.md) | Part 1 |
| ② 검토자 회로 | [`docs/mini-2-guide.md`](docs/mini-2-guide.md) | Part 2 |
| ③ 작성-검토 루프 | [`docs/mini-3-guide.md`](docs/mini-3-guide.md) | Part 3 |
| ④ 가드레일 차단 | [`docs/mini-4-guide.md`](docs/mini-4-guide.md) | Part 4 |
| → Part 5 본편 진입 | [`docs/part5-entry.md`](docs/part5-entry.md) | Part 5 |

---

## 6. 체크포인트 태그 사용법

학습자가 단계별 정답 상태를 참조할 수 있도록 **태그**를 제공합니다.

| 태그 | 상태 |
|------|------|
| `v0-start` | main과 동일 (미니 ① 시작 직전) |
| `mini-1-done` | 미니 ① 완료 (CLAUDE.md + settings.json + hooks/ 골격 추가) |
| `mini-2-done` | 미니 ② 완료 (Codex 플러그인 + reviewer.md 추가) |
| `mini-3-done` | 미니 ③ 완료 (tmux 셋업 적용 + run-mini.sh 추가) |
| `mini-4-done` | 미니 ④ 완료 (guardrails.md + validate.sh + pre-commit 추가) |

활용:

```bash
# 건너뛰기 — 미니 ②부터 시작
git checkout mini-1-done

# 비교 — 본인 결과가 안 돌면
git diff mini-3-done

# 재시작
git checkout v0-start
```

> **브랜치 X, 태그 ○.** 브랜치는 학습자 본인 작업용으로 비워둠.

---

## 7. 자주 막히는 지점

→ [`docs/troubleshooting.md`](docs/troubleshooting.md)

---

## 8. 강의 본편

- 인프런 강의 5: [TBA — 출시 후 링크]
- 강사: FlowCoder
- 라이선스: MIT (자유 사용, 상업 사용 가능)

---

## 9. 기여

이슈·PR 환영. → [`CONTRIBUTING.md`](CONTRIBUTING.md)

---

## ⚠️ 학습용 결함이 의도적으로 심어져 있습니다

`app/`의 task CRUD API에는 **6개 의도적 결함**이 있습니다 (미니 ②에서 검토자가 잡을 대상). **이 코드를 그대로 프로덕션에 쓰면 안 됩니다.** 결함 목록은 [`app/README.md`](app/README.md)에 명시.
