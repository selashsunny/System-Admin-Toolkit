# Lab 01 - Linux First Steps 🟢
**Time:** 30 min · **Needs:** Any Linux shell

## Goal
Get comfortable with the shell, files, and getting help.

## Steps
1. Where am I and who am I? `pwd`, `whoami`, `hostname`, `uname -a`, `cat /etc/os-release`
2. Build a tree:
   ```bash
   mkdir -p ~/lab01/{docs,scripts,backup}
   cd ~/lab01
   touch docs/notes.txt scripts/hello.sh
   ls -R
   ```
3. Edit and view: `nano docs/notes.txt` (type text, Ctrl+O, Ctrl+X); `cat`, `head`, `tail`, `less`.
4. Copy/move/delete: `cp docs/notes.txt backup/`, `mv backup/notes.txt backup/notes.bak`, `rm backup/notes.bak`.
5. Search: `grep -rn "text" ~/lab01`, `find ~ -name "*.txt"`.
6. Pipes: `ls -l /etc | wc -l`, `ps aux | grep ssh`, `cat /etc/passwd | cut -d: -f1 | sort`.
7. Help: `man ls`, `ls --help`, `type cd`, `apropos copy`.

## Verify
You can explain the difference between `>` and `>>`, and between `cp` and `mv`.

## Cleanup
`rm -r ~/lab01`

## Challenge
Find the 5 largest files in `/var/log` using only `ls`, `sort`, `head`.
