---
name: summarize-reviews
description: 수집된 리뷰 코멘트를 주제별로 요약 정리합니다
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep, Bash, AskUserQuestion
argument-hint: <주차번호>
---

# 리뷰 코멘트 요약 정리

인자: $ARGUMENTS (주차번호)

## 절차

1. 주차 디렉토리 확인: `data/week-{NN}` (주차번호를 2자리로 패딩)
   - `config.json`이 없으면 에러 → `/collect-prs` 먼저 실행하라고 안내
   - `review-comments/` 디렉토리에 수집된 데이터가 없으면 에러

2. 데이터 읽기:
   - `data/week-{NN}/config.json` - 미션 주제
   - `data/week-{NN}/review-comments/pr-*-comments.json` - 모든 인라인 리뷰 코멘트
   - `data/week-{NN}/prs/pr-*.json` - PR 메타데이터 (author 정보용)
   - `config/members.json` - GitHub login → 한국어 이름 매핑

3. 멤버 매핑 동기화:
   - `.claude/skills/sync-members/SKILL.md` 절차에 따라 매핑을 갱신
   - 핵심: `bash .claude/skills/sync-members/sync-members.sh <주차번호>`로 누락 login 배열을 받음 → 빈 배열이면 즉시 통과 / 누락이 있으면 각각 AskUserQuestion으로 한국어 이름을 묻고 ("건너뛰기" 옵션 포함) `config/members.json`에 누적 저장
   - 갱신된 `config/members.json`을 다시 Read해서 출력에 사용

4. 분석 방법:
   - 모든 PR의 리뷰 코멘트와 PR 메타데이터의 reviews를 읽는다
   - 전체 리뷰 내용을 파악하여 한 문단으로 개요를 작성한다
   - 중요하거나 반복되는 내용을 주제별로 묶는다
   - 각 주제에 간단한 설명(1-2줄)과 관련 리뷰 코멘트 링크를 나열한다
   - 링크 형식: `리뷰어이름 → PR작성자이름 (PR #번호): html_url`
     - 리뷰어이름: 코멘트의 `user` 필드를 `config/members.json`에서 한국어 이름으로 변환
     - PR작성자이름: PR 메타데이터의 `author.login`을 `config/members.json`에서 한국어 이름으로 변환
     - 사용자가 "건너뛰기"한 login은 `@<login>` 형식으로 fallback (예: `@hojunYang`)
     - html_url: 코멘트의 `html_url` 필드 (raw URL 그대로, 마크다운 링크 사용 금지)

5. 출력 파일명 결정:
   - `output/week-{NN}/` 디렉토리에서 `review-summary*.md` 패턴으로 기존 파일 확인 (Glob 사용)
   - 기존 파일이 없으면 → `review-summary.md`
   - 기존 파일이 있으면 → 가장 큰 번호 + 1 (예: `review-summary.md`만 있으면 `review-summary-2.md`, `review-summary-3.md`까지 있으면 `review-summary-4.md`)

6. `${CLAUDE_SKILL_DIR}/review-summary-template.md`의 형식을 참조하여 결정된 파일명으로 한국어로 작성

## 주의사항

- 수업 자료는 반드시 **한국어**로 작성
- URL은 마크다운 링크(`[text](url)`) 형식이 아닌 raw URL로 표시
