#!/bin/bash
set -euo pipefail

SKILLS_DIR="$HOME/.claude/skills"
MCP_DIR="$HOME/.claude/mcp"
REPOS_DIR="$HOME/.claude/repos"

echo "=== macOS Swift Starter Kit — Full Setup ==="
echo ""

# ──────────────────────────────────────
# Prerequisites
# ──────────────────────────────────────

if ! xcode-select -p &>/dev/null; then
    echo "ERROR: Xcode not installed. Install from the App Store first."
    exit 1
fi
echo "[ok] Xcode: $(xcodebuild -version 2>/dev/null | head -1)"

if ! command -v brew &>/dev/null; then
    echo "ERROR: Homebrew not installed. Install from https://brew.sh"
    exit 1
fi
echo "[ok] Homebrew"

if ! command -v gh &>/dev/null; then
    echo "[installing] GitHub CLI..."
    brew install gh
fi
echo "[ok] gh CLI"

# ──────────────────────────────────────
# CLI Tools (via Homebrew)
# ──────────────────────────────────────

echo ""
echo "--- CLI Tools ---"

install_brew() {
    local cmd="$1"
    local pkg="${2:-$1}"
    if ! command -v "$cmd" &>/dev/null; then
        echo "[installing] $pkg..."
        brew install "$pkg"
    else
        echo "[ok] $cmd"
    fi
}

install_brew xcodegen
install_brew swiftformat
install_brew xcode-build-server

# App Store Connect CLI
if ! command -v asc &>/dev/null; then
    echo "[installing] appstoreconnect-cli..."
    brew install appstoreconnect-cli 2>/dev/null || {
        echo "[skip] appstoreconnect-cli not in brew. Trying go install..."
        if command -v go &>/dev/null; then
            go install github.com/rudrankriyam/App-Store-Connect-CLI@latest 2>/dev/null || echo "[skip] asc install failed — install manually later"
        else
            echo "[skip] asc requires Go or brew tap — install manually later"
        fi
    }
else
    echo "[ok] asc"
fi

# Greenlight (pre-submission scanner — primarily iOS, macOS support varies)
if ! command -v greenlight &>/dev/null; then
    echo "[installing] greenlight..."
    brew install revylai/tap/greenlight 2>/dev/null || {
        echo "[skip] greenlight brew tap failed — install manually from https://github.com/RevylAI/greenlight"
    }
else
    echo "[ok] greenlight"
fi

# ──────────────────────────────────────
# Agent Skills (cloned to ~/.claude/repos/, symlinked to ~/.claude/skills/)
# ──────────────────────────────────────

echo ""
echo "--- Agent Skills ---"

mkdir -p "$SKILLS_DIR" "$REPOS_DIR"

clone_and_link_skill() {
    local repo="$1"
    local skill_subdir="$2"
    local link_name="$3"
    local repo_dir="$REPOS_DIR/$(echo "$repo" | tr '/' '-')"

    if [ -L "$SKILLS_DIR/$link_name" ] || [ -d "$SKILLS_DIR/$link_name" ]; then
        echo "[ok] $link_name"
        return
    fi

    if [ ! -d "$repo_dir" ]; then
        echo "[cloning] $repo..."
        gh repo clone "$repo" "$repo_dir" -- --depth 1 --quiet 2>/dev/null || {
            echo "[skip] Failed to clone $repo"
            return
        }
    fi

    if [ -d "$repo_dir/$skill_subdir" ]; then
        ln -sf "$repo_dir/$skill_subdir" "$SKILLS_DIR/$link_name"
        echo "[installed] $link_name -> $repo/$skill_subdir"
    else
        echo "[skip] $repo/$skill_subdir not found"
    fi
}

clone_and_link_skill "twostraws/SwiftUI-Agent-Skill" "swiftui-pro" "swiftui-pro"
clone_and_link_skill "twostraws/SwiftData-Agent-Skill" "swiftdata-pro" "swiftdata-pro"
clone_and_link_skill "twostraws/Swift-Concurrency-Agent-Skill" "swift-concurrency-pro" "swift-concurrency-pro"
clone_and_link_skill "twostraws/Swift-Testing-Agent-Skill" "swift-testing-pro" "swift-testing-pro"

clone_and_link_skill "ehmo/platform-design-skills" "skills/macos" "macos-hig"

clone_and_link_skill "pzep1/xcode-build-skill" "skills/xcode-build" "xcode-build"

ASC_REPO_DIR="$REPOS_DIR/rudrankriyam-app-store-connect-cli-skills"
if [ ! -d "$ASC_REPO_DIR" ]; then
    echo "[cloning] rudrankriyam/app-store-connect-cli-skills..."
    gh repo clone rudrankriyam/app-store-connect-cli-skills "$ASC_REPO_DIR" -- --depth 1 --quiet 2>/dev/null || {
        echo "[skip] Failed to clone asc skills"
    }
fi
if [ -d "$ASC_REPO_DIR/skills" ]; then
    for skill in asc-cli-usage asc-build-lifecycle asc-testflight-orchestration asc-release-flow asc-submission-health asc-signing-setup asc-metadata-sync; do
        if [ -d "$ASC_REPO_DIR/skills/$skill" ] && [ ! -L "$SKILLS_DIR/$skill" ]; then
            ln -sf "$ASC_REPO_DIR/skills/$skill" "$SKILLS_DIR/$skill"
            echo "[installed] $skill"
        fi
    done
    echo "[ok] asc workflow skills"
fi

GREENLIGHT_REPO_DIR="$REPOS_DIR/RevylAI-greenlight"
if [ ! -d "$GREENLIGHT_REPO_DIR" ]; then
    echo "[cloning] RevylAI/greenlight..."
    gh repo clone RevylAI/greenlight "$GREENLIGHT_REPO_DIR" -- --depth 1 --quiet 2>/dev/null || {
        echo "[skip] Failed to clone greenlight"
    }
fi
if [ -f "$GREENLIGHT_REPO_DIR/SKILL.md" ] && [ ! -L "$SKILLS_DIR/greenlight" ]; then
    ln -sf "$GREENLIGHT_REPO_DIR" "$SKILLS_DIR/greenlight"
    echo "[installed] greenlight skill"
else
    echo "[ok] greenlight skill"
fi

# ──────────────────────────────────────
# XcodeBuildMCP (MCP server via npx)
# ──────────────────────────────────────

echo ""
echo "--- MCP Server ---"

if command -v npx &>/dev/null; then
    echo "[ok] npx available — XcodeBuildMCP will run via npx xcodebuildmcp"

    CLAUDE_MCP_CONFIG="$HOME/.claude/mcp_servers.json"
    if [ -f "$CLAUDE_MCP_CONFIG" ]; then
        if grep -q "xcodebuildmcp" "$CLAUDE_MCP_CONFIG" 2>/dev/null; then
            echo "[ok] XcodeBuildMCP already in MCP config"
        else
            echo "[info] Add XcodeBuildMCP to your MCP config manually:"
            echo '  "xcodebuildmcp": { "command": "npx", "args": ["xcodebuildmcp"] }'
        fi
    else
        echo "[info] No MCP config found at $CLAUDE_MCP_CONFIG"
        echo "  To enable XcodeBuildMCP, add to your Claude settings:"
        echo '  "xcodebuildmcp": { "command": "npx", "args": ["xcodebuildmcp"] }'
    fi
else
    echo "[skip] npx not found — install Node.js for XcodeBuildMCP support"
fi

# ──────────────────────────────────────
# Editor LSP Setup
# ──────────────────────────────────────

echo ""
echo "--- Editor LSP ---"

if ls *.xcodeproj &>/dev/null 2>&1; then
    PROJ_NAME="$(basename *.xcodeproj .xcodeproj)"
    xcode-build-server config -scheme "$PROJ_NAME" -project "$PROJ_NAME.xcodeproj" 2>/dev/null && \
        echo "[ok] xcode-build-server configured for $PROJ_NAME" || \
        echo "[info] Run after xcodegen: xcode-build-server config -scheme $PROJ_NAME -project $PROJ_NAME.xcodeproj"
else
    echo "[info] No .xcodeproj yet. After running xcodegen, configure LSP:"
    echo "  xcode-build-server config -scheme StarterApp -project StarterApp.xcodeproj"
fi

# ──────────────────────────────────────
# Generate Xcode project
# ──────────────────────────────────────

echo ""
echo "--- Project Generation ---"

if command -v xcodegen &>/dev/null && [ -f "project.yml" ]; then
    xcodegen generate --quiet 2>/dev/null && echo "[ok] Xcode project generated" || echo "[info] xcodegen failed — check project.yml"
else
    echo "[info] Run xcodegen after setup to generate .xcodeproj"
fi

# ──────────────────────────────────────
# Credentials Verification
# ──────────────────────────────────────

echo ""
echo "--- Credentials ---"

CREDS_OK=true

if command -v asc &>/dev/null; then
    ASC_STATUS=$(asc auth status 2>&1)
    if echo "$ASC_STATUS" | grep -q "default"; then
        ASC_PROFILE=$(echo "$ASC_STATUS" | grep "(default)" | sed 's/.*- //' | sed 's/ (default).*//')
        echo "[ok] asc: authenticated as \"$ASC_PROFILE\" (keychain)"
    else
        CREDS_OK=false
        echo "[MISSING] asc: not authenticated"
        echo ""
        echo "  To set up App Store Connect API key:"
        echo "  1. Go to https://appstoreconnect.apple.com/access/integrations/api"
        echo "  2. Generate an API key (Admin role recommended)"
        echo "  3. Download the .p8 file to a safe location"
        echo "  4. Run:"
        echo "     asc auth login \\"
        echo "       --name \"MyApp\" \\"
        echo "       --key-id \"YOUR_KEY_ID\" \\"
        echo "       --issuer-id \"YOUR_ISSUER_ID\" \\"
        echo "       --private-key /path/to/AuthKey_XXXX.p8"
        echo ""
    fi
else
    echo "[skip] asc not installed"
fi

if security find-identity -v -p codesigning 2>/dev/null | grep -q "Apple Distribution"; then
    echo "[ok] code signing: Apple Distribution certificate found"
elif security find-identity -v -p codesigning 2>/dev/null | grep -q "Apple Development"; then
    echo "[ok] code signing: Apple Development certificate found (TestFlight needs Distribution)"
else
    echo "[warn] code signing: no Apple signing certificates found"
    echo "  Open Xcode > Settings > Accounts > Manage Certificates to create one"
fi

TEAM_ID=$(security find-identity -v -p codesigning 2>/dev/null | grep "Apple D" | head -1 | grep -oE '\([A-Z0-9]{10}\)' | tr -d '()' || true)
if [ -n "$TEAM_ID" ]; then
    echo "[ok] team ID: $TEAM_ID"
fi

# ──────────────────────────────────────
# Summary
# ──────────────────────────────────────

echo ""
echo "==========================================="
echo "  Setup complete."
echo "==========================================="
echo ""
echo "Installed:"
echo "  CLI: xcodegen, swiftformat, xcode-build-server, asc, greenlight"
echo "  Skills: swiftui-pro, swiftdata-pro, swift-concurrency-pro, swift-testing-pro,"
echo "          macos-hig, xcode-build, asc workflow skills (7), greenlight"
echo "  MCP: XcodeBuildMCP (via npx)"
echo ""
if [ "$CREDS_OK" = false ]; then
    echo "  ACTION NEEDED: Some credentials are missing (see above)."
    echo ""
fi
echo "To start a new project from this template:"
echo "  ./scripts/new-project.sh MyAppName"
echo ""
