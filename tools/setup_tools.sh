#!/usr/bin/env bash
# Gets everything the project's checks and tools need onto a fresh machine (a build server, a new cloud session, a fresh clone):
# the Godot engine (tools/get_godot.sh) and the Python packages in tools/requirements.txt.
#
#   tools/setup_tools.sh
#
# Safe to run again: it only fetches what is missing.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
bash tools/get_godot.sh
python3 -m pip install --quiet --disable-pip-version-check -r tools/requirements.txt \
  || python3 -m pip install --quiet --disable-pip-version-check --break-system-packages -r tools/requirements.txt
echo "Tools ready: Godot $(.tools/godot --version | head -1), Python packages from tools/requirements.txt."
