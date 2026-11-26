# Git

Subagents, worktrees and long jobs: `parallel-work.md`.

- **Resume:** `git fetch` first. If the remote is ahead, list the incoming commits and ask before
  `git pull --ff-only`. "0 commits not pushed" from a start-up hook is not a fetch.
- **Commit only on the user's yes.** Small commits, imperative subjects (≤ 72 characters), grouped
  by topic. Then {{PUSH_POLICY}}
- **Stage by path** (`git add <file> …`): other sessions and the user may share this checkout.
  Never `git add -A`, `git add .`, `git commit -a`, a blanket `git checkout -- <glob>`,
  `git reset --hard` or `git clean`, and never rewrite pushed history.
- **A regenerated file that didn't really change** (the same pixels or text, only a newer encoder
  or another machine): compare its decoded content with the committed one and revert it, so the
  commit holds only real changes.
- **A commit is not a release:** change the version number only when the user says this is a
  release, and ask which number (a first public release often restarts it). A game that compares
  versions between players or in save files needs a compatibility step for a renumber: check
  for one first.
- **Clone or push says "Repository not found" or 403:** usually the wrong account, not a wrong
  URL. Run
  `gh auth status`; with several accounts, tell the user which owns the repo and ask. Never switch
  the account (`gh auth switch`) or change global git config without asking: it changes every
  other project too. A one-off clone or push as the right account: `docs/guides/quirks.md`.
- **Secrets:** never paste, write or commit API keys or tokens. Key commands go in a normal
  terminal, never in chat. If a key lands in the chat or a file, tell the user to revoke it.
- **Review tools live in the repo:** a view, capture or measuring script that a later step or
  session re-runs goes in `tools/` from the start, never only in a scratch folder: the next step
  may run on another machine. *Example:* a review script in `tools/` renders the same five cameras
  before and after a change.
- Before ending a session: no uncommitted work left unsaid.
