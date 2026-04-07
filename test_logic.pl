%% ============================================================================
%%  test_logic.pl — Diagnostic Layer / Automated Unit Tests for C.I.E.S
%%  Crime Investigation Expert System
%% ============================================================================
%%  Run all tests with:  ?- run_tests.
%% ============================================================================

:- use_module(scenario).
:- consult(investigation).

%% ============================================================================
%%  TEST FRAMEWORK
%% ============================================================================

:- dynamic test_passed/1, test_failed/2.

%% Run a single test case
run_test(Name, Goal) :-
    (   catch(Goal, Error, (
            assertz(test_failed(Name, Error)),
            fail
        ))
    ->  assertz(test_passed(Name)),
        format('  ✓  PASS: ~w~n', [Name])
    ;   (   \+ test_failed(Name, _)
        ->  assertz(test_failed(Name, 'Assertion failed')),
            format('  ✗  FAIL: ~w~n', [Name])
        ;   test_failed(Name, Err),
            format('  ✗  FAIL: ~w — ~w~n', [Name, Err])
        )
    ).

%% ============================================================================
%%  TEST SUITE
%% ============================================================================

run_tests :-
    %% Clean previous results
    retractall(test_passed(_)),
    retractall(test_failed(_, _)),

    format('~n══════════════════════════════════════════════════════~n'),
    format('  C.I.E.S — AUTOMATED TEST SUITE~n'),
    format('══════════════════════════════════════════════════════~n~n'),

    %% ---- Knowledge Base Integrity Tests ----
    format('--- Knowledge Base Integrity ---~n'),
    run_test('Crime exists in knowledge base',
        crime(diamond, library, '22:00')),
    run_test('Robert is a registered person',
        person(robert)),
    run_test('Victoria is a registered person',
        person(victoria)),
    run_test('Library is a known location',
        location(library)),
    run_test('Robert has gambling debts motive',
        motive(robert, gambling_debts)),
    run_test('Elena has no motive',
        motive(elena, none)),
    nl,

    %% ---- Evidence Tests ----
    format('--- Evidence System ---~n'),
    run_test('Robert fingerprint on safe handle',
        evidence(fingerprint, robert, safe_handle)),
    run_test('Robert footprint on library carpet',
        evidence(footprint, robert, library_carpet)),
    run_test('Victoria fiber on curtain',
        evidence(fiber, victoria, curtain_thread)),
    run_test('James DNA on glass',
        evidence(dna, james, glass_fragment)),
    run_test('Robert digital evidence (phone)',
        evidence(digital, robert, phone_near_library_at_2155)),
    nl,

    %% ---- Suspect Identification Tests ----
    format('--- Suspect Identification ---~n'),
    run_test('Robert is identified as suspect',
        suspect(robert)),
    run_test('Victoria is identified as suspect',
        suspect(victoria)),
    run_test('James is identified as suspect',
        suspect(james)),
    run_test('Elena is NOT a suspect',
        \+ suspect(elena)),
    nl,

    %% ---- Motive Tests ----
    format('--- Motive Detection ---~n'),
    run_test('Robert has motive',
        has_motive(robert)),
    run_test('Victoria has motive',
        has_motive(victoria)),
    run_test('James has motive',
        has_motive(james)),
    run_test('Elena does NOT have motive',
        \+ has_motive(elena)),
    nl,

    %% ---- Crime Scene Presence Tests ----
    format('--- Crime Scene Presence ---~n'),
    run_test('Robert was at crime scene',
        at_crime_scene(robert)),
    run_test('Victoria was NOT at crime scene',
        \+ at_crime_scene(victoria)),
    run_test('James was NOT at crime scene',
        \+ at_crime_scene(james)),
    nl,

    %% ---- Conflict Detection Tests ----
    format('--- Alibi Conflict Detection ---~n'),
    run_test('Robert has alibi conflict',
        conflict(robert, _)),
    run_test('Robert is flagged as lying',
        is_lying(robert)),
    run_test('James is NOT lying',
        \+ is_lying(james)),
    run_test('Elena is NOT lying',
        \+ is_lying(elena)),
    nl,

    %% ---- Suspicion Scoring Tests ----
    format('--- Suspicion Scoring ---~n'),
    run_test('Robert score is above 80 (critical)',
        (suspicion_score(robert, S1), S1 >= 80)),
    run_test('Victoria score is below Robert',
        (suspicion_score(robert, SR), suspicion_score(victoria, SV), SR > SV)),
    run_test('Elena score is zero',
        (suspicion_score(elena, SE), SE =:= 0)),
    run_test('Robert is CRITICAL level',
        suspicion_level(robert, 'CRITICAL - Prime Suspect')),
    nl,

    %% ---- Evidence Weight Tests ----
    format('--- Evidence Weight System ---~n'),
    run_test('Fingerprint weight is 25',
        evidence_weight(fingerprint, 25)),
    run_test('DNA weight is 30',
        evidence_weight(dna, 30)),
    run_test('Footprint weight is 15',
        evidence_weight(footprint, 15)),
    run_test('Digital weight is 20',
        evidence_weight(digital, 20)),
    run_test('Fiber weight is 10',
        evidence_weight(fiber, 10)),
    nl,

    %% ---- Meta-Programming Tests ----
    format('--- Meta-Programming ---~n'),
    run_test('applicable_rules runs for robert',
        applicable_rules(robert)),
    run_test('inspect_evidence_types runs',
        inspect_evidence_types),
    nl,

    %% ---- Summary ----
    aggregate_all(count, test_passed(_), PassCount),
    aggregate_all(count, test_failed(_, _), FailCount),
    Total is PassCount + FailCount,
    format('══════════════════════════════════════════════════════~n'),
    format('  RESULTS: ~w / ~w tests passed~n', [PassCount, Total]),
    (   FailCount =:= 0
    ->  format('  STATUS:  ★ ALL TESTS PASSED ★~n')
    ;   format('  STATUS:  ⚠ ~w TEST(S) FAILED~n', [FailCount]),
        format('~n  Failed tests:~n'),
        forall(
            test_failed(Name, Reason),
            format('    ✗ ~w : ~w~n', [Name, Reason])
        )
    ),
    format('══════════════════════════════════════════════════════~n~n').
