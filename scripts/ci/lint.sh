#!/bin/sh
# quick test that can run after every commit
set -e
stylua --check src dev
selene src dev
