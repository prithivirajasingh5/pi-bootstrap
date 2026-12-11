# PROGRESS — move from the Pi (opi) to the mini PC (homeserver)

Beelink EQi, Intel Core 3 304 (Wildcat Lake), x86-64. OS: **Ubuntu Desktop 26.04 LTS**, user `user`,
hostname `homeserver`, booting to text mode (`desktop on` starts GNOME), optional RDP from the laptop.

## Done
- 2026-12-09 `bootstrap.sh` runs on both machines (one command, same questions + desktop/start ones):
  Ubuntu package names (`docker-compose-v2`, `openssh-server`), curl installed when missing (run with
  `wget`), apt waits for the package lock, Ubuntu security-only updates, NVMe smartd, wired/Wi-Fi
  device found by type, no sleep/suspend, `desktop` command (`desktop.sh`), GNOME Remote Login (RDP),
  stack not started (nor at boot, nor watched) on a new machine unless answered yes.
  Re-run on opi twice: works, idempotent. Package names and grdctl options checked in an ubuntu:26.04
  container.
- 2026-12-09 Tested on a real **Ubuntu Desktop 26.04.1** install (VM on the laptop, autoinstall: user
  `user`, host `homeserver`, kernel 7.0) with `bash <(wget -qO- ...) --no-stack`: all steps pass
  (sudo-rs passwordless sudo, Ubuntu security updates, DNS on `netplan-enp0s2`, zsh, no suspend);
  second run changes nothing; reboot -> text login on the TV (607 MB used, desktop off); `desktop on`
  -> RDP from the laptop shows the GNOME login screen; wrong RDP password refused; `desktop off` works.
  Not covered (needs the secrets bundle, not copied into a VM): GitHub sign-in, clone, unlock, the
  *Start the stack?* question. Those steps are unchanged from the Pi.

- 2026-12-11 No hard-coded `/home/pi` / `pi` left: media and `.ssh` paths are `../../` from
  `~/claude/docker` (right for any user, with sudo too), host units use `@STACK_DIR@`/`@USER@`
  (filled by bootstrap), bootstrap writes `host.env` (bot SSH user). Bootstrap re-run on opi: units
  and every container mount identical, 374 tests pass.
- 2026-12-11 pCloud: rclone native backend with an OAuth token (`PCLOUD_TOKEN`, no expiry) instead
  of WebDAV + password; movie / HA-backup sync switched, no re-upload. HA's backup key saved in
  `.env` (`HA_BACKUP_KEY`).
- 2026-12-11 Restic backup (weekly Tue 03:00 since 2026-12-11 evening; Telegram `homeserver data backup|restore`) of the stack's runtime data to pCloud `/backups/stack-restic`
  (docker repo `backup/README.md`, `host/stack-backup.sh`, `host/stack-restore.sh`, timer 03:30 via
  bootstrap; stops HA/qBittorrent/CrowdSec ~1 min; Telegram on failure). Tested on opi: 2 snapshots,
  systemd run, restore to a scratch folder matches (owners, permissions), forced failure alerts.
  Bootstrap asks *Restore data from pCloud?* (default yes) on a machine that never ran the stack.
  Round trip also tested in a scratch `/home/user/...` copy (local repository).

- 2026-12-11 VM test (Ubuntu Desktop 26.04, Compose 2.40, x86, user `user` uid 1000 like `pi`):
  real `docker-compose.yml` resolves media/.ssh to `/home/user` (as user, under sudo, from another
  folder), `host.env` gives the bot `user@127.0.0.1`; stack-backup image builds on amd64; backup ->
  wipe -> `sudo stack-restore.sh` round trip restores files with owners/permissions, git-tracked files
  untouched, no failure alerts. (Local test repository: the real pCloud backup needs the secrets.)
- 2026-12-11 **Full VM test with the real secrets** (fresh Ubuntu Desktop 26.04.1, owner typed the
  passphrase, restore yes, start no): bundle unlock, gh sign-in, GPG, clone, git-crypt unlock,
  router SSH, then restore of snapshot bb573706 from pCloud. Restored file counts, owners and
  permissions match opi; `git status` clean; no containers started, no timers. Two bugs found and
  fixed: git missing on a fresh desktop (installed early with curl), and `compose run` stopped by
  SIGTTIN when run from a terminal (`</dev/null`; reproduced and verified under `ssh -tt`).

## In progress
- Nothing half-done. Waiting for the Beelink.

## Next step
1. Laptop didn't answer Wake-on-LAN on 2026-12-11 (owner pressed the button). Find out why
   (WoL armed after poweroff?) and why `switch.laptop_plug` (Tuya) is unavailable since 2026-12-02.
2. `PCLOUD_PASS` / `PCLOUD_USER` still in `.env`: remove once nothing else needs them (ask owner).
3. Laptop: add Remmina (`remmina`, `remmina-plugin-rdp`) to laptop-bootstrap.
4. Pi-only readings: bot `vitals` / health-report use `vcgencmd`; add PC equivalents (`sensors`).
   Check every image has an amd64 build.
5. Switch-over evening: give homeserver 192.168.1.11 (router DHCP reservation); on opi run
   `host/stack-backup.sh`, then stop its stack; on homeserver run bootstrap (restore: yes, start:
   yes); check every container; retire opi's Claude Remote Control and claude-signin;
   `claude-home/CLAUDE.md`: add a *homeserver* section.
