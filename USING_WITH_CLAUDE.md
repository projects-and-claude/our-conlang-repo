# Using the verifier with Claude

The verifier is a program, so Claude needs a place to run it. **Claude Code** can run it, either on the web at claude.ai/code or in the desktop app. A plain claude.ai chat can't, because it can't install SWI-Prolog or see this repository.

## Option A: Claude Code on the web (recommended, already set up)

1. Go to **claude.ai/code**.
2. Choose the **Conlang** environment and the repository **projects-and-claude/our-conlang-repo**.
3. Start a session and chat as usual. For example: *"Coin three words for 'river' and check them."*

What's already done:
- The **Conlang** environment now has a setup script that installs SWI-Prolog when a session starts. It hasn't been tested in a fresh session yet. If `swipl` is missing, Claude installs it itself (the skill tells it how).
- The repository has a skill, `.claude/skills/conlang-verify`. It tells Claude to check every word it coins, and how to read the results.
- `CLAUDE.md` points Claude to the spec and the verifier.

Note: the skill and `CLAUDE.md` are only on the branch `claude/funny-cray-ee6spr` until you merge it. Until then, choose that branch when you start a session, or merge it into the main branch first.

## Option B: Claude Code on your own computer

1. Install SWI-Prolog:
   - macOS: `brew install swi-prolog`
   - Debian/Ubuntu: `sudo apt install swi-prolog-nox`
   - Windows: the installer from swi-prolog.org
2. Clone the repository and open Claude Code in it:

   ```bash
   git clone https://github.com/projects-and-claude/our-conlang-repo.git
   ```

   ```bash
   cd our-conlang-repo && claude
   ```

The skill and `CLAUDE.md` load automatically.

## Asking Claude to check words

- *"Is ⟨ɑxɦɑ⟩ valid?"*
- *"Check these words: …"*
- *"Coin a word for X and verify it."*
- *"Generate 20 two-syllable native words."* (Claude uses the generator)

Claude runs `verifier/verify WORD...` and reports native, foreign or invalid, with the reasons.
