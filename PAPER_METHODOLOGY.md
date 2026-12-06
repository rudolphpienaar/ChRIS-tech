# Paper Authoring Methodology: Storyboard, Editorial Overviews, and Telegraphic Outlines

This repository uses a structured, compile-first methodology for authoring technical and scientific papers—designed specifically for human–AI co-authoring and rapid architectural iteration before locking in full manuscript prose.

---

## 1. Core Principle: Separate Structural Architecture from Prose Rendering

Traditional manuscript drafting tangles **structural architecture** (what each section and paragraph argues, what evidence/citations it rests on, and how it advances the narrative arc) with **prose rendering** (sentence-level transitions and academic phrasing).

When an AI agent or co-author drafts 8,000 words of finished prose on the first pass:
- Structural flaws hide behind smooth-sounding sentences.
- Pivoting the thesis or reframing an argument (e.g., elevating the *predictive CNN vs. generative LLM governance mismatch*, or condensing a backend section into a ground description) requires tearing up pages of coupled prose.

Instead, we build the paper as a **load-bearing, compilable skeleton** with five components:
1. **A Five-Act Storyboard (`storyboard.adoc` / `STORYBOARD.md`)** that defines the dramatic arc of the paper (`Act I` $\to$ `Act V`) and maps each Act to a section, its central question, its visual/table anchor, and its handoff to the next Act.
2. **A Full-Narrative Abstract (`sections/00_abstract.adoc`)** written in finished, high-impact scientific prose (~250–280 words). This serves as the North Star for voice, compression, and thesis without prematurely freezing 20 pages of body text.
3. **Section Editorial Overviews** (`[NOTE]` blocks at the top of each section `01`–`05`) that state a four-point contract:
   - **What this section is:** The territory it covers in one line.
   - **Why it exists:** The specific job it does in the paper's argument.
   - **How it does it:** The analytical move, empirical dataset, table, or figure it uses.
   - **Storyboard fit:** Which Act of the Storyboard it executes and how it hands off to the next section.
4. **Two-Level Telegraphic Paragraph Outlines (`sections/01_introduction.adoc`–`sections/05_conclusion.adoc`):**
   - **Level 1 (`* Paragraph N — <short concept label>:`):** Names the single idea of that paragraph.
   - **Level 2 (`** <telegraphic fragment + data + \cite{...}>`):** 2–4 concise, fragment-style sub-bullets stating the exact claims, mathematical expressions, quantitative metrics, and BibTeX citation keys (`\cite{...}`) that will become the sentences of that paragraph.
5. **Live Figures, Tables, and Compiled Bibliography (`make`):**
   - Figures (`figs/*.png`), quantitative tables (`Tables 1–3`), and the full BibTeX database (`chris-tech.bib`) are integrated and compiled via `AsciiDoc -> DocBook -> Pandoc -> LaTeX (IEEEtran) + BibTeX -> PDF/HTML/DOCX` *during* the outline phase.

---

## 2. Why This Approach Works

1. **You debug the argument in 5 minutes, not 50 pages:** A co-author can scan 24 telegraphic paragraph specs across 5 sections in a few minutes, immediately spotting redundant paragraphs, missing citations, or misaligned framing. Pivoting a 24-paragraph outline takes minutes; pivoting 8,000 words of finished prose creates Franken-text.
2. **Editorial Overview blocks prevent section drift:** Requiring every section to declare *what it is, why it exists, how it works, and how it fits the storyboard* forces every paragraph inside that section to justify its presence.
3. **Front-loading `\cite{...}`, figures, and tables makes the outline load-bearing:** Most outlines fail because they are vague topic headers (*"Discuss related work here"*), deferring all evidentiary work. By compiling the outline with all 99 BibTeX references, 4 publication figures, and 3 data tables, the hard scholarship and empirical grounding are verified before prose expansion begins.
4. **Full-narrative Abstract + telegraphic body gives the best of both worlds:** Reviewers and co-authors can read the Abstract as a finished executive narrative, inspect the figures and tables in final form, and audit the exact paragraph-by-paragraph logic in the body.

---

## 3. Common Pitfall to Avoid: "Prose-in-Bullets"

When asked to write an outline, LLMs naturally gravitate toward writing full 40-word academic sentences and placing a bullet (`*`) in front of each sentence. That produces the worst of both worlds: it is too choppy to read as a paper and too dense to scan as an outline.

**Rule of thumb enforced in `sections/01_introduction.adoc`–`sections/05_conclusion.adoc`:**
- Keep Level-1 bullets to a **short paragraph label** (`Paragraph 2 — Grounding in the current clinical AI state`).
- Keep Level-2 sub-bullets to **telegraphic fragments** with explicit metrics and `\cite{...}` keys—never multi-sentence prose paragraphs disguised as bullets.

---

## 4. Epistemological Note: Why Canonical Outlines Beat Narrative Inflation

In contemporary scientific publishing, narrative prose often functions as a **lossy compression/decompression artifact**:
- **Author side (inflation):** The author starts with a structured mental graph (claims, equations, figures, tables, citations) and spends weeks inflating it into smooth connective prose (*"Furthermore, building upon these observations..."*) to satisfy 17th-century journal conventions.
- **Reader side (decompression):** Experienced scientists (and AI systems) read a paper by stripping that connective prose back out—scanning the abstract, figures, tables, and paragraph topic sentences to reconstruct the underlying outline.

By keeping the **Abstract** in full narrative prose and providing **Section Editorial Overviews** + a **Five-Act Storyboard** while keeping the body in **canonical telegraphic form**, this format preserves the pedagogical connective tissue at the macro level while giving zero rhetorical hiding places and instant random-access verification at the paragraph level.

---

## 5. Expanding from Telegraphic Outline to Full Submission Prose

Because each `Paragraph N` in `sections/01_introduction.adoc`–`sections/05_conclusion.adoc` is a self-contained specification with its exact claims, equations, and `\cite{...}` keys already attached:
1. Co-authors review and lock the Storyboard (`STORYBOARD.md`) and the telegraphic section outlines (`sections/01`–`05`).
2. Each `Paragraph N` can then be expanded 1-to-1 into a cohesive academic paragraph (one section at a time), using the section's Editorial Overview as an acceptance test.
3. Once expanded, the `[NOTE]` Editorial Overview blocks can either be toggled off via an AsciiDoc attribute (`ifdef::editorial[] ... endif::[]`) or removed for final journal submission.
