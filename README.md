# Wood Turning Quick Reference Poster

A single-page quick-reference poster for the wood turning lathe at **Roswell Firelabs**, compiled from LaTeX to PDF.

## Contents

- Laguna 12/16 lathe specs
- Speed formula: RPM = 6000 ÷ D (in)  [150,000 ÷ D (mm)]
- Turning speeds by diameter (1"–12"), roughing and finishing
- Scroll chuck jaw sizes (imperial + metric) with dovetail recess notes
- Drilling speeds for tailstock-mounted Jacobs chuck
- Sanding speeds by grit
- Safety reminders and rules of thumb

## Building

Requires a LaTeX installation with TeX Live (or similar) including `pdflatex`.

**First-time setup:** if you don't have TeX Live, install it via your package manager (`sudo apt install texlive-full` on Debian/Ubuntu, or download MacTeX at tug.org/mactex). Then run `make check` to verify all required packages and fonts are present — it will suggest the `tlmgr install` command for anything missing.

```bash
make check     # verify pdflatex, kpsewhich, required packages and fonts are installed
make all       # build all three sizes (runs check automatically)
make letter    # turning-poster-letter.pdf  (8.5" × 11")
make legal     # turning-poster-legal.pdf   (8.5" × 14")
make tabloid   # turning-poster-tabloid.pdf (11" × 17")
```

The dependency check runs automatically on first build and re-runs whenever the Makefile changes. If a package is missing it will suggest the `tlmgr install` command to fix it.

Print at 100% scale on the matching paper size. PDFs are not committed — run `make` to generate them.

## Files

```
turning-poster.tex   LaTeX source — the only file to edit
prompt.md            Content and layout specification
CLAUDE.md            Notes for AI-assisted editing
Makefile             Build targets for all paper sizes
LICENSE              CC BY-SA 4.0
.gitignore           Excludes build artifacts and compiled PDFs
images/
  roswellfirelabs-logo.png
```

PDFs and LaTeX build artifacts (`.aux`, `.log`, etc.) are excluded from version control — regenerate them with `make`.

## Editing

Edit `turning-poster.tex`, then rebuild. See `prompt.md` for the full content spec and `CLAUDE.md` for design constraints (particularly the one-page requirement and scaling approach).

## License

[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) — Roswell Firelabs. Share and adapt freely with attribution under the same license.
