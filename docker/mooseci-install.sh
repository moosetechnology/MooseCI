#!/usr/bin/env bash
set -e

# The group of the MooseCI baseline to install (default, python, all, ...)
GROUP="${1:-default}"

echo "Installing MooseCI ($GROUP group) in the image..."
# Lock the image's own Famix and MooseIDE first: the Moose image registers them but not as
# loaded, so dependencies that ask for them from their development branches would otherwise
# reload part of them and mix two versions (same as script/lock-moose.st for smalltalkCI).
./pharo --headless Moose13/Moose13.image eval --save "Metacello new baseline: 'Famix'; repository: 'github://moosetechnology/Famix:development/src'; lock. Metacello new baseline: 'MooseIDE'; repository: 'github://moosetechnology/MooseIDE:development/src'; lock. Metacello new baseline: 'MooseCI'; repository: 'github://moosetechnology/MooseCI:master/src'; load: #('$GROUP')."
