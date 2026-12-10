# bsdk Container Edition (Docker + noVNC)

A Windows-friendly prototype: Chromium and Tor run in Linux containers; the desktop is viewed in a local browser tab through noVNC.

## Requirements

- Windows 10/11 with Docker Desktop installed and running (WSL 2 backend recommended).
- Hardware virtualization enabled.
- Initial Docker Desktop setup may require administrator permission. Starting this Compose project normally should not.

## Start on Windows PowerShell

1. Extract this folder.
2. Open PowerShell in the `bsdk-container` folder.
3. Create your local environment file and set a unique VNC password (classic VNC authentication uses the first 8 characters):

```powershell
Copy-Item .env.example .env
notepad .env
```

4. Build and start:

```powershell
docker compose up --build -d
```

5. Check startup:

```powershell
docker compose ps
docker compose logs -f tor browser
```

6. Open `http://localhost:6080/vnc.html` and connect using the VNC password from `.env`.
7. In Chromium, visit `https://check.torproject.org/` to verify the Tor exit path.

## Stop / reset

```powershell
docker compose down
```

To remove containers and their writable data:

```powershell
docker compose down --volumes
```

## Network design and limitations

- The browser container shares the Tor container's network namespace.
- The Tor container installs an OUTPUT firewall rule allowing loopback and sockets owned by the `debian-tor` account, then rejecting other container-originated outbound traffic.
- Chromium is explicitly configured to use Tor SOCKS5 and remote DNS resolution.
- noVNC is published only on `127.0.0.1:6080`; it is not intentionally exposed to the LAN.
- This is an experimental prototype, not a Tor Browser replacement. It does not provide Tor Browser's anti-fingerprinting protections. Do not use it for high-risk anonymity.
- The firewall depends on Linux iptables and Docker networking behavior. Verify the firewall and test for leaks in the actual runtime before relying on it. Docker Desktop/WSL host networking and privileged host processes are outside this container firewall's protection.
- The browser uses Chromium's `--no-sandbox` because the container user namespace/sandbox configuration varies across Docker Desktop environments. This reduces defense-in-depth; do not browse untrusted sites with this prototype until a compatible Chromium sandbox configuration is implemented and tested.
- The Tor ControlPort is bound to loopback and cookie authentication is enabled, but a New Identity UI is not included in this first container prototype.

## Troubleshooting

- If the Tor health check never turns healthy, inspect `docker compose logs tor` and confirm outbound connectivity is allowed for Docker Desktop.
- If noVNC does not load, inspect `docker compose logs browser` and confirm port 6080 is not already in use.
- If VNC authentication fails, check the exact password in `.env` and restart with `docker compose up -d --force-recreate`.
