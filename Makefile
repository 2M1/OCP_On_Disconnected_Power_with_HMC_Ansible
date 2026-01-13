PANDOC = pandoc

TOC_TITLE = "Inhaltsverzeichnis"

PANDOC_UNIVERSAL_FLAGS = --variable mainfont="Noto Sans Symbols" --variable monofont="JetbrainsMonoNL Nerd Font Mono" 
PANDOC_UNIVERSAL_FLAGS += --toc --standalone -V toc-title=$(TOC_TITLE) --toc-depth=2 --syntax-highlighting tango
PANDOC_UNIVERSAL_FLAGS += -V colorlinks=true -V linkcolor=gray -V urlcolor=blue -V toccolor=gray
PANDOC_PDF_FLAGS = --pdf-engine=lualatex
PANDOC_UNIVERSAL_FILTER =  --lua-filter filter/diagram.lua
PANDOC_HTML_FILTER = $(PANDOC_UNIVERSAL_FILTER) --lua-filter filter/callouts.lua
PANDOC_PDF_FILTER = $(PANDOC_UNIVERSAL_FILTER)  -H setup.tex

HTML_OUT = OpenShift_with_Ansible_in_Disconnected_Environments.html
PDF_OUT = OpenShift_with_Ansible_in_Disconnected_Environments.pdf

SOURCE_DIR = chapters/
SOURCES = $(wildcard $(SOURCE_DIR)/*.md)

pdf: $(PDF_OUT)
html: $(HTML_OUT)

%.html: $(SOURCES)
	$(PANDOC) $@ $(PANDOC_UNIVERSAL_FLAGS) $(PANDOC_HTML_FLAGS) -o $@ $(PANDOC_HTML_FILTER) 

%.pdf: $(SOURCES)
	$(PANDOC) $^ $(PANDOC_UNIVERSAL_FLAGS) $(PANDOC_PDF_FLAGS) -o $@ $(PANDOC_PDF_FILTER)

.PHONY: clean
clean:
	rm -f $(HTML_OUT)
	rm -f $(PDF_OUT)

.PHONY: watch
watch:
	find $(SOURCE_DIR) -name "*.md" | entr "make"