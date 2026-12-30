#!/bin/sh
# opens the stories
set -e
cd "$(dirname "$0")"
# neither survives the zip: the permission to run it, + on a mac the trust in what was downloaded
chmod +x r-interface/r-interface
if [ "$(uname)" = "Darwin" ]; then
	xattr -dr com.apple.quarantine r-interface
fi
# it would rather use an r-object that's installed, which might be another version
R_INTERFACE_VIEWPORT_WORKER="$PWD/r-interface/r-interface"
export R_INTERFACE_VIEWPORT_WORKER
cd project
exec ../r-interface/r-interface --rojo dev.project.json "$@"
