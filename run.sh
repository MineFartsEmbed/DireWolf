#!/bin/sh

pkgs=(libgps30t64 libgps-dev libhamlib4t64 libhamlib-dev)
for pkg in "${pkgs[@]}"; do
    if ! dpkg -s "$pkg" >/dev/null 2>&1; then
        sudo apt install -y "$pkg"
    fi
done

# Get the folder where this script is located
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Add the local bin path to the library lookup matrix
export LD_LIBRARY_PATH="$SCRIPT_DIR/bin:$LD_LIBRARY_PATH"

# If the user didn't specify a config file (-c) in the arguments, force it to use our local one
HAS_CONFIG=0
for arg in "$@"; do
    if [ "$arg" = "-c" ]; then
        HAS_CONFIG=1
        break
    fi
done

# Execute direwolf
if [ $HAS_CONFIG -eq 1 ]; then
    # User passed their own config file, just feed it symbols and run
    exec "$SCRIPT_DIR/bin/direwolf" -t 0 "$@"
else
    # No config passed; point it to our local generated config and local share folder
    exec "$SCRIPT_DIR/bin/direwolf" -t 0 -c "$SCRIPT_DIR/direwolf.conf" "$@"
fi

