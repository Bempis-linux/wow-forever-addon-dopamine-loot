#!/usr/bin/env bash
# Stops a release whose player-facing notes weren't updated. Run by the release workflow before anything is
# published, by the pre-push hook when a v* tag is pushed, and by the kit's release-check.sh.
# Usage: check-release-notes.sh <version or tag> [git ref; default: the files on disk]
# Needs, for that version: the same ## Version in the .toc, a CHANGELOG.md section with text, and, if the addon has
# a WhatsNew.lua, an entry at the top of it:
#   { version = "1.7.0", features = { { name = "...", text = "..." }, ... } },
#   { version = "1.7.1", nothing = "Small fixes only" },          -- a release that deliberately shows no window
whats_new=required
set -u
version="${1#refs/tags/}"; version="${version#v}"; ref="${2:-}"; fail=0
[ -n "$version" ] || { echo "usage: check-release-notes.sh <version> [git ref]" >&2; exit 2; }
bad() { echo "  ERROR  $*"; fail=1; }
files() { if [ -n "$ref" ]; then git ls-tree -r --name-only "$ref"; else git ls-files -co --exclude-standard; fi; }
text() { if [ -n "$ref" ]; then git show "$ref:$1"; else cat "$1"; fi | tr -d '\r'; }
unfinished='\b(TODO|TBD|FIXME|XXX)\b|lorem ipsum|placeholder|sample text|not final|YYYY|\.\.\."'

toc=$(files | grep -E '^[^/]+/[^/]+\.toc$' | grep -v '^deprecated/' | head -1)
if [ -z "$toc" ]; then bad "no <Addon>/<Addon>.toc"; else
  tv=$(text "$toc" | sed -n 's/^## Version: *//p' | head -1)
  [ "$tv" = "$version" ] || bad "$toc says Version $tv, the release is $version"
fi

log=$(text CHANGELOG.md 2>/dev/null | awk -v v="$version" '/^## /{on=($2==v || $2=="v" v)} on')
if [ "$(printf '%s\n' "$log" | sed 1d | grep -c '[[:alnum:]]')" -eq 0 ]; then bad "CHANGELOG.md has no text under '## $version'"
elif printf '%s' "$log" | grep -qiE "$unfinished"; then bad "CHANGELOG.md $version still has placeholder text: $(printf '%s' "$log" | grep -iE "$unfinished" | head -1)"; fi

news=$(files | grep -E '^[^/]+/WhatsNew\.lua$' | grep -v '^deprecated/' | head -1)
if [ -n "$news" ]; then
  # the entries, without comments; the newest one runs from the first "version =" to the next
  body=$(text "$news" | sed 's/^[[:space:]]*--.*$//')
  top=$(printf '%s\n' "$body" | grep -oE '\bversion *= *"[^"]*"' | head -1 | sed 's/.*"\(.*\)"/\1/')
  if [ "$top" != "$version" ]; then bad "$news: the newest entry is ${top:-missing}, the release is $version. Write what's new, or say nothing = \"why\""
  else
    entry=$(printf '%s\n' "$body" | awk '/(^|[^[:alnum:]_])version *= *"/{n++} n==1')
    if printf '%s' "$entry" | grep -qiE "$unfinished"; then bad "$news $version still has placeholder text: $(printf '%s' "$entry" | grep -iE "$unfinished" | head -1)"; fi
    if ! printf '%s' "$entry" | grep -qE '\bnothing *= *"[^"]+"'; then
      printf '%s' "$entry" | grep -qE '\btext *= *"[^"]+"' || bad "$news $version has no features with text"
      printf '%s' "$entry" | grep -qE '\b(name|text) *= *""' && bad "$news $version has an empty name or text"
    fi
  fi
elif [ "$whats_new" = required ]; then bad "no <Addon>/WhatsNew.lua"
fi
[ $fail -eq 0 ] && echo "  ok     release notes for $version are written" || echo "release notes: not ready, nothing should be published"
exit $fail
