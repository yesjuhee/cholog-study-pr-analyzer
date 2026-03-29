---
name: analyze-week
description: 수집된 PR 데이터를 분석하여 수업 자료를 생성합니다
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep
argument-hint: <주차번호> [분석 주제]
---

# PR 분석 및 수업 자료 생성

인자: $ARGUMENTS

## 인자 파싱

- `$ARGUMENTS`의 첫 번째 토큰 = **주차번호**
- 나머지 토큰 = **분석 주제** (선택사항)
- 예: `2` → 주차번호=2, 분석 주제=없음
- 예: `2 자동차 움직임 테스트 방식 비교` → 주차번호=2, 분석 주제="자동차 움직임 테스트 방식 비교"
- 예: `2 리뷰 정리` → 주차번호=2, 분석 주제="리뷰 정리" (리뷰 요약 모드)

## 절차

1. 주차 디렉토리 확인: `data/week-{NN}` (주차번호를 2자리로 패딩)
   - `config.json`이 없으면 에러 → `/collect-prs` 먼저 실행하라고 안내
   - `prs/` 디렉토리에 수집된 데이터가 없으면 에러

2. 데이터 읽기:
   - `data/week-{NN}/config.json` - 미션 주제, 참여자 정보
   - `data/week-{NN}/mission.md` - 미션 요구사항 (있는 경우)
   - `data/week-{NN}/lesson-notes.md` - 기존 수업 노트 (있는 경우)
   - `data/week-{NN}/prs/pr-*.json` - 모든 PR 메타데이터
   - `data/week-{NN}/prs/pr-*.diff` - 모든 PR diff
   - `data/week-{NN}/review-comments/pr-*-comments.json` - 모든 리뷰 코멘트

3. **분석 주제가 없는 경우** → 전체 분석 (기존 동작):

   분석 관점:
   - **리뷰 수합**: 리뷰어가 자주 지적한 사항, 중요한 피드백
   - **우수 풀이**: 특히 잘 작성된 코드, 창의적인 접근
   - **접근법 비교**: 같은 문제를 다르게 풀어낸 방식 비교
   - **논의 주제**: 스터디에서 함께 이야기할 만한 주제

   `${CLAUDE_SKILL_DIR}/lesson-template.md`의 형식을 참조하여 `output/week-{NN}/lesson.md`에 한국어로 작성

4. **분석 주제가 '리뷰 정리'인 경우** → 리뷰 요약 모드:

   리뷰 코멘트를 중심으로 주제별 요약과 링크를 정리한다.

   분석 방법:
   - 모든 PR의 리뷰 코멘트(`review-comments/pr-*-comments.json`)와 PR 메타데이터(`prs/pr-*.json`)의 reviews를 읽는다
   - 전체 리뷰 내용을 파악하여 한 문단으로 개요를 작성한다
   - 중요하거나 반복되는 내용을 주제별로 묶는다
   - 각 주제에 간단한 설명(1-2줄)과 관련 리뷰 코멘트 링크를 나열한다
   - 링크 형식: `[리뷰어 → PR작성자 (PR #번호)](html_url)`
     - 리뷰어: 코멘트의 `user` 필드
     - PR작성자: PR 메타데이터의 `author.login` 필드
     - html_url: 코멘트의 `html_url` 필드

   `${CLAUDE_SKILL_DIR}/review-summary-template.md`의 형식을 참조하여 `output/week-{NN}/review-summary.md`에 한국어로 작성

5. **분석 주제가 있는 경우** (리뷰 정리 제외) → 포커스 분석:

   해당 주제에 관련된 코드와 리뷰에 집중하여 깊이 있는 분석을 수행한다.

   분석 방법:
   - 각 PR에서 해당 주제와 관련된 코드 부분을 추출
   - PR간 접근법을 비교하고 장단점을 분석
   - 개선 방안이나 베스트 프랙티스를 제시
   - 관련 리뷰 코멘트가 있으면 함께 정리

   출력 구조:
   - lesson-template.md를 따르지 않고, 주제에 맞게 자유롭게 구성
   - 출력 파일: `output/week-{NN}/topic-{주제를 영문 slug로 변환}.md`
     - slug 예: "자동차 움직임 테스트 방식 비교" → `topic-car-movement-testing.md`

## 주의사항

- 수업 자료는 반드시 **한국어**로 작성
- 코드 예시는 실제 PR에서 발췌 (작성자 이름 포함)
- mission.md가 있으면 미션 요구사항 대비 구현 분석도 포함
- lesson-notes.md가 있으면 기존 자료와 연계하여 작성
