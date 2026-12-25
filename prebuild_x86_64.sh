#!/bin/sh

set -ex

source env.sh

jhbuild shell <<END
	rustup target add x86_64-apple-darwin
	sed -I "" s/stable-aarch64-apple-darwin/stable-x86_64-apple-darwin/ "$HOME/.new_local/settings.toml"
	# was `cargo install build-c` but build-c doesn't exist no crates.io
	# cargo install cargo-c --features=vendored-openssl
END
