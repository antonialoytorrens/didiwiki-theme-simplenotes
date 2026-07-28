#!/bin/bash
# Regenerates WikiHome as a list of every note, newest first, and WikiFiles
# as an {{upload}} form plus a gallery of every uploaded image.
#
#   didiwiki-refresh-home            refresh once
#   didiwiki-refresh-home --watch    refresh on every note/upload change
#
# --watch prefers inotify and falls back to polling if inotify-tools is not
# installed
set -euo pipefail

WIKI_HOME=${WIKI_HOME:-/var/lib/didiwiki}
WIKI_URL=${WIKI_URL:-http://127.0.0.1:8000}
PREVIEW_LEN=100
POLL=${POLL:-2}

# Uploaded filenames aren't restricted like note names (CreateForm.htm's
# [A-Za-z0-9_-]+), and a space/+/%/] breaks a wiki [target] link
# (wikiashtml.c:81-86 stops at the first whitespace). Encode targets only,
# never labels.
url_encode_filename() {
  local s=$1
  s=${s//%/%25} # must go first - the substitutions below introduce new %
  s=${s//+/%2B}
  s=${s// /%20}
  s=${s//]/%5D}
  printf '%s' "$s"
}

# One gallery entry: a thumbnail that links to the full image, plus a plain
# (non-clickable) filename caption. [target target] - same encoded path
# twice - makes didiwiki wrap the <img> in an <a href> to itself
# (wikiashtml.c:340-350's "[image link]" case). The caption stays outside
# any bracket: with an image-extension target, a second [target label]
# would put the label in the <a>'s href instead of using it as text, and
# never in an href built from the raw (unencoded) filename either way.
gallery_entry() {
  local name=$1 urlname
  urlname=$(url_encode_filename "$name")
  printf '* [images/%s images/%s]%s\n' "$urlname" "$urlname" "$name"
}

refresh() {
  local wikitext name urlname preview image count=0
  local images_wikitext="" files_wikitext="" image_count=0 file_count=0

  # #section1/#section2: didiwiki numbers headings by the order they
  # actually render (wiki.c's TOC logic) - it has no way to give a heading
  # a custom id, so the labels below read "#images"/"#files" but the actual
  # targets stay #section1/#section2. The images/files headings further
  # down always print - even empty - to keep that numbering fixed.
  wikitext="[Create + New note]  [WikiFiles + New file]"$'\n'
  wikitext+="[#section1 #images]  [#section2 #files]"$'\n\n'

  while IFS= read -r file; do
    name=${file##*/}
    # .prev.1 is the backup the wiki writes on every save (wiki.c:107).
    case $name in
      WikiHome | WikiHelp | WikiFiles | *.template | *.css | *.prev.*) continue ;;
    esac

    # Flatten to one line. Image refs go entirely (the picture is on the card);
    # other [ ] go because the label sits inside a [name label] wiki link.
    preview=$(sed -E 's/\[[^]]*\.(png|jpe?g|gif)\]//gI' "$file" |
      tr -s '[:space:]' ' ' | tr -d '[]')
    preview=${preview# }
    preview=${preview% }
    [ ${#preview} -gt $PREVIEW_LEN ] && preview="${preview:0:$PREVIEW_LEN}…"

    # Put the note's first image on the card. Only extensions the server serves
    # (wiki.c:1066); outside the label, so the card keeps exactly two anchors.
    image=$(grep -oiE '\[[^]]*\.(png|jpe?g|gif)\]' "$file" | head -1 || true)

    wikitext+="* ${image}[$name ${preview:-(empty note)}] [$name?delete x]"$'\n'
    count=$((count + 1))
  done < <(find "$WIKI_HOME" -maxdepth 1 -type f -printf '%T@ %p\n' | sort -rn | cut -d' ' -f2-)

  [ $count -eq 0 ] && wikitext+="No notes yet. Click *+ New note* above to create one."

  # A second <ul>, styled as a gallery grid in styles.css (nth-of-type
  # disambiguates it from the note grid above).
  while IFS= read -r file; do
    name=${file##*/}
    # The stock default logo (wiki.c:1898-1900), not a real upload.
    [ "$name" = "ciwiki.png" ] && continue
    images_wikitext+=$(gallery_entry "$name")$'\n'
    image_count=$((image_count + 1))
  done < <(find "$WIKI_HOME/images" -maxdepth 1 -type f -printf '%T@ %p\n' 2>/dev/null | sort -rn | cut -d' ' -f2-)

  wikitext+=$'\n----\n== Images\n\n'
  if [ $image_count -gt 0 ]; then
    wikitext+="$images_wikitext"
  else
    wikitext+="No images yet."
  fi

  while IFS= read -r file; do
    name=${file##*/}
    urlname=$(url_encode_filename "$name")
    files_wikitext+="| [files/$urlname $name]"$'\n'
    file_count=$((file_count + 1))
  done < <(find "$WIKI_HOME/files" -maxdepth 1 -type f -printf '%T@ %p\n' 2>/dev/null | sort -rn | cut -d' ' -f2-)

  wikitext+=$'\n----\n== Files\n\n'
  if [ $file_count -gt 0 ]; then
    wikitext+="$files_wikitext"
  else
    wikitext+="No files yet."
  fi

  curl -sS -X POST "$WIKI_URL/WikiHome?edit" \
    --data-urlencode "wikitext=$wikitext" \
    --data-urlencode "save=Save" \
    -o /dev/null

  echo "WikiHome refreshed with $count note(s), $image_count image(s), $file_count file(s)."
}

refresh_wikifiles() {
  local wikitext name gallery_wikitext="" count=0

  wikitext="{{upload}}"$'\n\n'

  while IFS= read -r file; do
    name=${file##*/}
    # The stock default logo (wiki.c:1898-1900), not a real upload.
    [ "$name" = "ciwiki.png" ] && continue
    gallery_wikitext+=$(gallery_entry "$name")$'\n'
    count=$((count + 1))
  done < <(find "$WIKI_HOME/images" -maxdepth 1 -type f -printf '%T@ %p\n' 2>/dev/null | sort -rn | cut -d' ' -f2-)

  if [ $count -gt 0 ]; then
    wikitext+="$gallery_wikitext"
  else
    wikitext+="No images yet."
  fi

  curl -sS -X POST "$WIKI_URL/WikiFiles?edit" \
    --data-urlencode "wikitext=$wikitext" \
    --data-urlencode "save=Save" \
    -o /dev/null

  echo "WikiFiles refreshed with $count image(s)."
}

refresh_all() {
  refresh
  refresh_wikifiles
}

# Both watchers ignore WikiHome, WikiFiles and *.prev.* - refresh_all()
# writes both (wiki.c:107 renames the old copy to *.prev.1), so reacting to
# either would trigger itself forever.

watch_inotify() {
  # -m stays resident so a refresh's own writes queue instead of being
  # missed; the inner read swallows the rest of each burst. No -r: images/
  # and files/ need listing explicitly or uploads go unnoticed.
  inotifywait -qm --exclude '/(WikiHome|WikiFiles|\..*|.*\.prev\..*)$' \
    -e close_write,delete,moved_to,moved_from \
    "$WIKI_HOME" "$WIKI_HOME/images" "$WIKI_HOME/files" |
    while read -r _; do
      while read -r -t 0.3 _; do :; done
      refresh_all
    done
}

# One stat per file. Changes when a note, image or file is added, removed or
# written.
fingerprint() {
  {
    find "$WIKI_HOME" -maxdepth 1 -type f \
      -not -name 'WikiHome' -not -name 'WikiFiles' -not -name '*.prev.*' \
      -printf '%T@ %s %p\n'
    find "$WIKI_HOME/images" "$WIKI_HOME/files" -maxdepth 1 -type f \
      -printf '%T@ %s %p\n' 2>/dev/null
  } | sort | cksum
}

watch_poll() {
  local last new
  last=$(fingerprint)
  while sleep "$POLL"; do
    new=$(fingerprint)
    # Only talk to the wiki when something changed: polling every ${POLL}s
    # must not mean POSTing every ${POLL}s.
    [ "$new" = "$last" ] && continue
    last=$new
    refresh_all
  done
}

if [ "${1:-}" != --watch ]; then
  refresh_all
  exit 0
fi

refresh_all

if command -v inotifywait >/dev/null; then
  watch_inotify
else
  echo "WARNING: inotify-tools not installed - polling every ${POLL}s instead." >&2
  echo "WARNING: install inotify-tools for instant, zero-CPU updates." >&2
  watch_poll
fi
