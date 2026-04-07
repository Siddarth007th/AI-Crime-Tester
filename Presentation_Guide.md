# C.I.E.S — Crime Investigation Expert System
## Complete Presentation & Explanation Guide

---

## 1. Project Overview

| Item | Detail |
|---|---|
| **Title** | Crime Investigation Expert System (C.I.E.S) |
| **Goal** | Simulate an AI-driven detective capable of logical reasoning, evidence weighting, and conflict detection using symbolic logic |
| **Technology** | SWI-Prolog (Logic Programming Language) |
| **Paradigm** | Declarative / Logic Programming |
| **Case Study** | "The Midnight Manor Mystery" — a diamond theft |

### Why Prolog?
Unlike Python or Java (imperative — you tell the computer *how* to solve something), Prolog is **declarative** — you tell it *what is true*, and it **figures out the answer itself** through logical inference. This makes it perfect for:
- Expert Systems (medical diagnosis, crime investigation)
- Knowledge representation
- Automated reasoning

---

## 2. Architecture (3-Layer Design)

```
┌─────────────────────────────────────────────┐
│         test_logic.pl (Diagnostic Layer)    │
│         37 automated unit tests             │
├─────────────────────────────────────────────┤
│       investigation.pl (Inference Engine)   │
│       Rules, Scoring, Conflicts, why/1      │
├─────────────────────────────────────────────┤
│          scenario.pl (Knowledge Base)       │
│          Facts: people, evidence, alibis    │
└─────────────────────────────────────────────┘
```

| Layer | File | Purpose |
|---|---|---|
| **Knowledge Base** | `scenario.pl` | Contains ONLY raw facts — the "ground truth" of the case |
| **Inference Engine** | `investigation.pl` | Contains logical RULES that process facts to reach conclusions |
| **Diagnostic Layer** | `test_logic.pl` | Automated tests to verify the reasoning engine stays accurate |

> [!IMPORTANT]
> **Key design principle:** Facts and Rules are separated. You can swap `scenario.pl` with a completely different crime case and the inference engine still works without modification. This is the power of modular expert systems.

---

## 3. Prolog Concepts Used (What Sir Will Ask About)

### 3.1 Facts
Facts are unconditional truths. They have no "if" — they're just true.

```prolog
person(robert).              % "Robert is a person"
location(library).           % "Library is a location"
motive(robert, gambling_debts). % "Robert's motive is gambling debts"
evidence(fingerprint, robert, safe_handle). % "Fingerprint evidence links Robert to safe handle"
```

**How to explain:** *"These are like rows in a database table. Each fact stores one piece of known information."*

### 3.2 Rules
Rules are conditional — they derive NEW knowledge from existing facts.

```prolog
suspect(Person) :-
    person(Person),
    once((
        (motive(Person, Motive), Motive \= none)
    ;   evidence(_, Person, _)
    )).
```

**How to explain:** *"This rule says: Person is a suspect IF they are a person AND they either have a motive (that isn't 'none') OR there is physical evidence against them. Prolog automatically checks all people and tells us which ones qualify."*

### 3.3 Unification
Prolog matches variables to values automatically.

```prolog
?- evidence(Type, robert, Detail).
% Prolog finds: Type = fingerprint, Detail = safe_handle
% Press ; to get: Type = footprint, Detail = library_carpet
% Press ; to get: Type = digital, Detail = phone_near_library_at_2155
```

**How to explain:** *"We don't loop through data. We describe what we want, and Prolog's unification engine finds all matching answers."*

### 3.4 Backtracking
When Prolog finds one answer, pressing `;` makes it **backtrack** — undo the last choice and try the next possibility.

**How to explain:** *"Prolog explores a search tree. If one path doesn't lead to an answer, it backs up and tries another. This is how it finds ALL suspects, not just the first one."*

### 3.5 Modules
```prolog
:- module(scenario, [person/1, location/1, crime/3, ...]).
```
**How to explain:** *"Modules encapsulate the knowledge base. The `scenario` module exports specific predicates so the inference engine can access them cleanly. This is good software engineering practice."*

### 3.6 Negation as Failure (`\+`)
```prolog
\+ suspect(elena).  % "Elena is NOT a suspect" — true because suspect(elena) fails
```
**How to explain:** *"Prolog uses 'closed world assumption' — if something can't be proven true, it's considered false. `\+` means 'not provable'."*

### 3.7 findall/3 (Collecting Results)
```prolog
findall(W, (evidence(Type, robert, _), evidence_weight(Type, W)), Weights).
% Collects ALL evidence weights for Robert into a list
```
**How to explain:** *"findall collects every solution into a list. Here it gathers all evidence weights for a person so we can sum them."*

### 3.8 Meta-Programming
```prolog
applicable_rules(Person) :-
    (   has_motive(Person)
    ->  format('  [ACTIVE] has_motive/1~n')
    ;   format('  [-----] has_motive/1~n')
    ).
```
**How to explain:** *"The system reasons about its own rules — it checks which rules are active for a given person. This is meta-programming: code examining code. Prolog makes this natural because rules ARE data."*

---

## 4. The 5 Key Features (Explained)

### Feature 1: Suspect Identification
```prolog
suspect(Person) :- person(Person), once(( (motive(Person,M), M \= none) ; evidence(_,Person,_) )).
```
- Combines motive AND evidence checks
- `once/1` ensures each person is identified as a suspect only once (no duplicates)
- Uses **disjunction** (`;` = OR) — either condition qualifies someone

### Feature 2: Explanation Engine (`why/1`)
Instead of just saying "Robert is suspicious", the system provides a **detailed evidence chain**:
```
EVIDENCE CHAIN REPORT: robert
─────────────────────────────────
--- MOTIVE ANALYSIS ---
  [!] Motive detected: gambling_debts
  [!] Motive detected: inheritance_greed

--- PHYSICAL EVIDENCE ---
  [!] fingerprint found: safe_handle
  [!] footprint found: library_carpet
  [!] digital found: phone_near_library_at_2155

--- CRIME SCENE PRESENCE ---
  [!] Confirmed at library at 22:00 (crime scene/time).

--- ALIBI INTEGRITY CHECK ---
  [!!] CONFLICT: robert claimed bedroom at 22:00, but was seen at library
  [!!] WITNESS CONFLICT: robert claimed bedroom at 22:00, but elena saw them at library

--- VERDICT ---
  Suspicion Score : 160 / 100+
  Threat Level    : CRITICAL - Prime Suspect
```

**Why this matters:** *"Real expert systems must EXPLAIN their reasoning. A doctor can't just say 'you have disease X' — they need to show their evidence chain. Our system does exactly this."*

### Feature 3: Suspicion Scoring Algorithm
A **quantitative** scoring system that weights evidence types differently:

| Evidence Type | Points | Justification |
|---|---|---|
| DNA | 30 | Most reliable forensic evidence |
| Fingerprint | 25 | Strong physical evidence |
| Alibi Conflict | 25 | Lying indicates guilt |
| Digital (phone GPS) | 20 | Technology-based tracking |
| Crime Scene Presence | 20 | Direct placement at scene |
| Motive | 15 | Per motive (can have multiple) |
| Footprint | 15 | Moderate physical evidence |
| Witness Sighting | 10 | Per witness (at crime scene) |
| Fiber | 10 | Weakest physical evidence |

**Scoring formula:**
```
Total = Evidence_Score + Motive_Score + Scene_Score + Conflict_Score + Witness_Score
```

**Classification thresholds:**

| Score | Level |
|---|---|
| ≥ 80 | CRITICAL — Prime Suspect |
| 50–79 | HIGH — Major Suspect |
| 25–49 | MEDIUM — Person of Interest |
| 1–24 | LOW — Minimal Suspicion |
| 0 | CLEAR — No Suspicion |

### Feature 4: Conflict Detection ("Impossible Alibis")
The AI **cross-references** alibis against evidence:

```prolog
conflict(Person, Reason) :-
    alibi(Person, ClaimedLocation, Time),      % Robert says: "I was in bedroom at 22:00"
    seen_at(Person, ActualLocation, Time),      % CCTV shows: Robert was at library at 22:00
    ClaimedLocation \= ActualLocation.          % bedroom ≠ library → CONFLICT!
```

**Two types of conflicts detected:**
1. **CCTV/Physical Conflict** — claimed location vs. confirmed sighting
2. **Witness Conflict** — claimed location vs. witness testimony

**How to explain:** *"If someone says they were sleeping in their bedroom, but a witness AND CCTV place them at the crime scene at the same time — that's a lie. Our system catches this automatically."*

### Feature 5: Meta-Programming
The system can **inspect its own reasoning process**:

```prolog
?- applicable_rules(robert).

Meta-Analysis: Rules applicable to robert
------------------------------------------------
  [ACTIVE] has_motive/1
  [ACTIVE] has_evidence/1
  [ACTIVE] at_crime_scene/1
  [ACTIVE] is_lying/1 (alibi conflict detected)
  [ACTIVE] suspect/1
------------------------------------------------
```

**How to explain:** *"This is like the AI looking in a mirror. It can examine which of its own rules fired for a given person. In Prolog, code is data — predicates can inspect other predicates. This is a powerful concept called meta-programming."*

---

## 5. The Case Study: Midnight Manor Mystery

### The Crime
> A **diamond** was stolen from the **library** at **22:00**

### The Characters

| Person | Role | Motive | Evidence Against |
|---|---|---|---|
| **Robert** | Maxwell's nephew | Gambling debts, inheritance greed | Fingerprints on safe, footprints on carpet, phone GPS near library |
| **Victoria** | Maxwell's wife | Insurance payout | Fiber on curtain |
| **James** | Butler | Blackmailed by outsider | DNA on glass fragment |
| **Elena** | Maid | None | None (she's a witness) |
| **Maxwell** | Owner/Victim | — | — |

### Robert's Lie (The Key Plot Point)
- **Robert's Alibi:** "I was sleeping in my bedroom at 22:00"
- **CCTV Evidence:** Robert was seen at the **library** at 22:00
- **Witness (Elena):** Saw Robert at the **library** at 22:00
- **Result:** TWO alibi conflicts detected → He's lying

### Final Scores

| Suspect | Score | Level |
|---|---|---|
| **Robert** | 160+ | 🔴 CRITICAL — Prime Suspect |
| **James** | 45 | 🟡 MEDIUM — Person of Interest |
| **Victoria** | 25 | 🟡 MEDIUM — Person of Interest |
| **Elena** | 0 | 🟢 CLEAR — No Suspicion |

---

## 6. Code Walkthrough (File by File)

### scenario.pl — The Knowledge Base
```prolog
:- module(scenario, [person/1, evidence/3, ...]).

% FACTS ONLY — no logic, no rules
person(robert).                              % 5 people
location(library).                           % 7 locations
crime(diamond, library, '22:00').            % The crime
motive(robert, gambling_debts).              % Motives
evidence(fingerprint, robert, safe_handle).  % Physical evidence
alibi(robert, bedroom, '22:00').             % Self-reported alibis
witness(elena, robert, library, '22:00').    % Witness statements
seen_at(robert, library, '22:00').           % Confirmed sightings
```

**Key point:** This file is a **pure database**. Changing these facts changes the entire investigation outcome without touching any logic.

### investigation.pl — The Inference Engine
Contains 6 major sections:
1. **Suspect Identification** — who qualifies as a suspect
2. **Conflict Detection** — catching lies in alibis
3. **Suspicion Scoring** — weighted quantitative scoring
4. **Explanation Engine** — `why/1` evidence chain reports
5. **Meta-Programming** — self-inspection of rules
6. **Main Entry Point** — `investigate/0` dashboard

### test_logic.pl — The Diagnostic Layer
- **37 unit tests** across 8 categories
- Custom test framework using `assert/retract` (dynamic predicates)
- Tests: KB integrity, evidence, suspect ID, motives, crime scene, alibi conflicts, scoring, meta-programming

---

## 7. Live Demo Script (For Presentation)

### Step 1: Open Terminal
```bash
cd "/Users/siddarthguruprasad/AI TOOL/CIES"
swipl investigation.pl
```

### Step 2: Run the Investigation Dashboard
```prolog
?- investigate.
```
*Shows: suspect list, scores, conflicts, recommendation*

### Step 3: Show Robert's Evidence Chain
```prolog
?- why(robert).
```
*Shows: complete reasoning with motives, evidence, conflicts, verdict*

### Step 4: Catch the Lie
```prolog
?- conflict(robert, Reason).
```
*Press `;` to see the second conflict*

### Step 5: Compare Scores
```prolog
?- rank_suspects.
```

### Step 6: Show Elena is Innocent
```prolog
?- why(elena).
```
*Shows: all [OK] — no evidence, no motive, no conflicts*

### Step 7: Meta-Programming Demo
```prolog
?- applicable_rules(robert).
?- applicable_rules(elena).
```
*Compare: all rules ACTIVE for Robert vs all INACTIVE for Elena*

### Step 8: Run Tests (if sir asks about testing)
```prolog
?- halt.
```
```bash
swipl test_logic.pl
```
```prolog
?- run_tests.
```
*Shows: 37/37 tests passed ★*

---

## 8. Potential Questions Sir Might Ask

### Q: "What is the difference between facts and rules?"
**A:** Facts are unconditional truths (`person(robert).`). Rules are conditional — they have a body after `:-` that must be satisfied (`suspect(X) :- person(X), has_motive(X).`). Facts are the data; rules are the logic.

### Q: "How does Prolog find suspects?"
**A:** Through **unification and backtracking**. Prolog starts with `person(X)`, tries X=robert, checks if the body conditions hold (motive or evidence), and if yes, reports it. Then it backtracks and tries X=victoria, X=james, etc.

### Q: "Why separate scenario.pl from investigation.pl?"
**A:** **Modularity.** The knowledge base (facts) is independent from the inference engine (rules). We can plug in a completely different crime scenario without changing any rules. This is how real expert systems work.

### Q: "What is meta-programming?"
**A:** It's when a program reasons about its own structure. In `applicable_rules/1`, the system checks which of its own predicates succeed for a given person — the code is inspecting code. Prolog makes this natural because programs and data have the same structure (terms).

### Q: "How is the scoring reliable?"
**A:** We use **weighted evidence scoring** based on forensic reliability — DNA (30 pts) is weighted higher than fiber (10 pts) because it's more conclusive. The weights are configurable and the algorithm is validated by 37 automated tests.

### Q: "What happens if we add new evidence?"
**A:** Just add a new fact to `scenario.pl` (e.g., `evidence(dna, victoria, blood_on_door).`), and the entire scoring, conflict detection, and suspect ranking updates automatically. No rule changes needed.

### Q: "What is `once/1`?"
**A:** `once/1` ensures a goal succeeds at most once. Without it, `suspect(robert)` could return multiple times (once for each matching motive or evidence). `once/1` commits to the first successful proof.

### Q: "What is `findall/3`?"
**A:** `findall(Template, Goal, List)` collects all solutions of Goal into a List. We use it to gather all evidence weights and then sum them for the total score.

---

## 9. Future Enhancements (If Sir Asks "What's Next?")

1. **Web Dashboard** — React-based UI to visualize the crime scene and suspect network
2. **Fuzzy Logic** — Handle uncertain evidence ("witness is 50% sure")
3. **Temporal Reasoning** — Track suspect movements across an entire timeline, not just one moment
4. **Multi-Case Support** — Load different scenario files for different crimes
5. **Natural Language Interface** — Ask questions in English instead of Prolog queries
