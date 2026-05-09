---
name: analyze-week
description: 수집된 PR 데이터를 분석하여 전체 수업 자료를 생성합니다
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep, Bash, AskUserQuestion
argument-hint: <주차번호>
---

# 전체 수업 자료 생성

인자: $ARGUMENTS (주차번호)

## 절차

1. 주차 디렉토리 확인: `data/week-{NN}` (주차번호를 2자리로 패딩)
   - `config.json`이 없으면 에러 → `/collect-prs` 먼저 실행하라고 안내
   - `prs/` 디렉토리에 수집된 데이터가 없으면 에러

2. 데이터 읽기:
   - `data/week-{NN}/config.json` - 미션 주제
   - `data/week-{NN}/mission.md` - 미션 요구사항 (있는 경우)
   - `data/week-{NN}/lesson-notes.md` - 기존 수업 노트 (있는 경우)
   - `data/week-{NN}/prs/pr-*.json` - 모든 PR 메타데이터
   - `data/week-{NN}/prs/pr-*.diff` - 모든 PR diff
   - `data/week-{NN}/review-comments/pr-*-comments.json` - 모든 리뷰 코멘트
   - `config/members.json` - GitHub login → 한국어 이름 매핑

3. 멤버 매핑 동기화:
   - `.claude/skills/sync-members/SKILL.md` 절차에 따라 매핑을 갱신
   - 핵심: `bash .claude/skills/sync-members/sync-members.sh <주차번호>`로 누락 login 배열을 받음 → 빈 배열이면 즉시 통과 / 누락이 있으면 각각 AskUserQuestion으로 한국어 이름을 묻고 ("건너뛰기" 옵션 포함) `config/members.json`에 누적 저장
   - 갱신된 `config/members.json`을 다시 Read해서 분석에 사용

4. 분석 관점:
   - **리뷰 수합**: 리뷰어가 자주 지적한 사항, 중요한 피드백
   - **우수 풀이**: 특히 잘 작성된 코드, 창의적인 접근
   - **접근법 비교**: 같은 문제를 다르게 풀어낸 방식 비교
   - **논의 주제**: 스터디에서 함께 이야기할 만한 주제

5. 출력 파일명 결정:
   - `output/week-{NN}/` 디렉토리에서 `lesson*.md` 패턴으로 기존 파일 확인 (Glob 사용)
   - 기존 파일이 없으면 → `lesson.md`
   - 기존 파일이 있으면 → 가장 큰 번호 + 1 (예: `lesson.md`만 있으면 `lesson-2.md`, `lesson-3.md`까지 있으면 `lesson-4.md`)

6. `${CLAUDE_SKILL_DIR}/lesson-template.md`의 형식을 참조하여 결정된 파일명으로 한국어로 작성

## 주의사항

- 수업 자료는 반드시 **한국어**로 작성
- 코드 예시는 실제 PR에서 발췌하고, 작성자는 `config/members.json` 매핑된 한국어 이름으로 표기
- 사용자가 "건너뛰기"한 GitHub login은 `@<login>` 형식으로 fallback (예: `@hojunYang`)
- mission.md가 있으면 미션 요구사항 대비 구현 분석도 포함
- lesson-notes.md가 있으면 기존 자료와 연계하여 작성
- 리뷰 코멘트를 인용할 때 GitHub URL은 raw URL로 표시 (마크다운 `[text](url)` 형식 사용 금지)
  - 예: `예주희 → 양호준 (PR #123): https://github.com/org/repo/pull/123#discussion_r456`
