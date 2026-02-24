# Micro Bootstrap

Install the **Micro editor** and a sane SSH-friendly config on any Linux machine with a single command.

Perfect for fresh servers, containers, and quick SSH sessions.

---

## 🚀 One-line install

```
curl -fsSL https://raw.githubusercontent.com/Klick3R-1/microbsscipt/main/micro-bootstrap.sh | bash
```

Done. Open files with:

```
micro filename
```

---

## ✨ What it does

* Installs `micro` via system package manager
  *(apt, dnf, yum, pacman, apk, zypper supported)*
* Creates `~/.config/micro/settings.json`
* Sets:

```
EDITOR=micro
VISUAL=micro
```

* Safe to run multiple times (idempotent)

---

## ⚙️ Optional settings

You can override defaults via environment variables.

### Clipboard mode (recommended for SSH)

```
curl -fsSL https://raw.githubusercontent.com/Klick3R-1/microbsscipt/main/micro-bootstrap.sh | MICRO_CLIPBOARD=terminal bash
```

Options:

```
terminal  (default)
external
```

---

### Change tab size

```
curl -fsSL https://raw.githubusercontent.com/Klick3R-1/microbsscipt/main/micro-bootstrap.sh | MICRO_TABSIZE=4 bash
```

---

### Skip shell edits

```
curl -fsSL https://raw.githubusercontent.com/Klick3R-1/microbsscipt/main/micro-bootstrap.sh | MICRO_NO_SHELLRC=1 bash
```

---

### Only write config (skip install)

```
curl -fsSL https://raw.githubusercontent.com/Klick3R-1/microbsscipt/main/micro-bootstrap.sh | MICRO_ONLY_CONFIG=1 bash
```

---

## 🔐 Safer install (review first)

```
curl -fsSLo micro-bootstrap.sh https://raw.githubusercontent.com/Klick3R-1/microbsscipt/main/micro-bootstrap.sh
micro micro-bootstrap.sh
bash micro-bootstrap.sh
```

---

## 🖥️ Supported systems

Most Linux distributions:

* Ubuntu / Debian
* Fedora / RHEL variants
* Arch / Garuda
* Alpine
* openSUSE

Requires `bash` and `sudo` (or root).

---

## 📄 License

MIT / Public domain — use freely.
