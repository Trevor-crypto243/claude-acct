# LinkedIn post

Ready to paste. Attach `docs/screenshot.png` as the post image.

---

## Post

Claude Code can only hold one account at a time. So I built the switcher it is missing.

Here is the problem. Claude Code stores exactly one credential on disk. That makes
`claude auth login` destructive: sign into a second account and the first one is
gone. If you run a Max or Team plan for work and a Pro plan of your own, hitting a
weekly limit at 2pm means a browser round trip every single time you want to keep
moving.

I checked the CLI before assuming. On v2.1.278 the entire auth surface is three
commands: login, logout, status. One slot. No switching.

So I wrote `claude-acct`. One browser login per account, ever. After that, switching
takes milliseconds:

  claude-acct save work
  claude-acct login personal
  claude-acct use personal

The obvious approach would have been CLAUDE_CONFIG_DIR, pointing Claude Code at a
second config directory. I did not do that, and the reason is the interesting part.

That directory is not just a credential. It holds your settings, your session
history, your memory directory, your MCP server config, and your plugins. Fork it
and you fork all of it. Your memory diverges. `--resume` stops seeing half your
sessions. Every MCP server needs configuring twice. You solve authentication and
quietly break continuity.

So `claude-acct` swaps only the credential file and leaves one config directory
shared. Same memory, same history, same MCP servers, different identity. Plain
`claude` keeps working with no environment variable and no alias.

Two details I am glad I thought about before shipping:

Claude Code rewrites the credential file when it refreshes an access token. A naive
swapper would overwrite that with a stale copy and eventually hand you a dead
refresh token. So every switch syncs the live file back into the outgoing slot
first.

And the tool never prints, parses, or transmits a token. Credentials are only ever
copied between files on your own disk, in a directory locked to 700 with every file
at 600, with a rolling backup before each swap.

Small tool. Maybe 130 lines of bash. But it turns a daily interruption into a
command I do not think about, and that is usually the best kind of thing to build.

It ships with install paths for curl, npm, npx, apt, Homebrew and make, and it is
MIT licensed.

Repo, with the full write-up on how it works and why:
https://github.com/Trevor-crypto243/claude-acct

If you run more than one Claude account, try it and tell me what breaks. And if you
are on the Claude Code team and want to fold this into the CLI proper, take it, it
is MIT, no attribution needed. I would rather this stop being necessary.

#ClaudeCode #DeveloperTools #CLI #OpenSource #Anthropic #BuildInPublic

---

## Shorter variant

Some notes for a tighter feed. Same image, same link.

Claude Code holds one account at a time. `claude auth login` is destructive: sign
into a second account and the first is gone.

I have a Team plan for work and a Pro plan of my own. Hitting a weekly limit meant a
browser round trip every time I wanted to keep working.

So I built `claude-acct`. One browser login per account, ever. After that:

  claude-acct use personal

Milliseconds, no browser.

The trick was what NOT to do. The obvious fix is CLAUDE_CONFIG_DIR, but that forks
your settings, memory, history and MCP config along with the credential. You would
solve auth and break continuity. So this swaps only the credential file and keeps
one shared config.

130 lines of bash. MIT. curl, npm, npx, apt, brew and make.

https://github.com/Trevor-crypto243/claude-acct

Built something small that removes a daily interruption? Those are my favourite.

#ClaudeCode #DeveloperTools #OpenSource

---

## Notes for posting

- Attach `docs/screenshot.png`. Posts with an image consistently out-reach text only.
- The first two lines are what shows before "see more", so they carry the hook.
- LinkedIn strips markdown. The indented commands above will post as plain text,
  which reads fine. Do not bother with backticks, they render literally.
- Best windows for a developer audience are Tuesday to Thursday, roughly 8am to 10am
  in the timezone where most of your network sits.
- Reply to your own post with the install one liner once it has some traction. It
  gives the algorithm a second surface and saves people a click.

## Call to action

The post ends on a deliberate two part ask:

1. **Try it and report back.** "Tell me what breaks" invites a specific, low effort
   reply, which pulls more comments than "let me know what you think".
2. **An open handoff to Anthropic.** Offering the code to the Claude Code team
   under MIT with no attribution is the line most likely to travel, because it
   signals the work was about fixing the problem rather than owning it.
