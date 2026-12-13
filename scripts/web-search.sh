#!/usr/bin/env bash
# Search anything from anywhere (SUPER + Space) → opens in Firefox and focuses it.
#   type words            Brave Search (works in any browser; it is what makes the !bangs work)
#   type a URL/domain     opens it directly       (github.com/foo, localhost:8080, https://…)
#   !bang words           Brave Search bangs:     !g google · !gh github · !aw arch wiki
#                         !yt youtube · !so stackoverflow · !w wikipedia · !mdn · !npm · !pypi
#   go <pkg>              pkg.go.dev              man <page>   man7.org (Linux man pages)
#   rs <crate>            docs.rs                 ap <pkg>     archlinux.org packages
#   chatgpt|gpt <question>   ask ChatGPT     claude <question>   ask Claude
#   gemini <question>        ask Gemini (Gemini has no official prefill link, so the question
#                            is also copied to the clipboard: paste with Ctrl+V if the box is empty)
#   (the AI word alone just opens that site)
# Recent searches are listed first (stored in ~/.local/state/nightshift/search-history).
set -uo pipefail
. "$(dirname "$(readlink -f "$0")")/lib.sh"
need rofi
BROWSER="${NS_BROWSER:-firefox}"
command -v "$BROWSER" >/dev/null || BROWSER=xdg-open
HIST="$STATE/search-history"; touch "$HIST"

q=$(tac "$HIST" | awk '!seen[$0]++' | head -50 |
    rofi -dmenu -i -p "search" \
         -mesg "words → Brave Search · URL → open · !gh !aw !yt bangs · go/rs/man/ap <name> · chatgpt/claude/gemini <question>" \
         -theme-str 'window { width: 720px; } listview { lines: 8; }') || exit 0
q="$(printf '%s' "$q" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
[[ -z "$q" ]] && exit 0
printf '%s\n' "$q" >> "$HIST"
tail -n 500 "$HIST" > "$HIST.tmp" && mv "$HIST.tmp" "$HIST"

enc() { python3 -I -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$1"; }
rest="${q#* }"
[[ "$q" == *" "* ]] || rest=""
first="${q%% *}"; first="${first,,}"     # first word, lowercase: "ChatGPT how…" works too

case "$first" in
    chatgpt|gpt)
        url="https://chatgpt.com/${rest:+?q=$(enc "$rest")}" ;;
    claude)
        url="https://claude.ai/new${rest:+?q=$(enc "$rest")}" ;;
    gemini)
        url="https://gemini.google.com/app${rest:+?q=$(enc "$rest")}"
        if [[ -n "$rest" && -z "${NS_DRY:-}" ]] && command -v wl-copy >/dev/null; then
            printf '%s' "$rest" | wl-copy
            notify "Gemini" "Question copied: if the box is empty, paste with Ctrl+V"
        fi ;;
esac

[[ -z "${url:-}" ]] && case "$q" in
    http://*|https://*|file://*)                 url="$q" ;;
    localhost*|127.0.0.1*|0.0.0.0*)              url="http://$q" ;;
    "go "*)  url="https://pkg.go.dev/search?q=$(enc "$rest")" ;;
    "rs "*)  url="https://docs.rs/releases/search?query=$(enc "$rest")" ;;
    "man "*) url="https://search.brave.com/search?q=$(enc "site:man7.org $rest")" ;;
    "ap "*)  url="https://archlinux.org/packages/?q=$(enc "$rest")" ;;
    *)
        # a single "word.tld[/path]" with no spaces is treated as an address
        if [[ "$q" != *" "* && "$q" =~ ^[A-Za-z0-9.-]+\.[A-Za-z]{2,}(:[0-9]+)?(/.*)?$ ]]; then
            url="https://$q"
        else
            url="https://search.brave.com/search?q=$(enc "$q")"
        fi ;;
esac

[[ -n "${NS_DRY:-}" ]] && { printf '%s\n' "$url"; exit 0; }   # testing: print, don't open
setsid -f "$BROWSER" "$url" >/dev/null 2>&1
# bring the browser window forward (Firefox opens the tab in its existing window)
( sleep 0.4; hyprctl dispatch 'hl.dsp.focus({ window = "class:^(firefox)$" })' >/dev/null 2>&1 ) &
