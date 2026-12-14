# Chord Sheet Fetcher and Lyric Translator (Markdown)

Convert a chord/lyric chart URL (ja.chordwiki.org, ultimate-guitar.com, chordie, etc.) into a Markdown chord chart — a ` ```chords ` code block with chord names on their own line above the lyric syllable where they change. You fetch and parse the page yourself — the user only sends a URL. If a translation file is provided, also produce a translated `.md` while leaving every chord, barline, and rhythm mark untouched.

## Inputs and outputs

- A chart URL from the user
- Optional: plain-text translation file, one lyric line per line, blank lines between sections

Write the chart to `{Song} - {Composer}.md` (Obsidian vault: `Markdown/`). Per vault rules: move any prior version of the chart to `Backup/` first, and add/update the row in `Markdown/INDEX.md`. Keep intermediates (`raw.html`, block dumps, the checker script) in a scratch subdirectory — they are verification inputs, not deliverables.

## Target format

- `# {Song} Chords` H1, then one ` ```chords ` fenced block containing everything else.
- Two-row layout: chord names on their own line, positioned with U+0020 spaces directly above the lyric syllable where they change. No tabs, no NBSP/U+2005/etc. for alignment — ever.
- Lyric row carries the rhythm grid exactly where the source puts it: `|` barlines, `-` held syllables / eighth-note dashes, `>` / `○` / `~` marks.
- Instrumentals are bare chord rows (plus a dash-grid row if the source has one).
- `[Section]` labels (`[Intro]`, `[Verse 1]`, `[Chorus 2]`, `[Bridge]`, `[Outro]`...), separator lines are a single U+0020 space.
- `　` (U+3000) inside lyrics is content — keep it. Metadata lines (`Key: F`, BPM/notation legends, `Capo - 2nd fret`, `＜終わる場合＞`, `※N>` footnotes) are plain text lines, kept in place, in the original language.

## Phase 0: Fetch

```bash
curl -sL --compressed -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Safari/537.36" "<url>" -o raw.html
```

- Sanity-check `raw.html`: non-trivial size, real chart markup inside, not a Cloudflare/JS challenge page. Under ~100 KB usually means blocked, not a small page.
- Check charset (`file raw.html`, `<meta charset>`): old ChordWiki pages can be EUC-JP — `iconv -f EUC-JP -t UTF-8` when needed. Mojibake in the terminal is the tell.
- Do NOT use `webfetch` for extraction — it returns readability-filtered text and destroys the markup structure.
- If curl is blocked (403, Cloudflare `Just a moment...` challenge — ja.chordwiki.org does this): try the Wayback Machine next — `curl "http://archive.org/wayback/available?url=<url>"`, then fetch the snapshot with the `id_` suffix (`https://web.archive.org/web/<ts>id_/<url>` gives the unwrapped original HTML). Chart content for old songs is stable; still, eyeball the snapshot date. Then: real browser (chrome-devtools MCP if configured) dumping `document.documentElement.outerHTML`. Last resort: ask the user to "Save page as" — extraction is the same from there.
- Older ChordWiki snapshots put `onclick` handlers on chord spans — match `<span class="(chord|word|wordtop)"[^>]*>` (attributes may follow the class), not `">` immediately after.

## Phase 1: Extract to the two-row model

Normalize every site into ONE intermediate model — an ordered list of blocks: `text` lines (section labels, key markers, comments) and `pair` rows (chord row, lyric row). Chord rows and lyric rows are plain strings; columns are display width (CJK/full-width chars = 2, `east_asian_width` in `WF`).

### ChordWiki (ja.chordwiki.org)

Server-rendered: `raw.html` contains `div.main` with `<p class="line">` blocks of `span.chord` / `span.word` / `span.wordtop`, plus `p.key` and `p.comment`. Flatten each `p.line` into a pair by replaying the browser's flow layout:

- A span's column = cumulative display width of all preceding spans in the block.
- `span.chord` → **top row**. This includes not just chord names but `|`, `>--`, `○-`, `--`, `～` — ChordWiki classes all raised marks as chords.
- `span.wordtop` → top row only if its text is all grid chars (`|`, `>`, `-`, `○`, `~`, spaces) — i.e., a leading barline, not a lyric. Otherwise → lyric row (pickup words like "Mano kaimynas" are lyrics).
- `span.word`, bare text (`&nbsp;` → space) → lyric row.
- `&gt;`/`&amp;` etc. need `html.unescape`. Bare `\n` between spans collapses to nothing — do not paint it.

`p.key` / `p.line.comment` → `text` lines in place. `<br>` → section boundary: emit a ` ` separator and assign the next `[Section]` label in order — ChordWiki has no labels, so count sections against the song structure first (intro / verse / chorus / interlude / outro; the `<br>` before `Key:` changes is usually a modulation bar, not a new section).

### Ultimate Guitar

The rendered DOM is JS-built, but the full tab ships in the HTML as JSON inside `<div class="js-store" data-content='...'>`:

- `html.unescape` the `data-content` attribute, then `json.loads` — the blob is HTML-entity-encoded AND JSON-escaped; never regex into it.
- The path moves between releases (`store.page.data.tab.content`, `store.page.data.tab_view.wiki_tab.content`, ...). Robust approach: walk the JSON for a string containing `[ch]` markers — that is the tab body. Nearby fields give `song_name`, `artist_name`, `tonality`, `capo`, `tuning`, `username`.
- Normalize the body: `\r\n` → `\n`, and replace `\u2005` (four-per-em) with plain space — UG authors use it for lyric spacing and it violates the no-unicode-spaces alignment rule.
- The body is UG's native two-line layout — KEEP IT VERBATIM, do not flatten through a flow model:
  - `[tab]...\nlyric line[/tab]` blocks: first line is the chord row (strip `[ch]`/`[/ch]` tags, names stay at their stripped-line columns), second line is the lyric row, kept character-for-character.
  - `[ch]X[/ch]  [ch]Y[/ch]`-only lines (instrumentals): bare chord row.
  - `[Verse]`-style bracketed lines → `[Section]` labels.
  - `Capo - 2nd fret`-style notes → `text` lines in place.
- If a tab anchors chords inline (`[ch]Am[/ch]lyric` on one line), each chord's column is its position on the stripped line; split the lyric there — chords may land mid-word, that is the intended anchor.

### Other sites (chordie, etc.)

Mostly `<pre>` text — treat like UG's two-line layout: chord lines above lyric lines, merge by column.

## Phase 1.5: Romanize Japanese lyrics (when asked / when the vault wants romaji)

Japanese lyric text is converted to Hepburn romaji. This is a special case of the Phase 2 swap — every grid rule there applies: chord rows and all `|` / `-` / `>` / `○` / `~` marks stay byte-identical; only sung text changes.

- Furigana annotations `漢字(かな)` resolve to their parenthesized reading BEFORE romanizing — `空(そら)` → `sora`, `描(か)いた` → `kaita`. Annotations are often split across spans at barlines (`空(そ` + `ら)`); reconstruct the full lyric line first, resolve, then romanize — never romanize a span fragment.
- Vault romaji conventions (match existing charts): particles は→wa, へ→e, を→wo; keep long vowels as `ou`/`uu`/`ei` (no macrons); `っ`/small-つ doubles the following consonant; `ん` stays `n` (write `n'` before vowels/y only when ambiguous).
- Distribute romaji words under the same chord slots the kana syllables occupied — one sung syllable keeps its chord. Romaji words are longer than the kana they replace, so borrow space from neighboring dash runs / lyric gaps rather than shifting chords.
- Do NOT romanize chart metadata or comments (`BPM=…`, `＜終わる場合＞`, `※N>` footnotes, `＜コピー…` directives) — they stay in the original language.
- Same verification applies: lyric rows stripped of grid chars must equal the expected romaji line.

## Phase 2: Swap in translated lyrics

Operate on the two-row model, not raw text. Rules, in order of importance:

1. **The chord rows are sacred.** Every chord row, every `|`, `-`, `>`, `○`, `~` in lyric rows, key markers — not one character may change. Translating only replaces lyric text.
2. Establish the song structure before editing: count and label sections. Interludes often sit between the two choruses, not where a quick skim suggests — mis-ordering sections is the most common failure and drops entire choruses.
3. Map translation lines onto lyric rows at matching musical positions. Each chord row's columns define lyric slots: the text under a chord = from its column to the next chord's column. Distribute words so each chord keeps roughly the same amount of text under it. Never split a word mid-word; if the source splits a word across a barline (Japanese charts do this constantly — `トト|ロ`), mirror only at a natural morpheme or word boundary (`toto|ro`).
4. Translation files usually omit repeats, intro scat, and fade-outs. The chart must still show them: mirror the source syllable-for-syllable with the transliterated equivalent (トトロ → Totoro), preserving barline splits.
5. Preserve the translation file's wording, punctuation, and casing exactly. A translated sentence spanning two chart lines breaks at a word boundary at the barline. Only lowercase a capitalized line-start word when it joins mid-sentence.
6. Keep beat accounting honest in mixed word+dash slots: a longer translated word gets a shortened dash run (`いたら----|` → `stovi permirkus---|`). If the translation runs out of syllables where the source sings one, insert a `　` so the chord still has a slot to sit above.
7. Comments and footnotes are metadata — leave them in the original language.

## Verification (mandatory)

Write a Python check and run it; do not declare done until all pass.

1. **Structure**: parse both `.md` files — extract the ` ```chords ` block, split into (chord-row, lyric-row) pairs and text lines. Block counts must match.
2. **Grid**: chord rows identical character-for-character between original and translated file; count of `|` / `>` / `○` / `~` per lyric row identical.
3. **Lyrics**: per pair, strip grid chars (`|`, `-`, `>`, `○`, `~`) from the lyric row, collapse whitespace, compare against the expected translated line.
4. **Coverage**: every non-empty translation line appears in the output, case-insensitively, ignoring spaces.

Skeleton:

```python
import re
CHORD_ROW = re.compile(r'^[A-G(|[\]#/>~\-○\s]*[A-G(#b][\w#/()|>~\-○\s]*$')
def blocks(path):
    """split a ```chords block into ('pair', chord_row, lyric_row) and ('text', s)"""
    txt = re.search(r'```chords\n(.*?)```', open(path, encoding='utf-8').read(), re.S).group(1)
    rows = [l for l in txt.split('\n') if l.strip()]
    out, i = [], 0
    while i < len(rows):
        r = rows[i].rstrip()
        if r.startswith('[') and r.endswith(']') or not CHORD_ROW.match(r):
            out.append(('text', r)); i += 1; continue
        nxt = rows[i+1].rstrip() if i + 1 < len(rows) else None
        if nxt and not CHORD_ROW.match(nxt) and not (nxt.startswith('[') and nxt.endswith(']')):
            out.append(('pair', r, nxt)); i += 2
        else:
            out.append(('pair', r, None)); i += 1
    return out
```

(`CHORD_ROW` is a heuristic — chord rows contain only chord tokens, `|`, accent marks and spaces, no lowercase lyric words. Tune per file; comment/label lines like `Key: F` or `[Verse]` fall through to `text`.)

Gotchas that bite:

- `&gt;`/`&amp;` in source HTML need `html.unescape` before comparing.
- `|` lives both in chord rows (standalone barlines) and inside lyric rows (word splits, dash grids) — count both.
- A translated line that refuses to fit usually means sections are mis-ordered — recount blocks against the source before touching lyrics again.
- UG's `js-store` JSON is double-encoded — unescape the attribute first, then `json.loads`.
- Chord columns on UG `[tab]` lines must be measured on the tag-stripped line — the `[ch]` markup itself inflates positions if counted raw.
- Do NOT flatten UG's two-line layout through a span-flow model (ChordWiki-style chord+word flow) — lyric columns drift right by chord-name widths. UG is already the target format; keep it verbatim.

## Definition of done

- One `.md` per language, `# Title` + ` ```chords ` block, U+0020-only alignment, no tabs
- Chord rows programmatically identical between language versions; lyric-row grid marks preserved
- All translation lines present
- Opened in Obsidian and eyeballed for monospace alignment before handover
