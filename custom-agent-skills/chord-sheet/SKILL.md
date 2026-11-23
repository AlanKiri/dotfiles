---
name: chord-sheet
description: Turn a saved chord-chart webpage into a clean, portable, print-ready HTML sheet, optionally swapping in translated lyrics while keeping the chord grid character-for-character identical
argument-hint: "<saved-page.html> [translation.txt]"
triggers:
  - user
  - model
allowed-tools:
  - read
  - grep
  - glob
  - exec
  - edit
---

# Chord Sheet Cleaner and Lyric Translator

Convert a saved ("Save page as") chord/lyric chart from a chord site (ja.chordwiki.org, chordie, ultimate-guitar, etc.) into a single self-contained, print-ready HTML file with all website clutter removed. If a translation file is provided, also produce a translated version while leaving every chord, barline, and rhythm mark untouched. The output is meant to be printed — no interactive functionality survives.

## Inputs and outputs

- `saved-page.html` — the saved chart page, usually with a sibling `*_files/` asset directory
- Optional: plain-text translation file, one lyric line per line, blank lines between sections

Write the cleaned original-language sheet to `index.html`. If translating, write `index_<lang>.html` as well and leave `index.html` untouched.

## Phase 1: Clean the page

Keep only what a printed music sheet needs:

- Song title and credits (artist, lyricist, composer)
- Chart metadata: key markers (`Key: F`), BPM, time signature, notation legend (`-` = 8th note, `>` = accent), performance footnotes
- The chart itself: every chord-over-lyric line, section breaks, repeat and key-change markers, endings (e.g. ＜終わる場合＞)

Remove everything else: header/nav, sidebars, tags, ratings, video/CD/store links, ads, trackers, iframes, all `<script>` blocks, interactive controls (transposition forms, autoscroll buttons — dead without the site's server), all `onclick`/`oncopy`/`oncut` attributes, microdata attributes, cross-reference links that go nowhere offline, and the site copyright footer.

Migrate CSS. Do not link the site stylesheet; copy only the rules that lay out the chart into an embedded `<style>` block. For ChordWiki-style markup (spans classed `chord`, `word`, `wordtop`, `key`, `comment`), the essential rules:

```css
div.main { max-width: 800px; margin: 0 auto; line-height: 1.5em; }
span.chord { position: relative; top: -1.5em; font-size: smaller; font-family: sans-serif; color: blue; }
span.word  { position: relative; left: -0.5em; }
p.key { font-size: 12px; font-weight: bold; color: #dc143c; }
p.comment { font-weight: bold; font-size: 14px; }
h1.title { font-size: 18px; text-align: center; }
h2.subtitle { font-size: 12px; text-align: center; }
@media print {
  body { margin: 0; }
  span.chord { print-color-adjust: exact; -webkit-print-color-adjust: exact; }
}
```

The raised chord span (`top: -1.5em`) is what renders chords above lyrics; without it the chart collapses into a plain-text blob. For other sites, find the equivalent positioning rules in their CSS and port those instead of inventing new styles.

## Phase 2: Swap in translated lyrics

Rules, in order of importance:

1. The chord grid is sacred. Chord spans, barline `|` characters (both standalone barline chord spans and `|` inside word spans), accent marks (`>--`, `--`, `○-`), dash grids (`----`), and key markers must not change by one character.
2. Establish the song structure before editing: count and label sections (intro, verse 1, chorus 1, interlude, verse 2, chorus 2, outro, fade-outs). Interludes often sit between the two choruses, not where a quick skim suggests — mis-ordering sections is the most common failure and drops entire choruses.
3. Map translation lines onto the chart's lyric slots (word/wordtop spans) at matching musical positions, distributing words so each chord keeps roughly the same amount of text under it. Never split a word mid-word across spans. The source may split words across barlines (Japanese charts do this constantly); mirror that only at a natural morpheme or word boundary.
4. Translation files usually omit repeats, intro scat, and fade-outs because they repeat or carry no words. The chart must still show them: mirror the source syllable-for-syllable with the transliterated equivalent (トトロ → Totoro, トト|ロ → toto|ro), preserving the source's barline splits.
5. Preserve the translation file's wording, punctuation, and casing exactly. If a translated sentence spans two chart lines, break it at a word boundary at the barline. Only lowercase a capitalized line-start word when it joins mid-sentence.
6. Keep beat accounting honest in mixed word+dash slots: if the translated word has more syllables than the original, shorten the dash run to compensate (`いたら----|` → `stovi permirkus---|`). If the translation runs out of syllables where the source sings one, insert a full-width space (`　`) so the chord still has a span to sit above.
7. Chart comments and footnotes are metadata, not lyrics — leave them in the original language.

## Verification (mandatory)

A chord chart is too dense to verify by eye. Write a Python check and run it; do not declare done until all four pass.

1. Structure: parse both files into chart-line blocks (`<p class="line">` or the site's equivalent); block counts must match.
2. Grid: per block, span counts, span class sequences, every chord span's text, and the number of `|` in word/wordtop spans must be identical between the cleaned original and the translated file.
3. Lyrics: per block, strip grid characters (`|`, `-`, `>`, `○`, `~`), collapse whitespace, and compare the reconstructed word/wordtop text against the expected translated line.
4. Coverage: every non-empty line of the translation file must appear in the output, case-insensitively and ignoring spaces.

Skeleton for the grid comparison:

```python
import re, html
def blocks(path):
    body = re.search(r'<div class="main">(.*)</div>', open(path, encoding='utf-8').read(), re.S).group(1)
    out = []
    for b in re.findall(r'<p class="line[^"]*">(.*?)</p>', body, re.S):
        out.append([(cls, html.unescape(txt)) for cls, txt in
                    re.findall(r'<span class="(chord|word|wordtop)">(.*?)</span>', b, re.S)])
    return out
```

For Phase 1 alone, additionally strip event-handler attributes (`re.sub(r'\s(onclick|oncopy|oncut)="[^"]*"', '', s)`) before stripping tags, then unescape and compare the visible chart text against the source chart text.

Gotchas that bite:

- Naive tag-stripping silently corrupts text when an attribute contains `>` (e.g. `onclick="popupImage('/cd/>--.png', event)"`). Always strip `on*` attributes first.
- The source uses `>` where hand-written files use `>`; run everything through `html.unescape` before comparing.
- Barline `|` characters live in both chord spans and word spans; count both, in both files.
- A translated line that refuses to fit usually means the sections are mis-ordered — recount blocks against the source before touching the lyrics again.

## Definition of done

- One self-contained HTML file per language, zero external requests, no scripts
- Chord grid programmatically identical to the cleaned original
- All translation lines present
- Rendering checked in a browser print preview before handover
