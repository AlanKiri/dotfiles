---
name: pdf-notes
description: Turn a handwritten/scanned PDF in the current directory into corrected Obsidian study notes — renders pages, transcribes handwriting, verifies the math/notation, and fixes errors
argument-hint: "[file.pdf] [start-after phrase]"
triggers:
  - user
  - model
allowed-tools:
  - read
  - grep
  - glob
  - exec
  - write
  - edit
---

The user has a handwritten or scanned PDF (often a notes-app export — one normal cover page plus a single extremely tall page) in the current directory. Transcribe it into Obsidian study notes, **verifying every piece of notation** and fixing errors along the way. Delegate the note's style to the `/obsidian-notes` skill.

## Inputs

- **PDF:** the file named by the user, or the only/newest `*.pdf` in the current directory.
- **Start marker (optional):** the user may say the real notes begin after some written heading (e.g. "after 'Mathematical logic'"). Everything before it is scratch work — skip it, but briefly flag any glaring errors you noticed there.

## Workflow

1. **Inspect the PDF:** `pdfinfo <file>` for page count/size. Don't trust "Pages: N" — notes-app exports hide a huge second page.

2. **Render and slice** into a temp dir (e.g. `.pages/`):
   ```bash
   pdftoppm -png -r 200 "file.pdf" .pages/hi
   ```
   Check each image's dimensions (`sips -g pixelWidth -g pixelHeight`). If a page is very tall (e.g. 40000 px), slice it into readable ~1600 px chunks:
   ```bash
   magick page.png -crop <width>x1600 +repage .pages/slice_%02d.png
   ```
   Skip blank slices: `magick slice.png -colorspace gray -format "%[fx:1-mean]" info:` — values ~0.011 are empty grid paper.

3. **Read the slices** in order until you find the start marker, then transcribe everything after it.

4. **Zoom to verify.** Handwriting is ambiguous — before recording anything uncertain (arrows vs. double arrows, `q` vs `T`, subscripts, missing symbols), crop the region at 2-3x and re-read it:
   ```bash
   magick slice_09.png -crop 500x200+650+380 +repage -resize 200% zoom.png
   ```

5. **Check the math, don't just copy.** Verify every truth-table row, every claimed equivalence, and every algebraic step against what the notation actually means. Common real errors found in these notes:
   - wrong connective (e.g. `¬(p ⇒ q)` written where `¬(p ⇔ q)` is meant — check with a counterexample row)
   - missing half of a paired law (`p ∨ ¬p ~ T` dropped, leaving only `p ∧ ¬p ~ F`)
   - wrong table header (`p ⇒ T` instead of `p ⇒ q`)
   - constants called "variables" (T, F)

6. **Write the note** via `/obsidian-notes`: `.md` file named after the topic, vault style, all math in `$...$`/`$$...$$`. Include a short `## Errors Fixed from the Handwritten PDF` section near the end listing each correction with the reason — so the user can compare against the original.

7. **Clean up:** delete the temp render/slice directory you created. Leave only the PDF and the new `.md` file.

8. **Report** in chat: note file created, each error found and fixed (with the one-line justification), plus any out-of-scope errors spotted before the start marker.
