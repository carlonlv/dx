#!/usr/bin/env bash
#
# bump-version.sh - Increment plugin version in plugin.json
#
# Usage:
#   ./scripts/bump-version.sh [major|minor|patch]
#   ./scripts/bump-version.sh 1.2.3  # Set explicit version
#
# Default: patch increment

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(dirname "$SCRIPT_DIR")"
PLUGIN_JSON="$PLUGIN_ROOT/.claude-plugin/plugin.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Check dependencies
if ! command -v jq &> /dev/null; then
    log_error "jq is required but not installed. Install with: sudo apt install jq"
    exit 1
fi

# Get current version
if [[ ! -f "$PLUGIN_JSON" ]]; then
    log_error "plugin.json not found at $PLUGIN_JSON"
    exit 1
fi

CURRENT_VERSION=$(jq -r '.version' "$PLUGIN_JSON")
log_info "Current version: $CURRENT_VERSION"

# Parse current version
IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VERSION"

# Determine new version
BUMP_TYPE="${1:-patch}"

case "$BUMP_TYPE" in
    major)
        MAJOR=$((MAJOR + 1))
        MINOR=0
        PATCH=0
        ;;
    minor)
        MINOR=$((MINOR + 1))
        PATCH=0
        ;;
    patch)
        PATCH=$((PATCH + 1))
        ;;
    *)
        # Check if it's an explicit version (x.y.z format)
        if [[ "$BUMP_TYPE" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            IFS='.' read -r MAJOR MINOR PATCH <<< "$BUMP_TYPE"
        else
            log_error "Invalid bump type or version: $BUMP_TYPE"
            echo "Usage: $0 [major|minor|patch|x.y.z]"
            exit 1
        fi
        ;;
esac

NEW_VERSION="$MAJOR.$MINOR.$PATCH"
log_info "New version: $NEW_VERSION"

# Update plugin.json
TEMP_FILE=$(mktemp)
jq --arg v "$NEW_VERSION" '.version = $v' "$PLUGIN_JSON" > "$TEMP_FILE"
mv "$TEMP_FILE" "$PLUGIN_JSON"

log_info "Updated plugin.json"

# Output for scripting
echo "$NEW_VERSION"
