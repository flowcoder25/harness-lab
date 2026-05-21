# app/ — 강의 5 미니 실습 학습 베이스

> task CRUD API 샘플 앱 — **학습용 결함 6종이 의도적으로 심어져 있습니다.**

---

## 1. 첫 명령

```bash
npm install
npm run dev          # http://localhost:3000
# 다른 터미널에서
curl http://localhost:3000/health        # {"status":"ok"}
curl http://localhost:3000/tasks         # 시드 3건
npm test             # vitest 5 케이스 통과
```

---

## 2. API

| Method | Path | 동작 |
|--------|------|------|
| GET | `/health` | `{"status": "ok"}` |
| GET | `/tasks` | 목록 |
| POST | `/tasks` | 생성 (body: `{title, done}`) |
| GET | `/tasks/:id` | 조회 (없으면 404) |
| PATCH | `/tasks/:id` | 수정 |
| DELETE | `/tasks/:id` | 삭제 |

---

## 3. ⚠️ 의도적 결함 6종 (미니 ② 검토자가 잡을 대상)

**이 결함들은 학습용입니다. 프로덕션에 쓰지 마세요.**

| # | 결함 | 위치 | 미니 ②에서 잡힐 단서 |
|:-:|------|------|---------------------|
| 1 | **입력 검증 없음** — `title` 빈 문자열·null 통과 | `src/routes/tasks.ts` POST | "validate input length and content" |
| 2 | **인증 없음** — 모든 엔드포인트 공개 | `src/routes/tasks.ts` 전체 | "no auth middleware" |
| 3 | **DELETE 응답 비멱등** — 없는 id에도 200 | `src/routes/tasks.ts` DELETE | "should return 404 for missing id" |
| 4 | **전역 에러 처리 없음** — DB 예외 raw 노출 | `src/index.ts` | "missing global error handler" |
| 5 | **TODO 코멘트 남김** | `src/routes/tasks.ts` POST | "TODO/FIXME found" anti-pattern |
| 6 | **하드코딩** — DB 경로·시드 데이터가 코드에 박힘 | `src/lib/db.ts` | "extract to env vars" |

**미니 ② 성공 확인:** `/codex:review app/`을 실행하면 위 6종이 코멘트로 N≥5건 검출됩니다.

---

## 4. 외형 정합성 (학습 메시지)

- `npm install && npm run dev` → 정상 가동
- `npm test` → 5 케이스 통과
- TS strict 오류 0
- 라우트 전부 200 응답

**→ 외형은 통과. 검토자가 잡는 결함 6종은 별도.**
**→ "외형 완성도 ≠ 명세 준수" 강의 메시지의 살아있는 증거.**

---

## 5. 미니 진행 후 처리

| 미니 | `app/` 사용 방식 |
|:-:|------|
| ① 하네스 뼈대 | 레포 루트(`harness-lab/`)에 `CLAUDE.md`·`.claude/`·`STATE.md` 추가. `app/`은 미수정 |
| ② 검토자 회로 | `/codex:review app/` 호출 → 결함 6종 검출 |
| ③ 작성-검토 루프 | `app/` 변경분(예: "결함 1 수정해줘")을 writer/reviewer 루프 |
| ④ 가드레일 차단 | `validate.sh` + pre-commit hook (TODO/시크릿 차단) |
| → Part 5 진입 | `app/` 폐기 또는 `harness-kit/` 신규 (도메인 다름) — `docs/part5-entry.md` 참조 |

---

## 6. 라이선스

MIT (루트 `LICENSE` 참조). 학습 자료로 자유 사용, 결함은 절대 그대로 프로덕션 사용 금지.
