#!/usr/bin/env bash
# Instalador do Ferrugem Mail para Linux (x86_64), em um comando:
#
#   curl -fsSL https://raw.githubusercontent.com/tiagosouzaf/ferrugem-mail-releases/main/install.sh | bash
#
# Baixa a versão mais recente da página de Releases, confere o SHA-256 contra o
# SHA256SUMS e instala:
#
#   - Debian, Ubuntu e derivados: o .deb, com `sudo apt install`;
#   - o resto (Arch, Omarchy, Fedora...): o .tar.gz em ~/.local, com atalho no
#     menu de aplicativos, sem sudo.
#
# Rodar de novo atualiza. Opções (depois de `bash -s --`):
#   --local       instala em ~/.local mesmo no Debian/Ubuntu (sem sudo)
#   --uninstall   remove o que este script instalou em ~/.local

set -euo pipefail

REPO="tiagosouzaf/ferrugem-mail-releases"
# FERRUGEM_RELEASES_URL: outra origem com o mesmo formato, só para testes.
RELEASES="${FERRUGEM_RELEASES_URL:-https://github.com/$REPO/releases}"
BIN_DIR="$HOME/.local/bin"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"

say() { printf '\033[1m==>\033[0m %s\n' "$*"; }
die() { printf '\033[31merro:\033[0m %s\n' "$*" >&2; exit 1; }

mode=auto
for arg in "$@"; do
  case $arg in
    --local) mode=local ;;
    --uninstall) mode=uninstall ;;
    -h | --help) sed -n '2,16p' "$0" 2> /dev/null || true; exit 0 ;;
    *) die "opção desconhecida: $arg" ;;
  esac
done

uninstall_local() {
  rm -f "$BIN_DIR/ferrugem-mail" "$DATA_DIR/applications/ferrugem-mail.desktop"
  rm -f "$DATA_DIR"/icons/hicolor/*/apps/ferrugem-mail.png
  command -v update-desktop-database > /dev/null && update-desktop-database "$DATA_DIR/applications" 2> /dev/null || true
}

if [ "$mode" = uninstall ]; then
  uninstall_local
  say "Ferrugem Mail removido de ~/.local. (Contas e cache continuam em ~/.config/FerrugemMail e ~/.local/share/FerrugemMail.)"
  exit 0
fi

[ "$(uname -m)" = x86_64 ] || die "por enquanto só há pacote para x86_64."
command -v curl > /dev/null || die "preciso do curl."

# Versão mais recente pelo redirecionamento de /releases/latest (sem a API).
tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$RELEASES/latest" | sed -n 's#.*/tag/##p')
version=${tag#v}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "ainda não há versão publicada em $RELEASES"
say "Ferrugem Mail $version"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

download() {
  local name=$1
  curl -fL --proto '=https' --retry 3 --progress-bar -o "$tmp/$name" "$RELEASES/download/$tag/$name"
  curl -fsSL -o "$tmp/SHA256SUMS" "$RELEASES/download/$tag/SHA256SUMS"
  (cd "$tmp" && grep " $name\$" SHA256SUMS | sha256sum -c --quiet -) || die "o SHA-256 de $name não confere."
}

if [ "$mode" = auto ] && command -v apt-get > /dev/null && command -v dpkg > /dev/null; then
  deb="ferrugem-mail_${version}_amd64.deb"
  download "$deb"
  say "Instalando o .deb (pede a sua senha)"
  sudo apt-get install -y "$tmp/$deb"
  say "Pronto: procure Ferrugem Mail no menu de aplicativos."
  exit 0
fi

name="ferrugem-mail-$version-linux-x86_64"
download "$name.tar.gz"
tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
say "Instalando em ~/.local"
uninstall_local
install -Dm755 "$tmp/$name/bin/ferrugem-mail" "$BIN_DIR/ferrugem-mail"
(cd "$tmp/$name/share" && find . -type f) | while read -r f; do
  install -Dm644 "$tmp/$name/share/$f" "$DATA_DIR/$f"
done
# O atalho aponta para o caminho completo, para funcionar mesmo sem ~/.local/bin no PATH.
sed -i "s#^Exec=ferrugem-mail#Exec=$BIN_DIR/ferrugem-mail#" "$DATA_DIR/applications/ferrugem-mail.desktop"
command -v update-desktop-database > /dev/null && update-desktop-database "$DATA_DIR/applications" 2> /dev/null || true
command -v gtk-update-icon-cache > /dev/null && gtk-update-icon-cache -q "$DATA_DIR/icons/hicolor" 2> /dev/null || true

# Bibliotecas do sistema que o app usa.
if command -v pacman > /dev/null; then
  missing=$(pacman -T openssl libxkbcommon-x11 libglvnd 2> /dev/null || true)
  [ -z "$missing" ] || say "Falta instalar: sudo pacman -S --needed $(echo $missing)"
elif command -v ldd > /dev/null && ldd "$BIN_DIR/ferrugem-mail" | grep -q 'not found'; then
  say "Faltam bibliotecas do sistema: $(ldd "$BIN_DIR/ferrugem-mail" | awk '/not found/{print $1}' | xargs)"
fi

say "Pronto: procure Ferrugem Mail no menu de aplicativos, ou rode $BIN_DIR/ferrugem-mail"
