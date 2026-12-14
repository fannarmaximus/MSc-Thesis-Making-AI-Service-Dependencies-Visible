#!/usr/bin/env python3
"""
verify_aide_logic.py — Exhaustive logic verification of the AIDE intervention engine.

This is the AIDE's check of internal consistency in design and development, not an evaluation
episode (Hevner et al., 2004, "Simulation — execute artifact with artificial data").
Because every AIDE input is discrete and bounded, the entire decision space is
finite (~192,000 profiles) and is enumerated EXHAUSTIVELY — this is model-checking,
not sampling.

It encodes the AIDE v1.0 intervention decision logic exactly as specified in
the AIDE v1.0 specification, the version the R1 experts rated (Step 1 VUCA Meter; Step 2 RDT
Dependency Index + Hold-up flag; Step 4 project matrix; Intervention Decision Logic
cascade) and checks seven properties:

  P1  Exactly-one-output      every profile yields exactly one intervention tier
  P2  No rule disagreement    danger-quadrant placement is never paired with a
                              Standard-Adoption intervention (matrix vs cascade)
  P3  Monotonicity            raising any dependency/turbulence input never lowers
                              the intervention tier
  P4  Reachability            every intervention tier is produced by some profile
  P5  Boundary sensitivity    no single unit input increment jumps >1 tier
                              (knife-edge report; advisory)
  P7  Avoid-cell agreement    no matrix cell prescribing avoidance is paired with an
                              intervention below Architectural Redesign (advisory --
                              the one predicate here that CAN fail, and does)
  P6  Worked-example          each appendix scenario's stated output equals the
      conformance             engine's computed output  <-- catches Scenario C

Run modes:
  (default)               AIDE v1.0: BANI is ADVISORY, not a trigger
  --legacy-bani-binding   reproduces an earlier draft rule: BANI >=2
                          modes is a BINDING Architectural-Redesign trigger. Used to
                          demonstrate the checker flags the known Scenario C defect.

Usage:
  python3 verify_aide_logic.py
  python3 verify_aide_logic.py --legacy-bani-binding
  python3 verify_aide_logic.py --v2            # AIDE v2.0 (the version R2 evaluated)
  python3 verify_aide_logic.py --saturation    # the v2.0 counts behind the thesis's 95% figure
"""

import sys
import itertools

# ---- Intervention tiers (ordered) -------------------------------------------
STANDARD, HRI, AR, VETO = 0, 1, 2, 3
TIER_NAME = {STANDARD: "Standard Adoption", HRI: "High-Resilience Implementation",
             AR: "Architectural Redesign", VETO: "Veto"}

# ---- Input domains (instrument_specification.tex Steps 1-2) ------------------
VUCA_LEVELS = range(0, 4)      # V,U,C,A each 0-3
RDT_LEVELS = range(1, 6)       # RI,PD,RC each 1-5
CP_LEVELS = range(0, 3)        # CP 0-2
GAP_LEVELS = (False, True)     # infrastructure-service gap present


def vuca_total(p):
    return p["V"] + p["U"] + p["C"] + p["A"]


def dependency_index(p):
    return p["RI"] + p["PD"] + p["RC"] - p["CP"]   # spec: DI = RI + PD + RC - CP


def holdup_flag(p):
    # spec line ~224: Hold-up Exposure Flag iff RC>=4 AND PD>=3
    return p["RC"] >= 4 and p["PD"] >= 3


def bani_modes(p):
    # spec Table 16 (BANI Failure-Mode Prediction Rules)
    return sum([
        p["V"] >= 2 and p["RC"] >= 4,   # Brittleness
        p["U"] >= 2 and p["PD"] >= 3,   # Anxiety
        p["C"] >= 2 and p["RC"] >= 3,   # Nonlinearity
        p["A"] >= 2 and p["U"] >= 2,    # Incomprehensibility
    ])


def in_danger_quadrant(p):
    # spec line ~518/526: RI High (4-5) AND max(PD,RC) High (4-5), on RAW scores
    return p["RI"] >= 4 and max(p["PD"], p["RC"]) >= 4


def intervention(p, bani_binding=False, holdup=True, inert_triggers=True):
    """Ordered cascade Veto -> Architectural Redesign -> High-Resilience -> Standard
    (instrument_specification.tex 'Intervention Decision Logic'), then the Hold-up
    one-level escalation (spec line ~224). Standard Adoption is the default."""
    vt = vuca_total(p)
    di = dependency_index(p)
    m2 = max(p["PD"], p["RC"])          # project-matrix Axis 2 (magnitude of provider power)
    # The severe-tier VUCA floors take the LOWER of the two determinants, so both
    # must be present. Pfeffer & Salancik define dependence conjunctively, and
    # max() let concentration alone veto a self-hosted capability whose provider
    # holds no discretion at all -- prescribing, as its remedy, the state it was
    # already in. The matrix keeps max(): it asks how much provider power there
    # is, while this asks whether the conjunction holds. Different questions.
    pw = min(p["PD"], p["RC"])
    ri = p["RI"]

    # Veto; the programme-tier "mandatory barbell, no path" clause
    # is not enumerable here (programme tier not modelled) and is omitted.
    # The per-capability VUCA-Critical path carries a provider-power floor
    # (min(PD, RC) >= 4: BOTH determinants, not the higher of the two). Environmental intensity
    # alone is not dependence: Pfeffer & Salancik (1978) define it conjunctively,
    # and without the floor the cascade vetoes a self-hosted capability with tested
    # alternatives, whose prescribed remedy is the state it is already in. The
    # institution-wide crisis halt is unaffected -- it is not a per-capability tier.
    # inert_triggers=False drops the two triggers that never decide an output once CP is gone
    # (v2.0, 9 Nov 2026): DI = 15 implies RI = 5 and PD = 5, and RI >= 3 with max(PD, RC) >= 3
    # implies DI >= 7, where the index-band trigger or a higher one fires first.
    if (vt == 12 and pw >= 4) or (inert_triggers and di == 15) or (ri == 5 and p["PD"] == 5):
        base = VETO
    # Architectural Redesign. BANI is NOT a binding trigger in v1.0;
    # the legacy flag restores the earlier binding BANI rule.
    # The VUCA-High path carries the provider-power floor the High-Resilience
    # tier already uses, but on min(PD, RC) >= 3, so a high-intensity environment may
    # escalate below the danger quadrant's own >= 4 but not at zero provider power.
    elif ((vt >= 9 and pw >= 3)
          or (di >= 10 and ri >= 3)
          or (ri >= 4 and m2 >= 4)
          or (p["gap"] and ri >= 4)
          or (bani_binding and bani_modes(p) >= 2)):
        base = AR
    # High-Resilience Implementation
    # >= 5 rather than 5-8, so a VUCA-High or -Critical profile held back by
    # the provider-power floor above still retains the intensity floor below it.
    elif (vt >= 5
          or (7 <= di <= 9 and ri >= 3)
          or (inert_triggers and ri >= 3 and m2 >= 3)
          or (ri <= 3 and m2 >= 4)
          or (p["gap"] and ri >= 3)):
        base = HRI
    else:
        base = STANDARD                  # default clause

    # Hold-up escalation: one level, capped at AR; Veto unaffected
    if holdup and holdup_flag(p) and base in (STANDARD, HRI):
        base = min(base + 1, AR)

    # Criticality cap (option C): the severe, largely irreversible interventions
    # (Architectural Redesign, Veto) are reserved for RI >= 3; a low-criticality
    # capability (RI <= 2) is capped at High-Resilience. Conjunctive-RDT boundary
    # (importance necessary for dependence) on the severe tiers, with a reversible
    # hedge retained (TCE proportionality / real-options reversibility / Taleb).
    if p["RI"] <= 2 and base > HRI:
        base = HRI
    return base


def all_profiles():
    for V, U, C, A in itertools.product(VUCA_LEVELS, repeat=4):
        for RI, PD, RC in itertools.product(RDT_LEVELS, repeat=3):
            for CP in CP_LEVELS:
                for gap in GAP_LEVELS:
                    yield {"V": V, "U": U, "C": C, "A": A,
                           "RI": RI, "PD": PD, "RC": RC, "CP": CP, "gap": gap}


# ---- AIDE v2.0 (the specification in Appendix A of the thesis) ----------------------------------
# v1.0 above stays exactly as it was: it reproduces the version the R1 experts rated.
# v2.0 differs in two places only:
# the Countervailing Power modifier is removed from the Dependency Index, and a pre-contract assessment at A = 3 holds the decision until the
# classification is resolved, which adds an assessment-stage input. Every other rule is
# v1.0's, so v2 delegates to the v1 cascade with CP = 0 rather than keeping a second copy of it.
HOLD = 4
TIER_NAME[HOLD] = "Hold — classification unresolved (pre-contract)"
STAGES = ("pre-contract", "running")
TIER_BY_NAME = {name: tier for tier, name in TIER_NAME.items()}
TIER_BY_NAME["Hold"] = HOLD


def dependency_index_v2(p):
    return p["RI"] + p["PD"] + p["RC"]          # v2.0: DI = RI + PD + RC


def intervention_v2(p):
    """v2.0 cascade: a pre-contract assessment at A = 3 returns HOLD; otherwise the v1.0
    cascade with the Dependency Index computed without CP."""
    if p["stage"] == "pre-contract" and p["A"] == 3:
        return HOLD
    q = {k: v for k, v in p.items() if k != "stage"}
    q["CP"] = 0                                   # DI = RI + PD + RC - 0
    # The hold-up escalation is not part of v2.0 as the thesis presents it (8 Nov 2026): with CP gone
    # it changed no output in any of the 128,000 profiles (checked below in check_v2_holdup_inert),
    # so the flag is recorded but does not move the intervention.
    # The Veto trigger DI = 15 and the High-Resilience trigger RI >= 3 AND max(PD, RC) >= 3 are not part of
    # v2.0 either (9 Nov 2026): neither decides any output (check_v2_inert_triggers).
    return intervention(q, holdup=False, inert_triggers=False)


def check_v2_inert_triggers():
    """The v2.0 outputs with and without the two inert triggers are identical (the reason they were removed)."""
    changed = 0
    for p in all_profiles_v2():
        if p["stage"] == "pre-contract" and p["A"] == 3:
            continue
        q = {k: v for k, v in p.items() if k != "stage"}; q["CP"] = 0
        changed += intervention(q, holdup=False, inert_triggers=True) != intervention(q, holdup=False, inert_triggers=False)
    return changed


def check_v2_holdup_inert():
    """The v2.0 outputs with and without the hold-up escalation are identical (the reason it was removed)."""
    changed = 0
    for p in all_profiles_v2():
        if p["stage"] == "pre-contract" and p["A"] == 3:
            continue
        q = {k: v for k, v in p.items() if k != "stage"}; q["CP"] = 0
        changed += intervention(q, holdup=True) != intervention(q, holdup=False)
    return changed


def all_profiles_v2():
    for V, U, C, A in itertools.product(VUCA_LEVELS, repeat=4):
        for RI, PD, RC in itertools.product(RDT_LEVELS, repeat=3):
            for gap in GAP_LEVELS:
                for stage in STAGES:
                    yield {"V": V, "U": U, "C": C, "A": A, "RI": RI, "PD": PD, "RC": RC,
                           "gap": gap, "stage": stage}


# ---- Worked examples (the v1.0 scenarios' anticipated outputs) ------------------
SCENARIOS = {
    "A — AML narrative analysis": (
        {"V": 2, "U": 2, "C": 2, "A": 2, "RI": 5, "PD": 4, "RC": 4, "CP": 0, "gap": True},
        AR),
    "B — customer-service chatbot": (
        {"V": 1, "U": 1, "C": 1, "A": 1, "RI": 2, "PD": 3, "RC": 2, "CP": 0, "gap": True},
        STANDARD),
    "C — AI-assisted credit decision (borderline)": (
        {"V": 1, "U": 2, "C": 2, "A": 2, "RI": 3, "PD": 3, "RC": 3, "CP": 0, "gap": True},
        HRI),
    "D — real-time payment-fraud / sanctions screening (sole-source)": (
        {"V": 2, "U": 2, "C": 2, "A": 1, "RI": 5, "PD": 5, "RC": 5, "CP": 0, "gap": True},
        VETO),
}


# The project-tier matrix prescriptions, keyed (Axis 1 band, Axis 2 band). These
# are the spec's own cell texts, checked against the specification, so an
# invented label here cannot let P7 pass vacuously.
PROJECT_MATRIX = {
    ("High", "Low"): "Build in-house or fine-tune open-weight",
    ("High", "Moderate"): "Fine-tune open-weight; hedge with secondary provider",
    ("High", "High"): "Avoid or impose hard contractual mitigation (danger quadrant)",
    ("Moderate", "Low"): "API dependency with monitoring",
    ("Moderate", "Moderate"): "Selective fine-tune or multi-provider",
    ("Moderate", "High"): "Proceed with caution; multi-provider hedge required",
    ("Low", "Low"): "API dependency standard",
    ("Low", "Moderate"): "API dependency with standard due diligence",
    ("Low", "High"): "API dependency, hedged",
}


def matrix_cell(p):
    """The project-tier matrix cell a profile lands in (Axis 1 x Axis 2 bands)."""
    band = lambda v: "Low" if v <= 2 else ("Moderate" if v == 3 else "High")
    return band(p["RI"]), band(max(p["PD"], p["RC"]))


def avoid_cell_disagreements():
    """P7 (advisory): matrix cells prescribing avoidance, against the cascade.

    P2 asserts that no danger-quadrant placement yields Standard Adoption -- but
    `in_danger_quadrant` is the same predicate as the Architectural Redesign
    branch it is checked against, so P2 cannot fail on any correct transcription
    and discovers nothing. This one can fail, and does: the matrix's
    low-criticality x high-provider-power cell read "Avoid or defer" while the
    criticality cap deliberately held those same profiles at High-Resilience
    Implementation, and both outputs were shown on the study tool's result screen. The
    cell was reworded on 2026-08-29 to prescribe the bounded, reversible hedge
    the cap actually produces, which is what closed this. Kept and kept advisory:
    it is the only predicate here that has ever discriminated between the matrix
    and the cascade, and it is what would catch the two drifting apart again.
    """
    out = []
    for p in all_profiles():
        cell = PROJECT_MATRIX[matrix_cell(p)]
        if "avoid" in cell.lower() and intervention(p) < AR:
            out.append(p)
    return out


def check(bani_binding):
    profiles = list(all_profiles())
    results = {}

    # P1 exactly-one-output (the engine is total + deterministic by construction)
    p1 = all(intervention(p, bani_binding) in TIER_NAME for p in profiles)
    results["P1 exactly-one-output"] = (p1, "" if p1 else "some profile had no tier")

    # P2 no rule disagreement: danger quadrant never -> Standard Adoption
    p2_bad = [p for p in profiles
              if in_danger_quadrant(p) and intervention(p, bani_binding) == STANDARD]
    results["P2 no rule disagreement"] = (
        not p2_bad, "" if not p2_bad else f"{len(p2_bad)} danger-quadrant profiles -> Standard")

    # P3 monotonicity: raising any of V,U,C,A,RI,PD,RC never lowers the tier
    p3_bad = []
    for p in profiles:
        t = intervention(p, bani_binding)
        for k, hi in (("V", 3), ("U", 3), ("C", 3), ("A", 3),
                      ("RI", 5), ("PD", 5), ("RC", 5)):
            if p[k] < hi:
                q = dict(p); q[k] += 1
                if intervention(q, bani_binding) < t:
                    p3_bad.append((p, k))
    results["P3 monotonicity"] = (
        not p3_bad, "" if not p3_bad else f"{len(p3_bad)} non-monotone increments (e.g. {p3_bad[0]})")

    # P4 reachability: every tier produced by some profile
    produced = {intervention(p, bani_binding) for p in profiles}
    missing = [TIER_NAME[t] for t in (STANDARD, HRI, AR, VETO) if t not in produced]
    results["P4 reachability"] = (not missing, "" if not missing else f"unreachable: {missing}")

    # P5 boundary sensitivity (advisory): no single +1 increment jumps >1 tier
    jumps = []
    for p in profiles:
        t = intervention(p, bani_binding)
        for k, hi in (("V", 3), ("U", 3), ("C", 3), ("A", 3),
                      ("RI", 5), ("PD", 5), ("RC", 5)):
            if p[k] < hi:
                q = dict(p); q[k] += 1
                if intervention(q, bani_binding) - t >= 2:
                    jumps.append((p, k, t, intervention(q, bani_binding)))
    results["P5 boundary sensitivity (advisory)"] = (
        not jumps, "" if not jumps else f"{len(jumps)} single-increment >1-tier jumps")

    # P7 matrix-cascade agreement on avoidance (advisory): a predicate that can
    # actually fail, unlike P2, whose test is the AR branch restated.
    p7 = avoid_cell_disagreements()
    results["P7 avoid-cell agreement (advisory)"] = (
        not p7,
        "" if not p7 else (
            f"{len(p7)} profile(s) where the matrix cell prescribes avoidance and the "
            f"cascade returns below Architectural Redesign, e.g. {p7[0]} -> "
            f"{TIER_NAME[intervention(p7[0], bani_binding)]} -- the matrix and the "
            f"cascade have drifted apart again"))

    # P6 worked-example conformance: scenario claimed output == engine output
    p6_bad = []
    for name, (prof, claimed) in SCENARIOS.items():
        got = intervention(prof, bani_binding)
        if got != claimed:
            p6_bad.append((name, TIER_NAME[claimed], TIER_NAME[got]))
    results["P6 worked-example conformance"] = (
        not p6_bad,
        "" if not p6_bad else "; ".join(f"{n}: claims {c} but engine yields {g}" for n, c, g in p6_bad))

    return len(profiles), results


def check_v2():
    """The v2.0 properties: exhaustive over 128,000 profiles, Hold exactly at pre-contract A = 3,
    running profiles equal to v1.0 at CP = 0, DI range 3-15, and the criticality cap."""
    counts = {t: 0 for t in TIER_NAME}
    ok = {"exhaustive (one output per profile)": True, "Hold only at pre-contract A = 3": True,
          "running profiles equal v1.0 at CP = 0": True, "criticality cap (RI <= 2 never above HRI)": True}
    dis, n = set(), 0
    for p in all_profiles_v2():
        n += 1
        out = intervention_v2(p)
        if out not in counts:
            ok["exhaustive (one output per profile)"] = False
            continue
        counts[out] += 1
        dis.add(dependency_index_v2(p))
        if (out == HOLD) != (p["stage"] == "pre-contract" and p["A"] == 3):
            ok["Hold only at pre-contract A = 3"] = False
        if p["stage"] == "running":
            q = {k: v for k, v in p.items() if k != "stage"}
            q["CP"] = 0
            if out != intervention(q):
                ok["running profiles equal v1.0 at CP = 0"] = False
        if p["RI"] <= 2 and out not in (HOLD,) and out > HRI:
            ok["criticality cap (RI <= 2 never above HRI)"] = False
    ok["DI range 3-15"] = dis == set(range(3, 16))
    return n, counts, ok


def main_v2():
    n, counts, ok = check_v2()
    print("AIDE logic verification — mode: AIDE v2.0 (no CP; pre-contract Hold at A = 3)")
    print(f"Exhaustively enumerated {n:,} decision profiles.\n")
    for t, c in counts.items():
        print(f"  {TIER_NAME[t]}: {c:,}")
    print()
    for name, passed in ok.items():
        print(f"  [{'PASS' if passed else 'FAIL'}] {name}")
    print()
    # P6 for v2.0: the anticipated outputs of the v2.0 scenarios
    # (the answer key fixed before R2)
    print("Worked examples (v2.0 scenarios, engine outputs):")
    for letter, sc in sorted(SCENARIOS_V2.items()):
        got = intervention_v2(sc["profile"])
        claimed = TIER_BY_NAME.get(sc["intervention"])
        if got != claimed:
            ok["scenario " + letter + " matches the engine"] = False
        print(f"  {letter}: {TIER_NAME[got]}" + ("" if got == claimed else f"   <-- MISMATCH (scenario claims {sc['intervention']})"))
    print()
    print("RESULT:", "ALL PROPERTIES HOLD" if all(ok.values()) else "PROPERTY VIOLATION(S) FOUND")
    print(f"Outputs the hold-up escalation would change (of {n:,}): {check_v2_holdup_inert()}")
    print(f"Outputs the two removed triggers would change (of {n:,}): {check_v2_inert_triggers()}")
    return 0 if all(ok.values()) else 1


# Anticipated scores and outputs of the four v2.0 scenarios (the answer key fixed before R2)
SCENARIOS_V2 = {
    "A": {"profile": {"V": 2, "U": 2, "C": 2, "A": 2, "RI": 5, "PD": 4, "RC": 4, "gap": True, "stage": "running"}, "intervention": "Architectural Redesign"},
    "B": {"profile": {"V": 1, "U": 1, "C": 1, "A": 1, "RI": 2, "PD": 3, "RC": 2, "gap": True, "stage": "running"}, "intervention": "Standard Adoption"},
    "C": {"profile": {"V": 2, "U": 2, "C": 2, "A": 2, "RI": 3, "PD": 3, "RC": 3, "gap": True, "stage": "running"}, "intervention": "High-Resilience Implementation"},
    "D": {"profile": {"V": 2, "U": 2, "C": 2, "A": 1, "RI": 5, "PD": 5, "RC": 5, "gap": True, "stage": "running"}, "intervention": "Veto"},
}


def main_saturation():
    """The counts behind the thesis's saturation figure (Section 4.2.6): the intervention the v2.0
    rules return before a commitment, over the pre-contract profiles that return one (Ambiguity 0-2;
    Ambiguity 3 returns Hold), by criticality; then the profiles with criticality 4 or 5 and provider
    discretion 3 or more."""
    from collections import Counter
    order = [STANDARD, HRI, AR, VETO]
    by_ri, subset = Counter(), Counter()
    n = n_sub = 0
    for p in all_profiles_v2():
        if p["stage"] != "pre-contract":
            continue
        out = intervention_v2(p)
        if out == HOLD:
            continue
        n += 1
        by_ri[(p["RI"], out)] += 1
        if p["RI"] >= 4 and p["PD"] >= 3:
            n_sub += 1
            subset[out] += 1
    print("AIDE v2.0 saturation — pre-contract profiles that return an intervention")
    print(f"{n:,} profiles (Ambiguity 0-2; Ambiguity 3 returns Hold)\n")
    for ri in range(1, 6):
        row = ", ".join(f"{TIER_NAME[t]} {by_ri[(ri, t)]:,}" for t in order if by_ri[(ri, t)])
        print(f"  Criticality {ri}: {row}")
    print(f"\nCriticality 4 or 5 and provider discretion 3 or more: {n_sub:,} profiles")
    print("  " + ", ".join(f"{TIER_NAME[t]} {subset[t]:,} ({100 * subset[t] / n_sub:.0f}%)"
                           for t in order if subset[t]))
    share = 100 * (subset[AR] + subset[VETO]) / n_sub
    print(f"  Architectural Redesign or Veto: {share:.0f}%")
    prod, n_prod = Counter(), 0
    for p in all_profiles_v2():
        if p["stage"] == "running" and p["RI"] >= 4 and p["PD"] >= 3:
            n_prod += 1
            prod[intervention_v2(p)] += 1
    print(f"\nThe same combinations in production: {n_prod:,} profiles")
    print("  " + ", ".join(f"{TIER_NAME[t]} {prod[t]:,} ({100 * prod[t] / n_prod:.0f}%)"
                           for t in order if prod[t]))
    return 0


def main():
    if "--saturation" in sys.argv:
        return main_saturation()
    if "--v2" in sys.argv:
        return main_v2()
    legacy = "--legacy-bani-binding" in sys.argv
    mode = "LEGACY (earlier draft rule: BANI >=2 is a BINDING Architectural-Redesign trigger)" if legacy \
        else "AIDE v1.0 (BANI advisory)"
    n, results = check(bani_binding=legacy)
    print(f"AIDE logic verification — mode: {mode}")
    print(f"Exhaustively enumerated {n:,} decision profiles.\n")
    all_pass = True
    for name, (ok, detail) in results.items():
        advisory = "advisory" in name
        status = "PASS" if ok else ("WARN" if advisory else "FAIL")
        if not ok and not advisory:
            all_pass = False
        line = f"  [{status}] {name}"
        if detail:
            line += f"  — {detail}"
        print(line)
    print()
    print("Worked examples (engine outputs):")
    for name, (prof, claimed) in SCENARIOS.items():
        got = intervention(prof, legacy)
        flag = "" if got == claimed else f"   <-- MISMATCH (appendix claims {TIER_NAME[claimed]})"
        print(f"  {name}: {TIER_NAME[got]}{flag}")
    print()
    print("RESULT:", "ALL PROPERTIES HOLD" if all_pass else "PROPERTY VIOLATION(S) FOUND")
    return 0 if all_pass else 1


if __name__ == "__main__":
    sys.exit(main())
