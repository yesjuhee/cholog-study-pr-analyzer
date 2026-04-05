---
name: summarize-reviews
description: 수집된 리뷰 코멘트를 주제별로 요약 정리합니다
disable-model-invocation: true
allowed-tools: Read, Write, Glob, Grep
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

3. 분석 방법:
   - 모든 PR의 리뷰 코멘트와 PR 메타데이터의 reviews를 읽는다
   - 전체 리뷰 내용을 파악하여 한 문단으로 개요를 작성한다
   - 중요하거나 반복되는 내용을 주제별로 묶는다
   - 각 주제에 간단한 설명(1-2줄)과 관련 리뷰 코멘트 링크를 나열한다
   - 링크 형식: `리뷰어 → PR작성자 (PR #번호): html_url`
     - 리뷰어: 코멘트의 `user` 필드
     - PR작성자: PR 메타데이터의 `author.login` 필드
     - html_url: 코멘트의 `html_url` 필드 (raw URL 그대로, 마크다운 링크 사용 금지)

4. `${CLAUDE_SKILL_DIR}/review-summary-template.md`의 형식을 참조하여 `output/week-{NN}/review-summary.md`에 한국어로 작성

## 주의사항

- 수업 자료는 반드시 **한국어**로 작성
- URL은 마크다운 링크(`[text](url)`) 형식이 아닌 raw URL로 표시
