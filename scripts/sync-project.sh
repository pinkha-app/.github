#!/usr/bin/env bash
# Keeps the org project "Pinkha" in step with every repository of pinkha-app.
#
# Why a scheduled sync and not the project's built-in "Auto-add": on GitHub
# Free an organization gets ONE auto-add workflow, aimed at ONE repository —
# and pinkha-app has four. Why here and not an Action in each repository: an
# `issues` event runs the workflow from the DEFAULT branch, which for `pinkha`
# is `app-store`; a CI file would have to cross the whole promotion chain,
# Apple review included.
#
# Rules (the built-in workflows already cover closed → Done and merged → Done
# the moment they happen; this repeats them in case one was missed):
#   open issue or PR anywhere in the org      → added to the project
#   open issue without status, or still Done  → Todo   (reopened)
#   open pull request without status or Todo  → In Progress
#   closed issue, closed or merged PR         → Done
set -euo pipefail

ORG=pinkha-app
NUMBER=${PROJECT_NUMBER:-1}

project=$(gh api graphql -f query='
  query($org:String!,$n:Int!){organization(login:$org){projectV2(number:$n){
    id field(name:"Status"){... on ProjectV2SingleSelectField{id options{id name}}}}}}' \
  -F org="$ORG" -F n="$NUMBER")
pid=$(jq -r '.data.organization.projectV2.id' <<<"$project")
field=$(jq -r '.data.organization.projectV2.field.id' <<<"$project")
option() { jq -r --arg n "$1" '.data.organization.projectV2.field.options[] | select(.name==$n) | .id' <<<"$project"; }
TODO=$(option "Todo"); DOING=$(option "In Progress"); DONE=$(option "Done")

added=0
for repo in $(gh repo list "$ORG" --no-archived --limit 100 --json name -q '.[].name'); do
  for id in $(gh api graphql --paginate -f query='
      query($owner:String!,$name:String!,$endCursor:String){repository(owner:$owner,name:$name){
        issues(states:OPEN,first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{id}}}}' \
      -F owner="$ORG" -F name="$repo" -q '.data.repository.issues.nodes[].id') \
    $(gh api graphql --paginate -f query='
      query($owner:String!,$name:String!,$endCursor:String){repository(owner:$owner,name:$name){
        pullRequests(states:OPEN,first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{id}}}}' \
      -F owner="$ORG" -F name="$repo" -q '.data.repository.pullRequests.nodes[].id'); do
    # Idempotent: adding an item already in the project returns the existing one.
    gh api graphql -f query='mutation($p:ID!,$c:ID!){addProjectV2ItemById(input:{projectId:$p,contentId:$c}){item{id}}}' \
      -F p="$pid" -F c="$id" >/dev/null
    added=$((added+1))
  done
done
echo "open issues and pull requests checked: $added"

changed=0
while IFS=$'\t' read -r item kind state status; do
  want=""
  case "$kind:$state" in
    Issue:OPEN)             [[ "$status" == "" || "$status" == "Done" ]] && want=$TODO ;;
    PullRequest:OPEN)       [[ "$status" == "" || "$status" == "Todo" ]] && want=$DOING ;;
    *:CLOSED|*:MERGED)      [[ "$status" != "Done" ]] && want=$DONE ;;
  esac
  [[ -z "$want" ]] && continue
  gh api graphql -f query='mutation($p:ID!,$i:ID!,$f:ID!,$o:String!){
      updateProjectV2ItemFieldValue(input:{projectId:$p,itemId:$i,fieldId:$f,value:{singleSelectOptionId:$o}}){projectV2Item{id}}}' \
    -F p="$pid" -F i="$item" -F f="$field" -F o="$want" >/dev/null
  changed=$((changed+1))
done < <(gh api graphql --paginate -f query='
    query($org:String!,$n:Int!,$endCursor:String){organization(login:$org){projectV2(number:$n){
      items(first:100,after:$endCursor){pageInfo{hasNextPage endCursor} nodes{id
        content{__typename ... on Issue{state} ... on PullRequest{state}}
        fieldValueByName(name:"Status"){... on ProjectV2ItemFieldSingleSelectValue{name}}}}}}}' \
    -F org="$ORG" -F n="$NUMBER" \
    -q '.data.organization.projectV2.items.nodes[] | select(.content.__typename=="Issue" or .content.__typename=="PullRequest")
        | [.id, .content.__typename, .content.state, (.fieldValueByName.name // "")] | @tsv')
echo "statuses corrected: $changed"
