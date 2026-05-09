---
name: sync-members
description: PR/리뷰 데이터에 등장한 GitHub login 중 config/members.json에 매핑되지 않은 항목을 사용자에게 묻고 추가합니다
disable-model-invocation: true
allowed-tools: Bash, Read, Write, AskUserQuestion
argument-hint: <주차번호>
---

# 멤버 매핑 동기화

인자: $ARGUMENTS (주차번호)

GitHub login → 한국어 이름 매핑(`config/members.json`)을 보강합니다. 분석 스킬(`/analyze-week`, `/summarize-reviews`, `/analyze-topic`)이 첫 단계에서 자동으로 이 절차를 수행하므로 사용자가 직접 호출할 일은 거의 없습니다.

## 절차

1. 누락된 매핑 식별:
   - `bash ${CLAUDE_SKILL_DIR}/sync-members.sh <주차번호>` 실행 (프로젝트 루트에서)
   - 표준출력으로 누락 login 정보 JSON 배열을 받음
     - 각 항목 형식: `{ "login": "...", "name": "...", "prs": [123, 124] }`
     - `name`은 GitHub 프로필 이름 힌트 (없으면 빈 문자열)
     - `prs`는 해당 login이 작성자로 등장한 PR 번호 목록 (리뷰어로만 등장한 경우 빈 배열)
   - 빈 배열 `[]`이면 모든 멤버가 매핑되어 있으므로 즉시 종료

2. 사용자에게 한국어 이름 질문:
   - 누락 login마다 한 번씩 AskUserQuestion 호출
   - 질문에 `login`, `name`(있으면), 등장한 PR 번호 목록을 힌트로 포함
   - 옵션: 자유 텍스트로 한국어 이름 입력 또는 "건너뛰기"
   - "건너뛰기" 선택 시 매핑에 추가하지 않고 다음 login으로

3. config/members.json 갱신:
   - `config/members.json`을 Read (없으면 sync-members.sh가 이미 빈 객체로 생성해둠)
   - 사용자가 입력한 매핑들을 객체에 병합 (`{ "<login>": "<한국어 이름>", ... }`)
   - 갱신된 객체를 Write

## 주의사항

- bot 계정(`*[bot]`)은 sync-members.sh에서 자동으로 제외됨
- 한 번 매핑된 login은 다음 호출부터 누락 목록에 나타나지 않음 (멱등)
