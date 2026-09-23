# claude-acct

Switch between signed-in Claude Code accounts instantly, without re-running the browser login.

![claude-acct in use](docs/screenshot.png)

## The problem

Claude Code keeps exactly one credential, at `~/.claude/.credentials.json`.

That means `claude auth login` is destructive. Sign into a second account and the
first one is gone, and getting back to it costs another round trip through the
browser. If you hold a Max or Team plan for work and a Pro plan of your own, and
you hit a weekly limit mid-afternoon, you are stuck doing a browser dance every
time you want to keep working.

Claude Code has no built-in account switcher. Verified on v2.1.278:

```
$ claude auth --help
Commands:
  login [options]   Sign in to your Anthropic account
  logout            Log out from your Anthropic account
  status [options]  Show authentication status
```

Login, logout, status. One slot, no switching.

## What this does

`claude-acct` parks each account's credential in a named slot and swaps the live
file when you switch. One browser login per account, ever. After that, changing
accounts is a local file copy that takes milliseconds.

```bash
claude-acct save work     # park the account you are already signed into
claude-acct login personal   # browser once, stored as 'personal'
claude-acct use work      # switch back, no browser
```

## Why not CLAUDE_CONFIG_DIR

The usual advice is to point `CLAUDE_CONFIG_DIR` at a second directory. That works
for auth, but the config directory holds far more than a credential: settings,
session history, your memory directory, MCP server config, and plugins all live
there. Forking it forks all of that. Your memory and history diverge, `--resume`
stops seeing half your sessions, and every MCP server needs configuring twice.

`claude-acct` swaps only `.credentials.json`, so a single `~/.claude` stays intact
and shared. Everything except the identity is common across accounts, and plain
`claude` keeps working with no environment variable and no shell alias.

| | `CLAUDE_CONFIG_DIR` | `claude-acct` |
| --- | --- | --- |
| Credentials separate | yes | yes |
| Settings shared | no | yes |
| Memory and history shared | no | yes |
| MCP servers shared | no | yes |
| Needs an env var or alias | yes | no |

## Install

### curl (any Linux or macOS)

```bash
curl -fsSL https://raw.githubusercontent.com/Trevor-crypto243/claude-acct/main/install.sh | bash
```

Installs to `~/.local/bin`. Set `PREFIX` to change that.

### npm

```bash
npm install -g claude-acct
```

### npx (no install)

```bash
npx claude-acct list
```

Or run it straight from the repo without publishing:

```bash
npx github:Trevor-crypto243/claude-acct list
```

### apt (Debian, Ubuntu)

No PPA yet, so build the package from source. It is a two second build:

```bash
git clone https://github.com/Trevor-crypto243/claude-acct.git
cd claude-acct
make deb
sudo apt install ./build/claude-acct_1.0.0_all.deb
```

### Homebrew (macOS, Linuxbrew)

```bash
brew tap Trevor-crypto243/tap
brew install claude-acct
```

Before the tap exists, install the formula directly:

```bash
brew install --formula ./packaging/homebrew/claude-acct.rb
```

### make

```bash
git clone https://github.com/Trevor-crypto243/claude-acct.git
cd claude-acct
make install          # installs to ~/.local/bin
sudo make install PREFIX=/usr/local   # system wide
```

### Windows

`claude-acct` is a bash script, so it needs a POSIX shell. Windows `cmd.exe` and
PowerShell cannot run it directly. Use one of these:

```cmd
:: WSL, recommended, since Claude Code runs there anyway
wsl bash -c "curl -fsSL https://raw.githubusercontent.com/Trevor-crypto243/claude-acct/main/install.sh | bash"
```

```cmd
:: Git Bash
"C:\Program Files\Git\bin\bash.exe" -c "curl -fsSL https://raw.githubusercontent.com/Trevor-crypto243/claude-acct/main/install.sh | bash"
```

Under WSL the credential path is your Linux home, `~/.claude`, which is the same
one Claude Code uses there.

## Usage

```
claude-acct save <name>     store the currently signed-in account under <name>
claude-acct login <name>    run the browser login, then store it as <name>
claude-acct use <name>      switch the live credential to <name>
claude-acct list            show stored accounts (* marks the active one)
claude-acct current         show which account is live right now
claude-acct rm <name>       forget a stored account
```

### First run

You are already signed into one account, so park it before doing anything else:

```bash
claude-acct save work
claude-acct login personal
claude-acct use work
```

That is the only time a browser opens. From then on:

```bash
claude-acct use personal    # hit a limit, keep working
claude-acct use work        # limit resets, switch back
```

## How it works

Three moving parts, all of them boring on purpose.

**A slot store.** `~/.claude/accounts/<name>.json` is a copy of the credential
file. `<name>.meta` holds a human label, read from `claude auth status --json`, so
`list` can show you which email and plan a slot belongs to without ever opening
the credential itself. The directory is `700` and every file in it is `600`.

**Sync back before switching.** Claude Code rewrites `.credentials.json` whenever
it refreshes an access token. A naive swapper would overwrite that with a stale
copy and eventually hand you a dead refresh token. On every `use`, the live file
is copied back into the outgoing slot first, and the tool tells you when it did.

**Backups.** Each swap writes a timestamped `600` backup into the store before
touching the live file, keeping the last five. If a switch ever goes wrong, the
previous credential is sitting right there.

### What it deliberately does not do

It never prints, parses, or transmits a token. Credentials are only ever copied
between files on your own disk. The only thing it reads out of Claude Code is the
output of `claude auth status --json`, which contains an email, an org name, and a
plan type, and no secret material.

## Caveats

**Running sessions keep their token.** A Claude Code session that is already open
holds its credential in memory. Switching accounts does not reach into it. Start a
new session after switching, and do not switch mid-conversation in another
terminal expecting it to take effect.

**The store holds real credentials.** `~/.claude/accounts` is as sensitive as
`~/.claude/.credentials.json` itself. It lives outside any repository by default.
Never commit it, never sync it to a shared drive, and never copy it to a machine
you do not control.

**One machine.** This is not a way to share a seat. It switches between accounts
you are personally entitled to use, on your own machine, which is exactly what the
browser login would do, only without the browser.

## Requirements

- `bash` 4 or newer
- `python3`, used only to read the email and plan label out of `claude auth status --json`
- Claude Code, obviously, with file-based credentials

On macOS, Claude Code may store credentials in the Keychain rather than in
`~/.claude/.credentials.json`. If that file does not exist on your machine, this
tool has nothing to swap. Check with `ls -l ~/.claude/.credentials.json` first.

## Development

```bash
make check      # bash -n plus shellcheck if installed
make deb        # build the Debian package
make install    # install to ~/.local/bin
```

## Licence

MIT. See [LICENSE](LICENSE).
