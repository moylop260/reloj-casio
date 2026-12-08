#!/bin/sh
# Render the user manual to PDF: Markdown to HTML with pandoc, then HTML to
# PDF with a headless Chrome, which keeps the emoji and the print style.
#
#   docs/build-manual.sh        every language
#   docs/build-manual.sh es     only docs/manual.es.md
#
# The PDFs, and the HTML they are printed from, are written to build/, which
# is not part of the repository.
set -eu

cd "$(dirname "$0")"
out="$(cd .. && pwd)/build"
mkdir -p "$out"

chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
command -v pandoc >/dev/null || { echo "pandoc is required" >&2; exit 1; }
[ -x "$chrome" ] || chrome="$(command -v chromium || command -v google-chrome || true)"
[ -n "$chrome" ] || { echo "Chrome or Chromium is required (or set CHROME)" >&2; exit 1; }

if [ $# -eq 0 ]; then
    set -- manual.md manual.*.md
elif [ "$1" = en ]; then
    set -- manual.md
else
    set -- "manual.$1.md"
fi

for source in "$@"; do
    name="${source%.md}"
    pandoc "$source" --from gfm+yaml_metadata_block --standalone \
        --embed-resources --css manual.css --output "$out/$name.html"
    "$chrome" --headless --disable-gpu --no-pdf-header-footer \
        --print-to-pdf="$out/$name.pdf" "file://$out/$name.html" 2>/dev/null
    echo "$out/$name.pdf"
done
