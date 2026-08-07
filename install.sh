#!/usr/bin/env bash
# Symlink every tracked dotfile into $HOME. Safe to run repeatedly.
#
#   ./install.sh                          # link into $HOME
#   DOTFILES_HOME=/tmp/fake ./install.sh  # link into a throwaway tree (test)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${DOTFILES_HOME:-$HOME}"

# The repo's own files live at the root and are not dotfiles.
SKIP=".gitignore install.sh README.md"

linked=0 backed_up=0 skipped=0

# ponytail: git ls-files is the file list. No manifest to keep in sync, and a
# file that is not committed is not installed — which is the same allowlist
# .gitignore already enforces.
while IFS= read -r f; do
	case " $SKIP " in *" $f "*) continue ;; esac

	src="$REPO/$f"
	target="$DEST/$f"

	# Already pointing at this repo — nothing to do. Without this check a
	# second run would back up the symlink over the real .bak and lose the
	# original file.
	if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$src")" ]; then
		skipped=$((skipped + 1))
		continue
	fi

	# -e is false for a broken symlink, so test -L too or it survives the move.
	if [ -e "$target" ] || [ -L "$target" ]; then
		mv "$target" "$target.bak"
		echo "backup  $f -> $f.bak"
		backed_up=$((backed_up + 1))
	fi

	mkdir -p "$(dirname "$target")"
	ln -sfn "$src" "$target"
	echo "link    $f"
	linked=$((linked + 1))
done < <(git -C "$REPO" ls-files)

echo "--- $linked linked, $backed_up backed up, $skipped already correct"
