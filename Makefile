# ChRIS Technical Companion Paper build system (factory-style, matching ~/Projects/intent-server)
# Produces HTML, DocBook XML, LaTeX (IEEEtran + BibTeX), PDF, and DOCX in build/

BUILD_DIR := build
LATEX_TEMPLATE := latex/academic-template.tex
PDF_ENGINE ?= $(shell command -v tectonic >/dev/null 2>&1 && echo tectonic || echo pdflatex)
TECTONIC_CACHE_DIR ?= $(HOME)/.cache/Tectonic
TECTONIC_FMT_GLOB := $(TECTONIC_CACHE_DIR)/formats/*.fmt

COMMON_PANDOC_FLAGS := -V lang=en -V geometry:margin=1in -V fontsize=11pt

.PHONY: all papers lint clean help tectonic-cache

all: lint chris-tech storyboard

lint:
	./scripts/lint_outline.py

papers: all

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Document factory
define build_document
$(1)_SRC := $(2)
$(1)_DIR := $(BUILD_DIR)
$(1)_RESOURCE_PATH ?= $(dir $(2)):$(BUILD_DIR):.
$(1)_ADOC_ATTRS ?= -a allow-uri-read -a stem=latexmath
$(1)_HTML_ATTRS ?= -a data-uri $$($(1)_ADOC_ATTRS)
$(1)_DOCBOOK := $$($(1)_DIR)/$(1).xml
$(1)_HTML := $$($(1)_DIR)/$(1).html
$(1)_DOCX := $$($(1)_DIR)/$(1).docx
$(1)_TEX := $$($(1)_DIR)/$(1).tex
$(1)_PDF := $$($(1)_DIR)/$(1).pdf
$(1)_PANDOC_FLAGS ?= $(COMMON_PANDOC_FLAGS)

.PHONY: $(1) $(1)-html $(1)-pdf $(1)-docx $(1)-tex

$(1): $(1)-html $(1)-pdf $(1)-docx

$$($(1)_HTML): $$($(1)_SRC) $(wildcard sections/*.adoc) | $(BUILD_DIR)
	asciidoctor $$($(1)_HTML_ATTRS) -o $$@ $$<

$(1)-html: $$($(1)_HTML)

$$($(1)_DOCBOOK): $$($(1)_SRC) $(wildcard sections/*.adoc) | $(BUILD_DIR)
	asciidoctor $$($(1)_ADOC_ATTRS) -b docbook -o $$@ $$<

ifneq ($$($(1)_SKIP_TEX_RULE),1)
$$($(1)_TEX): $$($(1)_DOCBOOK) $(LATEX_TEMPLATE) | $(BUILD_DIR)
	@if command -v pandoc >/dev/null 2>&1; then \
		pandoc $$< -f docbook -t latex --template=$(LATEX_TEMPLATE) --resource-path=$$($(1)_RESOURCE_PATH) $$($(1)_PANDOC_FLAGS) -o $$@; \
	else \
		echo "pandoc not installed; cannot generate $$@"; exit 1; \
	fi
endif

$(1)-tex: $$($(1)_TEX)

$$($(1)_PDF): $$($(1)_TEX) | $(BUILD_DIR)
	@if command -v $(PDF_ENGINE) >/dev/null 2>&1; then \
		if [ "$(PDF_ENGINE)" = "tectonic" ]; then \
			$(PDF_ENGINE) --keep-logs --keep-intermediates --outdir=$(BUILD_DIR) $$<; \
		else \
			cp -f latex/IEEEtran.cls latex/IEEEtran.bst $(BUILD_DIR)/ 2>/dev/null || true; \
			TEXINPUTS="$(BUILD_DIR):latex:" $(PDF_ENGINE) -interaction=nonstopmode -output-directory=$(BUILD_DIR) $$< >/dev/null && \
			(cd $(BUILD_DIR) && BIBINPUTS=".:../latex:" BSTINPUTS=".:../latex:" bibtex $(1) >/dev/null || true) && \
			TEXINPUTS="$(BUILD_DIR):latex:" $(PDF_ENGINE) -interaction=nonstopmode -output-directory=$(BUILD_DIR) $$< >/dev/null && \
			TEXINPUTS="$(BUILD_DIR):latex:" $(PDF_ENGINE) -interaction=nonstopmode -output-directory=$(BUILD_DIR) $$< >/dev/null; \
		fi; \
	else \
		echo "PDF engine $(PDF_ENGINE) not found; LaTeX left at $$<"; \
	fi

$(1)-pdf: $$($(1)_PDF)

$$($(1)_DOCX): $$($(1)_DOCBOOK) | $(BUILD_DIR)
	@if command -v pandoc >/dev/null 2>&1; then \
		pandoc $$< -f docbook -t docx --resource-path=$$($(1)_RESOURCE_PATH) -o $$@; \
	else \
		echo "pandoc not installed; skipping $$@"; \
	fi

$(1)-docx: $$($(1)_DOCX)

endef

chris-tech_PANDOC_FLAGS := $(COMMON_PANDOC_FLAGS) -V documentclass=IEEEtran -V classoption=onecolumn -V bibliography=chris-tech
chris-tech_ADOC_ATTRS := -a allow-uri-read -a stem=latexmath
chris-tech_SKIP_TEX_RULE := 1

storyboard_PANDOC_FLAGS := $(COMMON_PANDOC_FLAGS) -V documentclass=IEEEtran -V classoption=onecolumn -V bibliography=chris-tech
storyboard_ADOC_ATTRS := -a allow-uri-read -a stem=latexmath
storyboard_SKIP_TEX_RULE := 1

$(eval $(call build_document,chris-tech,chris-tech.adoc))
$(eval $(call build_document,storyboard,storyboard.adoc))

build/chris-tech.bib: chris-tech.bib | $(BUILD_DIR)
	cp $< $@

build/chris-tech.tex: build/chris-tech.xml $(LATEX_TEMPLATE) build/chris-tech.bib | $(BUILD_DIR)
	@if command -v pandoc >/dev/null 2>&1; then \
		pandoc build/chris-tech.xml -f docbook -t latex --template=$(LATEX_TEMPLATE) --resource-path=$(chris-tech_RESOURCE_PATH) $(chris-tech_PANDOC_FLAGS) -o $@; \
		./scripts/fix_cites.py $@; \
		./scripts/strip_embedded_references.py $@; \
	else \
		echo "pandoc not installed; cannot generate $@"; exit 1; \
	fi

build/storyboard.tex: build/storyboard.xml $(LATEX_TEMPLATE) build/chris-tech.bib | $(BUILD_DIR)
	@if command -v pandoc >/dev/null 2>&1; then \
		pandoc build/storyboard.xml -f docbook -t latex --template=$(LATEX_TEMPLATE) --resource-path=$(storyboard_RESOURCE_PATH) $(storyboard_PANDOC_FLAGS) -o $@; \
		./scripts/fix_cites.py $@; \
		./scripts/strip_embedded_references.py $@; \
	else \
		echo "pandoc not installed; cannot generate $@"; exit 1; \
	fi

clean:
	rm -rf $(BUILD_DIR)

help:
	@echo "Build targets:"
	@echo "  all / papers / chris-tech   Build HTML, LaTeX, PDF, and DOCX in build/"
	@echo "  chris-tech-pdf              Build LaTeX + PDF only"
	@echo "  chris-tech-html             Build HTML only"
	@echo "  chris-tech-docx             Build DOCX only"
	@echo "  clean                       Remove build/"
