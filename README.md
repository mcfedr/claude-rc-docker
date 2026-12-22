# claude-rc-docker

A small arm64 image that runs [Claude Code Remote Control](https://code.claude.com/docs/en/remote-control)
as a service, for coding sessions driven from claude.ai/code or the Claude mobile app.

It has Claude Code from the stable apt channel, git, gh, ssh, kubectl, jq, ripgrep, python3, a C toolchain, and
[fnm](https://github.com/Schniz/fnm) and rustup. There is no sudo, so anything else that sessions need has to be
added to the `Dockerfile`.

The first start installs the current Node LTS and stable Rust into the home volume. After that they are updated
from a session, with `fnm install --lts` and `rustup update`. A `.node-version` or `.nvmrc` selects the Node version
in a project.

## Running

The container runs as uid 1000 and needs a TTY and stdin.

| Path | Purpose |
|---|---|
| `/home/agent` | Claude login, settings and session history, git and gh config. Must persist. |
| `/work` | Working directory for sessions |

```shell
docker run -it -v claude-home:/home/agent -v "$PWD":/work ghcr.io/mcfedr/claude-rc
```

The first run asks to log in, to trust `/work` and to enable Remote Control. Remote Control needs a claude.ai
login; API keys and `claude setup-token` tokens don't work. When the login expires the container restarts and
waits for a new one.

Arguments are passed on to `claude remote-control`, e.g. `--permission-mode=auto`.

## Releases

Each push to `main`, and a weekly schedule, publishes `ghcr.io/mcfedr/claude-rc:<claude version>-<build number>`.
Auto-update is disabled in the image.
