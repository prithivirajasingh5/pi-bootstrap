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
- 2026-12-11 Daily restic backup of the stack's runtime data to pCloud `/backups/stack-restic`
  (docker repo `backup/README.md`, `host/stack-backup.sh`, `host/stack-restore.sh`, timer 03:30 via
  bootstrap; stops HA/qBittorrent/CrowdSec ~1 min; Telegram on failure). Tested on opi: 2 snapshots,
  systemd run, restore to a scratch folder matches (owners, permissions), forced failure alerts.
  Bootstrap asks *Restore data from pCloud?* (default yes) on a machine that never ran the stack.
  Round trip also tested in a scratch `/home/user/...` copy (local repository).

## In progress
- Laptop VM test of the restore: blocked, the laptop doesn't wake (off, not on the LAN; WoL got no
  answer 2026-12-11). Needs its power button pressed once. `switch.laptop_plug` (Tuya) has been
  unavailable in HA since 2026-12-02, so it can't be power-cycled remotely either.

## Next step
1. Once the laptop is up: VM test (`~/vmtest` there): real `docker-compose.yml` on Ubuntu's
   Compose 2.40 (paths -> `/home/user`), build the stack-backup image on x86, restore round trip.
2. `PCLOUD_PASS` / `PCLOUD_USER` still in `.env`: remove once nothing else needs them (ask owner).
3. Laptop: add Remmina (`remmina`, `remmina-plugin-rdp`) to laptop-bootstrap.
4. Pi-only readings: bot `vitals` / health-report use `vcgencmd`; add PC equivalents (`sensors`).
   Check every image has an amd64 build.
5. Switch-over evening: give homeserver 192.168.1.11 (router DHCP reservation); on opi run
   `host/stack-backup.sh`, then stop its stack; on homeserver run bootstrap (restore: yes, start:
   yes); check every container; retire opi's Claude Remote Control and claude-signin;
   `claude-home/CLAUDE.md`: add a *homeserver* section.
