---
name: analyze-topic
description: 특정 주제에 포커스한 심화 분석을 수행합니다
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep, Bash, AskUserQuestion
argument-hint: <주차번호> <분석 주제>
---

# 주제별 포커스 분석

인자: $ARGUMENTS

## 인자 파싱

- `$ARGUMENTS`의 첫 번째 토큰 = **주차번호**
- 나머지 토큰 = **분석 주제** (필수)
- 예: `2 자동차 움직임 테스트 방식 비교` → 주차번호=2, 분석 주제="자동차 움직임 테스트 방식 비교"
- 예: `3 예외 처리 패턴 분석` → 주차번호=3, 분석 주제="예외 처리 패턴 분석"

## 절차

1. 주차 디렉토리 확인: `data/week-{NN}` (주차번호를 2자리로 패딩)
   - `config.json`이 없으면 에러 → `/collect-prs` 먼저 실행하라고 안내
   - `prs/` 디렉토리에 수집된 데이터가 없으면 에러

2. 데이터 읽기:
   - `data/week-{NN}/config.json` - 미션 주제
   - `data/week-{NN}/mission.md` - 미션 요구사항 (있는 경우)
   - `data/week-{NN}/prs/pr-*.json` - 모든 PR 메타데이터
   - `data/week-{NN}/prs/pr-*.diff` - 모든 PR diff
   - `data/week-{NN}/review-comments/pr-*-comments.json` - 모든 리뷰 코멘트
   - `config/members.json` - GitHub login → 한국어 이름 매핑

3. 멤버 매핑 동기화:
   - `.claude/skills/sync-members/SKILL.md` 절차에 따라 매핑을 갱신
   - 핵심: `bash .claude/skills/sync-members/sync-members.sh <주차번호>`로 누락 login 배열을 받음 → 빈 배열이면 즉시 통과 / 누락이 있으면 각각 AskUserQuestion으로 한국어 이름을 묻고 ("건너뛰기" 옵션 포함) `config/members.json`에 누적 저장
   - 갱신된 `config/members.json`을 다시 Read해서 분석에 사용

4. 분석 방법:
   - 각 PR에서 해당 주제와 관련된 코드 부분을 추출
   - PR간 접근법을 비교하고 장단점을 분석
   - 개선 방안이나 베스트 프랙티스를 제시
   - 관련 리뷰 코멘트가 있으면 함께 정리

5. 출력:
   - 별도 템플릿 없이 주제에 맞게 자유롭게 구성
   - slug 결정: 주제를 영문 slug로 변환 (예: "자동차 움직임 테스트 방식 비교" → `car-movement-testing`)
   - 출력 파일명 결정:
     - `output/week-{NN}/` 디렉토리에서 `topic-{slug}*.md` 패턴으로 기존 파일 확인 (Glob 사용)
     - 기존 파일이 없으면 → `topic-{slug}.md`
     - 기존 파일이 있으면 → 가장 큰 번호 + 1 (예: `topic-{slug}.md`만 있으면 `topic-{slug}-2.md`)

## 주의사항

- 수업 자료는 반드시 **한국어**로 작성
- 코드 예시는 실제 PR에서 발췌하고, 작성자는 `config/members.json` 매핑된 한국어 이름으로 표기
- 사용자가 "건너뛰기"한 GitHub login은 `@<login>` 형식으로 fallback (예: `@hojunYang`)
- 리뷰 코멘트를 인용할 때 GitHub URL은 raw URL로 표시 (마크다운 `[text](url)` 형식 사용 금지)
  - 예: `예주희 → 양호준 (PR #123): https://github.com/org/repo/pull/123#discussion_r456`
