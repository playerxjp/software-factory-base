#!/usr/bin/env bash
# PR の最新コミットに対応する Vercel Preview のデプロイが成功するまで待ち、その URL を出力する（bootstrap 6.1）。
# 別のコミットのデプロイは使わない。時間切れは「確認不能」として失敗させる。
# 使い方: wait-for-vercel-preview.sh <commit-sha> [timeout-seconds]
set -euo pipefail

sha="$1"
timeout="${2:-900}"
deadline=$(( $(date +%s) + timeout ))

while [ "$(date +%s)" -lt "$deadline" ]; do
  deployment_id=$(gh api "repos/${GITHUB_REPOSITORY}/deployments?sha=${sha}&per_page=20" \
    --jq '[.[] | select(.environment | test("^Preview"))][0].id // empty')
  if [ -n "$deployment_id" ]; then
    status=$(gh api "repos/${GITHUB_REPOSITORY}/deployments/${deployment_id}/statuses?per_page=1" --jq '.[0] // {}')
    state=$(jq -r '.state // "pending"' <<<"$status")
    case "$state" in
      success)
        jq -r '.environment_url // .target_url' <<<"$status"
        exit 0
        ;;
      failure | error)
        echo "Vercel Preview deployment failed for ${sha}" >&2
        exit 1
        ;;
    esac
  fi
  sleep 15
done

echo "Timed out waiting for the Vercel Preview of ${sha} (確認不能)" >&2
exit 1
