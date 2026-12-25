#!/usr/bin/env bash
# Linux (WSL2/Ubuntu) environment setup script
# Usage: bash setup_linux.sh

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${GREEN}==>${NC} $1"; }
warn()  { echo -e "${YELLOW}Warning:${NC} $1"; }
err()   { echo -e "${RED}Error:${NC} $1"; }

ARCH=$(uname -m)  # x86_64 or aarch64

# Helper: get latest release tag from GitHub API
# Uses gh CLI if authenticated (avoids rate limits), falls back to curl
gh_latest_tag() {
  local repo="$1"
  local tag
  if command -v gh &>/dev/null && gh auth status &>/dev/null; then
    tag=$(gh release view --repo "$repo" --json tagName -q .tagName 2>/dev/null)
  fi
  if [[ -z "$tag" ]]; then
    tag=$(curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" \
      | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')
  fi
  if [[ -z "$tag" ]]; then
    err "Failed to fetch latest tag for ${repo} (GitHub API rate limit?)"
    return 1
  fi
  echo "$tag"
}

# Helper: download a file and verify it exists
download() {
  local url="$1" dest="$2"
  curl -fSL -o "$dest" "$url"
  if [[ ! -f "$dest" ]]; then
    err "Download failed: $url"
    return 1
  fi
}

# ============================================================
# System packages
# ============================================================
info "Updating system packages..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y \
  curl wget git zsh tmux unzip \
  build-essential pkg-config \
  libssl-dev zlib1g-dev libbz2-dev libreadline-dev \
  libsqlite3-dev libncursesw5-dev libffi-dev liblzma-dev

# ============================================================
# CLI tools via apt
# ============================================================
info "Installing CLI tools via apt..."
sudo apt install -y fzf ripgrep trash-cli openjdk-21-jdk

# bat (Ubuntu registers as batcat due to naming conflict)
sudo apt install -y bat 2>/dev/null || true
sudo ln -sf /usr/bin/batcat /usr/local/bin/bat 2>/dev/null || true

# fd (Ubuntu registers as fdfind)
sudo apt install -y fd-find 2>/dev/null || true
sudo ln -sf /usr/bin/fdfind /usr/local/bin/fd 2>/dev/null || true

# ============================================================
# GitHub CLI
# ============================================================
if ! command -v gh &>/dev/null; then
  info "Installing GitHub CLI..."
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] \
    https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
  sudo apt update && sudo apt install -y gh
fi

# ============================================================
# Neovim (binary tarball)
# ============================================================
info "Installing/updating Neovim..."
if [[ "$ARCH" == "aarch64" ]]; then
  NVIM_ARCHIVE="nvim-linux-arm64.tar.gz"
  NVIM_DIR="nvim-linux-arm64"
else
  NVIM_ARCHIVE="nvim-linux-x86_64.tar.gz"
  NVIM_DIR="nvim-linux-x86_64"
fi
if download "https://github.com/neovim/neovim/releases/latest/download/${NVIM_ARCHIVE}" "/tmp/${NVIM_ARCHIVE}"; then
  sudo rm -rf "/opt/${NVIM_DIR}"
  sudo tar -C /opt -xzf "/tmp/${NVIM_ARCHIVE}"
  sudo ln -sf "/opt/${NVIM_DIR}/bin/nvim" /usr/local/bin/nvim
  rm -f "/tmp/${NVIM_ARCHIVE}"
  info "Neovim $(nvim --version | head -1) installed"
else
  warn "Skipping Neovim install"
fi

# ============================================================
# eza
# ============================================================
if ! command -v eza &>/dev/null; then
  info "Installing eza..."
  sudo mkdir -p /etc/apt/keyrings
  wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc \
    | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg
  echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" \
    | sudo tee /etc/apt/sources.list.d/gierens.list
  sudo chmod 644 /etc/apt/keyrings/gierens.gpg /etc/apt/sources.list.d/gierens.list
  sudo apt update && sudo apt install -y eza
fi

# ============================================================
# git-delta
# ============================================================
if ! command -v delta &>/dev/null; then
  info "Installing git-delta..."
  if DELTA_VERSION=$(gh_latest_tag "dandavison/delta"); then
    if [[ "$ARCH" == "aarch64" ]]; then
      DELTA_PKG="git-delta_${DELTA_VERSION}_arm64.deb"
    else
      DELTA_PKG="git-delta_${DELTA_VERSION}_amd64.deb"
    fi
    if download "https://github.com/dandavison/delta/releases/download/${DELTA_VERSION}/${DELTA_PKG}" "/tmp/${DELTA_PKG}"; then
      sudo dpkg -i "/tmp/${DELTA_PKG}"
      rm -f "/tmp/${DELTA_PKG}"
    fi
  fi
fi

# ============================================================
# lazygit
# ============================================================
if ! command -v lazygit &>/dev/null; then
  info "Installing lazygit..."
  if LAZYGIT_TAG=$(gh_latest_tag "jesseduffield/lazygit"); then
    LAZYGIT_VERSION="${LAZYGIT_TAG#v}"
    if [[ "$ARCH" == "aarch64" ]]; then
      LAZYGIT_ARCH="arm64"
    else
      LAZYGIT_ARCH="x86_64"
    fi
    LAZYGIT_FILE="lazygit_${LAZYGIT_VERSION}_Linux_${LAZYGIT_ARCH}.tar.gz"
    if download "https://github.com/jesseduffield/lazygit/releases/download/${LAZYGIT_TAG}/${LAZYGIT_FILE}" "/tmp/${LAZYGIT_FILE}"; then
      tar xf "/tmp/${LAZYGIT_FILE}" -C /tmp lazygit
      sudo install /tmp/lazygit /usr/local/bin
      rm -f /tmp/lazygit "/tmp/${LAZYGIT_FILE}"
    fi
  fi
fi

# ============================================================
# lazydocker
# ============================================================
if ! command -v lazydocker &>/dev/null; then
  info "Installing lazydocker..."
  curl -fsSL https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash
fi

# ============================================================
# procs
# ============================================================
if ! command -v procs &>/dev/null; then
  info "Installing procs..."
  if PROCS_TAG=$(gh_latest_tag "dalance/procs"); then
    PROCS_VERSION="${PROCS_TAG#v}"
    if [[ "$ARCH" == "aarch64" ]]; then
      PROCS_ARCHIVE="procs-v${PROCS_VERSION}-aarch64-linux.zip"
    else
      PROCS_ARCHIVE="procs-v${PROCS_VERSION}-x86_64-linux.zip"
    fi
    if download "https://github.com/dalance/procs/releases/download/${PROCS_TAG}/${PROCS_ARCHIVE}" "/tmp/${PROCS_ARCHIVE}"; then
      unzip -o "/tmp/${PROCS_ARCHIVE}" procs -d /tmp
      sudo install /tmp/procs /usr/local/bin
      rm -f /tmp/procs "/tmp/${PROCS_ARCHIVE}"
    fi
  fi
fi

# ============================================================
# starship
# ============================================================
info "Installing/updating starship..."
curl -fsSL https://starship.rs/install.sh | sh -s -- --yes

# ============================================================
# zoxide
# ============================================================
if ! command -v zoxide &>/dev/null; then
  info "Installing zoxide..."
  curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
fi

# ============================================================
# herdr
# ============================================================
if ! command -v herdr &>/dev/null; then
  info "Installing herdr..."
  if HERDR_TAG=$(gh_latest_tag "herdrdev/herdr"); then
    HERDR_VERSION="${HERDR_TAG#v}"
    if [[ "$ARCH" == "aarch64" ]]; then
      HERDR_BIN="herdr-linux-aarch64"
    else
      HERDR_BIN="herdr-linux-x86_64"
    fi
    if download "https://github.com/herdrdev/herdr/releases/download/${HERDR_TAG}/${HERDR_BIN}" "/tmp/herdr"; then
      sudo install /tmp/herdr /usr/local/bin
      rm -f /tmp/herdr
    fi
  fi
fi

# ============================================================
# atuin
# ============================================================
if ! command -v atuin &>/dev/null && [[ ! -f "$HOME/.atuin/bin/atuin" ]]; then
  info "Installing atuin..."
  curl --proto '=https' --tlsv1.2 -fsSL https://setup.atuin.sh | sh
fi

# ============================================================
# ghq
# ============================================================
if ! command -v ghq &>/dev/null; then
  info "Installing ghq..."
  if GHQ_TAG=$(gh_latest_tag "x-motemen/ghq"); then
    GHQ_VERSION="${GHQ_TAG#v}"
    if [[ "$ARCH" == "aarch64" ]]; then
      GHQ_ARCHIVE="ghq_linux_arm64.zip"
    else
      GHQ_ARCHIVE="ghq_linux_amd64.zip"
    fi
    if download "https://github.com/x-motemen/ghq/releases/download/${GHQ_TAG}/${GHQ_ARCHIVE}" "/tmp/${GHQ_ARCHIVE}"; then
      unzip -o "/tmp/${GHQ_ARCHIVE}" -d /tmp/ghq_tmp
      sudo install /tmp/ghq_tmp/ghq_linux_*/ghq /usr/local/bin
      rm -rf /tmp/ghq_tmp "/tmp/${GHQ_ARCHIVE}"
    fi
  fi
fi

# ============================================================
# crit
# ============================================================
if ! command -v crit &>/dev/null; then
  info "Installing crit..."
  if CRIT_TAG=$(gh_latest_tag "tomasz-tomczyk/crit"); then
    if [[ "$ARCH" == "aarch64" ]]; then
      CRIT_BIN="crit-linux-arm64"
    else
      CRIT_BIN="crit-linux-amd64"
    fi
    if download "https://github.com/tomasz-tomczyk/crit/releases/download/${CRIT_TAG}/${CRIT_BIN}" "/tmp/crit"; then
      sudo install /tmp/crit /usr/local/bin
      rm -f /tmp/crit
    fi
  fi
fi

# ============================================================
# tmdview (cargo install — requires Rust)
# ============================================================
if ! command -v tmdview &>/dev/null; then
  info "Installing tmdview..."
  if command -v cargo &>/dev/null; then
    cargo install tmdview
  else
    warn "Skipping tmdview: cargo not found. Install Rust first."
  fi
fi

# ============================================================
# terminal-browser (official install script, Linux x64/arm64)
# ============================================================
if ! command -v terminal-browser &>/dev/null; then
  info "Installing terminal-browser..."
  curl -fsSL https://terminal-browser.sh/install | bash
fi

# ============================================================
# Ghostty (Linux: build from source or distro package)
# ============================================================
if ! command -v ghostty &>/dev/null; then
  warn "Ghostty is not installed. On Linux, install via your distro's package manager or build from source: https://ghostty.org/docs/install"
fi

# ============================================================
# Docker Engine
# ============================================================
if ! command -v docker &>/dev/null; then
  info "Installing Docker Engine..."
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker "$USER"
  warn "Docker installed. Log out and back in to use without sudo."
fi

# ============================================================
# Language managers
# ============================================================

# Rust (rustup)
if ! command -v rustup &>/dev/null; then
  info "Installing rustup (Rust)..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi

# Python (uv)
if ! command -v uv &>/dev/null; then
  info "Installing uv (Python)..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi

# Haskell (ghcup)
if ! command -v ghcup &>/dev/null; then
  info "Installing ghcup (Haskell)..."
  curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org \
    | BOOTSTRAP_HASKELL_NONINTERACTIVE=1 sh
fi

# Node (nvm)
if [ ! -d "$HOME/.nvm" ]; then
  info "Installing nvm (Node)..."
  NVM_VERSION=$(curl -fsSL "https://api.github.com/repos/nvm-sh/nvm/releases/latest" \
    | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')
  if [[ -n "$NVM_VERSION" ]]; then
    curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash
  fi
fi

# Elixir (Erlang + Elixir)
if ! command -v elixir &>/dev/null; then
  info "Installing Erlang and Elixir..."
  sudo apt install -y erlang-dev erlang-nox elixir
fi

# Scala (coursier)
if ! command -v cs &>/dev/null; then
  info "Installing coursier (Scala)..."
  if [[ "$ARCH" == "aarch64" ]]; then
    curl -fL "https://github.com/coursier/launchers/raw/master/cs-aarch64-pc-linux.gz" | gzip -d > /tmp/cs
  else
    curl -fL "https://github.com/coursier/launchers/raw/master/cs-x86_64-pc-linux.gz" | gzip -d > /tmp/cs
  fi
  chmod +x /tmp/cs
  /tmp/cs setup --yes
  rm -f /tmp/cs
fi

# ============================================================
# Oh My Zsh + plugins
# ============================================================
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    "" --unattended
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [ ! -d "${ZSH_CUSTOM}/plugins/zsh-autosuggestions" ]; then
  info "Installing zsh-autosuggestions..."
  git clone https://github.com/zsh-users/zsh-autosuggestions \
    "${ZSH_CUSTOM}/plugins/zsh-autosuggestions"
fi

if [ ! -d "${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting" ]; then
  info "Installing zsh-syntax-highlighting..."
  git clone https://github.com/zsh-users/zsh-syntax-highlighting \
    "${ZSH_CUSTOM}/plugins/zsh-syntax-highlighting"
fi

if [ ! -d "${ZSH_CUSTOM}/plugins/zsh-abbr" ]; then
  info "Installing zsh-abbr..."
  git clone https://github.com/olets/zsh-abbr \
    "${ZSH_CUSTOM}/plugins/zsh-abbr"
fi

# ============================================================
# Change default shell to zsh
# ============================================================
if [ "$SHELL" != "$(command -v zsh)" ]; then
  info "Changing default shell to zsh..."
  chsh -s "$(command -v zsh)"
fi

echo ""
info "Done!"
echo ""
echo "Next steps:"
echo "  1. Install dotfiles: bash <(curl -fsSL https://raw.githubusercontent.com/NorihitoN/dotfiles/main/install.sh)"
echo "  2. Restart shell: exec zsh"
echo "  3. Install Node LTS: nvm install --lts"
echo "  4. Install GHC: ghcup install ghc && ghcup install cabal"
echo "  5. Install Scala tools: cs install scala scalac scala-cli sbt sbtn scalafmt metals amm"
