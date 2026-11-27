# hermes-fly-starter

A reproducible deploy of [Nous Hermes Agent](https://github.com/NousResearch/hermes-agent) on a single Fly.io Machine, defined as code with CDK Terrain (TypeScript). It is the setup I run my own Hermes agent on, with the personal parts removed and the permissions tightened for business use.

What you get:

- **Infrastructure as code**: Fly app, 8 GB volume and Machine, created and destroyed with one command (`infra/main.ts`).
- **Persistent state**: memory, skills and sessions live on the volume at `/opt/data` and survive redeploys.
- **Seeded agent**: `SOUL.md`, `config.yaml`, memories and skills are pushed from `infra/seed/` on deploy, and `backup.sh` pulls them back from the live box.
- **Secrets kept out of state**: keys go straight to Fly secrets from your env or `infra/.env`. They never land in Terraform state or git.
- **Guardrails on by default**: the agent runs as an unprivileged user with no sudo. Approval prompts deny when nobody answers. Subagents never auto-approve dangerous commands. Edits to the agent's own instructions need a human. Tool-loop hard stops are on. Discord is limited to allowlisted channels and users.
- **Task memory**: a `beads-workflow` skill, so multi-step work is tracked as issues with an explicit next step.
- **Department pilots**: `examples/agents/` has Marketing, Finance, HR and Operations role overlays. Each has a trigger, its allowed tools, an approval gate and a test case.

## Deploy

Requires: `flyctl` (logged in), `bun` or `npm`, and OpenTofu or Terraform.

```bash
cd infra
cp .env.example .env            # set OPENAI_API_KEY (any OpenAI-compatible endpoint, see seed/config.yaml)
bun install
TERRAFORM_BINARY_NAME=tofu npx cdktn get          # once: generates .gen/ (null provider)
TERRAFORM_BINARY_NAME=tofu npx cdktn deploy --auto-approve
```

Options (as `TF_VAR_*`):

| variable | default | |
|---|---|---|
| `app_name` | `hermes-agent` | one app per agent/department, e.g. `hermes-finance` |
| `region` | `iad` | Fly region |
| `vm_memory_mb` | `4096` | Machine memory |
| `discord_channels` | empty | comma-separated channel ids, if you use the Discord gateway |

Tear down with `npx cdktn destroy --auto-approve`. This deletes the app and its volume.

## Operate

- `infra/scripts/backup.sh <app>` copies SOUL.md, config.yaml, memories and the local skills from the live machine back into `seed/`.
- `fly ssh console -a <app>` opens a shell on the box. `fly logs -a <app>` streams the gateway logs.
- Add a skill: put it in `infra/seed/skills/<name>/` and list it in `skills.local`, or pin a git repo and commit in `skills.git`.

## How it works

The archived `fly-apps/fly` Terraform provider no longer works: Fly removed the GraphQL volume operations, and its Machines API calls return 401. So each resource is an idempotent `null_resource` that drives `flyctl`, and that keeps the whole lifecycle under `cdktn deploy` / `destroy`. The Machine is replaced when the Dockerfile, size or env changes. The bootstrap step re-runs when `SOUL.md` or `config.yaml` changes.

What gets restored on deploy:

- `SOUL.md` and `config.yaml` are overwritten.
- `memories/` and `skills/` are merged, and files already on the box are never overwritten.
- `skills.git` entries are cloned.
- Session history (`state.db`) and auth files are never part of the seed.

## License

MIT
