#!/bin/sh
set -eu

case "$1" in
    /*) libdir=$1 ;;
    *) libdir="$MESON_INSTALL_PREFIX/$1" ;;
esac

library=liblinkcell_eh.dylib
installed_dir="${DESTDIR:-}$libdir"

# Staging changes the prefix used by the loader. A direct prefix install
# keeps the linked install name. System Linkcell keeps its install name.
if [ -n "${DESTDIR:-}" ] && [ -f "$installed_dir/$library" ]; then
    module="$installed_dir/dseams_core.so"
    install_name_tool -change "$libdir/$library" "@loader_path/$library" "$module"
    codesign --force --sign - "$module"
fi
