#!/usr/bin/env bash
set -euo pipefail

# Install the full global skill set for a fresh machine (macOS or Linux).
# Codex reads ~/.agents/skills natively; by default we link Claude Code and Antigravity.
#
# Usage:
#   ./install.sh
#   ./install.sh --dry-run
#   ./install.sh --agent claude-code --agent antigravity

DRY_RUN=0
AGENTS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -a|--agent)
      AGENTS+=("$2")
      shift 2
      ;;
    -h|--help)
      sed -n '3,11p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [[ ${#AGENTS[@]} -eq 0 ]]; then
  AGENTS=(claude-code antigravity)
fi

AGENT_FLAGS=()
for agent in "${AGENTS[@]}"; do
  AGENT_FLAGS+=(-a "$agent")
done

install_pack() {
  local cmd=(npx -y skills add "$@" "${AGENT_FLAGS[@]}" -g -y)
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '%q ' "${cmd[@]}"
    printf '\n'
  else
    "${cmd[@]}"
  fi
}

# Own skills
install_pack gamellis/skills

# Web & UX
install_pack GoogleChrome/modern-web-guidance
install_pack ChromeDevTools/chrome-devtools-mcp
install_pack vercel-labs/agent-skills --skill web-design-guidelines
install_pack emilkowalski/skills \
  --skill emil-design-eng \
  --skill animate \
  --skill review-animations \
  --skill animation-performance \
  --skill remove-animations
install_pack dammyjay93/interface-design --skill interface-design

# Engineering & workflow
install_pack mattpocock/skills
install_pack ast-grep/agent-skill
install_pack schpet/linear-cli
install_pack cursor/plugins --skill thermos
install_pack typesafe-ai/skills

# Cloudflare
install_pack cloudflare/skills
