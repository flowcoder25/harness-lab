# Contributing to harness-lab

> 강의 5 학습자용 fallback 베이스. 이슈·PR 환영합니다.

---

## 이슈 등록

- **막힌 지점 보고**: [`.github/ISSUE_TEMPLATE/bug.md`](.github/ISSUE_TEMPLATE/bug.md)
- **질문**: [`.github/ISSUE_TEMPLATE/question.md`](.github/ISSUE_TEMPLATE/question.md)

이슈 등록 전 다음 확인:

1. `docs/troubleshooting.md` 에 동일 증상이 있는지
2. 기존 이슈에 중복 보고가 있는지 (검색)
3. 사전 요구사항 5종(`scripts/check-prereqs.sh`)이 모두 통과하는지

---

## PR 가이드

본 레포는 **학습용 fallback 베이스**입니다. PR 환영하지만 다음 정책:

### 받는 PR

- 문서 오타·번역 개선
- 트러블슈팅 항목 추가 (재현 + 해결)
- 사전 요구사항 검증 스크립트 개선
- 새 환경(Linux distro/Windows WSL 등) 호환성

### 받기 어려운 PR

- `app/` 코드의 **의도적 결함** 수정 (미니 ②에서 검토자가 잡을 대상 — 수정 시 미니 학습 베이스가 깨짐)
- 미니 ①~④의 *정답 코드*를 main에 추가 (체크포인트 태그로 별도 관리)
- 도메인 자체를 task CRUD 외로 변경 (TaskFlow와 도메인 분리 정책)

### PR 작성

[`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md) 양식 사용.

---

## 코드 컨벤션

- **TypeScript strict 모드** 유지
- 들여쓰기 2칸
- 세미콜론 사용
- import는 alphabetical

```bash
cd app
npm run lint    # ESLint
npm run format  # Prettier (있으면)
```

---

## 새 트러블슈팅 항목 추가

`docs/troubleshooting.md`에 다음 양식으로 추가:

```markdown
## [TS-XXX] 한 줄 증상

**환경**: macOS 14 / Node 20.10 / tmux 3.4 등
**재현**: ...
**원인**: ...
**해결**:
\`\`\`bash
명령어
\`\`\`
**참고**: 강의 5 어디서 다루는지 (예: 미니 ③ Step 3.3)
```

---

## 행동 규범

- 친절·정확·간결
- 학습자가 막힌 지점을 보고할 때 환경 정보 확인 + 재현 안내
- 비판은 코드·문서에 한정 — 사람 대상 비판 금지

---

## 강의 본편

- 인프런 강의 5 (출시 후 링크)
- 강사: FlowCoder

질문은 인프런 Q&A로도 가능합니다.
