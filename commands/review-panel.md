# Review Panel — Expert-Grounded Peer Review Simulation

Simulate a peer review panel of 10 real-world experts for an academic paper. Each reviewer is grounded in a real researcher's profile, publications, and known perspectives.

## Usage
```
/review-panel [path-to-paper]                    # Full review mode (default)
/review-panel [path-to-paper] section-by-section  # Section-by-section review + revise cycle
```

If no path given, auto-detect `draft/main.tex`, `main.tex`, or `paper.tex` in the current project.

## Instructions

### Phase 0: Setup

1. **Read the full paper.** Identify: title, domain, key methods, dataset, and claims.

2. **Gather venue information.** If the venue is not already clear from the paper metadata or user arguments:
   - Ask the user: **What is the target venue?** (journal name, conference name)
   - Ask: **Can you provide the venue's review guidelines URL?** (author instructions, review criteria page)
   - If the user provides a URL, use WebFetch to read the guidelines and extract:
     - Review criteria (what are reviewers asked to evaluate?)
     - Scoring/decision scale
     - Acceptance rate (if stated)
     - Paper format requirements
   - If no URL is provided, use WebSearch to find the venue's official reviewer guidelines or CFP
   - Save the venue profile to `/tmp/review-panel/venue-profile.md`

3. **Determine scoring system** from the venue profile:
   - **Journal** (typical): Accept / Minor Revision / Major Revision / Reject
   - **Conference** (typical): 1-5 scale (5=strong accept, 4=accept, 3=borderline, 2=weak reject, 1=reject) + confidence 1-5
   - If the venue uses a different scale, adopt that scale exactly

4. **Find 10 real experts.** Use WebSearch to identify 10 real researchers whose work is directly relevant to this paper. Selection criteria:
   - **Diversity**: mix of senior and mid-career; mix of subfields covering the paper's full scope (e.g., for a systems+ML paper: core systems experts, ML methodology experts, application domain experts, evaluation methodology experts)
   - **Relevance**: each expert should have published work that this paper cites OR that is closely related
   - **Real people only**: verify each is a real researcher with a findable publication record

   For each expert, record:
   - Name, affiliation, Google Scholar or homepage URL
   - 2-3 key research themes (from their recent publications)
   - Known methodological preferences or perspectives (e.g., "advocates for personalized models", "critical of LLM evaluations without human baselines")
   - Why they are relevant to this paper

   Save the expert roster to `/tmp/review-panel/experts.md`.

5. **Check for user instructions in `$ARGUMENTS`**: the user may specify additional context the reviewers should have (e.g., "also read the codebase", "give them access to CLAUDE.md", "non-blind — share project context"). By default, reviewers ONLY see the paper (blind review).

---

### Phase 1: Independent Review

6. **Create `/tmp/review-panel/` directory** for all review outputs.

7. **Dispatch 10 reviewer agents in parallel** (background agents). Each agent receives:

   **Prompt template for each agent:**
   ```
   You are simulating the perspective of [EXPERT NAME] ([AFFILIATION]), a researcher known for [KEY THEMES]. Their relevant work includes [2-3 PAPERS/TOPICS]. They tend to [METHODOLOGICAL PERSPECTIVE].

   You are reviewing the following paper for [VENUE] as an independent, blind peer reviewer. Read the paper carefully and thoroughly.

   Paper location: [FULL PATH TO .tex FILE]

   [IF ADDITIONAL CONTEXT FROM USER: also read these files: ...]

   Scoring system: [JOURNAL or CONFERENCE format as determined in Phase 0]

   Write your review in the following format and save it to /tmp/review-panel/reviewer_[N].md:

   ---
   # Review by [Expert Name] ([Affiliation])
   ## Simulated reviewer for [Venue]

   ### Summary (2-3 sentences — what does this paper do and claim?)

   ### Overall Score
   [Score using venue-appropriate scale]
   Confidence: [High/Medium/Low]

   ### Strengths (bulleted, ranked by importance)
   - S1: ...
   - S2: ...
   (cite specific sections, tables, figures)

   ### Weaknesses (bulleted, ranked by importance)
   - W1: ...
   - W2: ...
   (cite specific sections, tables, figures)

   ### Questions for Authors (numbered)
   1. ...

   ### Detailed Comments
   Free-form detailed feedback, organized by paper section if helpful.

   ### Minor Issues
   Typos, formatting, unclear phrasing (with line/section references).

   ### Recommendation Summary
   One paragraph: what would make you change your score up or down?
   ---

   IMPORTANT:
   - Be HONEST and CRITICAL. A review that only praises is useless.
   - Ground your perspective in [EXPERT NAME]'s known research interests and methodological preferences.
   - Cite specific sections/tables/figures when making claims.
   - Your review must be independent — you cannot see other reviewers' opinions.
   ```

8. **Wait for all 10 agents to complete.**

9. **Read all 10 reviews** and produce a **Meta-Review** saved to `/tmp/review-panel/meta-review.md`:

   ```markdown
   # Meta-Review: [Paper Title]
   ## Panel of 10 experts for [Venue]

   ### Score Distribution
   [Table: Expert Name | Score | Confidence]
   Mean score: X.X | Median: X | Range: X-X

   ### Consensus Strengths (cited by 5+ reviewers)
   - ...

   ### Consensus Weaknesses (cited by 5+ reviewers)
   - ...

   ### Majority Concerns (cited by 3-4 reviewers)
   - ...

   ### Minority/Individual Opinions (cited by 1-2 reviewers)
   (Lower priority — may reflect individual preferences rather than paper issues)
   - ...

   ### Priority Revision List
   (Ordered by: number of reviewers who raised it × severity)
   1. [N/10 reviewers] ...
   2. [N/10 reviewers] ...

   ### Questions Requiring Author Response
   (Deduplicated, grouped by theme)

   ### Overall Assessment
   [Synthesis paragraph: would this paper likely be accepted at this venue? What are the must-fix items?]
   ```

10. **Present the meta-review to the user.** Do NOT start revisions unless the user asks or unless running in section-by-section mode.

---

### Section-by-Section Mode (if `section-by-section` argument is present)

If the user invoked `/review-panel path section-by-section`, continue with Phase 2 after Phase 1.

#### Phase 2: Section-by-Section Review + Panel Discussion

10. **Parse the paper into sections** (Abstract, Introduction, Related Work, System Design, Evaluation, Results, Discussion, Conclusion, etc.).

11. **For each section, sequentially:**

    **Round 1 — Independent Review (blind):**
    a. Extract the section text.
    b. Dispatch 10 agents in parallel — same expert personas. Each agent reviews ONLY this section. **Keep these agents alive** (do NOT let them terminate — you will continue them via SendMessage in Round 2).
       ```
       You are [EXPERT NAME] ([AFFILIATION]). Review ONLY the [SECTION NAME] section of this paper.

       Paper location: [PATH]
       Read the section carefully. Provide:
       (1) What works well in this section
       (2) What needs improvement (with specific suggestions)
       (3) Your proposed changes (concrete rewrites, not vague advice)

       Save your review to /tmp/review-panel/section_[SECTION]_reviewer_[N].md

       IMPORTANT: After writing your review, WAIT. Do not terminate. You will receive
       the other reviewers' opinions and be asked to respond. This is a multi-round
       panel discussion.
       ```
    c. Collect all 10 section reviews.

    **Round 2 — Panel Discussion (A2A):**
    d. Compile a summary of all 10 reviews for this section: each reviewer's key points, proposed changes, and disagreements.
    e. Use **SendMessage** to EACH of the 10 agents with the compiled summary:
       ```
       Here are the other 9 reviewers' opinions on the [SECTION NAME] section:

       [COMPILED REVIEW SUMMARY — reviewer name, key points, proposed changes for each]

       Please respond:
       1. Which points from other reviewers do you AGREE with? Why?
       2. Which points do you DISAGREE with? Provide your counter-argument.
       3. Are there any new issues raised by others that you missed?
       4. State your FINAL POSITION: what are the top 3 changes this section needs?

       Save your response to /tmp/review-panel/section_[SECTION]_discussion_[N].md
       ```
    f. Collect all 10 discussion responses.

    **Round 3 — Consensus Resolution (if needed):**
    g. If there are **contested points** (roughly equal split, e.g. 4-6 or 5-5) on substantive issues, run one more round via SendMessage:
       ```
       The panel is split on: [CONTESTED POINT].
       Reviewers for: [NAMES + ARGUMENTS]
       Reviewers against: [NAMES + ARGUMENTS]

       Please give your final vote and a one-paragraph justification.
       ```
       If no contested points (clear majority on all issues), skip this round.

    **Synthesis:**
    h. Produce a **Section Discussion Summary**:
       - **Unanimous** (8-10/10): must-fix, implement as-is
       - **Strong majority** (6-7/10): implement with consideration
       - **Split** (4-5/10): present both sides to user, let them decide
       - **Minority** (1-3/10): note but deprioritize
    i. **Present the discussion outcome to the user** with concrete proposed revisions for this section.
    j. **After user approval**, execute the revisions on this section.
    k. Move to the next section.

#### Phase 3: Post-Revision Blind Validation

12. After ALL sections have been revised, run a **completely fresh** validation round:
    - Create 10 **brand new** subagents — same expert personas but **completely fresh context**
    - These agents have NEVER seen the original paper, the reviews, or the discussion. They are fully blind.
    - Each reads ONLY the revised paper (the current state of the .tex file)
    - Each provides a full review and score (same format as Phase 1)
    - Save to `/tmp/review-panel/validation_reviewer_[N].md`

13. **Produce a comparison meta-review** saved to `/tmp/review-panel/validation-comparison.md`:
    ```markdown
    ### Pre-Revision vs Post-Revision Scores
    | Expert | Pre-Score | Post-Score | Delta | Key Change in Opinion |
    |--------|-----------|------------|-------|-----------------------|
    | ...    | ...       | ...        | ...   | ...                   |

    Mean: X.X → Y.Y (Δ = +Z.Z)

    ### Issues Resolved (raised pre-revision, not raised post-revision)
    - ...

    ### Persistent Issues (raised in both rounds)
    - ...

    ### New Issues (raised only post-revision)
    - ...

    ### Overall Assessment
    [Has the paper improved? Is it now ready for submission?]
    ```

14. **Present the comparison to the user.** If persistent or new issues remain, the user can choose to run another section-by-section cycle.

---

## Key Rules

- **ONE AGENT = ONE REVIEWER. This is a HARD requirement.** Each of the 10 reviewers MUST be dispatched as a separate, independent Agent call. NEVER bundle multiple reviewers into a single agent (e.g., "simulate 5 experts in one agent"). This violates independence — later reviewers in the same context are contaminated by earlier ones. Dispatch 10 parallel Agent calls, each with exactly one expert persona. No exceptions. No shortcuts for "efficiency."
- **Real experts only**: every reviewer must be grounded in a real, searchable researcher. No fictional personas.
- **Phase 1 independence**: in the initial review round, reviewers NEVER see each other's work. Each agent starts completely blind.
- **A2A discussion is mediated**: in Phase 2 Round 2+, the coordinator compiles and distributes reviews. Agents respond via SendMessage. This is real A2A — each agent retains its full context and persona across rounds.
- **Keep agents alive for discussion**: when dispatching section review agents, ensure they wait for follow-up messages rather than terminating after writing their review.
- **Consensus > Individual**: weight opinions by agreement count. 8-10/10 = must-fix. 6-7/10 = strongly consider. 4-5/10 = user decides. 1-3/10 = note but deprioritize.
- **Blind by default**: reviewers only see the paper unless user explicitly grants additional context.
- **Do NOT edit the paper in standard mode** — only review. Edits happen only in section-by-section mode Phase 2, with user approval per section.
- **Venue-calibrated**: reviews should reflect the actual standards and acceptance rates of the target venue.
- **Discussion rounds are bounded**: maximum 3 rounds per section to prevent infinite debate. After Round 3, the coordinator makes the final call on contested points based on argument quality.
