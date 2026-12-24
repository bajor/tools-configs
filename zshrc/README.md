Shared zsh aliases. Source them from `~/.zshrc`:
```zsh
source ~/repos/current/tools-configs/zshrc/aliases.zsh
```

`clauderead`, `agyread` and `openread` start Claude Code, Antigravity CLI and
OpenCode without permission prompts, but deny file-edit tools and commands that
commit, push, rewrite the working tree or start GitHub Actions runs. Arguments
pass through, e.g. `clauderead -p "review this branch"`.

The denies are prefix rules, not a sandbox: shell redirects or `git -C dir commit`
can still write. Edit `_readonly_denied_commands` to change the list for all three.
