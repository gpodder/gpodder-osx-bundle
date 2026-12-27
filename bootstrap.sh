#!/bin/sh

set -e

target_arch="${1}"
builder="${2}"

. env.sh
. pins.sh

# to allow bootstrapping again, try to delete everything first
for f in "_gtk-osx" "_bundler" "$HOME/.newlocal"; do
	if [ -e "$f" ]; then
		chmod -R u+w "$f"
		rm -Rf "$f"
	fi
done
rm -Rf "$HOME/.newlocal"
rm -f "$HOME/.config/jhbuildrc"
rm -f "$HOME/.config/jhbuildrc-custom"

mkdir -p "$HOME/.config"
cp misc/jhbuildrc-custom "$HOME/.config/jhbuildrc-custom"

# patch with target_arch
if [ -n "$target_arch" ] && [ "$target_arch" != arm64 ]; then
	sed -i "" \
		's/architectures=\["arm64"\]/architectures=["'"$target_arch"'"]/' \
		"$HOME/.config/jhbuildrc-custom"
	cat "$HOME/.config/jhbuildrc-custom"
fi

git clone https://gitlab.gnome.org/GNOME/gtk-osx.git _gtk-osx
(cd _gtk-osx && git checkout "$PIN_GTK_OSX_COMMIT")
# don't silence curl errors when bootstrapping
sed -i '' 's:curl -ks :curl -ksS :' _gtk-osx/gtk-osx-setup.sh
./_gtk-osx/gtk-osx-setup.sh

git clone https://gitlab.gnome.org/GNOME/gtk-mac-bundler.git _bundler
(cd _bundler && git checkout "$PIN_GTK_MAC_BUNDLER_COMMIT")
(cd _bundler && make install bindir="$HOME/.new_local/bin")

# Add cross-build rust architecture
# Source: https://gitlab.gnome.org/GNOME/gtk-osx/-/wikis/Cross-Compiling-x86_64-on-Apple-Silicon
if [ "$target_arch" = x86_64 ] && [ -n "$builder" ] && [[ "$builder" != *-intel ]]; then
jhbuild shell <<END
	rustup target add x86_64-apple-darwin
	sed -I "" s/stable-aarch64-apple-darwin/stable-x86_64-apple-darwin/ "$HOME/.new_local/settings.toml"
END
cat "$HOME/.new_local/settings.toml"
fi
