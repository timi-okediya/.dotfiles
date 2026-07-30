# Dotfiles

A modular Zsh toolkit for common development tasks on Linux and WSL.

## Install

Clone the repository wherever you keep your dotfiles, then source its loader
from `~/.zshrc`:

```zsh
source /path/to/.dotfiles/dotfiles.zsh
```

Restart Zsh or run `source ~/.zshrc`. The loader determines its own location,
so the repository does not need to live at `~/.dotfiles`.

## Layout

```text
.
├── dotfiles.zsh       # Loader; source this from .zshrc
├── zsh/
│   ├── aliases/       # Short, optional command aliases
│   ├── functions/     # Namespaced public commands
│   └── lib/           # Internal shared helpers
├── crons/             # Cron examples
└── README.md
```

Each module uses a plain `.zsh` extension and is loaded automatically.

## Commands

| Area | Help command | Examples |
| --- | --- | --- |
| Node.js | `pm.help` | `pm.install`, `pm.dev`, `pm.test` |
| Python environments | `venv.help` | `venv.init uv`, `venv.uv.add requests` |
| Django | `dj.help` | `dj.run`, `dj.migrate`, `dj.test` |
| Flask | `flask.help` | `flask.dev`, `flask.shell` |
| FastAPI | `fastapi.help` | `fastapi.dev`, `fastapi.prod` |
| Docker | `d.help` | `d.ps`, `d.exec`, `dc.up.d` |
| MySQL | `mysql.help` | `mysql.local.shell`, `mysql.docker.start` |
| MongoDB | `mongo.help` | `mongo.status`, `mongo.docker.start` |
| System | `history.help` | `system.update`, `system.ports` |

Short aliases are defined in `zsh/aliases`. They are conveniences only; the
namespaced functions above are the stable interface.

## Configuration

Commands use sensible defaults and can be configured with environment
variables before loading the toolkit. For example:

```zsh
export FASTAPI_APP='src.main:app'
export MYSQL_USER='app_user'
export MONGO_CONTAINER='development-mongo'
```

See the relevant `*.help` command for its supported variables.

## uv

`uv` is supported as an explicit virtual-environment backend. Create an
environment with `venv.init uv`; then use `venv.uv.add`, `venv.uv.remove`,
`venv.uv.sync`, and the other `venv.uv.*` commands to manage packages. These
commands target the active environment or the local `.venv` directory.

## Safety

Some helpers remove data or invoke privileged commands. Review and use these
with care: `d.nuke`, `d.rm-all`, `node.clean`, `dj.clean`, `dj.resetdb`,
`venv.destroy`, and `history.nuke.all`.
