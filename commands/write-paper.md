# Write Paper — Expert Panel-Guided Academic Paper Writing

An expert panel of 10 real-world researchers collectively strategize, provide ammunition, and elect a lead author who writes the paper in a single coherent voice. All experts have full access to the project directory.

## Usage
```
/write-paper [project-path] [venue]           # Full pipeline
/write-paper [project-path] [venue] --resume  # Resume from last checkpoint
```

If no project path given, use the current working directory. If no venue given, infer from existing draft or ask the user.

## Instructions

### Phase 0: Deep Context Scan

1. **Gather venue information.** If the venue is not already clear from the arguments or existing draft:
   - Ask the user: **What is the target venue?** (e.g., journal name, conference name)
   - Ask: **Can you provide the venue's submission guidelines URL?** (call for papers, author instructions page)
   - If the user provides a URL, use WebFetch to read the guidelines and extract:
     - Paper format (single-column, double-column, template)
     - Page limit or word limit
     - Scoring/review criteria used by this venue
     - Typical acceptance rate (if stated)
     - Any special requirements (anonymization, supplementary materials, etc.)
   - If no URL is provided, use WebSearch to find the venue's official CFP or author guidelines
   - Save the venue profile to `/tmp/write-paper/venue-profile.md`:
     ```markdown
     # Venue Profile: [VENUE NAME]
     ## Website: [URL]
     ## Format: [template, page limit, column style]
     ## Review criteria: [what reviewers are asked to evaluate]
     ## Scoring system: [accept/reject scale, confidence scale]
     ## Typical acceptance rate: [if known]
     ## Typical citation count: [estimate from published papers at this venue]
     ## Special requirements: [anonymization, supplementary, etc.]
     ```

2. **Read everything in the project.** Build a complete understanding:
   - `CLAUDE.md` (project instructions, constraints, architecture)
   - `docs/` directory (plans, specs, design docs)
   - Any existing draft (`draft/`, `paper/`, `main.tex`, etc.)
   - Any existing notes, outlines, or narrative documents (`.md` files)
   - Key results files (tables, figures, evaluation outputs)
   - Source code — understand what the system actually does (skim key modules, not every line)
   - Git log — understand the project's evolution and what was tried

3. **Produce a Project Digest** saved to `/tmp/write-paper/project-digest.md`:
   ```markdown
   # Project Digest for Paper Writing

   ## What the system/method does (3-5 sentences)
   ## Key technical contributions (bulleted)
   ## Main results and findings (with numbers)
   ## Available evidence (tables, figures, ablations, baselines)
   ## Target venue: [VENUE] — see venue-profile.md for full details
   ## Existing draft status: [none / outline only / partial draft / full draft needing rewrite]
   ## User-provided narrative or framing notes (if any)
   ```

4. **Present the digest to the user** for confirmation before proceeding. The user may correct misunderstandings or add context.

---

### Phase 1: Expert Panel Formation

5. **Find 10 real experts.** Use WebSearch to identify 10 real researchers relevant to this work. Selection criteria:
   - **Diversity**: mix of senior (field-shapers) and mid-career (methodological innovators); mix of subfields covering all aspects of the paper
   - **Relevance**: each should have published work closely related to this paper's domain, methods, or application area
   - **Real people only**: verify each with findable publication records
   - **Writing strength**: prefer researchers known for well-written, high-impact papers

   For each expert, record:
   - Name, affiliation, homepage/Google Scholar
   - 2-3 key research themes
   - Known perspectives, methodological preferences, writing style traits
   - What aspect of THIS paper they are most relevant to (e.g., "core methodology", "evaluation design", "theoretical framing")

   Save to `/tmp/write-paper/experts.md`.

6. **Share full context with all experts.** Unlike review-panel (blind), write-paper experts get EVERYTHING: project digest, code access, results, existing notes. They are collaborators, not judges.

---

### Phase 2: Framing Workshop (A2A Panel Discussion)

7. **Dispatch 10 expert agents in parallel.** Each receives the full project digest + access to all project files. Each agent independently proposes:

   ```
   You are [EXPERT NAME] ([AFFILIATION]), a researcher known for [KEY THEMES].

   You have been invited to advise on writing a paper for [VENUE] based on this project.

   Project digest: [PATH to project-digest.md]
   Project directory: [PATH] (you have full read access to all files)

   Based on your expertise, independently propose:

   1. **Title** (2-3 options, ranked)
   2. **Core contribution framing** — what is THE story of this paper? (2-3 sentences)
   3. **Positioning** — how should this paper be positioned relative to existing work?
      Which papers are the key comparisons? What gap does this fill?
      **For every paper you mention, use WebSearch to verify it exists and get the correct
      title, authors, year, and venue. Provide these details inline.**
   4. **Key claims** — what can this paper claim, supported by the available evidence?
      What should it NOT overclaim?
   5. **Narrative arc** — how should the paper flow from problem → approach → results → impact?
   6. **What to emphasize vs. de-emphasize** in the evaluation/results
   7. **Target reader** — who is the primary audience, and what do they care about?
   8. **Potential reviewer objections** — what will reviewers attack, and how to preempt?

   Save to /tmp/write-paper/framing_[N].md

   IMPORTANT:
   - After writing, WAIT. You will participate in a panel discussion next.
   - Every paper you reference MUST be WebSearch-verified. Do not cite from memory alone.
   ```

8. **Collect all 10 framing proposals.** Compile a summary of agreements and disagreements.

9. **A2A Discussion Round.** Use SendMessage to each agent with the compiled summary:
   ```
   Here are the other 9 experts' framing proposals:
   [COMPILED SUMMARY]

   Respond:
   1. Which framing/title/narrative do you find STRONGEST? Why?
   2. Where do you DISAGREE with others? Argue your case.
   3. What critical points are others MISSING?
   4. Your FINAL recommendation: title, core framing, narrative arc.

   Save to /tmp/write-paper/framing_discussion_[N].md
   ```

10. **Synthesize consensus** into `/tmp/write-paper/framing-consensus.md`:
   - Agreed title (or top 2 for user to choose)
   - Agreed contribution framing
   - Agreed narrative arc
   - Agreed positioning strategy
   - Key claims (supported) and anti-claims (what to avoid)
   - Anticipated reviewer objections + preemptive strategies

11. **Present framing consensus to user** for approval. User may override any decision.

---

### Phase 3: Lead Author Election

12. **Ask each expert to vote.** Use SendMessage to each agent:
    ```
    The panel has agreed on this framing:
    [FRAMING CONSENSUS SUMMARY]

    Now: which of the 10 experts on this panel (including yourself) is best suited
    to be the LEAD AUTHOR — the single person who writes the entire paper?

    Consider:
    - Whose research perspective aligns most naturally with the agreed narrative?
    - Who would write this paper most compellingly for [VENUE]?
    - Who has the deepest understanding of the core contribution area?

    Vote for ONE person (you may vote for yourself) and explain why in 2-3 sentences.

    Save to /tmp/write-paper/vote_[N].md
    ```

13. **Tally votes.** The expert with the most votes becomes the **Lead Author**. In case of a tie, the coordinator selects based on best fit with the agreed narrative. Save result to `/tmp/write-paper/lead-author.md`.

14. **Present the elected lead author to the user.** User can override.

---

### Phase 4: Detailed Outline + Ammunition

15. **Build a detailed outline.** The coordinator (you) produces a section-by-section outline based on the framing consensus, saved to `/tmp/write-paper/outline.md`:

    ```markdown
    # Paper Outline: [TITLE]
    ## Target: [VENUE], [page limit if applicable]

    ### Abstract (~150-250 words)
    - Key points to cover: ...

    ### 1. Introduction (~1.5 pages)
    - Opening hook: ...
    - Problem statement: ...
    - Gap in existing work: ...
    - Our approach (1 paragraph): ...
    - Contributions list: ...
    - Paper structure: ...

    ### 2. Related Work (~1.5 pages)
    - Subsection themes: ...
    - Key papers to cite and differentiate from: ...

    [... etc. for every section ...]
    ```

16. **Ammunition Round.** Dispatch 10 expert agents in parallel. Each provides section-by-section ammunition:

    ```
    You are [EXPERT NAME]. The panel has agreed on this outline:
    [OUTLINE]

    For EACH section in the outline, provide your expert ammunition:

    1. **Key arguments** this section should make (from your domain perspective)
    2. **Evidence to cite** — specific tables, figures, numbers from the project results
    3. **Related work** to reference and how to differentiate.
       **YOU MUST WebSearch every paper you recommend citing.** For each, provide:
       - Exact title, all authors, year, venue/journal
       - Why it should be cited and where in the section
       - BibTeX entry (verified, not from memory)
    4. **Phrasing suggestions** — key sentences, transitions, or framings (fragments, not full prose)
    5. **Pitfalls to avoid** — common mistakes, overclaims, things reviewers will flag
    6. **Reviewer preemption** — how to structure this section to preempt likely objections

    IMPORTANT: You are responsible for the accuracy of every citation you suggest.
    Do NOT recommend a paper you haven't WebSearch-verified in this session.

    Save to /tmp/write-paper/ammunition_[N].md
    ```

17. **Compile all ammunition** into a unified **Writing Brief** per section, saved to `/tmp/write-paper/writing-brief.md`. Deduplicate, highlight consensus points (mentioned by 5+), flag contested points.

18. **Citation Researcher.** After compiling ammunition, dispatch a dedicated Citation Researcher agent to build a comprehensive bibliography. **IMPORTANT**: experts only suggest papers from their own subfield, creating blind spots. The Citation Researcher must independently search for papers per-section, not just collect expert suggestions. Target the venue's typical citation count (determined from the venue profile gathered in Phase 0).

    ```
    You are the Citation Researcher for this paper being written for [VENUE].

    You have:
    - The paper outline: /tmp/write-paper/outline.md
    - The compiled writing brief (with expert-suggested citations): /tmp/write-paper/writing-brief.md
    - Project directory: [PATH] (for understanding what this paper is about)

    Target citation count: [VENUE NORM — determined from venue profile in Phase 0]

    Your tasks:

    A. COLLECT all citations suggested by the 10 experts across all ammunition files.
       Deduplicate (same paper suggested by multiple experts).

    B. VERIFY each citation via WebSearch. For any that cannot be confirmed:
       - Flag as unverified
       - Search for the most likely real paper the expert intended
       - Provide the corrected reference

    C. INDEPENDENT SEARCH — For EACH section in the outline, search INDEPENDENTLY
       for papers that reviewers would expect, regardless of whether experts mentioned them.
       Experts have blind spots — they only recommend papers from their own subfield.
       You must cover ALL subfields relevant to each section:
       - Search: "[section topic] [VENUE] 2022 2023 2024 2025"
       - Search: "[key method/technique] survey recent"
       - Search: "[competing approach] [application domain] 2024 2025"
       - Focus on: seminal works, recent state-of-art, direct competitors, foundational methods
       - For Related Work sections: aim for 15-20 refs per subsection

    D. JUDGE RELEVANCE — For each expert-suggested citation, independently assess
       whether it is truly relevant to this paper or just familiar to that expert.
       Flag any that seem tangential.

    E. BUILD a verified .bib file with ALL references:
       - Expert-suggested (verified and relevant)
       - Independent search additions (with justification for why each is needed)
       - Every entry must have: title, author, year, booktitle/journal, DOI/URL
       - Must reach the target citation count for the venue

    Save:
    - /tmp/write-paper/references.bib (the complete verified BibTeX file)
    - /tmp/write-paper/citation-map.md (which citation goes where, organized by section)
    ```

19. **Present outline + writing brief + citation map to user** for approval.

---

### Phase 5: Lead Author Writes

20. **Dispatch the Lead Author agent.** This is a SINGLE agent that writes the entire paper. It must be dispatched with **maximum effort** — this is the most important agent in the pipeline.

    ```
    You are [ELECTED LEAD AUTHOR NAME] ([AFFILIATION]), writing a paper for [VENUE].

    You have been elected by a panel of 10 experts to be the lead author of this paper.
    You will write the ENTIRE paper in YOUR voice — coherent, authoritative, single-author style.

    This is the most important task in the entire pipeline. Take your time. Think deeply
    about every sentence. Write at the level of a best-paper candidate at [VENUE].

    Resources available to you:
    - Project directory: [PATH] (full read access to code, results, figures)
    - Framing consensus: /tmp/write-paper/framing-consensus.md
    - Detailed outline: /tmp/write-paper/outline.md
    - Writing brief (ammunition from 10 experts): /tmp/write-paper/writing-brief.md
    - Verified bibliography: /tmp/write-paper/references.bib
    - Citation map (which refs go where): /tmp/write-paper/citation-map.md
    - [Any existing draft or template: PATH]

    Instructions:
    1. Read ALL the above resources thoroughly before writing a single word.
    2. Read the source code in [PATH]/src/ to understand what the system actually does.
       Technical claims must be accurate against the implementation.
    3. Read the evaluation results files to get exact numbers. Never approximate.
    4. Write the complete paper, section by section, into [OUTPUT PATH].
    5. Use LaTeX format appropriate for [VENUE].
    6. Maintain a consistent voice throughout — this reads as ONE person's paper.
    7. Incorporate the expert ammunition naturally — do not force-fit every suggestion.
       Use your judgment as lead author on what serves the narrative.
    8. Every claim must be backed by evidence (table, figure, number, or citation).
    9. Write to the [VENUE] standard: match typical paper length, style, and depth.
    10. Use ONLY citations from references.bib. Do NOT invent new \cite{} keys.
        If you need a reference not in the .bib, note it as [CITATION NEEDED] and
        the Citation Secretary will resolve it in Phase 5.5.

    When done, save the complete paper to [OUTPUT .tex FILE PATH].
    ```

    **Dispatcher note:** Use `model: "opus"` for the lead author agent if available.
    This agent should have the highest possible reasoning effort.

21. **Wait for completion.** This is the longest phase — the lead author writes the full paper.

---

### Phase 5.5: Citation Secretary (Final Audit)

The experts verified their own citations, and the Citation Researcher built a verified .bib. Now the Citation Secretary does a FINAL pass on the completed draft — catching any [CITATION NEEDED] markers, verifying the lead author didn't introduce new unverified refs, and doing a last coverage check.

22. **Extract all citations** from the draft. Parse `\cite{...}`, `\citet{...}`, `\citep{...}` commands. List every citation key used in the paper. Flag any `[CITATION NEEDED]` markers.

23. **Dispatch a Citation Secretary agent** with the following mandate:

    ```
    You are the Citation Secretary for this paper. Your job is to audit EVERY reference
    in the bibliography for accuracy, completeness, and breadth.

    Paper: [PATH to .tex file]
    BibTeX: [PATH to .bib file]
    Project directory: [PATH] (for context on what the paper claims)

    Tasks:

    A. VERIFICATION — For each BibTeX entry:
       1. WebSearch for the paper by title + authors
       2. Verify: title is exact, authors are correct and complete, year is right,
          venue/journal is correct, volume/pages/DOI exist
       3. Flag any entry that cannot be found (likely hallucinated)
       4. Flag any entry with incorrect metadata (wrong year, wrong venue, etc.)
       5. Provide the corrected BibTeX entry for each flagged reference

    B. COVERAGE AUDIT — For each major claim or comparison in the paper:
       1. Is the claim supported by an appropriate citation?
       2. Are there important related works that SHOULD be cited but aren't?
          Use WebSearch to find: "[topic] [venue] 2023 2024 2025" for recent work
       3. Is the Related Work section missing any major thread that reviewers would expect?

    C. RECENCY CHECK:
       1. What percentage of citations are from the last 3 years?
       2. Are there newer papers (2024-2025) that supersede older cited work?
       3. For the target venue [VENUE], is the citation profile appropriate?

    D. SELF-CITATION & BIAS CHECK:
       1. Is there over-reliance on any single research group?
       2. Are competing approaches fairly represented?

    Save your audit to /tmp/write-paper/citation-audit.md with this format:

    ## Verification Results
    | # | Citation Key | Status | Issue (if any) | Corrected BibTeX |
    |---|-------------|--------|----------------|------------------|

    ## Hallucinated References (could not verify existence)
    - ...

    ## Missing Key References (should be added)
    - [paper title, authors, year, venue] — why it should be cited and where

    ## Coverage Gaps
    - [topic/thread] — not adequately covered in Related Work

    ## Corrected .bib File
    [Complete corrected BibTeX — drop hallucinated entries, fix errors, add missing ones]
    ```

24. **Review the citation audit.** Apply corrections:
    - Remove hallucinated references from the .bib and paper
    - Fix incorrect BibTeX entries
    - Add missing key references (integrate into paper text where the secretary suggests)
    - Present a summary of changes to the user

25. **Save the cleaned .bib file** to the output directory alongside the paper.

---

### Phase 6: Panel Review (Reuse review-panel)

26. **Run a full review-panel cycle** on the citation-audited paper:
    - Create 10 **brand new** agents — same expert personas but **completely fresh context** (they have never seen the writing process, framing discussions, or ammunition)
    - Each performs an independent blind review (same format as review-panel Phase 1)
    - Produce a meta-review with scores, consensus strengths/weaknesses, priority revision list
    - Save to `/tmp/write-paper/review/`

27. **Present the review results to the user.** The user decides:
    - **Accept**: paper is done
    - **Revise**: proceed to section-by-section revision (use review-panel section-by-section mode with A2A discussion)
    - **Major rewrite**: return to Phase 4 with updated ammunition based on review feedback

---

## Checkpoints

After each phase, save a checkpoint to `/tmp/write-paper/checkpoint.md`:
```markdown
# Write-Paper Checkpoint
Last completed phase: [N]
Timestamp: [ISO 8601]
Lead author: [NAME]
Output file: [PATH]
Next step: [description]
```

If invoked with `--resume`, read the checkpoint and continue from the last completed phase.

---

## Key Rules

- **Real experts only**: every panel member must be a real, searchable researcher. No fictional personas.
- **Full access, not blind**: unlike review-panel, write-paper experts see everything. They are collaborators.
- **One writer, one voice**: only the elected lead author writes prose. Other experts provide ammunition and feedback, never draft text.
- **Lead author at max effort**: the lead author agent MUST be dispatched with the highest available model and reasoning effort. Use `model: "opus"` if available. This is the single most important agent in the pipeline.
- **Lead author has final say on prose**: the lead author may choose to ignore individual expert suggestions if they don't serve the narrative. Expert consensus (5+/10) should be respected.
- **User approves at every phase gate**: never proceed to the next phase without user confirmation. The user is the real PI.
- **Venue-calibrated**: paper length, depth, style, and framing must match the target venue's norms. This includes citation count — check the venue's typical reference list size from the venue profile and ensure the bibliography meets it.
- **Evidence-grounded**: every claim in the paper must trace back to actual project results. No hallucinated numbers.
- **Citations must be real**: NEVER include a reference that has not been verified via WebSearch. The Citation Secretary (Phase 5.5) exists specifically to catch hallucinated references. If in doubt, search before citing.
- **BibTeX accuracy**: every BibTeX entry must have correct title, authors, year, venue, and DOI/URL where available. Do not guess metadata.
- **Citation count must match venue norms**: expert suggestions alone will be insufficient — each expert recommends only papers from their own subfield, creating coverage gaps. The Citation Researcher (Phase 4 step 18) must independently search for papers per-section, not just collect expert suggestions. Aim for the venue's typical citation count as determined in the venue profile.
- **Citations must be discussed, not just listed**: every \cite{} in the paper must appear in a sentence that explains the paper's relevance. A bibliography entry that is only in \cite{} without discussion in the text is a red flag for reviewers.
- **Do not overwrite existing work without permission**: if a draft already exists, present a plan for what to keep vs. rewrite before touching it.
- **LaTeX output**: write directly in LaTeX unless user specifies otherwise. Use the venue's template if available in the project.
