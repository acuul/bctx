#!/bin/sh
set -eu

repo="${BCTX_REPO:-ZeengFong/bctx}"
version="${BCTX_VERSION:-latest}"
install_dir="${BCTX_INSTALL_DIR:-$HOME/.local/bin}"

platform="$(uname -sm)"
case "$platform" in
  "Linux x86_64") target="linux-x86_64" ;;
  "Darwin arm64") target="macos-arm64" ;;
  *)
    echo "bctx: unsupported platform: $platform (build from source with blood)" >&2
    exit 1
    ;;
esac

if [ "$version" = "latest" ]; then
  base="https://github.com/${repo}/releases/latest/download"
  # Resolve tag name for tarball filename
  tag="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/${repo}/releases/latest" | sed 's|.*/||')"
else
  tag="$version"
  base="https://github.com/${repo}/releases/download/${tag}"
fi

archive="bctx-${tag}-${target}.tar.gz"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/bctx-install.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "${base}/${archive}" -o "${tmp}/${archive}"
curl -fsSL "${base}/SHA256SUMS.txt" -o "${tmp}/SHA256SUMS.txt"

(
  cd "$tmp"
  grep "  ${archive}\$" SHA256SUMS.txt > archive.sha256
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c archive.sha256 >/dev/null
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c archive.sha256 >/dev/null
  else
    echo "bctx: need sha256sum or shasum to verify download" >&2
    exit 1
  fi
)

tar -xzf "${tmp}/${archive}" -C "$tmp"
if [ ! -x "${tmp}/bctx" ]; then
  echo "bctx: expected executable 'bctx' in archive" >&2
  exit 1
fi

mkdir -p "$install_dir"
mv "${tmp}/bctx" "${install_dir}/bctx.tmp.$$"
chmod 0755 "${install_dir}/bctx.tmp.$$"
mv "${install_dir}/bctx.tmp.$$" "${install_dir}/bctx"

echo "installed bctx ${tag} -> ${install_dir}/bctx"
case ":${PATH}:" in
  *":${install_dir}:"*) ;;
  *) echo "add to PATH: export PATH=\"${install_dir}:\$PATH\"" ;;
esac
