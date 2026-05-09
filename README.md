# 초록 스터디 PR 분석 도구

스터디에서 매주 제출되는 PR(코드 diff + 리뷰 코멘트)을 자동 수집하고, 분석하여 수업 자료를 생성하는 [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill 기반 도구입니다.

## 주요 기능

- **PR 수집** (`/collect-prs`) — GitHub PR의 코드 diff와 리뷰 코멘트를 JSON으로 수집
- **전체 분석** (`/analyze-week`) — 수집된 데이터를 분석하여 수업 자료(lesson.md) 생성
- **리뷰 정리** (`/summarize-reviews`) — 리뷰 코멘트를 주제별로 요약하고 링크 포함
- **주제별 분석** (`/analyze-topic`) — 특정 주제에 포커스한 심화 분석

## 사전 요구사항

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) (CLI)
- [GitHub CLI](https://cli.github.com/) (`gh`) — 인증 완료 상태
- `python3` — 멤버 매핑 동기화 스크립트가 사용

## 사용법

```bash
# 1. 레포 클론 후 Claude Code 실행
claude

# 2. PR 데이터 수집 (처음 실행 시 repo, PR 번호 등 설정)
/collect-prs 1

# 3. 미션 요구사항 직접 작성
#    data/week-01/mission.md 편집

# 4. (선택) 기존 수업 자료/노트 추가
#    data/week-01/lesson-notes.md 편집

# 5. 수업 자료 생성
/analyze-week 1

# 6. (선택) 리뷰 코멘트 요약 정리
/summarize-reviews 1

# 7. (선택) 특정 주제 심화 분석
/analyze-topic 1 예외 처리 패턴 분석
```

수집은 1회만 하면 되고, 분석은 여러 번 반복 가능합니다.
분석 재실행 시 기존 파일을 덮어쓰지 않고 넘버링하여 새 파일을 생성합니다 (예: `lesson.md` → `lesson-2.md` → `lesson-3.md`).

## 디렉토리 구조

```
.
├── CLAUDE.md                          # 프로젝트 설정
├── config/
│   ├── week-template.json             # 주차별 설정 템플릿
│   └── members.json                   # GitHub login → 한국어 이름 매핑
├── .claude/skills/
│   ├── collect-prs/                   # PR 수집 skill
│   ├── analyze-week/                  # 전체 수업 자료 분석 skill
│   ├── summarize-reviews/             # 리뷰 요약 정리 skill
│   ├── analyze-topic/                 # 주제별 포커스 분석 skill
│   └── sync-members/                  # 멤버 매핑 동기화 skill (분석 스킬에서 자동 호출)
├── data/week-NN/                      # 수집 데이터 (gitignore)
│   ├── config.json
│   ├── mission.md
│   ├── lesson-notes.md            # (선택) 기존 수업 자료/노트
│   ├── prs/
│   └── review-comments/
└── output/week-NN/                    # 생성된 수업 자료 (gitignore)
    ├── lesson.md
    ├── review-summary.md
    └── topic-*.md
```

## 커스터마이징

- `config/week-template.json`을 수정하여 수집 설정을 조정할 수 있습니다.
- `config/members.json`에서 GitHub 닉네임 ↔ 한국어 이름 매핑을 관리합니다. 분석 스킬(`/analyze-week`, `/summarize-reviews`, `/analyze-topic`) 실행 시 매핑되지 않은 멤버가 있으면 한국어 이름을 자동으로 물어보고 파일을 갱신합니다.
- `.claude/skills/analyze-week/lesson-template.md`에서 수업 자료 템플릿을 변경할 수 있습니다.
- `.claude/skills/summarize-reviews/review-summary-template.md`에서 리뷰 요약 템플릿을 변경할 수 있습니다.
