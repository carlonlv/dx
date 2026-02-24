#!/usr/bin/env bash
#
# reinstall.sh - Clean up and reinstall the dx plugin
#
# This script:
#   1. Cleans up orphaned cache entries
#   2. Updates the installed_plugins.json registry
#   3. Ensures the symlink is in place
#
# Usage:
#   ./scripts/reinstall.sh [--symlink|--cache]
#
# Options:
#   --symlink  Use symlink-based installation (default, best for development)
#   --cache    Use cache-based installation (copies files, for testing release)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(dirname "$SCRIPT_DIR")"
PLUGIN_JSON="$PLUGIN_ROOT/.claude-plugin/plugin.json"

# Claude Code paths
CLAUDE_DIR="$HOME/.claude"
CLAUDE_PLUGINS_DIR="$CLAUDE_DIR/plugins"
CLAUDE_CACHE_DIR="$CLAUDE_PLUGINS_DIR/cache"
INSTALLED_PLUGINS="$CLAUDE_PLUGINS_DIR/installed_plugins.json"
KNOWN_MARKETPLACES="$CLAUDE_PLUGINS_DIR/known_marketplaces.json"
SETTINGS_JSON="$CLAUDE_DIR/settings.json"

# Plugin identifiers
PLUGIN_NAME="dx"
MARKETPLACE_ID="local-dx"
PLUGIN_ID="${PLUGIN_NAME}@${MARKETPLACE_ID}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_step() { echo -e "${BLUE}[STEP]${NC} $1"; }

# Check dependencies
check_deps() {
    if ! command -v jq &> /dev/null; then
        log_error "jq is required but not installed. Install with: sudo apt install jq"
        exit 1
    fi
}

# Get current version from plugin.json
get_version() {
    if [[ -f "$PLUGIN_JSON" ]]; then
        jq -r '.version // "unknown"' "$PLUGIN_JSON"
    else
        echo "unknown"
    fi
}

# Clean up orphaned cache entries
cleanup_cache() {
    log_step "Cleaning up cache..."

    local cache_path="$CLAUDE_CACHE_DIR/$MARKETPLACE_ID/$PLUGIN_NAME"

    if [[ -d "$cache_path" ]]; then
        # Remove orphaned entries (those with .orphaned_at file)
        find "$cache_path" -name ".orphaned_at" -type f | while read -r orphan_file; do
            local orphan_dir=$(dirname "$orphan_file")
            log_info "Removing orphaned cache: $orphan_dir"
            rm -rf "$orphan_dir"
        done

        # Clean up empty version directories
        find "$cache_path" -type d -empty -delete 2>/dev/null || true

        # If the marketplace cache dir is empty, remove it
        if [[ -d "$cache_path" ]] && [[ -z "$(ls -A "$cache_path" 2>/dev/null)" ]]; then
            rm -rf "$cache_path"
        fi
    fi

    log_info "Cache cleanup complete"
}

# Ensure symlink exists
ensure_symlink() {
    log_step "Ensuring symlink..."

    local symlink_path="$CLAUDE_PLUGINS_DIR/$PLUGIN_NAME"

    if [[ -L "$symlink_path" ]]; then
        local current_target=$(readlink -f "$symlink_path")
        if [[ "$current_target" == "$PLUGIN_ROOT" ]]; then
            log_info "Symlink already correct: $symlink_path -> $PLUGIN_ROOT"
            return 0
        else
            log_warn "Symlink points to wrong location, updating..."
            rm "$symlink_path"
        fi
    elif [[ -e "$symlink_path" ]]; then
        log_warn "Non-symlink exists at $symlink_path, backing up and replacing..."
        mv "$symlink_path" "${symlink_path}.backup.$(date +%s)"
    fi

    ln -s "$PLUGIN_ROOT" "$symlink_path"
    log_info "Created symlink: $symlink_path -> $PLUGIN_ROOT"
}

# Create cache copy (for --cache mode)
create_cache_copy() {
    local version="$1"
    log_step "Creating cache copy..."

    local cache_path="$CLAUDE_CACHE_DIR/$MARKETPLACE_ID/$PLUGIN_NAME/$version"

    # Remove old cache if exists
    if [[ -d "$cache_path" ]]; then
        rm -rf "$cache_path"
    fi

    mkdir -p "$cache_path"

    # Copy plugin files (excluding .git, scripts for dev)
    rsync -a --exclude='.git' --exclude='scripts' "$PLUGIN_ROOT/" "$cache_path/"

    log_info "Created cache at: $cache_path"
    echo "$cache_path"
}

# Update installed_plugins.json
update_registry() {
    local install_path="$1"
    local version="$2"

    log_step "Updating plugin registry..."

    if [[ ! -f "$INSTALLED_PLUGINS" ]]; then
        log_warn "installed_plugins.json not found, creating..."
        echo '{"version": 2, "plugins": {}}' > "$INSTALLED_PLUGINS"
    fi

    local now=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")

    # Create the new plugin entry
    local entry=$(cat <<EOF
[{
    "scope": "user",
    "installPath": "$install_path",
    "version": "$version",
    "installedAt": "$now",
    "lastUpdated": "$now"
}]
EOF
)

    # Update the JSON
    local temp_file=$(mktemp)
    jq --argjson entry "$entry" --arg id "$PLUGIN_ID" \
        '.plugins[$id] = $entry' "$INSTALLED_PLUGINS" > "$temp_file"
    mv "$temp_file" "$INSTALLED_PLUGINS"

    log_info "Updated registry: $PLUGIN_ID -> $install_path (v$version)"
}

# Update known_marketplaces.json
update_known_marketplaces() {
    local install_path="$1"

    log_step "Updating known marketplaces..."

    if [[ ! -f "$KNOWN_MARKETPLACES" ]]; then
        log_warn "known_marketplaces.json not found, creating..."
        echo '{}' > "$KNOWN_MARKETPLACES"
    fi

    local now=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")

    # Create the marketplace entry for local-dx
    local temp_file=$(mktemp)
    jq --arg id "$MARKETPLACE_ID" \
       --arg path "$install_path" \
       --arg now "$now" \
       '.[$id] = {
           "source": {
               "source": "directory",
               "path": $path
           },
           "installLocation": $path,
           "lastUpdated": $now
       }' "$KNOWN_MARKETPLACES" > "$temp_file"
    mv "$temp_file" "$KNOWN_MARKETPLACES"

    log_info "Updated known_marketplaces: $MARKETPLACE_ID -> $install_path"
}

# Enable plugin in settings.json
enable_in_settings() {
    log_step "Ensuring plugin is enabled in settings..."

    if [[ ! -f "$SETTINGS_JSON" ]]; then
        log_warn "settings.json not found at $SETTINGS_JSON"
        return 0
    fi

    # Check if plugin is already enabled
    local is_enabled=$(jq -r --arg id "$PLUGIN_ID" '.enabledPlugins[$id] // false' "$SETTINGS_JSON")

    if [[ "$is_enabled" != "true" ]]; then
        local temp_file=$(mktemp)
        jq --arg id "$PLUGIN_ID" '.enabledPlugins[$id] = true' "$SETTINGS_JSON" > "$temp_file"
        mv "$temp_file" "$SETTINGS_JSON"
        log_info "Enabled plugin in settings.json"
    else
        log_info "Plugin already enabled in settings.json"
    fi
}

# Main installation
main() {
    local mode="symlink"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --symlink)
                mode="symlink"
                shift
                ;;
            --cache)
                mode="cache"
                shift
                ;;
            -h|--help)
                echo "Usage: $0 [--symlink|--cache]"
                echo ""
                echo "Options:"
                echo "  --symlink  Use symlink-based installation (default, best for development)"
                echo "  --cache    Use cache-based installation (copies files, for testing release)"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    check_deps

    local version=$(get_version)
    log_info "Plugin version: $version"
    log_info "Installation mode: $mode"

    # Step 1: Cleanup
    cleanup_cache

    # Step 2: Install based on mode
    local install_path
    if [[ "$mode" == "symlink" ]]; then
        ensure_symlink
        install_path="$CLAUDE_PLUGINS_DIR/$PLUGIN_NAME"
    else
        install_path=$(create_cache_copy "$version")
    fi

    # Step 3: Update registry
    update_registry "$install_path" "$version"

    # Step 4: Update known marketplaces
    update_known_marketplaces "$install_path"

    # Step 5: Enable in settings
    enable_in_settings

    echo ""
    log_info "Installation complete!"
    log_info "Install path: $install_path"
    log_info "Version: $version"
    echo ""
    log_warn "Restart Claude Code for changes to take effect"
}

main "$@"
