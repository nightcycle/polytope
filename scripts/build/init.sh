#!/bin/sh
# everything a fresh checkout needs before it can be worked on, + a place to open in studio
set -e
: "${PROJECT:=dev.project.json}"
: "${BUILD_FILE:=build.rbxl}"
export PROJECT

sh scripts/build/install-deps.sh
rojo build "$PROJECT" --output "$BUILD_FILE"
