# Pin a digest for production: nousresearch/hermes-agent@sha256:...
FROM nousresearch/hermes-agent:latest
# No sudo on purpose. The agent runs as the unprivileged `hermes` user.
# Install the extra CLIs your skills need here, at build time, so the running agent never needs root.
# RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends jq && rm -rf /var/lib/apt/lists/*
