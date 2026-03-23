MAIN   = turning-poster
LATEX  = pdflatex
FLAGS  = -interaction=nonstopmode -halt-on-error
DEPS   = $(MAIN).tex images/roswellfirelabs-logo.png .check-stamp

## LaTeX packages required by turning-poster.tex
REQUIRED_PKGS = \
	geometry.sty \
	helvet.sty \
	xcolor.sty \
	graphicx.sty \
	booktabs.sty \
	array.sty \
	nicefrac.sty \
	tcolorbox.sty \
	amsmath.sty \
	enumitem.sty \
	microtype.sty \
	ifthen.sty

## URW Helvetica Type 1 font (provides \sfdefault via helvet)
REQUIRED_FONTS = uhvr8a.pfb uhvb8a.pfb

## Check log for known LaTeX issues and fail if any are found.
## Usage: $(call check_log, jobname)
define check_log
	@failed=0; \
	if grep -qE "^(Overfull|Underfull)" $(1).log; then \
		echo "ERROR [$(1)]: Box overflow/underflow:"; \
		grep -E "^(Overfull|Underfull)" $(1).log; \
		failed=1; \
	fi; \
	if grep -q "LaTeX Font Warning" $(1).log; then \
		echo "ERROR [$(1)]: Font substitution (Helvetica may not be rendering correctly):"; \
		grep "LaTeX Font Warning" $(1).log; \
		failed=1; \
	fi; \
	if grep -q "Missing character" $(1).log; then \
		echo "ERROR [$(1)]: Missing character (glyph not in font):"; \
		grep "Missing character" $(1).log; \
		failed=1; \
	fi; \
	if grep -q "Label(s) may have changed" $(1).log; then \
		echo "ERROR [$(1)]: Labels still changing after 2 passes — run make again or check layout:"; \
		grep "Label(s) may have changed" $(1).log; \
		failed=1; \
	fi; \
	if grep -q "There were undefined references" $(1).log; then \
		echo "ERROR [$(1)]: Undefined references:"; \
		grep "There were undefined references" $(1).log; \
		failed=1; \
	fi; \
	if grep -qE "pdfTeX warning.*pdf version" $(1).log; then \
		echo "WARNING [$(1)]: PDF version compatibility issue:"; \
		grep -E "pdfTeX warning.*pdf version" $(1).log; \
		failed=1; \
	fi; \
	pages=$$(grep -oP "Output written on.*\(\K[0-9]+" $(1).log); \
	if [ "$$pages" != "1" ]; then \
		echo "ERROR [$(1)]: Expected 1 page but got $$pages — content overflowed."; \
		failed=1; \
	fi; \
	if [ "$$failed" -ne 0 ]; then exit 1; fi
endef

help:
	@echo "Usage: make [target]"
	@echo ""
	@echo "  check    verify pdflatex, required packages, and fonts are installed"
	@echo "  all      build letter, legal, and tabloid PDFs"
	@echo "  letter   build turning-poster-letter.pdf  (8.5\" x 11\")"
	@echo "  legal    build turning-poster-legal.pdf   (8.5\" x 14\")"
	@echo "  tabloid  build turning-poster-tabloid.pdf (11\" x 17\")"
	@echo "  clean    remove build artifacts"
	@echo "  distclean  remove build artifacts and PDFs"

all: letter legal tabloid

letter:  $(MAIN)-letter.pdf
legal:   $(MAIN)-legal.pdf
tabloid: $(MAIN)-tabloid.pdf

## ---- Dependency check (runs once; re-runs if Makefile changes) ----
.check-stamp: Makefile
	@echo "==> Checking dependencies..."
	@command -v $(LATEX) >/dev/null 2>&1 \
		|| { echo "ERROR: '$(LATEX)' not found — install TeX Live or MacTeX."; exit 1; }
	@command -v kpsewhich >/dev/null 2>&1 \
		|| { echo "ERROR: 'kpsewhich' not found — install TeX Live or MacTeX."; exit 1; }
	@for pkg in $(REQUIRED_PKGS); do \
		kpsewhich $$pkg >/dev/null 2>&1 \
			|| { echo "ERROR: LaTeX package not found: $$pkg"; \
			     echo "       Try: tlmgr install $$(basename $$pkg .sty)"; exit 1; }; \
	done
	@for font in $(REQUIRED_FONTS); do \
		kpsewhich $$font >/dev/null 2>&1 \
			|| { echo "ERROR: Font file not found: $$font"; \
			     echo "       Try: tlmgr install urw-base35"; exit 1; }; \
	done
	@echo "==> All dependencies OK."
	@touch $@

## Run checks explicitly without building
check: .check-stamp

## ---- Build targets ----
$(MAIN)-letter.pdf: $(DEPS)
	$(LATEX) $(FLAGS) -jobname $(MAIN)-letter "\def\PAPER{letter}\input{$(MAIN)}"
	$(LATEX) $(FLAGS) -jobname $(MAIN)-letter "\def\PAPER{letter}\input{$(MAIN)}"
	$(call check_log,$(MAIN)-letter)

$(MAIN)-legal.pdf: $(DEPS)
	$(LATEX) $(FLAGS) -jobname $(MAIN)-legal "\def\PAPER{legal}\input{$(MAIN)}"
	$(LATEX) $(FLAGS) -jobname $(MAIN)-legal "\def\PAPER{legal}\input{$(MAIN)}"
	$(call check_log,$(MAIN)-legal)

$(MAIN)-tabloid.pdf: $(DEPS)
	$(LATEX) $(FLAGS) -jobname $(MAIN)-tabloid "\def\PAPER{tabloid}\input{$(MAIN)}"
	$(LATEX) $(FLAGS) -jobname $(MAIN)-tabloid "\def\PAPER{tabloid}\input{$(MAIN)}"
	$(call check_log,$(MAIN)-tabloid)

## ---- Housekeeping ----
clean:
	rm -f $(MAIN)-letter.aux  $(MAIN)-letter.log
	rm -f $(MAIN)-legal.aux   $(MAIN)-legal.log
	rm -f $(MAIN)-tabloid.aux $(MAIN)-tabloid.log
	rm -f $(MAIN).aux $(MAIN).log  ## leftover from direct pdflatex runs without -jobname
	rm -f .check-stamp

distclean: clean
	rm -f $(MAIN)-letter.pdf $(MAIN)-legal.pdf $(MAIN)-tabloid.pdf

.PHONY: help all letter legal tabloid check clean distclean
