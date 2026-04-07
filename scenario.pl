%% ============================================================================
%%  scenario.pl — Knowledge Base for the "Midnight Manor Mystery"
%%  Crime Investigation Expert System (C.I.E.S)
%% ============================================================================
%%  This file contains ONLY ground-truth facts: people, locations, motives,
%%  evidence, alibis, and witness statements. NO rules live here.
%% ============================================================================

:- module(scenario, [
    person/1,
    location/1,
    crime/3,
    motive/2,
    evidence/3,
    alibi/3,
    witness/4,
    seen_at/3,
    relationship/3
]).

%% ---------- People ----------------------------------------------------------
person(robert).
person(victoria).
person(james).
person(elena).
person(maxwell).

%% ---------- Locations -------------------------------------------------------
location(library).
location(garden).
location(kitchen).
location(study).
location(bedroom).
location(hallway).
location(garage).

%% ---------- The Crime -------------------------------------------------------
%%  crime(Item, Location, Time).
crime(diamond, library, '22:00').

%% ---------- Relationships ---------------------------------------------------
%%  relationship(Person, Relation, RelatedTo).
relationship(robert, nephew, maxwell).
relationship(victoria, wife, maxwell).
relationship(james, butler, maxwell).
relationship(elena, maid, maxwell).

%% ---------- Motives ---------------------------------------------------------
%%  motive(Person, Reason).
motive(robert, gambling_debts).
motive(robert, inheritance_greed).
motive(victoria, insurance_payout).
motive(james, blackmail_by_outsider).
motive(elena, none).

%% ---------- Physical & Forensic Evidence ------------------------------------
%%  evidence(Type, Person, Detail).
%%  Types: fingerprint, dna, footprint, digital, fiber, tool_mark
evidence(fingerprint, robert, safe_handle).
evidence(footprint,   robert, library_carpet).
evidence(fiber,       victoria, curtain_thread).
evidence(dna,         james, glass_fragment).
evidence(digital,     robert, phone_near_library_at_2155).
evidence(tool_mark,   unknown, forced_window_latch).

%% ---------- Alibis (self-reported) ------------------------------------------
%%  alibi(Person, Location, Time).
alibi(robert,   bedroom,  '22:00').
alibi(victoria, garden,   '22:00').
alibi(james,    kitchen,  '22:00').
alibi(elena,    bedroom,  '22:00').

%% ---------- Witness Statements ----------------------------------------------
%%  witness(Witness, SawPerson, AtLocation, AtTime).
witness(elena,    robert,   library,  '22:00').
witness(elena,    victoria, hallway,  '21:55').
witness(james,    robert,   hallway,  '21:50').
witness(victoria, james,    kitchen,  '22:00').

%% ---------- Confirmed Sightings (from CCTV / multiple witnesses) -----------
%%  seen_at(Person, Location, Time).
seen_at(robert, hallway, '21:50').
seen_at(robert, library, '22:00').
seen_at(victoria, hallway, '21:55').
seen_at(james, kitchen, '22:00').
