# dotsync-whitelist

Whitelist-driven dotfile sync. `bin/dotsync` copies only the paths listed in
`conf/dotsync.toml`, so machine-local files stay on the machine that made them.

## Quick start

```sh
git clone https://github.com/ikasamitabh/dotsync-whitelist.git
cd dotsync-whitelist
./bin/dotsync --list
./bin/dotsync --source "$HOME" --dry-run
```

## Options

| Flag | Default | Meaning |
| --- | --- | --- |
| `-c`, `--config PATH` | `conf/dotsync.toml` | config file to read |
| `-s`, `--source DIR` | `$HOME` | tree the copies come from |
| `-t`, `--target DIR` | `sync.target` | staging tree the copies land in |
| `-d`, `--dry-run` | off | print the plan, copy nothing |
| `-l`, `--list` | off | print whitelisted paths and exit |
| `-h`, `--help` | | usage text |

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | finished, all entries handled |
| 1 | bad flag or missing argument |
| 2 | config unreadable, or `sync.target` missing |
| 3 | source tree does not exist |

## Config

```toml
[sync]
target = "staging"

[whitelist]
include = ["bash/bashrc", "vim/vimrc", "git/gitconfig"]

[ignore]
paths = ["*.swp", "*.bak"]
```

## Sample run

```console
$ ./bin/dotsync --source "$HOME" --dry-run
plan bash/bashrc -> staging/bash/bashrc
plan vim/vimrc -> staging/vim/vimrc
skip git/gitconfig (absent)
```

## Tests

```sh
./tests/run_tests.sh
```
