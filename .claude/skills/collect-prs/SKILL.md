---
name: collect-prs
description: 주차별 PR 데이터를 수집합니다
disable-model-invocation: true
allowed-tools: Bash, Read, Write, Glob
argument-hint: <주차번호>
---

# PR 데이터 수집

주차번호: $ARGUMENTS

## 절차

1. 주차 디렉토리 경로 결정: `data/week-{NN}` (주차번호를 2자리로 패딩)

2. `data/week-{NN}/config.json`이 없으면:
   - 유저에게 다음을 질문:
     - GitHub 레포 (예: `organization/repo-name`)
     - 수집할 PR 번호 목록 (쉼표 구분)
     - 미션 주제
   - 응답을 바탕으로 `data/week-{NN}/config.json` 생성 (config/week-template.json 참조)

3. config.json이 있으면 (또는 생성 후):
   - `${CLAUDE_SKILL_DIR}/collect-prs.sh`를 실행하여 PR 데이터 수집:
     ```
     bash "${CLAUDE_SKILL_DIR}/collect-prs.sh" <주차번호>
     ```
   - 스크립트는 프로젝트 루트에서 실행해야 함

4. 수집 완료 후 결과 요약 출력:
   - 수집된 PR 수
   - 실패한 PR (있는 경우)
   - 수집된 파일 목록
