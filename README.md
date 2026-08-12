# llm-wiki-skill

Installs the **llm-wiki** agent skill into any project: `SKILL.md`, the
`references/` docs (ingest/query/lint workflows, schema template), and
`scripts/init.sh` to scaffold new wiki projects.

The skill teaches your coding agent (OpenCode, Codex, Claude Code, Cursor, and
70+ others) to build and maintain a persistent, interlinked markdown **wiki**
from your sources — instead of re-deriving a synthesis from scratch on every
question, the way plain RAG / file-upload chat does. See
`skills/llm-wiki/SKILL.md` for the full pattern.

## Install (recommended)

This repo follows the [Agent Skills specification](https://agentskills.io), so
it installs with a single command via [`npx skills`](https://github.com/vercel-labs/skills)
— no cloning, no config:

```bash
npx skills add https://github.com/One4Shell/llm-wiki-skill --skill llm-wiki
```

`npx skills` auto-detects which coding agents you have installed and copies
(or symlinks) the skill into the right directory for each — `.agents/skills/`
for OpenCode/Codex/Cursor/Amp, `.claude/skills/` for Claude Code, and so on.
Add `-a <agent>` to target a specific one, or `-g` to install globally instead
of per-project. See [vercel-labs/skills](https://github.com/vercel-labs/skills)
for the full option list.

## Install (no npm required)

If you'd rather not depend on the `skills` CLI, use the plain shell installer
bundled in this repo instead:

```bash
curl -fsSL https://raw.githubusercontent.com/One4Shell/llm-wiki-skill/main/install.sh | bash
```

To pass options through the pipe, use `bash -s --`:

```bash
curl -fsSL https://raw.githubusercontent.com/One4Shell/llm-wiki-skill/main/install.sh | bash -s -- --claude
```

Or clone and run it locally (no network access needed at install time):

```bash
git clone https://github.com/One4Shell/llm-wiki-skill.git
cd llm-wiki-skill
./install.sh --dir /path/to/your/project
```

### `install.sh` options

```
--dir <path>     Project root to install into (default: current directory)
--path <path>    Custom install path, relative to --dir
                  (default: .agents/skills/llm-wiki)
--claude         Shorthand for --path .claude/skills/llm-wiki
--force          Overwrite existing files (default: skip files that already exist)
-h, --help       Show help
```

Env vars (only used in the `curl | bash` case, i.e. no local checkout):

```
LLM_WIKI_REPO     GitHub "owner/repo" to fetch from (default: baked into install.sh)
LLM_WIKI_BRANCH   Branch/ref to fetch (default: main)
```

Either method never overwrites existing files unless `--force` is passed, so
it's safe to re-run.

## What gets installed

```
skills/llm-wiki/                  # repo layout — also discoverable as .agents/skills/llm-wiki
├── SKILL.md                      # entry point the agent reads
├── scripts/
│   └── init.sh                   # scaffolds a new wiki project (raw/, wiki/, schema file)
└── references/
    ├── schema-template.md        # template for the wiki's own AGENTS.md/CLAUDE.md
    ├── ingest.md                  # workflow: adding a new source to the wiki
    ├── query.md                   # workflow: answering questions from the wiki
    ├── lint.md                    # workflow: health-checking the wiki
    └── index-and-log.md           # conventions for index.md and log.md
```

## After installing

Point your agent at a project containing the skill, then scaffold a new wiki:

```bash
bash .agents/skills/llm-wiki/scripts/init.sh --name "My Wiki" --domain "What it tracks"
```

Your agent will pick up `SKILL.md` from there — walking you through setup,
then ingesting sources and answering queries against the growing wiki.

## License

MIT
