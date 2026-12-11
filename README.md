# dotfiles

All my settings, managed by chezmoi!

## Quick Start

### wsl2

- Create `.wslconfig` in `%UserProfile%` as:
    ```
    [wsl2]
    # choose some value that makes sense
    memory=32GB

    # Sets additional kernel parameters, in this case enabling older Linux base
    # images such as Centos 6
    # kernelCommandLine = vsyscall=emulate

    [experimental]
    autoMemoryReclaim=gradual
    sparseVhd=true
    ```
  - If you don't do this step first: https://superuser.com/a/1834374/485811
- Install the latest Ubuntu LTS from the Microsoft Store.

### chezmoi

```
# "--classic" mode gives apps more permissions
sudo snap install --classic chezmoi

chezmoi init --apply --verbose https://github.com/ntextreme3/dotfiles.git
```

To make changes to this repo, install the pre-commit hooks (`uv` comes from the step above):

```
uv tool install prek
chezmoi cd && prek install
```

## Full Setup

Basically, my target when getting a new PC / laptop.

Some things, like the PC settings that only happen once every few years, aren't worth automating. It's quick enough to record which settings I like here.

Other things, like the dotfiles and such, I'll re-run whenever I setup a new VM, which can be frequent.

### BIOS

- disable default fn keys
- swap fn and ctrl

### OS

- trackpad scroll = down moves down
- do all windows updates
- set system dark mode
- set accent color #9BCC29
- set background (fill)
- update explorer to show file extensions and hidden items
- disable windows aero shake
    - `gpedit.msc > User Config > Admin Templates > Desktop > Turn off Aero Shake`
- restore documents and pictures

### Install

- password manager
- Cascadia Code NF - https://github.com/microsoft/cascadia-code (or Fira Code)
- Logseq - https://logseq.com/
- Sublime Text 3 - http://sublimetext.com/3
- vs code

#### Microsoft Store

- Windows Terminal
- Slack

### Windows Terminal

- <details>
    <summary>Copy settings (or use these for some good defaults)</summary>

    ```jsonc
    {
        "$help": "https://aka.ms/terminal-documentation",
        "$schema": "https://aka.ms/terminal-profiles-schema",
        "actions":
        [
            {
                "command":
                {
                    "action": "prevTab"
                },
                "id": "User.prevTab.0"
            },
            {
                "command":
                {
                    "action": "nextTab"
                },
                "id": "User.nextTab.0"
            },
            {
                "command":
                {
                    "action": "scrollToMark",
                    "direction": "previous"
                },
                "id": "User.ScrollToPreviousMark"
            },
            {
                "command":
                {
                    "action": "scrollToMark",
                    "direction": "next"
                },
                "id": "User.ScrollToNextMark"
            },
            {
                "command":
                {
                    "action": "sendInput",
                    "input": "\n"
                },
                "id": "User.SendNewLine"
            }
        ],
        "copyFormatting": "none",
        "copyOnSelect": true,
        "defaultProfile": "{d8e96812-b789-5068-a5ae-10b2fb53e95f}",
        "keybindings":
        [
            {
                "id": "User.prevTab.0",
                "keys": "ctrl+pgup"
            },
            {
                "id": "User.nextTab.0",
                "keys": "ctrl+pgdn"
            },
            // Disabled these for now because I pretty much just use tmux, and
            // these interfere with tmux resize-pane default keybindings
            // {
            //     "id": "User.ScrollToPreviousMark",
            //     "keys": "ctrl+up"
            // },
            // {
            //     "id": "User.ScrollToNextMark",
            //     "keys": "ctrl+down"
            // },
            {
                "id": "Terminal.CopyToClipboard",
                "keys": "ctrl+c"
            },
            {
                "id": "Terminal.PasteFromClipboard",
                "keys": "shift+insert"
            },
            {
                "id": "User.SendNewLine",
                "keys": "shift+enter"
            }
        ],
        "newTabMenu":
        [
            {
                "type": "remainingProfiles"
            }
        ],
        "profiles":
        {
            "defaults":
            {
                "autoMarkPrompts": true,
                "showMarksOnScrollbar": true
            },
            "list":
            [
                {
                    "commandline": "%SystemRoot%\\System32\\WindowsPowerShell\\v1.0\\powershell.exe",
                    "guid": "{61c54bbd-c2c6-5271-96e7-009a87ff44bf}",
                    "hidden": false,
                    "name": "Windows PowerShell"
                },
                {
                    "commandline": "%SystemRoot%\\System32\\cmd.exe",
                    "guid": "{0caa0dad-35be-5f56-a8ff-afceeeaa6101}",
                    "hidden": false,
                    "name": "Command Prompt"
                },
                {
                    "font":
                    {
                        "face": "Cascadia Code NF"
                    },
                    "guid": "{963ff2f7-6aed-5ce3-9d91-90d99571f53a}",
                    "hidden": true,
                    "name": "Ubuntu-24.04",
                    "source": "Windows.Terminal.Wsl"
                },
                {
                    "bellStyle":
                    [
                        "window",
                        "taskbar"
                    ],
                    "colorScheme": "Campbell",
                    "font":
                    {
                        "face": "Cascadia Code NF"
                    },
                    "guid": "{d8e96812-b789-5068-a5ae-10b2fb53e95f}",
                    "hidden": false,
                    "name": "Ubuntu 24.04.1 LTS",
                    "source": "CanonicalGroupLimited.Ubuntu24.04LTS_79rhkp1fndgsc"
                }
            ]
        },
        "schemes": [],
        "tabSwitcherMode": "disabled",
        "themes": []
    }
    ```
  </details>

### Slack

- unset 'shift+enter' to send in code mode
- set noise to 'Ding'

### vs-code

> [!WARNING]
> Launching from WSL might not work without updating everything

- settings sync
- update extensions

### Sublime Text 3

- copy `%APPDATA%/Sublime Text 3` from old laptop
    - restore drafts
    - <details>
        <summary>restore settings (the "User" package, or merge with this:)</summary>

        ```json
        {
            "default_line_ending": "unix",
            "highlight_modified_tabs": true,
            "index_files": true,
            "translate_tabs_to_spaces": true,
            "update_check": false,
            "word_wrap": true,
            // '0' wraps at window size
            "wrap_width": 0
        }
        ```
    - install Package Control (probably manually, bc proxy)
    - package Control should install all extensions from settings
- open files + drafts from original
- register with my Personal license



</details>

## Startup Apps

Run `shell:startup` and add shortcuts.

## Smoke Tests

- wsl2
    - setup new venv
    - install numpy
    - git pull and commit
    - apt update
    - tmux session and restore
    - `code .` from in wsl

## Tests

Shell function and script tests live in `tests/` (ignored by chezmoi) and use [bats](https://github.com/bats-core/bats-core). The pre-commit hook runs them when `dot_profile`, `dot_profile.d/`, `dot_bashrc`, `dot_bashrc.d/`, `dot_local/bin/`, or `tests/` changes. To run manually:

```sh
prek run bats --all-files
```

## Notes

You might also want to consider merging / copying `~/.bash_history` from other PCs. Below does NOT necessarily preserve timestamp order, but should be good enough if the history files are roughly in order.

```sh
cp ~/.bash_history ~/.bash_history.backup
cat .bash_history.backup.1 .bash_history.backup.2 .bash_history.backup.n \
  > .bash_history.merged
```

Inspect `.bash_history.merged` and if all looks good

```
history -c
history -r .bash_history.merged
history -w
```

### Release-delayed externals

Externals that track GitHub releases use `.chezmoitemplates/github-release-asset-url`, which picks the newest stable release at least 7 days old so a compromised release has time to be pulled first. It makes a couple of GitHub API calls per external, which can hit the 60/hour unauthenticated limit; set `GITHUB_TOKEN` (or `CHEZMOI_GITHUB_ACCESS_TOKEN`) to avoid it.

### Runtimes (mise)

[mise](https://mise.jdx.dev) manages node (LTS), go, and most CLI tools (see `[tools]`); pin a project's go version with `mise use go@1.23` (writes `mise.toml`) and add other runtimes under `[tools]` in `~/.config/mise/config.toml`. It honors the same 7-day release delay via `minimum_release_age`. `chezmoi apply` runs `mise install` and `mise upgrade` when that config changes and on the first apply of each week.

### chezmoi layers

Shell config is split into numbered chezmoi layers: each chezmoi source dir puts one or more numbered directories in `~/.profile.d/` and `~/.bashrc.d/` (see the `chezwork` alias in `30-alias.sh`). This repo's chezmoi layer is `10-base`. chezmoi layers load in number order, so a higher one wins.

* `~/.profile.d/<chezmoi-layer>/*.sh` sets PATH. Add a directory with `path_prepend DIR`, which puts it first and removes any other copy. That's how a higher chezmoi layer replaces a script from `~/.local/bin`. These files must be POSIX sh, because dash may run `~/.profile`.
* `~/.bashrc.d/<chezmoi-layer>/*.sh` holds interactive setup: aliases, prompt, completion, mise.

`~/.profile` loads the `~/.profile.d` chezmoi layers in every login shell. `~/.bashrc` loads them too if PATH is missing any of their directories, for example in a shell that never read `~/.profile`.

Caveats:

* In interactive shells, mise's tool directories come before the chezmoi layers' directories.
* cron jobs and systemd units don't load any of this.

### File picker

`prefix+F` (tmux) / `prefix+shift+f` (herdr) opens `~/.local/bin/file-picker` in a popup: fzf over the pane's directory with a preview (bat for files, tree for dirs). `Tab` marks multiple picks, `Enter` types them into the pane — as `@path` mentions when the pane runs Claude, shell-escaped otherwise.

To search elsewhere without leaving the popup: `alt-u` goes up a directory, `alt-g` jumps to the repo root, `alt-o` goes into the highlighted directory (or a file's directory), `alt-r` picks a recent directory with `cdr-pick` (the picker behind `cdr`), and `alt-.` returns to the pane's directory. `alt-t` cycles between listing files, directories, or both (the current mode is in the border label), and `alt-s` sends the directory being searched. Picks outside the pane's directory are sent as absolute paths.

## Teardown

Reminder to purge old pc. Check the Teardown note.
