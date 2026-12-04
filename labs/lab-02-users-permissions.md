# Lab 02 - Users, Groups & Permissions 🟢
**Time:** 40 min · **Needs:** Linux VM with sudo

## Goal
Create a shared directory where team members can collaborate but others cannot read.

## Steps
```bash
sudo groupadd devteam
sudo useradd -m -s /bin/bash -G devteam alice
sudo useradd -m -s /bin/bash -G devteam bob
sudo useradd -m -s /bin/bash carol          # NOT in devteam
sudo passwd alice ; sudo passwd bob ; sudo passwd carol

sudo mkdir /srv/project
sudo chown root:devteam /srv/project
sudo chmod 2770 /srv/project                # setgid + rwx for owner/group, none for others
```
Test:
```bash
sudo -u alice bash -c 'echo "from alice" > /srv/project/a.txt'
sudo -u bob   cat /srv/project/a.txt        # works
sudo -u carol cat /srv/project/a.txt        # Permission denied
ls -l /srv/project                          # file group should be devteam (setgid)
```
ACL extension: give carol read-only access.
```bash
sudo setfacl -m u:carol:rx /srv/project
sudo setfacl -m u:carol:r  /srv/project/a.txt
getfacl /srv/project
```

## Verify
carol can read but not write; new files keep group `devteam`.

## Cleanup
```bash
sudo userdel -r alice ; sudo userdel -r bob ; sudo userdel -r carol
sudo groupdel devteam ; sudo rm -rf /srv/project
```

## Challenge
Allow bob to run only `systemctl restart nginx` through a `/etc/sudoers.d/` file (use `visudo -f`).
