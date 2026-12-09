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
  container. **Not yet run on real Ubuntu Desktop.**

## In progress
- Nothing half-done. Waiting for the Beelink to arrive.

## Next step
1. Test `bootstrap.sh` in an Ubuntu Desktop 26.04 VM on the laptop (desktop step, RDP from Remmina,
   text-mode boot, `START_STACK=no` path) before the hardware arrives.
2. Docker stack (repo `docker`) for a second machine:
   - `.env` paths hold `/home/pi` (`MOVIES_PATH`, `MOVIES_ARCHIVE_PATH`, `DOWNLOADS_PATH`);
     `KEYSYNC_SSH_DIR` defaults to `/home/pi/.ssh` in `docker-compose.yml`. Make them per-machine
     (`$HOME`-relative) so one `.env` works on both.
   - Pi-only commands: bot `vitals` / health-report use `vcgencmd` (throttling, temperature): add
     PC equivalents (`sensors`), skip cleanly when absent.
   - Check every image has an amd64 build (most are multi-arch).
3. Switch-over checklist (one evening):
   - Give homeserver the Pi's address **192.168.1.11** (router DHCP reservation), so port forwards,
     WireGuard, SMB paths, the laptop's `from=192.168.1.11` key rule and `ssh opi` keep working.
   - Stop the Pi's stack; copy the stack's data (config folders and named volumes: Home Assistant,
     WireGuard keys, letsencrypt, qBittorrent, crowdsec, ...) and the media folders to homeserver.
   - Re-run bootstrap on homeserver and answer **y** to *Start the stack*; check every container.
   - Claude Remote Control: both machines can run it; retire opi's (and its claude-signin, which
     would keep sending Telegram sign-in links) once homeserver works.
   - `claude-home/CLAUDE.md`: add a *homeserver* section (machine table, specs, rules) next to *Pi only*.
