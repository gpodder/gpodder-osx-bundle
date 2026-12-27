#!/bin/sh

set -ex

. env.sh

jhbuild shell <<END
	rustup target add x86_64-apple-darwin
	sed -I "" s/stable-aarch64-apple-darwin/stable-x86_64-apple-darwin/ "$HOME/.new_local/settings.toml"
END
