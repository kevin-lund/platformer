#!/usr/bin/env bash
set -euo pipefail

GODOT_VERSION="4.7.2-stable"
GODOT_VERSION_PREFIX="4.7.2.stable"
GDTOOLKIT_VERSION="4.5.0"

LOCAL_BIN="${HOME}/.local/bin"
mkdir -p "${LOCAL_BIN}"

# Ensure ~/.local/bin is on PATH in both interactive and non-interactive shells.
if [ -f "${HOME}/.bashrc" ]; then
  sed -i '/case \$- in/,/esac/d' "${HOME}/.bashrc" 2>/dev/null || true
fi
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "${HOME}/.bashrc" 2>/dev/null \
  || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "${HOME}/.bashrc"
export PATH="${LOCAL_BIN}:${PATH}"

install_godot() {
  local arch
  case "$(uname -m)" in
    x86_64) arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
    *)
      echo "Unsupported architecture: $(uname -m)" >&2
      exit 1
      ;;
  esac

  local current_version=""
  if [ -x "${LOCAL_BIN}/godot" ]; then
    current_version="$("${LOCAL_BIN}/godot" --headless --version 2>/dev/null || true)"
  fi

  if [[ "${current_version}" == "${GODOT_VERSION_PREFIX}"* ]]; then
    echo "Godot ${GODOT_VERSION} already installed (${current_version})."
    return 0
  fi

  local asset="Godot_v${GODOT_VERSION}_linux.${arch}.zip"
  local binary="Godot_v${GODOT_VERSION}_linux.${arch}"
  local tmpdir
  tmpdir="$(mktemp -d)"
  trap "rm -rf '${tmpdir}'" RETURN

  echo "Installing Godot ${GODOT_VERSION} (${arch})..."
  if ! (command -v curl >/dev/null 2>&1 && curl -fsSL "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${asset}" -o "${tmpdir}/${asset}"); then
    if command -v gh >/dev/null 2>&1; then
      gh release download "${GODOT_VERSION}" --repo godotengine/godot \
        --pattern "${asset}" --dir "${tmpdir}" --clobber
    else
      echo "Failed to download Godot ${GODOT_VERSION}." >&2
      exit 1
    fi
  fi

  if ! command -v unzip >/dev/null 2>&1; then
    sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq unzip
  fi

  unzip -qo "${tmpdir}/${asset}" -d "${tmpdir}"
  mv "${tmpdir}/${binary}" "${LOCAL_BIN}/godot"
  chmod +x "${LOCAL_BIN}/godot"
}

install_gdtoolkit() {
  local current_version=""
  if command -v gdlint >/dev/null 2>&1; then
    current_version="$(gdlint --version 2>/dev/null || true)"
  fi

  if [[ "${current_version}" == *"${GDTOOLKIT_VERSION}"* ]]; then
    echo "gdtoolkit ${GDTOOLKIT_VERSION} already installed (${current_version})."
    return 0
  fi

  echo "Installing gdtoolkit ${GDTOOLKIT_VERSION}..."
  if command -v uv >/dev/null 2>&1; then
    uv tool install --force "gdtoolkit==${GDTOOLKIT_VERSION}"
  elif command -v pipx >/dev/null 2>&1; then
    pipx install --force "gdtoolkit==${GDTOOLKIT_VERSION}"
  else
    python3 -m pip install --user --no-input "gdtoolkit==${GDTOOLKIT_VERSION}"
  fi
}

install_godot
install_gdtoolkit

echo "Verified: godot $(godot --headless --version)"
echo "Verified: $(gdlint --version)"
echo "Verified: $(gdformat --version)"
