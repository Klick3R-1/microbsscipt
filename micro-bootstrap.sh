#!/usr/bin/env bash
set -euo pipefail

# Configurable via env:
#   MICRO_CLIPBOARD=terminal|external   (default: terminal)
#   MICRO_TABSIZE=2                    (default: 2)
#   MICRO_NO_SHELLRC=1                 (default: 0)
#   MICRO_ONLY_CONFIG=1                (default: 0)  # skip package install

MICRO_CLIPBOARD="${MICRO_CLIPBOARD:-terminal}"
MICRO_TABSIZE="${MICRO_TABSIZE:-2}"
MICRO_NO_SHELLRC="${MICRO_NO_SHELLRC:-0}"
MICRO_ONLY_CONFIG="${MICRO_ONLY_CONFIG:-0}"

ts(){ date '+%Y-%m-%d %H:%M:%S'; }
log(){ printf '[%s] %s\n' "$(ts)" "$*" >&2; }

need(){ command -v "$1" >/dev/null 2>&1; }

as_root() {
  if [[ "$(id -u)" -eq 0 ]]; then
    bash -lc "$*"
  elif need sudo; then
    # try non-interactive first, then interactive
    sudo -n bash -lc "$*" 2>/dev/null || sudo bash -lc "$*"
  else
    log "ERROR: Need root or sudo for package install."
    exit 10
  fi
}

detect_mgr() {
  if need apt-get; then echo apt
  elif need dnf; then echo dnf
  elif need yum; then echo yum
  elif need pacman; then echo pacman
  elif need apk; then echo apk
  elif need zypper; then echo zypper
  else echo unknown
  fi
}

install_micro() {
  local mgr; mgr="$(detect_mgr)"
  log "Package manager: $mgr"

  case "$mgr" in
    apt)
      as_root "DEBIAN_FRONTEND=noninteractive apt-get update -y"
      as_root "DEBIAN_FRONTEND=noninteractive apt-get install -y micro"
      ;;
    dnf)
      as_root "dnf install -y micro"
      ;;
    yum)
      as_root "yum install -y micro"
      ;;
    pacman)
      as_root "pacman -Sy --noconfirm micro"
      ;;
    apk)
      as_root "apk add --no-cache micro"
      ;;
    zypper)
      as_root "zypper --non-interactive install -y micro"
      ;;
    *)
      log "ERROR: Unsupported/unknown package manager. Install micro manually."
      exit 11
      ;;
  esac
}

write_settings() {
  mkdir -p "$HOME/.config/micro"

  cat > "$HOME/.config/micro/settings.json" <<JSON
{
  "/etc/*": { "filetype": "conf" },
  "\$HOME/.config/*": { "filetype": "conf" },

  "autosu": true,
  "colorscheme": "geany",
  "mkparents": true,

  "autosave": true,
  "clipboard": "${MICRO_CLIPBOARD}",
  "mouse": true,
  "tabstospaces": true,
  "tabsize": ${MICRO_TABSIZE},
  "softwrap": true,
  "rmtrailingws": true,
  "savecursor": true
}
JSON

  log "Wrote $HOME/.config/micro/settings.json"
}

ensure_shellrc() {
  [[ "$MICRO_NO_SHELLRC" == "1" ]] && { log "Skipping shell rc edits"; return 0; }

  for f in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [[ -f "$f" ]] || continue
    grep -qE '^\s*export\s+EDITOR=micro\b' "$f" || echo -e '\nexport EDITOR=micro' >> "$f"
    grep -qE '^\s*export\s+VISUAL=micro\b' "$f" || echo 'export VISUAL=micro' >> "$f"
    log "Ensured EDITOR/VISUAL in $f"
  done
}

main() {
  log "micro bootstrap starting (user=$(id -un) host=$(hostname) term=${TERM:-})"
  log "Options: clipboard=$MICRO_CLIPBOARD tabsize=$MICRO_TABSIZE no_shellrc=$MICRO_NO_SHELLRC only_config=$MICRO_ONLY_CONFIG"

  if [[ "$MICRO_ONLY_CONFIG" != "1" ]]; then
    if ! need micro; then
      log "micro not found; installing..."
      install_micro
    else
      log "micro already installed: $(command -v micro)"
    fi
  else
    log "MICRO_ONLY_CONFIG=1: skipping install"
  fi

  write_settings
  ensure_shellrc

  if need micro; then
    log "micro version: $(micro -version 2>/dev/null || micro --version 2>/dev/null || echo unknown)"
  fi

  log "Done."
}

main "$@"
