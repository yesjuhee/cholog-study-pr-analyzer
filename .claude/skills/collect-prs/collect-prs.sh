#!/usr/bin/env bash
set -euo pipefail

# SCG 스터디 PR 데이터 수집 스크립트
# Usage: bash collect-prs.sh <주차번호>
# data/week-NN/config.json이 존재해야 함

WEEK_NUM="$1"
WEEK_DIR="data/week-$(printf '%02d' "$WEEK_NUM")"
CONFIG_FILE="$WEEK_DIR/config.json"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "ERROR: $CONFIG_FILE 파일이 없습니다."
  echo "먼저 /collect-prs 커맨드로 config.json을 생성하세요."
  exit 1
fi

REPO=$(jq -r '.repo' "$CONFIG_FILE")
PR_NUMBERS=$(jq -r '.pr_numbers[]' "$CONFIG_FILE")

if [[ -z "$PR_NUMBERS" ]]; then
  echo "ERROR: config.json에 pr_numbers가 비어있습니다."
  exit 1
fi

# 출력 디렉토리 생성
mkdir -p "$WEEK_DIR/prs"
mkdir -p "$WEEK_DIR/review-comments"

echo "=== Week $WEEK_NUM PR 데이터 수집 시작 ==="
echo "Repo: $REPO"
echo ""

TOTAL=0
SUCCESS=0
FAIL=0

for PR_NUM in $PR_NUMBERS; do
  TOTAL=$((TOTAL + 1))
  echo "--- PR #$PR_NUM 수집 중..."

  # 1. PR 메타데이터 (댓글, 리뷰 포함)
  if gh pr view "$PR_NUM" -R "$REPO" \
    --json number,title,author,body,comments,reviews,files,additions,deletions,createdAt,state,headRefName \
    2>/dev/null | jq . > "$WEEK_DIR/prs/pr-${PR_NUM}.json"; then
    echo "  [OK] 메타데이터"
  else
    echo "  [FAIL] 메타데이터 수집 실패"
    FAIL=$((FAIL + 1))
    continue
  fi

  # 2. Diff
  if gh pr diff "$PR_NUM" -R "$REPO" \
    > "$WEEK_DIR/prs/pr-${PR_NUM}.diff" 2>/dev/null; then
    echo "  [OK] Diff"
  else
    echo "  [FAIL] Diff 수집 실패"
    FAIL=$((FAIL + 1))
    continue
  fi

  # 3. 인라인 리뷰 코멘트 (REST API)
  OWNER=$(echo "$REPO" | cut -d'/' -f1)
  REPO_NAME=$(echo "$REPO" | cut -d'/' -f2)
  if gh api "repos/${OWNER}/${REPO_NAME}/pulls/${PR_NUM}/comments" --paginate 2>/dev/null \
    | jq -s '[.[][] | {body, path, diff_hunk, user: .user.login, html_url, line, original_line, created_at}]' \
    > "$WEEK_DIR/review-comments/pr-${PR_NUM}-comments.json"; then
    COMMENT_COUNT=$(jq 'length' "$WEEK_DIR/review-comments/pr-${PR_NUM}-comments.json")
    echo "  [OK] 인라인 리뷰 코멘트 (${COMMENT_COUNT}개)"
  else
    echo "  [FAIL] 인라인 리뷰 코멘트 수집 실패"
    FAIL=$((FAIL + 1))
    continue
  fi

  SUCCESS=$((SUCCESS + 1))
  echo ""
done

# collected_at 업데이트
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
jq --arg ts "$TIMESTAMP" '.collected_at = $ts' "$CONFIG_FILE" > "${CONFIG_FILE}.tmp" && mv "${CONFIG_FILE}.tmp" "$CONFIG_FILE"

echo "=== 수집 완료 ==="
echo "전체: $TOTAL / 성공: $SUCCESS / 실패: $FAIL"
echo "수집 시간: $TIMESTAMP"
