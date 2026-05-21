# 트러블슈팅 — 자주 막히는 지점

> 미니 ①~④ + Part 5 진입 시 자주 마주치는 증상과 해결. 새 항목 발견 시 `CONTRIBUTING.md`에 추가 절차.

---

## 미니 ① (`TS-001`~`TS-009`)

### TS-001 — `claude` 실행 시 CLAUDE.md 로딩 안 됨

- **증상**: 시스템 메시지에 `Loaded: CLAUDE.md` 라인이 안 보임
- **원인**: 파일이 레포 루트가 아닌 하위 디렉토리에 있음
- **해결**:
  ```bash
  ls CLAUDE.md   # 루트에 있는지 확인
  pwd            # 현재 디렉토리가 harness-lab/ 인지 (app/이 아님)
  ```

### TS-002 — `.claude/settings.json` 파싱 에러

- **증상**: Claude Code 시작 시 settings 파싱 실패 로그
- **원인**: JSON 문법 오류 (트레일링 콤마·따옴표 누락)
- **해결**:
  ```bash
  jq . .claude/settings.json   # 문법 검증
  # 에러 위치 보고 → 해당 줄 수정
  ```

### TS-003 — `mkdir: .claude/hooks: Permission denied`

- **원인**: 디렉토리 권한 없음
- **해결**: `chmod u+w . && mkdir -p .claude/hooks`

### TS-004 — `date` 명령이 heredoc 안에서 치환 안 됨

- **증상**: `STATE.md`에 `$(date +%F)` 가 문자 그대로 박힘
- **원인**: `'EOF'` (싱글 쿼트) heredoc은 변수 치환 안 됨
- **해결**: heredoc 대신 `echo`로 작성하거나, heredoc EOF에 쿼트 빼기 (`<<EOF`)

### TS-005 — git 한국어 파일명 깨짐

- **증상**: `git status`에 한글 파일명이 `\xXX\xXX` 로 보임
- **해결**: `git config --local core.quotepath false`

---

## 미니 ② (`TS-010`~`TS-019`)

### TS-010 — `/codex:review` unknown command

- **원인**: 플러그인 미설치 또는 `/reload-plugins` 누락
- **해결**: Claude Code 안에서
  ```
  /plugin install codex@openai-codex
  /reload-plugins
  ```

### TS-011 — `/codex:setup` OAuth 로그인 실패

- **원인**: ChatGPT 계정 미인증 또는 브라우저 차단
- **해결**:
  1. `https://chat.openai.com` 에서 직접 로그인 후 재시도
  2. 브라우저 popup blocker 해제

### TS-012 — Free tier 5h당 10메시지 한도 초과

- **증상**: `/codex:review` 호출 시 "rate limit" 에러
- **해결**: Plus 업그레이드 ($20/월) 또는 5시간 후 재시도

### TS-013 — `/codex:review CLAUDE.md` 코멘트 0건

- **원인**: CLAUDE.md가 너무 짧음 (예: 1줄)
- **해결**: 미니 ① 단계 3.2 다시 — 5섹션 이상 채우기

### TS-014 — `/codex:review app/` 결함 6종 중 5개 미만 검출

- **증상**: 검토자가 결함을 다 잡지 못함
- **원인**: 검토자 프롬프트가 약함
- **해결**: `.claude/agents/reviewer.md`의 "Anti-pattern" 섹션을 더 구체적으로 명시 (예: "TODO 토큰을 grep으로 검색해서 모두 보고")

### TS-015 — Codex 응답 한국어로 안 오고 영어로만

- **해결**: `/codex:review --lang ko` 또는 reviewer.md에 "한국어로 응답" 추가

---

## 미니 ③ (`TS-020`~`TS-029`)

### TS-020 — Stop 훅 호출 안 됨

- **증상**: `.harness/writer.done` 마커가 안 만들어짐
- **원인**: `~/.claude/settings.json`에 hook 미등록
- **해결**: `setup-tmux.sh` 재실행 (jq로 자동 patch)
  ```bash
  jq .hooks.Stop ~/.claude/settings.json   # 등록 확인
  ```

### TS-021 — 마커 파일 안 만들어짐

- **원인**: `MARKER_PATH` 환경 변수 미설정 또는 디렉토리 권한
- **해결**: `scripts/stop-hook-template.sh` 직접 호출 + echo 추가
  ```bash
  bash scripts/stop-hook-template.sh
  ls -la .harness/   # 마커 생성 확인
  ```

### TS-022 — tmux 세션이 안 뜸

- **원인**: 기존 세션 충돌 또는 tmux 미설치
- **해결**:
  ```bash
  tmux kill-server     # 모든 세션 정리
  tmux -V              # 설치 확인
  bash scripts/setup-tmux.sh
  ```

### TS-023 — 무한 루프 (run-mini.sh 종료 안 됨)

- **원인**: `should_break()` 종료 조건 누락 또는 검토자가 PASS 안 함
- **해결**: `Ctrl+C` 후 (1) `scripts/run-mini.sh`의 `should_break()` 함수 채우기, (2) 검토자 프롬프트에 "PASS 또는 NEEDS_REVISION 명시" 추가

### TS-024 — Enter swallowed (tmux send-keys 한 줄로 다 안 들어감)

- **원인**: `tmux send-keys -t writer "text" Enter` 같은 한 줄 명령은 Enter가 텍스트로 인식될 수 있음
- **해결**: 항상 2단계 분리
  ```bash
  tmux send-keys -t writer -l "<text>"
  tmux send-keys -t writer Enter
  ```
  (`setup-tmux.sh` + `run-mini.sh`는 이미 이 패턴으로 작성됨)

### TS-025 — `redacted_thinking` 에러

- **증상**: tmux 안의 Claude 세션이 갑자기 응답 안 함
- **원인**: Anthropic API의 thinking 모드 redaction 처리
- **해결**: 세션 재시작 + 마지막 메시지 재전송
  ```bash
  tmux kill-session -t writer
  tmux new-session -d -s writer 'claude'
  ```

---

## 미니 ④ (`TS-030`~`TS-039`)

### TS-030 — pre-commit hook 안 호출됨

- **원인**: symlink 미생성 또는 실행 권한 부재
- **해결**:
  ```bash
  ls -la .git/hooks/pre-commit   # symlink인지 확인
  chmod +x scripts/validate.sh
  ln -sf ../../scripts/validate.sh .git/hooks/pre-commit
  ```

### TS-031 — 차단이 안 됨

- **증상**: TODO 포함 commit이 통과
- **원인**: `validate.sh`가 exit 0 으로 끝남 / `git diff --cached --name-only`가 빈 결과
- **해결**:
  ```bash
  bash -x scripts/validate.sh   # 디버그
  git status                    # staged 파일 확인
  ```

### TS-032 — Git이 hook 무시

- **원인**: `core.hooksPath`가 다른 경로 가리킴
- **해결**: `git config --local --unset core.hooksPath`

### TS-033 — `git checkout -- requirements.md` 가 작동 안 함

- **원인**: 파일이 staged 상태
- **해결**: `git reset HEAD requirements.md && git checkout -- requirements.md`

---

## Part 5 진입 (`TS-040`~)

### TS-040 — Part 5 본편 시작 시 `app/` 폐기/재사용 결정

→ [`part5-entry.md`](part5-entry.md) 참조. 권장: 신규 디렉토리 `harness-kit/`.

### TS-041 — harness-lab의 미니 결과물(체크포인트 태그)을 Part 5에서 어떻게 이어갈까?

- 미니 ①~④ 결과물 (`CLAUDE.md`·`.claude/`·`scripts/`·`guardrails.md`) 은 그대로 **재사용**
- `app/` 만 도메인이 달라 폐기 또는 별도 디렉토리

---

## 환경별 (`TS-050`~)

### TS-050 — Windows WSL에서 tmux 세션이 안 뜸

- **해결**: WSL2 + Ubuntu 22.04+ 권장. `tmux` 설치: `sudo apt install tmux`

### TS-051 — Apple Silicon Mac에서 `better-sqlite3` 빌드 실패

- **원인**: native binding 컴파일 실패
- **해결**:
  ```bash
  cd app
  rm -rf node_modules
  npm install
  # 또는 brew install python@3.11 후 재시도
  ```

### TS-052 — `npm test` 실패 — `vitest` 설치 안 됨

- **해결**: `cd app && npm install` 재실행 (devDependencies가 누락된 경우 있음)

---

## 새 항목 추가

`CONTRIBUTING.md` → "새 트러블슈팅 항목 추가" 양식 사용. 환경·재현·원인·해결·참고 5단 구성.
