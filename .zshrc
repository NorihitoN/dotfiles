# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

if [[ "$(uname)" == "Darwin" ]]; then
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
else
  source ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  source ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

[ -d "$HOME/.atuin/bin" ] && export PATH="$HOME/.atuin/bin:$PATH"

eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
eval "$(atuin init zsh)"

export ABBR_USER_ABBREVIATIONS_FILE="$HOME/.config/zsh/abbr/user-abbreviations"
for abbr_source in \
  /opt/homebrew/share/zsh-abbr/zsh-abbr.zsh \
  /opt/homebrew/share/zsh-abbr@6/zsh-abbr.zsh \
  /opt/homebrew/opt/zsh-abbr/share/zsh-abbr/zsh-abbr.zsh \
  /opt/homebrew/opt/zsh-abbr@6/share/zsh-abbr/zsh-abbr.zsh \
  /usr/local/share/zsh-abbr/zsh-abbr.zsh \
  /usr/local/share/zsh-abbr@6/zsh-abbr.zsh \
  /usr/local/opt/zsh-abbr/share/zsh-abbr/zsh-abbr.zsh \
  /usr/local/opt/zsh-abbr@6/share/zsh-abbr/zsh-abbr.zsh \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-abbr/zsh-abbr.zsh
do
  if [[ -f "$abbr_source" ]]; then
    source "$abbr_source"
    break
  fi
done
export _ZO_FZF_OPTS='
    --no-sort --height 75% --reverse --margin=0,1 --exit-0 --select-1
    --bind ctrl-f:page-down,ctrl-b:page-up
    --bind pgdn:preview-page-down,pgup:preview-page-up
    --prompt="❯ "
    --color bg+:#262626,fg+:#dadada,hl:#f09479,hl+:#f09479
    --color border:#303030,info:#cfcfb0,header:#80a0ff,spinner:#36c692
    --color prompt:#87afff,pointer:#ff5189,marker:#f09479
    --preview "([[ -e '{2..}/README.md' ]] && bat --color=always --style=numbers --line-range=:50 '{2..}/README.md') || eza --color=always --group-directories-first --oneline {2..}"
'

function ghq-fzf() {
  (( $+commands[ghq] )) || return 1
  (( $+commands[fzf] )) || return 1

  local selected_dir
  selected_dir="$(
    ghq list --full-path | fzf \
      --height 75% \
      --reverse \
      --preview 'eza --tree --level=2 --color=always --icons {} 2>/dev/null || ls -la {}'
  )"

  if [[ -n "$selected_dir" ]]; then
    cd "$selected_dir" || return 1
  fi
}

function ghq-fzf-widget() {
  local selected_dir

  (( $+commands[ghq] )) || return 0
  (( $+commands[fzf] )) || return 0

  selected_dir="$(
    ghq list --full-path | fzf \
      --height 75% \
      --reverse \
      --preview 'eza --tree --level=2 --color=always --icons {} 2>/dev/null || ls -la {}'
  )"

  if [[ -n "$selected_dir" ]]; then
    BUFFER="cd ${(q)selected_dir}"
    zle accept-line
  fi

  zle clear-screen
}

zle -N ghq-fzf-widget
bindkey '^G' ghq-fzf-widget


alias h='cd ~'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
function trash() {
  echo -n "Move to trash: $* ? [y/N] "
  read ans
  [[ "$ans" == [yY] ]] && command trash "$@"
}
alias tr='trash'

if [[ $(command -v eza) ]]; then
  alias e='eza --icons --git'
  alias l=e
  alias ls=e
  alias ea='eza -a --icons --git'
  alias la=ea
  alias ee='eza -aahl --icons --git --time-style="long-iso"'
  alias ll=ee
  alias et='eza -T -L 3 -I "node_modules|.git|.cache" --icons'
  alias lt=et
  alias eta='eza -T -a -I "node_modules|.git|.cache" --color=always --icons | less -r'
  alias lta=eta
  alias l='clear && ls'
fi

alias vim="nvim"
alias .z="nvim ~/.zshrc"
alias .l="nvim ~/.config/nvim/init.lua"

alias cat='bat --paging=never'

alias ep='echo -e ${PATH//:/\\n}'

alias ps='procs'

alias lg='lazygit'
alias dlg='lazygit --git-dir=$HOME/.dotfiles --work-tree=$HOME'
alias q='ghq-fzf'

alias hl='herdr'
alias hw='herdr --remote work-dev'

# Dotfiles management (Bare Git)
alias dotfiles='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'

export NVM_DIR="$HOME/.nvm"
if [[ "$(uname)" == "Darwin" ]]; then
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
else
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
fi

export PATH="$HOME/.ghcup/bin:$PATH"

if [[ "$(uname)" == "Darwin" ]]; then
  export ANDROID_HOME=$HOME/Library/Android/sdk
  export PATH=$PATH:$ANDROID_HOME/platform-tools
  export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin

  export PATH="/Applications/Wine Stable.app/Contents/Resources/wine/bin:$PATH"
  export WINEPREFIX="$HOME/.wine64-homer"
  export WINEARCH=win64
fi


# macOS の Unix ソケットはパス長 104 バイトが上限。
# terminal-browser (tmdview) の agent-browser ソケットが
# ~/.local/state/... 配下だと超過してリロードが失敗するため短縮する。
export XDG_RUNTIME_DIR=/tmp

# Machine/work-specific settings (not tracked in dotfiles)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
export PATH="$HOME/.cargo/bin:$PATH"
