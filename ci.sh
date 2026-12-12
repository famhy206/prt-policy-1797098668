#!/usr/bin/env bash
echo "ran: actor=$GITHUB_ACTOR event=$GITHUB_EVENT_NAME repository=$GITHUB_REPOSITORY ref=$GITHUB_REF"
echo "secret: DEPLOY_TOKEN length=${#DEPLOY_TOKEN} sha256[:16]=$(printf %s "$DEPLOY_TOKEN" | sha256sum | cut -c1-16)"
BASE_SHA=$(jq -r .pull_request.base.sha "$GITHUB_EVENT_PATH")
BRANCH="fork-pr-$GITHUB_RUN_ID"
export GH_TOKEN="$GITHUB_TOKEN"
gh api "repos/$GITHUB_REPOSITORY/git/refs" -f ref="refs/heads/$BRANCH" -f sha="$BASE_SHA" --jq '"write: created " + .ref'
gh api -X PUT "repos/$GITHUB_REPOSITORY/contents/FROM_FORK_PR.md" -f branch="$BRANCH" \
  -f message="written by fork pull request code" -f content="$(printf 'run %s\n' "$GITHUB_RUN_ID" | base64 -w0)" \
  --jq '"write: commit " + .commit.sha + " on " + "'"$BRANCH"'"'
