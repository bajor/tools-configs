# Read-only agent sessions: the harness runs any command without asking, but
# its file-edit tools and commands that change git history, the working tree
# or GitHub (commits, pushes, workflow runs) are denied.
# ponytail: Denies are command-prefix rules, so shell redirects (echo > f),
# interpreters and `git -C dir commit` can still write; run the harness in an
# OS sandbox with a read-only filesystem if that ever needs to be enforced.
_readonly_denied_commands=(
  "git commit" "git push" "git merge" "git rebase" "git cherry-pick"
  "git revert" "git am" "git apply" "git tag" "git reset" "git restore"
  "git checkout" "git switch" "git stash" "git clean" "git rm" "git mv"
  "gh workflow" "gh run rerun" "gh pr create" "gh pr merge" "gh release create"
)

# Prints its arguments as a JSON array of strings (no escaping: inputs are ours).
_readonly_json_list() {
  local items=$(printf '"%s",' "$@")
  print -r -- "[${items%,}]"
}

clauderead() {
  local -a deny=(Edit Write NotebookEdit
    mcp__plugin_github_github__push_files
    mcp__plugin_github_github__create_or_update_file
    mcp__plugin_github_github__delete_file
    mcp__plugin_github_github__create_branch
    mcp__plugin_github_github__create_pull_request
    mcp__plugin_github_github__merge_pull_request)
  deny+=("Bash("${^_readonly_denied_commands}":*)")
  claude --dangerously-skip-permissions \
    --settings "{\"permissions\":{\"deny\":$(_readonly_json_list "${deny[@]}")}}" "$@"
}

agyread() {
  local -a deny=("write_file(*)" "command("${^_readonly_denied_commands}")")
  agy --dangerously-skip-permissions \
    --settings "{\"permissions\":{\"deny\":$(_readonly_json_list "${deny[@]}")}}" "$@"
}

openread() {
  local bash_rules=$(printf '"%s*":"deny",' "${_readonly_denied_commands[@]}")
  OPENCODE_CONFIG_CONTENT="{\"permission\":{\"*\":\"allow\",\"edit\":\"deny\",\"bash\":{\"*\":\"allow\",${bash_rules%,}}}}" \
    opencode "$@"
}
