# 초록 스터디 PR 분석 도구

## 프로젝트 목적

초록 스터디에서 매주 제출되는 PR(코드 diff + 리뷰 코멘트)을 자동 수집하고, 분석하여 수업 자료를 생성하는 도구.

## 디렉토리 구조

- `config/` - 설정 템플릿 (`week-template.json`, `members.json` — GitHub login → 한국어 이름 매핑)
- `.claude/skills/collect-prs/` - PR 수집 skill (스크립트 포함)
- `.claude/skills/analyze-week/` - 전체 수업 자료 분석 skill
- `.claude/skills/summarize-reviews/` - 리뷰 요약 정리 skill
- `.claude/skills/analyze-topic/` - 주제별 포커스 분석 skill
- `.claude/skills/sync-members/` - 멤버 매핑 동기화 skill (분석 스킬에서 자동 호출)
- `data/week-NN/` - 주차별 수집 데이터 (config.json, prs/, review-comments/)
- `output/week-NN/` - 생성된 수업 자료

## 사용법

1. `/collect-prs <주차>` - PR 데이터 수집 (처음 실행 시 repo, PR 번호 등 설정)
2. `data/week-NN/mission.md` 작성 - 미션 요구사항 직접 기록
3. `data/week-NN/lesson-notes.md` 작성 (선택) - 기존 수업 자료/노트
4. `/analyze-week <주차>` - 전체 수업 자료 분석 → `output/week-NN/lesson.md` 생성
5. `/summarize-reviews <주차>` - 리뷰 코멘트 주제별 요약 정리 → `output/week-NN/review-summary.md` 생성
6. `/analyze-topic <주차> <분석 주제>` - 특정 주제 포커스 분석 → `output/week-NN/topic-*.md` 생성
   - 예: `/analyze-topic 2 자동차 움직임 테스트 방식 비교`
   - 예: `/analyze-topic 3 예외 처리 패턴 분석`

## 관례

- 수업 자료(`lesson.md`)는 **한국어**로 작성
- 수집과 분석은 분리: 수집 1회 후 분석 여러 번 가능
- PR 데이터는 JSON + diff 원본으로 저장
- 분석 스킬 재실행 시 기존 파일을 덮어쓰지 않고 넘버링하여 새 파일 생성 (예: `lesson.md` → `lesson-2.md` → `lesson-3.md`)
- 분석 스킬은 출력에서 GitHub login 대신 `config/members.json`에 매핑된 한국어 이름을 사용. 첫 단계에서 sync-members가 자동 실행되어 누락된 매핑을 사용자에게 묻고 갱신 (수집 스킬은 매핑을 건드리지 않음)
- 기능 변경 시 README.md도 함께 업데이트 필요 여부를 검토
