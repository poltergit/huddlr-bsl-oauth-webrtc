# Huddlr — OAuth 2.0 & WebRTC with BSL

Huddlr is a browser-based group video-calling and real-time chat application built with **Bonezegei Scripting Language (BSL)**. The BSL HTTP server handles Google and GitHub OAuth 2.0 sign-in, secure sessions, and WebSocket signaling. The browser uses WebRTC for peer-to-peer audio/video and a WebSocket channel for signaling and chat.

> **Laboratory target:** BSL v1.3.4. Verify your installed runtime with `bonezegei --version`.

## Features

- Google OAuth 2.0 and GitHub OAuth sign-in.
- Server-side OAuth state validation and authorization-code exchange.
- HttpOnly, Secure, SameSite=Lax session cookie.
- Authenticated WebSocket signaling.
- Peer-to-peer WebRTC audio/video, participant tiles, camera and microphone controls.
- Multi-user text chat (application capacity is intended for up to eight participants).
- Responsive login, call-stage, and chat layouts.

## Repository layout

```text
.
├── app.bzg                 # BSL HTTPS server, OAuth routes, sessions and signaling
├── config.example.bzg      # Safe configuration template (no credentials)
├── config.bzg              # Local-only secrets; intentionally git-ignored
├── package.json            # BSL package manifest
├── public/
│   └── index.html          # Login, video-call and chat client
└── cert/                   # Local-only TLS certificate and private key
```

## Prerequisites

- Bonezegei Scripting Language **v1.3.4**.
- Git.
- OpenSSL for local self-signed certificate generation.
- Google and GitHub OAuth applications for authentication testing.
- A modern browser with WebRTC support.

Check the runtime:

```powershell
bonezegei --version
```

## Setup on Windows (PowerShell)

Run these commands from the repository root.

### 1. Install project dependencies

```powershell
bzg install
```

### 2. Create your private configuration and TLS files

A helper script creates local `config.bzg` (only if it does not already exist) and generates a localhost certificate with a Subject Alternative Name:

```powershell
.\scripts\setup-local.ps1
notepad config.bzg
```

The script requires OpenSSL on PATH. Replace all four OAuth placeholders in `config.bzg` with your provider credentials. Do not commit `config.bzg` or anything under `cert/`.

If you prefer manual setup, copy `config.example.bzg` to `config.bzg` and follow the OpenSSL command below.

### 3. Configure Google OAuth

In Google Cloud Console:

1. Select or create a project.
2. Configure the OAuth consent screen and add the intended testers.
3. Create an OAuth Client ID of type **Web application**.
4. Add this authorized redirect URI: `https://localhost/google-callback`.
5. Copy the client ID and client secret into your local `config.bzg`.

### 4. Configure GitHub OAuth

In GitHub **Settings → Developer settings → OAuth Apps**:

1. Create an OAuth App.
2. Set the homepage URL to `https://localhost`.
3. Set the authorization callback URL to `https://localhost/github-callback`.
4. Copy the client ID and generate a client secret; put both in local `config.bzg`.

For a different hostname, update `baseUrl`, `googleRedirectUri`, and `githubRedirectUri` consistently in `config.bzg` and in both OAuth provider dashboards.

### 5. Generate local TLS certificates

The BSL server expects these relative paths:

- `cert/cert.pem`
- `cert/key.pem`

Generate them with OpenSSL:

```powershell
New-Item -ItemType Directory -Force cert | Out-Null
openssl req -x509 -newkey rsa:4096 -keyout cert/key.pem -out cert/cert.pem -sha256 -days 365 -nodes -subj "/CN=localhost"
```

Confirm both files exist:

```powershell
Get-ChildItem cert
```

The certificate is self-signed, so your browser will show a trust warning on first visit. Only bypass that warning for your own local development environment. Never upload the private key.

### 6. Start Huddlr

```powershell
bzg run
```

When TLS initialization succeeds, the server should print:

```text
Open https://localhost
```

Open [https://localhost](https://localhost) in your browser. On Linux, binding to port 443 may require elevated privileges; alternatively, configure an available unprivileged port and update the callback URLs.

## Architecture and implementation

### BSL server — `app.bzg`

- Serves `public/index.html`.
- Starts Google and GitHub authorization flows and validates OAuth state on callback.
- Exchanges authorization codes for access tokens and retrieves provider profiles.
- Creates BSL OAuth sessions and sets a Secure, HttpOnly session cookie.
- Protects `/api/me`, logout, and the `/signal` WebSocket endpoint.
- Relays WebRTC offers, answers, ICE candidates, and chat messages between connected participants.

### Browser client — `public/index.html`

- The login view provides branded provider buttons, session-loading feedback, and an error state.
- The call view includes authenticated identity, call status, a responsive participant grid, avatar fallbacks, and media controls.
- The chat panel renders sender identity and message bubbles and becomes a slide-in drawer on narrow screens.
- WebRTC media is peer-to-peer; the BSL server relays signaling and chat rather than forwarding media.

## Security notes

- `config.bzg`, `cert/`, `*.pem`, and `*.key` are ignored by Git.
- `config.example.bzg` contains placeholders and is safe to commit.
- OAuth client secrets and TLS private keys must never be placed in source code, screenshots, issues, or commits.
- If a real credential was ever committed, rotate/revoke it at the provider. Deleting the file or adding it to `.gitignore` does not remove it from Git history.
- Use HTTPS in browser environments that require secure contexts for camera/microphone access.

## Validation and evidence

Run and record the following on the actual submission machine:

| Check | Required evidence | Result |
|---|---|---|
| BSL runtime | `bonezegei --version` showing v1.3.4 | Pending local verification |
| Dependencies | Successful `bzg install` output | Pending local verification |
| TLS/server | Successful `bzg run` and `Open https://localhost` | Pending local verification |
| Google OAuth | Successful sign-in screenshot | Pending live test |
| GitHub OAuth | Successful sign-in screenshot | Pending live test |
| Multi-user call | All group members visible simultaneously | Pending live test |
| Real-time chat | Messages exchanged during the call | Pending live test |

### Screenshots to add

Place genuine, unaltered demonstration screenshots in a repository folder such as `docs/screenshots/`, then embed them here:

- `login.png` — redesigned login screen.
- `google-login.png` — authenticated Google account.
- `github-login.png` — authenticated GitHub account.
- `group-call-chat.png` — full-group call with live chat.

Do not mark these checks complete or add fabricated terminal output. Capture the real results after running the project.

## Group members and contributions

Complete this table with the actual group roster and each member's work before submission. Do not claim contributions that are not reflected in the repository or team records.

| Member | GitHub username | Specific contribution |
|---|---|---|
| [Rossmir Adrian Wong] | LumpestBeefBroth | [Verified contribution] |
| [Jheo Sayson] | [JheoSayson] | [UI/UX Modification] |
| [Phil Marvin Saragoza] | [nysvooo] | [Documentation and testing] |
| [Francis Pulido] | [Zorag] | [Integrated Rooms and Room codes] |
| [Michael Angelo Quinit] | [username] | [Verified contribution] |
| [Patrick Josh Fortich] | patrickfortich | [Added Features] |


## Laboratory demonstration and submission

Record a full-group demonstration showing the server startup, both OAuth flows, all group members joining the call, camera/microphone controls, and live chat. Upload the recording to an approved sharing service and submit both the repository URL and viewable recording URL through MOLE.

## License

See [LICENSE](LICENSE).
