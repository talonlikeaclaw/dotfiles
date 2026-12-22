# Export paths
export PATH="$PATH:$HOME/.local/bin"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH=/opt/cuda/bin:$PATH
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.deno/bin:$PATH"

# Export environment variables
export ZSH="$HOME/.oh-my-zsh"
export CUDA_VISIBLE_DEVICES=0
export EDITOR=/usr/bin/nvim
export LD_LIBRARY_PATH=/opt/cuda/lib64:$LD_LIBRARY_PATH
export OLLAMA_FLASH_ATTENTION=1
export OLLAMA_KV_CACHE_TYPE=bf16

# Zsh History
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_VERIFY
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# CONDITIONAL PLUGIN LOADING
if [[ -z "$CONTAINER_ID" ]]; then
    # Full plugin list for host
    plugins=(
      eza
      brew
      ssh-agent
      web-search
      zoxide
      starship
      zsh-autosuggestions
      copypath
      copyfile
      fzf
      you-should-use
      aliases
      colored-man-pages
      zsh-syntax-highlighting
    )
else
    # Minimal plugins for containers
    plugins=(
      git
      aliases
      colored-man-pages
      copypath
      copyfile
    )
fi

# Configure eza
zstyle ':omz:plugins:eza' dirs-first 'yes'
zstyle ':omz:plugins:eza' git-status 'yes'
zstyle ':omz:plugins:eza' header 'no'
zstyle ':omz:plugins:eza' show-group 'no'
zstyle ':omz:plugins:eza' time-style 'long-iso'
zstyle ':omz:plugins:eza' icons 'yes'

# Configure ssh-agent
zstyle ':omz:plugins:ssh-agent' agent-forwarding 'yes'

# Load Oh My Zsh
source $ZSH/oh-my-zsh.sh

# Custom aliases
alias c='clear'
alias lg='lazygit'
alias n='clear ; fastfetch'
alias or='nvim ~/Documents/Obsidian/talons-brain/inbox/*.md'
alias py='python3'
alias size="du -sh"
alias tm='task_manager'
alias ks='tv kitty-sessions'
alias r='ranger'
alias v='nvim'
alias szsh='source ~/.zshrc'
alias y='yazi'
alias h='helix'
alias glf='git log --oneline | fzf --preview="git show {1} | bat --color=always -l diff" | awk "{print \$1}" | xargs -r git show'

# HOST-ONLY CONFIGURATION
if [[ -z "$CONTAINER_ID" ]]; then
    # Aliases that require host tools
    alias cat='bat -p'
    alias can='bat'
    alias gptoss='llama-server -m ~/.local/share/llama-models/unsloth/gpt-oss-20b-Q4_K_M.gguf -c 60000 --gpu-layers 999 --parallel 2 --batch-size 512 --host 127.0.0.1 --port 8080'
    alias llama-swap='llama-swap -config ~/.config/llama-swap/config.yaml -listen 127.0.0.1:12434'

    # Initialize tools
    eval "$(starship init zsh)"
    eval "$(zoxide init zsh)"

    # Clear screen and run fastfetch
    clear
    fastfetch
else
    # Container-friendly configuration
    alias cat='cat'

    # Simple prompt for containers
    PROMPT='%F{yellow}%~%f on %F{cyan}${CONTAINER_ID}%f %# '
fi

# pnpm
export PNPM_HOME="/home/talon/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH="$HOME/code/local-llamas/llama.cpp/build/bin:$PATH"
export LD_LIBRARY_PATH="$HOME/code/local-llamas/llama.cpp/build/bin:$LD_LIBRARY_PATH"

# television shell integration
eval "$(tv init zsh)"

# opencode
alias o='opencode'
# Long-context Pi fallback via OpenCode Go
alias pi-long='pi --model opencode-go/deepseek-v4.1-flash'
export OPENCODE_ENABLE_EXA=1
export PATH=/home/talon/.opencode/bin:$PATH

# flyx local model server + pi launcher
FLYX_CONFIG="${HOME}/.config/flyx"
typeset -ga FLYX_SERVE_FLAGS
FLYX_SERVE_FLAGS=(
  --ctx 262144 --sessions 1 --kv fp8
  --kv-disk /mnt/documents/ai/kv:150
  --host 100.114.241.90
  --chat-template-kwargs '{"preserve_thinking":true}'
)

# Foreground server with pinned flags: flyx-serve inkling|qwen4|glimmer
flyx-serve() {
  emulate -L zsh
  local model name key
  local -a extra
  case "${1:-}" in
    inkling) model="unsloth/Inkling-2-Mini-GGUF:UD-IQ3_XXS"; name="inkling-2-mini" ;;
    qwen4)   model="unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS";   name="qwen4-35b-a3b" ;;
    glimmer) model="unsloth/Muse-Glimmer-1.5-30B-GGUF:UD-IQ2_M"; name="muse-glimmer-15-30b"
             extra=(--drafter-file 'unsloth/Muse-Glimmer-1.5-30B-GGUF:dflash-Muse-Glimmer-1.5-30B-Q4_K_M.gguf') ;;
    *) print -u2 "usage: flyx-serve inkling|qwen4|glimmer"; return 2 ;;
  esac
  shift
  key="$(<"${FLYX_CONFIG}/api-key")"
  [[ -n "$key" ]] || { print -u2 "flyx-serve: missing ${FLYX_CONFIG}/api-key"; return 1; }
  FLYX_API_KEY="$key" command flyx serve "$model" --name "$name" "${FLYX_SERVE_FLAGS[@]}" "${extra[@]}" "$@"
}

# Start the matching model if needed, run pi, stop what it started:
#   flyx-pi inkling -p "explain this repo"
flyx-pi() {
  emulate -L zsh
  local alias_name="${1:-}" model name key base pid loaded log i
  local -a extra
  case "$alias_name" in
    inkling) model="unsloth/Inkling-2-Mini-GGUF:UD-IQ3_XXS"; name="inkling-2-mini" ;;
    qwen4)   model="unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS";   name="qwen4-35b-a3b" ;;
    glimmer) model="unsloth/Muse-Glimmer-1.5-30B-GGUF:UD-IQ2_M"; name="muse-glimmer-15-30b"
             extra=(--drafter-file 'unsloth/Muse-Glimmer-1.5-30B-GGUF:dflash-Muse-Glimmer-1.5-30B-Q4_K_M.gguf') ;;
    *) print -u2 "usage: flyx-pi inkling|qwen4|glimmer [pi args...]"; return 2 ;;
  esac
  shift
  key="$(<"${FLYX_CONFIG}/api-key")"
  [[ -n "$key" ]] || { print -u2 "flyx-pi: missing ${FLYX_CONFIG}/api-key"; return 1; }
  base="http://100.114.241.90:8080"

  loaded="$(curl -fsS -m 2 -H "Authorization: Bearer $key" "$base/v1/models" 2>/dev/null | jq -r '.data[0].id // empty')"
  if [[ -n "$loaded" ]]; then
    if [[ "$loaded" != "$name" ]]; then
      print -u2 "flyx-pi: flyx is serving '$loaded', not '$name'; stop it first (q in its terminal)"
      return 1
    fi
  else
    log="${TMPDIR:-/tmp}/flyx-${name}.log"
    FLYX_API_KEY="$key" command flyx serve "$model" --name "$name" "${FLYX_SERVE_FLAGS[@]}" "${extra[@]}" >|"$log" 2>&1 &
    pid=$!
    print -u2 "flyx-pi: loading $name (log: $log)"
    for i in {1..180}; do
      loaded="$(curl -fsS -m 2 -H "Authorization: Bearer $key" "$base/v1/models" 2>/dev/null | jq -r '.data[0].id // empty')"
      [[ "$loaded" == "$name" ]] && break
      if ! kill -0 "$pid" 2>/dev/null; then
        print -u2 "flyx-pi: flyx exited; see $log"
        return 1
      fi
      sleep 2
    done
    if [[ "$loaded" != "$name" ]]; then
      print -u2 "flyx-pi: $name not ready; see $log"
      kill "$pid" 2>/dev/null
      return 1
    fi
  fi

  command pi --model "flyx/${name}" "$@"
  local rc=$?
  if [[ -n "$pid" ]]; then
    kill "$pid" 2>/dev/null
    wait "$pid" 2>/dev/null
  fi
  return $rc
}
eval "$(mise activate zsh)"
