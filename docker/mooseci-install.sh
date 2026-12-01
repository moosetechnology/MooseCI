#!/usr/bin/env bash
set -e

# The group of the MooseCI baseline to install (default, python, all, ...)
GROUP="${1:-default}"

echo "Installing MooseCI ($GROUP group) in the image..."
# useLoaded: keep the image's own Famix and MooseIDE; dependencies that ask for them from
# their development branches would otherwise reload part of them and mix two versions.
./pharo --headless Moose13/Moose13.image eval --save "Metacello new baseline: 'MooseCI'; repository: 'github://moosetechnology/MooseCI:master/src'; onConflict: [ :ex | ex useLoaded ]; onUpgrade: [ :ex | ex useLoaded ]; load: #('$GROUP')."
