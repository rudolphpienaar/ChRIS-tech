# Systems Architecture for Clinical AI Translation: How ChRIS and `mise` Operationalize Deterministic Imaging Workflows Under Generative-Era Hospital Governance

[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)

> **Technical systems companion paper to Tsai & Pienaar (*European Radiology*, 2025; DOI: [`10.1007/s00330-025-12022-0`](https://doi.org/10.1007/s00330-025-12022-0), PMID: `40990984`)**

## Overview

In 2025, Tsai and Pienaar demonstrated the end-to-end clinical deployment and two-phase prospective validation ($N = 198$ pediatric radiographs: $N = 84$ shadow phase and $N = 114$ live clinical phase; mean execution time $42.4 \pm 3.9\text{ s}$) of a 2D U-Net convolutional neural network (CNN) for pediatric lower-extremity limb-length discrepancy (LLD) measurement inside Boston Children's Hospital PACS using the open-source **ChRIS** platform.

While that study established the *clinical* validity of the pipeline, it treated the underlying software platform as a black box. This repository contains the **technical systems companion paper** (`chris-tech.adoc`) and its **Storyboard / Summary Narrative Arc** (`storyboard.adoc` and `STORYBOARD.md`), examining:

1. **The "One-Size-Fits-All" AI Governance Problem:** How hospital AI governance frameworks—constructed reactively in response to cloud-hosted generative large language models (LLMs)—stall local, deterministic predictive medical imaging pipelines by applying category-confused risk controls (e.g., asking whether patient Protected Health Information [PHI] is memorized in model weights $\theta$, when Node 2 [`pl-med2img`] of the ChRIS LLD DAG mechanically strips 100% of DICOM text tags before Node 3 [`pl-lld_inference`] ever executes).
2. **The Two-Plane ChRIS + `mise` Architecture:** How CUBE's hypermedia-driven (`Collection+JSON` / HATEOAS) compute substrate (`pfcon`, `oxidicom`/`pfdcm`, `Orthanc`, `PostgreSQL`, `DragonflyDB`, `Swift`/`MinIO`) pairs with the **`mise` operational control plane** (`porter`, `berth-launcher`, `calypso`, `brasa`, `fond`, `salsa`, `cumin`, `stratus`, `chell`, and `ARGUS`) to make data-handling invariants, container isolation, and session security boundaries mechanically inspectable.

## Document Format Convention

* **Abstract (`sections/00_abstract.adoc`):** Written in full scientific narrative prose.
* **Introduction (`sections/01_introduction.adoc`), Background (`sections/02_background.adoc`), Methods (`sections/03_methods.adoc`), Discussion (`sections/04_discussion.adoc`), and Conclusion (`sections/05_conclusion.adoc`):** Written in **telegraphic outline form** with a **Section Editorial Overview** (`What this section is`, `Why it exists`, `How it does it`, `Storyboard fit`) at the top of each section, followed by concise `Paragraph N — <concept>:` bullets containing the exact claims, equations, empirical metrics, and `\cite{...}` BibTeX references (`chris-tech.bib`, 99 entries). See [`PAPER_METHODOLOGY.md`](PAPER_METHODOLOGY.md) for the rationale and authoring workflow behind this approach.

## Repository Structure

```text
ChRIS-tech/
├── chris-tech.adoc                 # Master AsciiDoc document for the companion paper
├── chris-tech.bib                  # BibTeX bibliography (99 references)
├── storyboard.adoc                 # AsciiDoc Storyboard & Summary Narrative Arc
├── STORYBOARD.md                   # Markdown mirror of the Storyboard
├── PAPER_METHODOLOGY.md            # Rationale & workflow: Storyboard + Editorial Overviews + Telegraphic Outlines
├── sections/                       # Modular paper sections
│   ├── 00_abstract.adoc            # Full scientific narrative abstract
│   ├── 01_introduction.adoc        # Outline + literature study + RQ1-RQ4
│   ├── 02_background.adoc          # Predictive vs. generative AI, LLD DAG, CUBE HATEOAS
│   ├── 03_methods.adoc             # CUBE + mise architecture, berths, 4 publication figures
│   ├── 04_discussion.adoc          # Governance scorecard, threats to validity, limitations
│   └── 05_conclusion.adoc          # Contributions & actionable checklist
├── figs/                           # Publication figures (mise visual style, HTML/CSS + 2x PNG)
│   ├── governance-and-lld-dag.html # Source for Figure 1 (Governance mismatch + 6-node LLD DAG)
│   ├── governance-and-lld-dag.png  # Figure 1 PNG
│   ├── chris-as-a-machine.png      # Figure 2 PNG (mise bastion + CUBE across the network line)
│   ├── cube-and-what-it-stands-on.png # Figure 3 PNG (CUBE and its 7 runtime dependencies)
│   ├── berths-and-hosts.html       # Source for Figure 4 (pangea vs. titan vs. store berths)
│   ├── berths-and-hosts.png        # Figure 4 PNG
│   ├── mise-as-a-machine.png       # Reference diagram from mise/docs/images/
│   ├── bastion-hub.png             # Reference diagram from mise/docs/images/
│   └── bastion-spoke.png           # Reference diagram from mise/docs/images/
├── literature/                     # Reference clinical paper
│   ├── Tsai_Pienaar_2025_Clinical_Deployment_LLD_ChRIS.pdf
│   └── Tsai_Pienaar_2025_Clinical_Deployment_LLD_ChRIS.docx
├── latex/                          # LaTeX IEEEtran template and BibTeX style
│   ├── academic-template.tex
│   ├── IEEEtran.cls
│   └── IEEEtran.bst
├── scripts/                        # DocBook -> LaTeX citation & reference post-processors
│   ├── fix_cites.py
│   └── strip_embedded_references.py
├── Makefile                        # AsciiDoc -> DocBook -> Pandoc -> LaTeX/BibTeX -> PDF/HTML/DOCX
└── build/                          # Generated outputs (chris-tech.* and storyboard.*)
```

## Building the Paper and Storyboard

The `Makefile` uses the same `AsciiDoc -> DocBook XML -> Pandoc -> LaTeX (IEEEtran) + BibTeX -> PDF / HTML / DOCX` factory pipeline as `~/Projects/intent-server`.

```bash
# Build all outputs (HTML, DocBook XML, LaTeX, PDF, and DOCX) for both chris-tech and storyboard
make

# Or clean and rebuild from scratch
make clean && make

# Individual targets
make chris-tech          # Build build/chris-tech.{html,pdf,docx,tex}
make storyboard          # Build build/storyboard.{html,pdf,docx,tex}
make chris-tech-pdf      # Build LaTeX + PDF only
make chris-tech-html     # Build standalone HTML (with data-uri embedded PNGs)
make chris-tech-docx     # Build Word DOCX (with embedded PNGs)
```

### Re-rendering the HTML/CSS Figures

Figures 1 (`figs/governance-and-lld-dag.png`) and 4 (`figs/berths-and-hosts.png`) are authored in HTML/CSS using the `mise` diagram design system (IBM Plex Sans / IBM Plex Mono on `#f8f7f4` paper) and rendered at 2x device scale via headless Chromium:

```bash
chromium --headless --disable-gpu --force-device-scale-factor=2 \
  --window-size=1680,1260 --screenshot=figs/governance-and-lld-dag.png \
  figs/governance-and-lld-dag.html

chromium --headless --disable-gpu --force-device-scale-factor=2 \
  --window-size=1680,1040 --screenshot=figs/berths-and-hosts.png \
  figs/berths-and-hosts.html
```
