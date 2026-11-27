import { App, TerraformStack, TerraformVariable } from "cdktn";
import { Construct } from "constructs";
import * as path from "path";
import { NullProvider } from "./.gen/providers/null/provider";
import { Resource as NullResource } from "./.gen/providers/null/resource";

// Hermes Agent on one Fly Machine with a persistent volume.
// The archived fly-apps/fly Terraform provider no longer works, so each Fly resource is an
// idempotent null_resource that drives flyctl. Auth: `fly auth login` or export FLY_API_TOKEN.
// Secrets never enter Terraform state: scripts/secrets.sh pushes them straight to Fly.
const root = path.resolve(__dirname);

class HermesStack extends TerraformStack {
  constructor(scope: Construct, id: string) {
    super(scope, id);
    new NullProvider(this, "null");

    const appName = new TerraformVariable(this, "app_name", { type: "string", default: "hermes-agent" });
    const region = new TerraformVariable(this, "region", { type: "string", default: "iad" });
    const size = new TerraformVariable(this, "vm_memory_mb", { type: "string", default: "4096" });
    // Optional Discord gateway: comma-separated channel ids the agent may read/answer in.
    const channels = new TerraformVariable(this, "discord_channels", { type: "string", default: "" });
    const A = appName.stringValue;
    const R = region.stringValue;

    const env: Record<string, string> = {
      HERMES_UID: "10000",
      HERMES_GID: "10000",
      DISCORD_ALLOWED_CHANNELS: channels.stringValue,
      DISCORD_HOME_CHANNEL: channels.stringValue,
      DISCORD_ALLOW_ALL_USERS: "false", // allowlist users explicitly; never open the bot to everyone
    };
    const envFlags = Object.entries(env).map(([k, v]) => `-e ${k}=${v}`).join(" ");

    const flyApp = new NullResource(this, "app", {
      triggers: { app: A },
      provisioners: [
        { type: "local-exec", command: `fly apps list --json | grep -q '"Name": *"${A}"' || fly apps create ${A}` },
        // destroy provisioners can only read self.triggers
        { type: "local-exec", when: "destroy", command: "fly apps destroy ${self.triggers.app} -y" },
      ],
    });

    const vol = new NullResource(this, "data", {
      triggers: { app: A, region: R },
      dependsOn: [flyApp],
      provisioners: [{
        type: "local-exec",
        command: `fly volumes list -a ${A} --json | grep -q '"name": *"hermes_data"' || fly volumes create hermes_data -a ${A} -r ${R} -s 8 -n 1 -y`,
      }],
    });

    // Replaced when the Dockerfile, size or env changes. Memory, skills and sessions live on the volume and survive.
    const machine = new NullResource(this, "machine", {
      triggers: { app: A, dockerfile: `\${filesha256("${root}/image/Dockerfile")}`, mem: size.stringValue, env: JSON.stringify(env) },
      dependsOn: [vol],
      provisioners: [{
        type: "local-exec",
        command: [
          `for m in $(fly machine list -a ${A} -q); do fly machine destroy -a ${A} --force $m; done;`,
          `cd ${root}/image && fly machine run . gateway run -a ${A} -r ${R} --name hermes`,
          `--vm-cpu-kind performance --vm-cpus 2 --vm-memory ${size.stringValue} -v hermes_data:/opt/data`,
          `--restart always ${envFlags}`,
        ].join(" "),
      }],
    });

    // Secrets, then SOUL.md / config.yaml / memories / skills onto the volume. Re-runs when seed files change.
    new NullResource(this, "bootstrap", {
      triggers: {
        machine: machine.id,
        soul: `\${filesha256("${root}/seed/SOUL.md")}`,
        config: `\${filesha256("${root}/seed/config.yaml")}`,
      },
      dependsOn: [machine],
      provisioners: [{ type: "local-exec", command: `${root}/scripts/secrets.sh ${A} && ${root}/scripts/seed.sh ${A}` }],
    });
  }
}

const app = new App();
new HermesStack(app, "hermes");
app.synth();
