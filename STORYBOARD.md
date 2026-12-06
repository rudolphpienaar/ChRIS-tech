# Storyboard & Summary Narrative Arc: ChRIS & `mise` Technical Companion Paper

**Authors:** Rudolph Pienaar, Andy Tsai  
**Companion To:** Tsai & Pienaar, *"Clinical deployment and prospective validation of an AI model for limb-length discrepancy measurements using an open-source platform"*, *European Radiology* (2025), DOI: [`10.1007/s00330-025-12022-0`](https://doi.org/10.1007/s00330-025-12022-0) (PMID: `40990984`)

---

## 1. Premise & Central Thesis

- **Companion Context:** Our 2025 *European Radiology* study validated a 2D U-Net CNN for pediatric lower-extremity limb-length discrepancy (LLD) across $N = 198$ prospective studies ($N = 84$ shadow phase, $N = 114$ clinical phase) at Boston Children's Hospital, returning annotated QA DICOM series to PACS in $42.4 \pm 3.9\text{ s}$ with an $88.6\%$ technologist acceptance rate. Because that paper addressed a clinical readership, it treated **ChRIS** as a black box.
- **Twin Thesis of This Companion Paper:**
  1. **The "One-Size-Fits-All" AI Governance Problem:** Hospital AI governance evolved reactively around cloud-hosted generative LLMs (2023–2025) and applies generative-AI questionnaires indiscriminately to local, deterministic 100 MB imaging CNNs—stalling deployment over category-confused questions such as *"is patient PHI memorized in the model weights?"*
  2. **Architectural Proof via `CUBE` + `mise`:** Decomposing the pipeline into a 6-node containerized DAG on `CUBE` (where Node 2 [`pl-med2img`] strips **100% of DICOM text metadata** before Node 3 [`pl-lld_inference`] executes a deterministic pixel forward pass $\mathbf{z} = g_\theta(\mathbf{x})$) and supervising operator sessions through the `mise` zero-trust bastion (`porter`, `calypso`, `berth-launcher`, `brasa`, `stratus`, `chell`, `ARGUS`) turns governance compliance into a mechanically inspectable property of the system.

---

## 2. The Five-Act Narrative Arc (Mapped to Section Editorial Overviews)

| Act & Section | Dramatic Question | Key Claim & Evidence | Visual / Table Anchor | Handoff to Next Act |
| :--- | :--- | :--- | :--- | :--- |
| **Act I: The Clinical Paradox**<br>(`Section 1: Introduction`, `¶1–¶6`) | *If our 100 MB pediatric LLD model works in 42 seconds with 0.999 concordance, why is clinical AI translation so hard?* | The bottleneck is not model accuracy ($F_1$/Dice), but three intersecting realities: closed commercial PACS vendors, missing hospital compute, and genAI-biased governance (`RQ1`–`RQ4`). | Companion framing to Tsai & Pienaar (2025) | Sets up the biggest institutional blocker: the predictive vs. generative AI category error. |
| **Act II: The Category Error & The Clinical DAG**<br>(`Section 2: Background`, `¶1–¶5`) | *Why is asking "is PHI in the model weights?" mathematically meaningless for a predictive pixel CNN?* | Autoregressive LLMs ($P_\Phi(w_t \mid w_{<t})$) sample text; our U-Net CNN ($\mathbf{z}=g_\theta(\mathbf{x})$) applies frozen $3\times 3$ bone-edge filters to a pure pixel matrix after Node 2 (`pl-med2img`) strips 100% of DICOM text tags. `CUBE` models the DAG as `Collection+JSON` (HATEOAS). | `Table 1` (GenAI vs. Predictive CNN) & `Figure 1` (`figs/governance-and-lld-dag.png`) | Shows *what* the 6-node DAG guarantees; now how is the machine engineered and operated? |
| **Act III: The Machine (`CUBE` + `mise` Control Plane)**<br>(`Section 3: Methods`, `¶1–¶6`) | *How do `CUBE` and `mise` work together across hospital PACS and multi-tenant bastions?* | Below the `Collection+JSON` line: `CUBE` + 7 services (`PostgreSQL`, `DragonflyDB`, `Celery`, `pfcon`, `Swift`/`MinIO`, `Orthanc`, `oxidicom`/`pfdcm`). Above the line: `mise` (`porter`, `calypso`, `berth-launcher`, `brasa`, `fond`, `salsa`, `cumin`, `stratus`, `chell`, `ARGUS`) across `pangea`, `titan`, and `store`. | `Figure 2` (`chris-as-a-machine.png`), `Figure 3` (`cube-and-what-it-stands-on.png`), `Figure 4` (`berths-and-hosts.png`), & `Table 2` ($N=198$ telemetry) | Having proven the machine runs in $42.4\text{ s}$, how does it resolve every hospital governance objection? |
| **Act IV: Resolving the Governance Impasse**<br>(`Section 4: Discussion`, `¶1–¶5`) | *How does this architecture reform hospital AI governance and compare against commercial/research tools?* | Maps every generative-LLM governance objection to its mechanical proof in `CUBE` + `mise`; compares against commercial PACS marketplaces, MONAI Deploy, and Kaapana; evaluates threats to validity. | `Table 3` (Hospital AI Governance Scorecard) | Distills the lessons into a portable 5-point blueprint for other hospitals. |
| **Act V: The Blueprint**<br>(`Section 5: Conclusion`, `¶1–¶2`) | *What checklist can another academic medical center use tomorrow?* | Four core contributions + a 5-step deployment checklist (separate predictive vs. genAI intake, enforce a `pl-med2img` PHI airlock, return Series `1099` QA overlays, isolate sessions in `mise-berth`, automate via `stratus`). | 5-Point Actionable Checklist | Completes the companion arc to Tsai & Pienaar (2025). |

---

## 3. Section-by-Section Paragraph Map

- **Abstract (`sections/00_abstract.adoc`):** Single ~270-word narrative paragraph: frames the clinical translation paradox, cites the $N=198$ ($42.4\text{ s}$, $88.6\%$ acceptance) clinical LLD study, identifies the generative-vs-predictive governance category error, and summarizes how `CUBE` (Node 2 `pl-med2img` stripping 100% of DICOM text tags before Node 3 `pl-lld_inference`) + `mise` (`porter`, `calypso`, `berth-launcher`, `brasa`, `stratus`, `chell`, `ARGUS`) provide a governed blueprint.
- **Section 1 — Introduction (`sections/01_introduction.adoc`):**
  - *Editorial Overview:* Scope, purpose, mechanism, and fit as **Act I**.
  - `¶1` Companion paper framing to Tsai & Pienaar (2025).
  - `¶2` Grounding in current clinical AI state (explosion of DL models vs. minimal clinical adoption).
  - `¶3` Literature Barrier 1: Closed commercial PACS marketplaces and vendor lock-in.
  - `¶4` Literature Barrier 2: Research pipeline managers (Nipype, Nextflow, XNAT, MONAI Deploy, Kaapana) and the missing operational control plane.
  - `¶5` Literature Barrier 3: The "one-size-fits-all" AI governance mismatch (generative LLMs vs. predictive CNNs).
  - `¶6` Design Science Research methodology and Research Questions `RQ1`–`RQ4`.
- **Section 2 — Background (`sections/02_background.adoc`):**
  - *Editorial Overview:* Scope, purpose, mechanism, and fit as **Act II**.
  - `¶1` Why hospital AI governance defaults to generative-LLM assumptions.
  - `¶2` Mathematical contrast: stochastic text generation $P_\Phi(w_t \mid w_{<t})$ vs. deterministic 2D spatial convolution $\mathbf{z} = g_\theta(\mathbf{x})$ (`Table 1` & `Figure 1A`).
  - `¶3` Anatomy of the 6-node clinical LLD DAG (`Figure 1B`).
  - `¶4` How DAG decomposition turns governance claims into inspectable container filesystem invariants.
  - `¶5` Ground description of `CUBE` as a `Collection+JSON` (HATEOAS) backend.
- **Section 3 — Methods and Systems Architecture (`sections/03_methods.adoc`):**
  - *Editorial Overview:* Scope, purpose, mechanism, and fit as **Act III**.
  - `¶1` System overview across the `HTTPS / Collection+JSON` boundary (`Figure 2`).
  - `¶2` Below the line: `CUBE` and its seven runtime dependencies (`Figure 3`).
  - `¶3` Above the line: The `mise` operational control plane (`brasa`, `fond`, `salsa`, `cumin`, `stratus`, `chell`, `ARGUS`).
  - `¶4` Multi-tenant session isolation (`porter`, `calypso`, `berth-launcher`) and reconciliation of earlier `mise` diagrams against `berths.adoc`.
  - `¶5` Three production bastion topologies (`pangea`, `titan`, and Oracle `store` VM) (`Figure 4`).
  - `¶6` Prospective clinical validation telemetry across $N=198$ studies (`Table 2`).
- **Section 4 — Discussion (`sections/04_discussion.adoc`):**
  - *Editorial Overview:* Scope, purpose, mechanism, and fit as **Act IV**.
  - `¶1` Why "one-size-fits-all" governance fails predictive medical imaging AI.
  - `¶2` Hospital AI Governance Scorecard mapping each generative-AI objection to its mechanical proof in `ChRIS` + `mise` (`Table 3`).
  - `¶3` Architectural trade-offs: why keeping `CUBE` as pure HATEOAS and placing procedural control in `mise` avoids monolith bloat.
  - `¶4` Comparison against commercial marketplaces, MONAI Deploy, and Kaapana.
  - `¶5` Threats to construct, internal, and external validity and study limitations.
- **Section 5 — Conclusion (`sections/05_conclusion.adoc`):**
  - *Editorial Overview:* Scope, purpose, mechanism, and fit as **Act V**.
  - `¶1` Four core contributions of this companion study.
  - `¶2` Five-point actionable blueprint for academic hospitals and AI governance committees.
