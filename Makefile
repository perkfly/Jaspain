SHELL := /bin/bash

PANDOC ?= pandoc
OUT_DIR ?= dist
PDF_ENGINE ?= xelatex

# Choose a font that can render both Japanese and Simplified Chinese.
# Override if your system lacks this font, e.g.:
#   make pdf CJK_MAINFONT="PingFang SC"
CJK_MAINFONT ?= Hiragino Sans GB
MAINFONT ?= $(CJK_MAINFONT)
MONOFONT ?= $(MAINFONT)

# If you have the LaTeX package xeCJK installed, set USE_XECJK=1 to force CJK font selection.
# Default is 0 because some TeX installs do not include xeCJK out of the box.
USE_XECJK ?= 0

ifeq ($(USE_XECJK),1)
PANDOC_CJK_FLAGS := -V CJKmainfont="$(CJK_MAINFONT)"
else
PANDOC_CJK_FLAGS :=
endif

PANDOC_PDF_FLAGS ?= \
	--pdf-engine=$(PDF_ENGINE) \
	-V documentclass=book \
	-V geometry:margin=1in \
	-V mainfont="$(MAINFONT)" \
	-V monofont="$(MONOFONT)" \
	$(PANDOC_CJK_FLAGS) \
	--toc --toc-depth=2

ZH2JA_MD := \
	book/zh2ja/README.md \
	book/zh2ja/j01-typology.md \
	book/zh2ja/j02-sound-rhythm.md \
	book/zh2ja/j03-writing-kanji-strategy.md \
	book/zh2ja/j04-core-sentence-skeletons.md \
	book/zh2ja/j05-particles-engine.md \
	book/zh2ja/j06-verbs-politeness-morphology.md \
	book/zh2ja/j07-information-structure.md \
	book/zh2ja/j08-daily-life-coverage-set.md \
	book/zh2ja/j09-english-to-japanese-pipeline.md \
	book/zh2ja/j10-keigo-proper-japanese.md

BOOK_MD := book/outline.md $(ZH2JA_MD)

.PHONY: help pdf book outline zh2ja clean

help:
	@echo "Targets:"
	@echo "  make pdf        -> $(OUT_DIR)/book.pdf"
	@echo "  make zh2ja      -> $(OUT_DIR)/zh2ja.pdf"
	@echo "  make outline    -> $(OUT_DIR)/outline.pdf"
	@echo "  make clean"
	@echo ""
	@echo "Variables:"
	@echo "  CJK_MAINFONT=...  (default: $(CJK_MAINFONT))"
	@echo "  PDF_ENGINE=...    (default: $(PDF_ENGINE))"

$(OUT_DIR):
	@mkdir -p "$(OUT_DIR)"

pdf: $(OUT_DIR)/book.pdf

book: $(OUT_DIR)/book.pdf

outline: $(OUT_DIR)/outline.pdf

zh2ja: $(OUT_DIR)/zh2ja.pdf

$(OUT_DIR)/book.pdf: $(BOOK_MD) Makefile | $(OUT_DIR)
	@command -v "$(PANDOC)" >/dev/null || (echo "pandoc not found (set PANDOC=... or install pandoc)"; exit 1)
	@"$(PANDOC)" $(PANDOC_PDF_FLAGS) \
		-M title="Jaspain" \
		-o "$@" \
		$(BOOK_MD)

$(OUT_DIR)/outline.pdf: book/outline.md Makefile | $(OUT_DIR)
	@command -v "$(PANDOC)" >/dev/null || (echo "pandoc not found (set PANDOC=... or install pandoc)"; exit 1)
	@"$(PANDOC)" $(PANDOC_PDF_FLAGS) \
		-M title="Jaspain (Outline)" \
		-o "$@" \
		book/outline.md

$(OUT_DIR)/zh2ja.pdf: $(ZH2JA_MD) Makefile | $(OUT_DIR)
	@command -v "$(PANDOC)" >/dev/null || (echo "pandoc not found (set PANDOC=... or install pandoc)"; exit 1)
	@"$(PANDOC)" $(PANDOC_PDF_FLAGS) \
		-M title="Japanese for Chinese Native Speakers" \
		-o "$@" \
		$(ZH2JA_MD)

clean:
	@rm -rf "$(OUT_DIR)"
