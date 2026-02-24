#!/usr/bin/env bash
#
# deploy.sh - Full deployment workflow for dx plugin
#
# This script:
#   1. Bumps version (optional)
#   2. Cleans up old cache
#   3. Reinstalls the plugin
#   4. Optionally commits the version change
#
# Usage:
#   ./scripts/deploy.sh                    # Reinstall only (no version bump)
#   ./scripts/deploy.sh patch              # Bump patch, reinstall
#   ./scripts/deploy.sh minor              # Bump minor, reinstall
#   ./scripts/deploy.sh major              # Bump major, reinstall
#   ./scripts/deploy.sh 2.0.0              # Set explicit version, reinstall
#   ./scripts/deploy.sh patch --commit     # Bump, reinstall, and git commit
#   ./scripts/deploy.sh --cache            # Use cache-based install (for testing)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_step() { echo -e "${BLUE}[STEP]${NC} $1"; }
log_header() { echo -e "\n${CYAN}═══════════════════════════════════════════════════════════${NC}"; echo -e "${CYAN}  $1${NC}"; echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}\n"; }

# Parse arguments
BUMP_TYPE=""
DO_COMMIT=false
INSTALL_MODE="symlink"

while [[ $# -gt 0 ]]; do
    case "$1" in
        major|minor|patch)
            BUMP_TYPE="$1"
            shift
            ;;
        [0-9]*.[0-9]*.[0-9]*)
            BUMP_TYPE="$1"
            shift
            ;;
        --commit|-c)
            DO_COMMIT=true
            shift
            ;;
        --cache)
            INSTALL_MODE="cache"
            shift
            ;;
        --symlink)
            INSTALL_MODE="symlink"
            shift
            ;;
        -h|--help)
            cat <<EOF
Usage: $(basename "$0") [VERSION_BUMP] [OPTIONS]

Version Bump (optional):
  major         Bump major version (1.0.0 -> 2.0.0)
  minor         Bump minor version (1.0.0 -> 1.1.0)
  patch         Bump patch version (1.0.0 -> 1.0.1)
  x.y.z         Set explicit version

Options:
  --commit, -c  Commit version change to git
  --cache       Use cache-based installation (for testing release)
  --symlink     Use symlink-based installation (default, for development)
  -h, --help    Show this help

Examples:
  $(basename "$0")                    # Reinstall only
  $(basename "$0") patch              # Bump patch, reinstall
  $(basename "$0") minor --commit     # Bump minor, reinstall, commit
  $(basename "$0") 2.0.0 --commit     # Set to 2.0.0, reinstall, commit
  $(basename "$0") --cache            # Test cache-based installation
EOF
            exit 0
            ;;
        *)
            log_error "Unknown argument: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Get current version
get_current_version() {
    jq -r '.version' "$PLUGIN_ROOT/.claude-plugin/plugin.json"
}

log_header "DX Plugin Deployment"

OLD_VERSION=$(get_current_version)
NEW_VERSION="$OLD_VERSION"

# Step 1: Version bump (if requested)
if [[ -n "$BUMP_TYPE" ]]; then
    log_step "Bumping version..."
    NEW_VERSION=$("$SCRIPT_DIR/bump-version.sh" "$BUMP_TYPE" | tail -1)
    log_info "Version: $OLD_VERSION -> $NEW_VERSION"
else
    log_info "No version bump requested, keeping $OLD_VERSION"
fi

# Step 2: Reinstall
log_step "Reinstalling plugin..."
"$SCRIPT_DIR/reinstall.sh" "--$INSTALL_MODE"

# Step 3: Git commit (if requested)
if [[ "$DO_COMMIT" == true ]] && [[ -n "$BUMP_TYPE" ]]; then
    log_step "Committing version change..."

    cd "$PLUGIN_ROOT"

    if git diff --quiet .claude-plugin/plugin.json 2>/dev/null; then
        log_warn "No changes to commit"
    else
        git add .claude-plugin/plugin.json
        git commit -m "chore: bump version to $NEW_VERSION"
        log_info "Committed version bump"
    fi
fi

# Summary
log_header "Deployment Complete"

echo -e "  Plugin:      ${CYAN}dx${NC}"
echo -e "  Version:     ${CYAN}$NEW_VERSION${NC}"
echo -e "  Install:     ${CYAN}$INSTALL_MODE${NC}"
if [[ "$DO_COMMIT" == true ]] && [[ -n "$BUMP_TYPE" ]]; then
    echo -e "  Git:         ${CYAN}committed${NC}"
fi
echo ""
log_warn "Restart Claude Code for changes to take effect"
