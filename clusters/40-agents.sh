#!/usr/bin/env bash
cluster 40-agents

item name=claude-code \
  desc="Claude Code — native arm64 binary, no Node runtime, background auto-update" \
  check='command -v claude' version='claude --version' method=script \
  home='~/.local/bin/claude:launcher|~/.local/share/claude:versions|~/.claude:config and sessions' shell='' \
  network='https://claude.ai/install.sh' system='' apps='' receipt='' \
  purge='rm -rf "$HOME/.local/share/claude" "$HOME/.local/bin/claude" "$HOME/.claude"' \
  manual='curl -fsSL https://claude.ai/install.sh | bash' \
  alt='npm install -g @anthropic-ai/claude-code (legacy; the npm copy shadows the native binary on PATH)' \
  update='claude update' \
  install=install_claude_code
install_claude_code() {
  have claude || install_via_script "https://claude.ai/install.sh" || return 1
  if npm ls -g --depth=0 @anthropic-ai/claude-code >/dev/null 2>&1; then
    warn "an npm copy of claude-code exists and will shadow the native binary"
    warn "fix: npm uninstall -g @anthropic-ai/claude-code && hash -r && claude doctor"
  fi
  return 0
}

item name=gh \
  desc="GitHub CLI via mise — pull requests, CI checks and releases from the terminal (agents use it for PRs)" \
  check='command -v gh' version='gh --version | head -1' method=mise \
  home="~/.local/share/mise/installs/gh:binary|$DEV_CONFIG_DIR/mise.toml:+ gh entry|~/.config/gh:hosts.yml with the login token (written by gh auth login)" \
  shell='mise shims:gh' \
  network='github.com/cli/cli releases via mise; gh auth login reaches github.com' system='' apps='' receipt='' \
  purge='mise unuse --global --no-prune gh; mise uninstall --all gh; rm -rf "$HOME/.config/gh"' \
  manual='mise use --global gh@latest && gh auth login' \
  alt='brew install gh (Homebrew-managed instead of mise)' \
  install=install_gh
install_gh() {
  have mise || { err "mise missing — run: dev install mise"; return 1; }
  run mise use --global --yes gh@latest || return 1
  have gh && ! gh auth status >/dev/null 2>&1 && warn "not logged in yet — run: gh auth login"
  return 0
}

item name=codex \
  desc="OpenAI Codex CLI — Rust binary via the standalone installer, no Node" \
  check='command -v codex' version='codex --version' method=script \
  home='~/.local/bin/codex:binary|~/.codex:config.toml and auth' shell='' \
  network='https://chatgpt.com/codex/install.sh' system='' apps='' receipt='' \
  purge='rm -rf "$HOME/.local/bin/codex" "$HOME/.codex"' \
  manual='curl -fsSL https://chatgpt.com/codex/install.sh | sh' \
  alt='npm install -g @openai/codex — note the scope; the bare "codex" package is unrelated' \
  update='install_via_script "https://chatgpt.com/codex/install.sh"' \
  install=install_codex
install_codex() {
  have codex && return 0
  install_via_script "https://chatgpt.com/codex/install.sh" && return 0
  warn "standalone installer failed; falling back to the GitHub release binary"
  case "$DEV_PLATFORM:$DEV_ARCH" in
    darwin:arm64)  install_gh_bin openai/codex 'aarch64-apple-darwin' codex ;;
    darwin:x86_64) install_gh_bin openai/codex 'x86_64-apple-darwin' codex ;;
    linux:arm64)   install_gh_bin openai/codex 'aarch64-unknown-linux' codex ;;
    linux:x86_64)  install_gh_bin openai/codex 'x86_64-unknown-linux' codex ;;
  esac
}

item name=gemini-cli \
  desc="Gemini CLI — the only agent here that needs Node at runtime" \
  check='command -v gemini' version='gemini --version' method=npm \
  home='global npm prefix:node_modules/@google|~/.gemini:config' shell='' \
  network='registry.npmjs.org' system='' apps='' receipt='' \
  purge='npm uninstall -g @google/gemini-cli; rm -rf "$HOME/.gemini"' \
  manual='npm install -g @google/gemini-cli' \
  update='npm install -g @google/gemini-cli@latest' \
  alt='npx @google/gemini-cli for one-off use — nothing installed, but it re-resolves from the registry every run' \
  install=install_gemini
install_gemini() {
  have npm || { err "node missing — run: dev install mise"; return 1; }
  warn "Google retired the hosted CLI for free / AI Pro / AI Ultra accounts on 18 Jun 2026"
  warn "(moved to Antigravity CLI). A paid API key or Vertex AI credentials still work."
  run npm install -g @google/gemini-cli
}
