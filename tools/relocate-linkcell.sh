#!/bin/sh
set -eu

case "$1" in
    /*) libdir=$1 ;;
    *) libdir="$MESON_INSTALL_PREFIX/$1" ;;
esac

library=liblinkcell_eh.dylib
installed_dir="${DESTDIR:-}$libdir"

# A bundled Linkcell sits beside the module in both staged and rock installs.
# System Linkcell keeps its original install name.
if [ -f "$installed_dir/$library" ]; then
    module="$installed_dir/dseams_core.so"
    install_name_tool -change "$libdir/$library" "@loader_path/$library" "$module"
    codesign --force --sign - "$module"
fi
