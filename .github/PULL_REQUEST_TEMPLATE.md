# PR 제목 (한 줄 요약)

## 변경 내용

(무엇을 / 왜)

## 변경 영역

- [ ] 문서 (`docs/`, `README.md`, `CONTRIBUTING.md`)
- [ ] 사전 요구사항 스크립트 (`scripts/check-prereqs.sh`)
- [ ] 트러블슈팅 항목 추가
- [ ] 환경 호환성 (Linux/Windows WSL 등)
- [ ] 기타: ___________

## 받지 않는 PR (확인)

- [ ] `app/` 코드의 **의도적 결함 6종**을 수정하지 않습니다 (학습 베이스 보호)
- [ ] 미니 ①~④의 정답 코드를 main에 추가하지 않습니다 (체크포인트 태그로만 관리)
- [ ] 도메인을 task CRUD 외로 변경하지 않습니다

## 테스트

- [ ] `cd app && npm install && npm run dev` 정상 동작
- [ ] `npm test` 통과 (5 케이스)
- [ ] `bash scripts/check-prereqs.sh` 통과

## 관련 이슈

Closes #___ (있을 시)
