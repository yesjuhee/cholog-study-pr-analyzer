#!/usr/bin/env bash
set -euo pipefail

# 멤버 매핑 동기화 스크립트
# Usage: bash sync-members.sh <주차번호>
#
# data/week-NN의 PR 메타데이터와 리뷰 코멘트에서 등장한 GitHub login 중
# config/members.json에 매핑되지 않은 항목을 JSON 배열로 stdout에 출력합니다.
# 출력 항목: {login, name, prs}
# 모두 매핑되어 있으면 빈 배열 `[]`을 출력합니다.

WEEK_NUM="${1:?주차번호를 인자로 전달하세요}"
WEEK_DIR="data/week-$(printf '%02d' "$WEEK_NUM")"
MEMBERS_FILE="config/members.json"

if [[ ! -d "$WEEK_DIR" ]]; then
  echo "ERROR: $WEEK_DIR 디렉토리가 없습니다." >&2
  exit 1
fi

if [[ ! -f "$MEMBERS_FILE" ]]; then
  mkdir -p "$(dirname "$MEMBERS_FILE")"
  echo "{}" > "$MEMBERS_FILE"
fi

# PR 본문에 raw newline이 포함된 경우가 있어 strict JSON 파싱이 실패함.
# Python의 json.load(strict=False)로 처리.
exec python3 - "$WEEK_DIR" "$MEMBERS_FILE" <<'PYEOF'
import json
import sys
from pathlib import Path

week_dir = Path(sys.argv[1])
members_file = Path(sys.argv[2])

with members_file.open() as f:
    known = json.load(f)

pr_files = sorted((week_dir / "prs").glob("pr-*.json"))
comment_files = sorted((week_dir / "review-comments").glob("pr-*-comments.json"))

# login -> {"name": str, "prs": set[int]}
info: dict[str, dict] = {}

for pf in pr_files:
    with pf.open() as f:
        pr = json.load(f, strict=False)
    author = pr.get("author") or {}
    if author.get("is_bot"):
        continue
    login = author.get("login")
    if not login:
        continue
    entry = info.setdefault(login, {"name": "", "prs": set()})
    if not entry["name"] and author.get("name"):
        entry["name"] = author["name"]
    pr_num = pr.get("number")
    if pr_num is not None:
        entry["prs"].add(pr_num)

for cf in comment_files:
    with cf.open() as f:
        comments = json.load(f, strict=False)
    for c in comments:
        user = c.get("user")
        if isinstance(user, dict):
            login = user.get("login")
        else:
            login = user
        if not login:
            continue
        info.setdefault(login, {"name": "", "prs": set()})

missing = []
for login, entry in info.items():
    if login in known:
        continue
    if login.endswith("[bot]"):
        continue
    missing.append({
        "login": login,
        "name": entry["name"],
        "prs": sorted(entry["prs"]),
    })

missing.sort(key=lambda x: x["login"])
json.dump(missing, sys.stdout, ensure_ascii=False, indent=2)
sys.stdout.write("\n")
PYEOF
