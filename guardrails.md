# harness-lab 가드레일

## 1. 학습 베이스 보호 (requirements.md / app/README.md 수정 금지)
**Why:** PRD 변경은 별도 PR로
**How:** validate.sh가 git diff 검출 시 차단

## 2. TODO/FIXME 커밋 금지
**Why:** 미완성 표시를 main에 들이지 않기
**How:** grep 결과 있으면 차단

## 3. 테스트 없는 함수 (경고)
**Why:** anti-pattern
**How:** 새 export 함수에 테스트 부재 시 경고

## 4. Scope creep (>10 파일, 경고)
**Why:** 1회 호출 = 1 WI 원칙
**How:** 변경 파일 수 카운트

## 5. .env 등 금지 파일 차단
**Why:** 시크릿 노출 방지
**How:** 패턴 매칭으로 즉시 차단
