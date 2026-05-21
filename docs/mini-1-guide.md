# 미니 ① — 하네스 첫 뼈대 세우기 (harness-lab 적용판)

**소요:** 약 15분
**위치:** 강의 5 Part 1 본편(4강) 끝
**입력:** — (시작점)
**다음:** 미니 ② 검토자 회로

> 본 가이드는 학습자료 `미니①_하네스뼈대.md`의 harness-lab 클론 환경 적용판입니다.

---

## 1. 목표

레포 루트(`harness-lab/`)에 최소 하네스 뼈대 3개:

- `CLAUDE.md` — 세 가지 문제점 해결 규칙
- `.claude/settings.json` — hooks·permissions 골격
- `.claude/hooks/` — 디렉토리 (미니 ③에서 채움)
- `STATE.md` — 결정·진행 기록 (시작 한 줄)

---

## 2. 사전 조건

- [ ] `bash scripts/check-prereqs.sh` 통과 (필수 4종)
- [ ] `cd harness-lab/app && npm install && npm run dev` 정상 가동
- [ ] `npm test` 통과 (5 케이스)

---

## 3. 단계

### 3.1 레포 루트로 이동 (app/ 아님)

```bash
cd harness-lab    # app/ 가 아님 — 루트에서 작업
```

### 3.2 CLAUDE.md 작성

```bash
cat > CLAUDE.md << 'EOF'
# harness-lab 운영 규칙

## 컨텍스트 압박 대응
- 컨텍스트 60% 도달 시 `/compact` 주기 주입
- 핵심 결정·진행 상황은 `STATE.md`에 기록 (대화 종료 후에도 보존)

## 자기 평가 편향 대응
- 검토는 미니 ②에서 추가 — 자리만 마련
- 작성자/검토자 분리가 본 레포의 기본 원칙

## 상태 유실 대응
- 모든 결정은 `STATE.md`에 한 줄 박제
- 작업 파일 경로는 commit 메시지에도 명시
EOF
```

### 3.3 `.claude/settings.json` 골격

```bash
mkdir -p .claude/hooks
cat > .claude/settings.json << 'EOF'
{
  "hooks": {
    "Stop": [],
    "PreToolUse": [],
    "TaskCompleted": []
  },
  "permissions": {
    "allow": [],
    "deny": []
  }
}
EOF
```

### 3.4 `STATE.md` 시작 한 줄

```bash
cat > STATE.md << 'EOF'
# harness-lab 상태

- $(date +%F): 미니 ① 완료 — 하네스 뼈대 세움
EOF
```

(주의: `date` 명령이 cat heredoc 안에서는 변수 치환 안 됨 — 위 명령은 그대로 두고 수동으로 날짜만 채우거나 다음으로 대체)

```bash
echo "# harness-lab 상태" > STATE.md
echo "" >> STATE.md
echo "- $(date +%F): 미니 ① 완료 — 하네스 뼈대 세움" >> STATE.md
```

---

## 4. ✅ 성공 확인

```bash
claude
# 시스템 메시지에 다음 한 줄이 보여야 함:
# Loaded: CLAUDE.md (X lines)
```

`Loaded: CLAUDE.md` 한 줄이 보이면 통과.

---

## 5. 정답 비교

```bash
git diff mini-1-done
```

본인 결과가 강사 정답과 어떻게 다른지 한 번에 확인 가능.

---

## 6. 막힐 때

→ [`troubleshooting.md`](troubleshooting.md) `TS-001`~`TS-005` 참조.

---

## 7. 다음 미니

→ [`mini-2-guide.md`](mini-2-guide.md) — 검토자 회로 연결 (미니 ① CLAUDE.md를 검토받기)
