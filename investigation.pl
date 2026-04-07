%% ============================================================================
%%  investigation.pl — Inference Engine for C.I.E.S
%%  Crime Investigation Expert System
%% ============================================================================
%%  This file contains ALL logical rules: suspect identification, suspicion
%%  scoring, conflict detection, explanation engine, and meta-programming.
%% ============================================================================

:- use_module(scenario).

%% ============================================================================
%%  1. SUSPECT IDENTIFICATION
%% ============================================================================

%% A person is a suspect if they have a motive OR physical evidence against them.
suspect(Person) :-
    person(Person),
    once((
        (motive(Person, Motive), Motive \= none)
    ;   evidence(_, Person, _)
    )).

%% ---------- Suspect with motive --------------------------------------------
has_motive(Person) :-
    person(Person),
    motive(Person, Motive),
    Motive \= none.

%% ---------- Suspect with physical evidence ----------------------------------
has_evidence(Person) :-
    person(Person),
    evidence(_, Person, _).

%% ---------- Suspect present at crime scene ----------------------------------
at_crime_scene(Person) :-
    crime(_, Location, Time),
    seen_at(Person, Location, Time).

%% ============================================================================
%%  2. CONFLICT DETECTION — "Impossible Alibis"
%% ============================================================================

%% A conflict exists when a person claims to be at one location but was
%% seen (by a witness or CCTV) at a DIFFERENT location at the same time.
conflict(Person, Reason) :-
    alibi(Person, ClaimedLocation, Time),
    seen_at(Person, ActualLocation, Time),
    ClaimedLocation \= ActualLocation,
    format(atom(Reason),
        'CONFLICT: ~w claimed to be at ~w at ~w, but was seen at ~w',
        [Person, ClaimedLocation, Time, ActualLocation]).

%% Conflict via witness testimony
conflict(Person, Reason) :-
    alibi(Person, ClaimedLocation, Time),
    witness(Witness, Person, WitnessLocation, Time),
    ClaimedLocation \= WitnessLocation,
    format(atom(Reason),
        'WITNESS CONFLICT: ~w claimed ~w at ~w, but ~w saw them at ~w',
        [Person, ClaimedLocation, Time, Witness, WitnessLocation]).

%% ---------- Check if a person is lying --------------------------------------
is_lying(Person) :-
    conflict(Person, _).

%% ============================================================================
%%  3. SUSPICION SCORING SYSTEM
%% ============================================================================
%%
%%  Evidence Weights:
%%    fingerprint   = 25 points
%%    dna           = 30 points
%%    footprint     = 15 points
%%    digital       = 20 points
%%    fiber         = 10 points
%%    tool_mark     = 20 points
%%    motive        = 15 points per motive
%%    at_scene      = 20 points
%%    alibi_conflict= 25 points per conflict
%%    witness_seen  = 10 points per sighting
%% ============================================================================

evidence_weight(fingerprint, 25).
evidence_weight(dna, 30).
evidence_weight(footprint, 15).
evidence_weight(digital, 20).
evidence_weight(fiber, 10).
evidence_weight(tool_mark, 20).

%% Calculate total evidence score for a person
evidence_score(Person, Total) :-
    findall(W, (
        evidence(Type, Person, _),
        evidence_weight(Type, W)
    ), Weights),
    sum_list(Weights, Total).

%% Calculate motive score (15 per motive)
motive_score(Person, Total) :-
    findall(15, (
        motive(Person, M), M \= none
    ), Scores),
    sum_list(Scores, Total).

%% Calculate scene presence score
scene_score(Person, Score) :-
    (   at_crime_scene(Person)
    ->  Score = 20
    ;   Score = 0
    ).

%% Calculate alibi conflict score (25 per conflict)
conflict_score(Person, Total) :-
    findall(25, conflict(Person, _), Scores),
    sum_list(Scores, Total).

%% Calculate witness sighting score (10 per sighting at crime scene)
witness_score(Person, Total) :-
    crime(_, CrimeLocation, CrimeTime),
    findall(10, (
        witness(_, Person, CrimeLocation, CrimeTime)
    ), Scores),
    sum_list(Scores, Total).

%% ---------- TOTAL SUSPICION SCORE -------------------------------------------
suspicion_score(Person, Score) :-
    person(Person),
    evidence_score(Person, E),
    motive_score(Person, M),
    scene_score(Person, S),
    conflict_score(Person, C),
    witness_score(Person, W),
    Score is E + M + S + C + W.

%% ---------- Suspicion Level Classification ----------------------------------
suspicion_level(Person, 'CRITICAL - Prime Suspect') :-
    suspicion_score(Person, S), S >= 80.
suspicion_level(Person, 'HIGH - Major Suspect') :-
    suspicion_score(Person, S), S >= 50, S < 80.
suspicion_level(Person, 'MEDIUM - Person of Interest') :-
    suspicion_score(Person, S), S >= 25, S < 50.
suspicion_level(Person, 'LOW - Minimal Suspicion') :-
    suspicion_score(Person, S), S > 0, S < 25.
suspicion_level(Person, 'CLEAR - No Suspicion') :-
    suspicion_score(Person, S), S =:= 0.

%% ============================================================================
%%  4. EXPLANATION ENGINE — why/1
%% ============================================================================

why(Person) :-
    person(Person),
    format('~n========================================================~n'),
    format('  EVIDENCE CHAIN REPORT: ~w~n', [Person]),
    format('========================================================~n~n'),

    %% --- Motive Analysis ---
    format('--- MOTIVE ANALYSIS ---~n'),
    (   has_motive(Person)
    ->  forall(
            (motive(Person, M), M \= none),
            format('  [!] Motive detected: ~w~n', [M])
        )
    ;   format('  [OK] No known motive.~n')
    ),
    nl,

    %% --- Physical Evidence ---
    format('--- PHYSICAL EVIDENCE ---~n'),
    (   has_evidence(Person)
    ->  forall(
            evidence(Type, Person, Detail),
            format('  [!] ~w found: ~w~n', [Type, Detail])
        )
    ;   format('  [OK] No physical evidence found.~n')
    ),
    nl,

    %% --- Crime Scene Presence ---
    format('--- CRIME SCENE PRESENCE ---~n'),
    (   at_crime_scene(Person)
    ->  crime(_, Loc, Time),
        format('  [!] Confirmed at ~w at ~w (crime scene/time).~n', [Loc, Time])
    ;   format('  [OK] Not confirmed at crime scene during the crime.~n')
    ),
    nl,

    %% --- Alibi Conflicts ---
    format('--- ALIBI INTEGRITY CHECK ---~n'),
    (   is_lying(Person)
    ->  forall(
            conflict(Person, Reason),
            format('  [!!] ~w~n', [Reason])
        )
    ;   format('  [OK] Alibi is consistent with all evidence.~n')
    ),
    nl,

    %% --- Witness Statements ---
    format('--- WITNESS STATEMENTS ---~n'),
    (   witness(_, Person, _, _)
    ->  forall(
            witness(W, Person, WLoc, WTime),
            format('  [i] ~w saw ~w at ~w at ~w~n', [W, Person, WLoc, WTime])
        )
    ;   format('  [OK] No witness statements involving ~w.~n', [Person])
    ),
    nl,

    %% --- Final Score ---
    suspicion_score(Person, Score),
    suspicion_level(Person, Level),
    format('--- VERDICT ---~n'),
    format('  Suspicion Score : ~w / 100+~n', [Score]),
    format('  Threat Level    : ~w~n', [Level]),
    format('========================================================~n~n').

%% ============================================================================
%%  5. META-PROGRAMMING — Reasoning About Reasoning
%% ============================================================================

%% List all rules that apply to a given person
applicable_rules(Person) :-
    person(Person),
    format('~nMeta-Analysis: Rules applicable to ~w~n', [Person]),
    format('------------------------------------------------~n'),
    (   has_motive(Person)
    ->  format('  [ACTIVE] has_motive/1~n')
    ;   format('  [-----] has_motive/1~n')
    ),
    (   has_evidence(Person)
    ->  format('  [ACTIVE] has_evidence/1~n')
    ;   format('  [-----] has_evidence/1~n')
    ),
    (   at_crime_scene(Person)
    ->  format('  [ACTIVE] at_crime_scene/1~n')
    ;   format('  [-----] at_crime_scene/1~n')
    ),
    (   is_lying(Person)
    ->  format('  [ACTIVE] is_lying/1 (alibi conflict detected)~n')
    ;   format('  [-----] is_lying/1~n')
    ),
    (   suspect(Person)
    ->  format('  [ACTIVE] suspect/1~n')
    ;   format('  [-----] suspect/1~n')
    ),
    format('------------------------------------------------~n~n').

%% Inspect what evidence types exist in the knowledge base
inspect_evidence_types :-
    format('~nMeta-Inspection: All evidence types in knowledge base~n'),
    format('----------------------------------------------------~n'),
    findall(Type, evidence(Type, _, _), AllTypes),
    sort(AllTypes, UniqueTypes),
    forall(
        member(T, UniqueTypes),
        (   evidence_weight(T, W),
            aggregate_all(count, evidence(T, _, _), Count),
            format('  ~w  (weight: ~w pts, instances: ~w)~n', [T, W, Count])
        )
    ),
    format('----------------------------------------------------~n~n').

%% ============================================================================
%%  6. MAIN INVESTIGATION ENTRY POINT
%% ============================================================================

investigate :-
    format('~n'),
    format('  ╔══════════════════════════════════════════════════════╗~n'),
    format('  ║   C.I.E.S — Crime Investigation Expert System       ║~n'),
    format('  ║   Case: The Midnight Manor Mystery                  ║~n'),
    format('  ╚══════════════════════════════════════════════════════╝~n'),
    format('~n'),

    %% --- Crime Summary ---
    crime(Item, Location, Time),
    format('  CRIME: ~w stolen from the ~w at ~w~n~n', [Item, Location, Time]),

    %% --- Identify Suspects ---
    format('  IDENTIFIED SUSPECTS:~n'),
    format('  ─────────────────────────────────────────────────~n'),
    findall(Person, suspect(Person), SuspectsBag),
    sort(SuspectsBag, Suspects),
    forall(
        member(S, Suspects),
        (   suspicion_score(S, Score),
            suspicion_level(S, Level),
            format('    ▸ ~w  |  Score: ~w  |  ~w~n', [S, Score, Level])
        )
    ),
    format('  ─────────────────────────────────────────────────~n~n'),

    %% --- Alibi Conflicts ---
    format('  ALIBI CONFLICTS DETECTED:~n'),
    format('  ─────────────────────────────────────────────────~n'),
    (   conflict(_, _)
    ->  findall(P-R, conflict(P, R), Conflicts),
        sort(Conflicts, UniqueConflicts),
        forall(
            member(_-Reason, UniqueConflicts),
            format('    ⚠  ~w~n', [Reason])
        )
    ;   format('    ✓  No conflicts detected.~n')
    ),
    format('  ─────────────────────────────────────────────────~n~n'),

    %% --- Recommendation ---
    format('  RECOMMENDATION:~n'),
    format('  ─────────────────────────────────────────────────~n'),
    (   find_prime_suspect(Prime, TopScore)
    ->  format('    ★  Interrogate ~w first (Score: ~w)~n', [Prime, TopScore]),
        format('    ★  Cross-reference ~w alibi with forensics~n', [Prime])
    ;   format('    ○  Insufficient evidence to recommend a prime suspect.~n')
    ),
    format('  ─────────────────────────────────────────────────~n~n'),

    %% --- Available Commands ---
    format('  AVAILABLE COMMANDS:~n'),
    format('    ?- why(robert).              %% Full evidence chain~n'),
    format('    ?- conflict(robert, Reason). %% Check alibi conflicts~n'),
    format('    ?- suspicion_score(robert, S).%% Get suspicion score~n'),
    format('    ?- applicable_rules(robert). %% Meta-analysis~n'),
    format('    ?- inspect_evidence_types.   %% Evidence overview~n'),
    format('    ?- rank_suspects.            %% Ranked suspect list~n'),
    format('    ?- full_report.              %% Complete case report~n'),
    format('~n').

%% ---------- Find prime suspect (highest score) ------------------------------
find_prime_suspect(Prime, TopScore) :-
    findall(Person, suspect(Person), SBag),
    sort(SBag, Unique),
    findall(Score-P, (
        member(P, Unique),
        suspicion_score(P, Score)
    ), Pairs),
    Pairs \= [],
    sort(0, @>=, Pairs, [TopScore-Prime|_]).

%% ---------- Rank all suspects by score --------------------------------------
rank_suspects :-
    format('~n  SUSPECT RANKING (Descending):~n'),
    format('  ─────────────────────────────────────────────────~n'),
    findall(Person, suspect(Person), SBag),
    sort(SBag, Unique),
    findall(Score-P, (
        member(P, Unique),
        suspicion_score(P, Score)
    ), Pairs),
    sort(0, @>=, Pairs, Sorted),
    rank_print(Sorted, 1),
    format('  ─────────────────────────────────────────────────~n~n').

rank_print([], _).
rank_print([Score-Person|Rest], Rank) :-
    suspicion_level(Person, Level),
    format('    #~w  ~w — Score: ~w — ~w~n', [Rank, Person, Score, Level]),
    NextRank is Rank + 1,
    rank_print(Rest, NextRank).

%% ---------- Full Case Report ------------------------------------------------
full_report :-
    investigate,
    format('~n══════════════════════════════════════════════════════~n'),
    format('           DETAILED INDIVIDUAL REPORTS~n'),
    format('══════════════════════════════════════════════════════~n'),
    findall(P, suspect(P), SBag),
    sort(SBag, Suspects),
    forall(member(S, Suspects), why(S)),
    format('~n══════════════════════════════════════════════════════~n'),
    format('           META-PROGRAMMING ANALYSIS~n'),
    format('══════════════════════════════════════════════════════~n'),
    inspect_evidence_types,
    forall(member(S, Suspects), applicable_rules(S)),
    format('═══════════════ END OF REPORT ═══════════════════════~n~n').
