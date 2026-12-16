# nadll/dotfiles

My macOS setup in one repository: zsh with oh-my-zsh and powerlevel10k, Homebrew, git, fzf, tmux,
iTerm2, VS Code and Claude Code, themed with Catppuccin Mocha.

One command turns a fresh Mac into a familiar one, and the repository stays the place where every
change is made, so it can be pushed and pulled to the next machine.

## What this is

A collection of config files, one folder per tool (`zsh`, `git`, `tmux`, `fzf`, `iterm2`, `code`,
`claude`, ...). `install.sh` installs Homebrew and the packages in `brew/Brewfile`, then runs each
folder's `configure.sh`, which links the files into your home folder.

Files in `~` become **symlinks** into the repository: edit a file in the repo, or through its link,
and the change is already in git.

## Who it's for

- **Me**, setting up a new Mac or keeping two Macs in sync.
- **Anyone curious** about a documented macOS terminal setup who wants to borrow a single alias,
  function, setting or theme without adopting the whole thing.

!!! note "Take only what you need"
    Every page says which file a setting lives in, so you can read and copy one piece on its own.
    Running `install.sh` is only needed if you want the whole setup.

## Principles

- **One command:** `./install.sh` on a fresh Mac; run it again any time, it only changes what's missing.
- **Safe to try:** `--dry-run` shows every change first, and existing files are backed up before they are replaced.
- **No secrets in the repository:** name, email, signing key, SSH hosts and work settings live in
  `*.local` files that stay on the machine.
- **Documented:** these pages list the keys, aliases and tools, written from the config files.
- **One look:** Catppuccin Mocha in iTerm2, tmux, VS Code, bat, fzf, btop, `ls` colors, the prompt and Claude Code.

## What you get

| Area | Tools |
|---|---|
| **Shell** | zsh, oh-my-zsh, powerlevel10k, zsh-autocomplete, aliases, functions and scripts |
| **Search & navigation** | fzf, fd, ripgrep, zoxide, eza, bat |
| **Git** | Config with aliases, delta, lazygit, tig |
| **Terminal** | iTerm2 profiles, tmux with plugins |
| **Editors** | VS Code settings and extensions, Vim |
| **macOS** | Preferences script, text-field key bindings, a read-only security check |
| **AI** | Claude Code settings, status line, hooks and theme |
| **Apps** | Homebrew casks: browsers, messengers, VPN, password manager and more |

## Install

```sh
xcode-select --install
git clone https://github.com/nadll/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh            # add --dry-run to only see what it would do
```

The full steps and options are in [Internals](internals.md).

## Where to go next

- [Overview](overview.md): the most used keys and commands on one page.
- [zsh](zsh.md) and [Aliases & functions](shell.md): the command line.
- [Git](git.md): aliases, settings, lazygit and tig.
- [iTerm2](iterm2.md) and [tmux](tmux.md): the terminal.
- [Tools](tools.md): everything the Brewfile installs.
- [Claude Code](claude-code.md): settings, status line, hooks, sandboxes.
