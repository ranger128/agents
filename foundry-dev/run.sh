#!/usr/bin/env zsh
set -euo pipefail
 
AGENT_YAML="${0:A:h}/foundry-dev.yaml"
IMPL_ROOT="$HOME/projects/impl_data"
ENV_DIR="$IMPL_ROOT/.foundry-envs"
 
if [[ -n "${1:-}" ]]; then
  STACK="$1"
  shift
else
  files=("$ENV_DIR"/*.env(N))
  if (( ${#files} == 0 )); then
    echo "No .env files found in $ENV_DIR" >&2
    exit 1
  fi
  stacks=("${files[@]:t:r}")
  echo "Select a Foundry stack:"
  select STACK in "${stacks[@]}"; do
    [[ -n "$STACK" ]] && break
  done
fi
 
ENV_FILE="$ENV_DIR/$STACK.env"
WORK_DIR="$IMPL_ROOT/$STACK"
DATA_DIR="$HOME/.cagent-stacks/$STACK"
 
[[ -f "$ENV_FILE" ]] || { echo "Missing env file: $ENV_FILE" >&2; exit 1; }
mkdir -p "$WORK_DIR" "$DATA_DIR"
 
export DOCKER_AGENT_DATA_DIR="$DATA_DIR"
export DOCKER_AGENT_AUTO_INSTALL=false
export DOCKER_AGENT_DISABLE_DESKTOP_PROXY=1
export NODE_EXTRA_CA_CERTS="/private/etc/ssl/certs/palantir-ca-bundle.crt"
export SSL_CERT_FILE="/private/etc/ssl/certs/palantir-ca-bundle.crt"
 
exec docker agent run \
  --working-dir "$WORK_DIR" \
  --env-from-file "$ENV_FILE" \
  "$AGENT_YAML" "$@"
