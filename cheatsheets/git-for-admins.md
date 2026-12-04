# 🌿 Git for Admins

```bash
git init ; git clone URL
git status ; git diff ; git add -p ; git commit -m "msg"
git log --oneline --graph ; git blame file
git branch feature ; git switch feature ; git merge feature
git remote add origin URL ; git push -u origin main ; git pull --rebase
git stash ; git stash pop
git restore file ; git revert COMMIT          # safe undo
git tag v1.0 ; git push --tags
```
Track configs: `etckeeper init`, or keep dotfiles/scripts in a repo. **Never commit secrets** - use `.gitignore`, `git-secrets`, or `gitleaks`.
