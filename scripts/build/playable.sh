#!/bin/sh
# a folder for each system with the stories + what plays them, nothing else has to be installed
set -e
: "${OUT:=build/playable}"
# as r-interface names its releases
: "${SYSTEMS:=windows-x86_64 linux-x86_64 macos-aarch64}"

VERSION="$(sed -n 's|^r-interface *= *"Anime-Vanguards/r-interface@\([^"]*\)".*|\1|p' rokit.toml)"
if [ -z "$VERSION" ]; then
	echo "rokit.toml has no r-interface"
	exit 1
fi
if [ ! -d Packages ] || [ ! -d DevPackages ]; then
	echo "the packages aren't installed, run scripts/build/install-deps.sh first"
	exit 1
fi

fetch() {
	FOLDER="$OUT/$1"
	mkdir -p "$FOLDER/r-interface" "$FOLDER/project"
	curl --fail --silent --show-error --location --retry 3 --output "$FOLDER.zip" \
		"https://github.com/Anime-Vanguards/r-interface/releases/download/v$VERSION/r-interface-$VERSION-$1.zip"
	# its licenses come along with it
	unzip -q "$FOLDER.zip" -d "$FOLDER/r-interface"
	rm "$FOLDER.zip"
	cp -R src dev Packages DevPackages dev.project.json LICENSE "$FOLDER/project"
	case "$1" in
		windows*) cp scripts/build/playable/play.cmd "$FOLDER" ;;
		*) cp scripts/build/playable/play.sh "$FOLDER" ;;
	esac
	echo "built $FOLDER"
}

rm -rf "$OUT"
mkdir -p "$OUT"
PIDS=""
for SYSTEM in $SYSTEMS; do
	fetch "$SYSTEM" &
	PIDS="$PIDS $!"
done
# by itself, wait doesn't tell if one of them failed
for PID in $PIDS; do
	wait "$PID"
done
