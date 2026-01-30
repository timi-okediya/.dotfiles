# .dotfiles

A **clean, dependency-light, namespaced Zsh toolkit** for day-to-day development in wsl ubuntu.

This repo is built around a simple idea:

> **Commands should be discoverable, predictable, and self-documenting.**

No magic. No heavy frameworks. Just well-structured shell code.

---

## Philosophy

- **Namespaced commands** (`pm.*`, `dj.*`, `d.*`, `system.*`)
- **Zero required external dependencies**
- **Help-first UX** (`*.help` for every domain)
- **Auto-detection over configuration**
- **Safe defaults**, destructive commands are explicit

---

## Structure

```text
.dotfiles/
├── dotfiles.zsh              # main entry point
├── aliases/
│   ├── docker.aliases.zsh
│   ├── django.aliases.zsh
│   └── systems.aliases.zsh
├── functions/
│   ├── docker.fn.zsh
│   ├── node.fn.zsh
│   ├── venv.fn.zsh
│   ├── system.fn.zsh
│   ├── django.fn.zsh
│   └── git.fn.zsh
├── lib/
│   └── helpers.zsh
└── scripts/
    └── bin/
