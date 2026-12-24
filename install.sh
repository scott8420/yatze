#!/usr/bin/env bash
# Install Yatzé! for this user (no root): ~/.local/bin/yatze, its .desktop
# entry, icons and metainfo, then refresh the caches GNOME reads.
#   ./install.sh            builds Release first if needed
#   ./install.sh --release   the same: this always builds a release
#   PREFIX=/usr/local sudo -E ./install.sh   (system-wide, if you want it)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

# This always builds a release; --release is accepted so every app's installer
# takes the same option.
rel_args=()
for a in "$@"; do if [ "$a" != --release ]; then rel_args+=("$a"); fi; done
set -- ${rel_args[@]+"${rel_args[@]}"}
PREFIX="${PREFIX:-$HOME/.local}"
# A build-release/ made in another folder (or that came with a clone) makes CMake
# refuse. It is only a build folder: start it fresh.
if [[ -f build-release/CMakeCache.txt ]]; then
    was="$(sed -n 's/^CMAKE_HOME_DIRECTORY:INTERNAL=//p' build-release/CMakeCache.txt)"
    [[ "$(realpath -m "$was")" == "$(pwd -P)" ]] || rm -rf build-release
fi
cmake -B build-release -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX"
cmake --build build-release -- -j"$(nproc)"
cmake --install build-release
for c in gtk4-update-icon-cache gtk-update-icon-cache; do   # Fedora / Ubuntu name it either way
    if command -v "$c" >/dev/null; then "$c" -q -t -f "$PREFIX/share/icons/hicolor" || true; break; fi
done
command -v update-desktop-database >/dev/null && update-desktop-database -q "$PREFIX/share/applications" || true
echo ""
echo "Installed to $PREFIX. Yatzé! is in the GNOME overview (search \"Yatze\" or \"dice\")."
case ":$PATH:" in *":$PREFIX/bin:"*) ;; *) echo "Note: $PREFIX/bin is not on PATH (the overview launcher still works).";; esac
