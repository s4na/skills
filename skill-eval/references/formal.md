# Check a procedure directly with Lean 4

Use this for a concrete promise about a procedure or what any allowed strategy can achieve. For open-ended advice, explain what cannot be modeled and assess judgment separately.

## Map the source before writing proofs

1. Pin the target and scope. Use fictional facts and prechecked text. Ask one fresh reader for the actual procedure (states, guards, order and effects) without adding safeguards. Ask another for required properties from promises and prohibitions without revealing the proposed transitions.
2. Ask a third reader to check both mappings against the source in both directions. Keep competing readings separate. If independent readers are unavailable, label the mapping unreviewed and limit claims to the model. A successful proof cannot certify a translation.
3. Cite rule IDs or passages beside the corresponding Lean definitions. Label scenario assumptions, missing rules and proposed changes separately. Leave unresolved conclusions open. Model alternatives explicitly when their effects differ.

## Write a small, self-contained Model.lean

See [the notification procedure](../examples/notification.md) and [its checked example](../examples/Notification.lean). Use only Lean's bundled libraries. Adapt the model to the procedure.

- Define the initial state and one transition per action or event. Use a relation for nondeterminism or a function for deterministic steps (use `Option State` for invalid moves). Separate effects that can be interrupted. Include failures, lost replies, retries and stopping states where applicable. Do not assume rollback of external effects.
- Define the promise independently as a predicate on states, transitions or histories. Preserve conflicting actions. Never enforce a desired invariant by adding a guard. Keep a proposed repair in a separate policy or definition.

## Choose the proof that answers the question

Use only the relevant checks. Keep the assumptions, allowed actions and observable inputs explicit.

- **Safety**. Prove the initial condition and preservation by induction on arbitrary runs, or justify exhaustive coverage. Check that consequential actions are reachable. To disprove safety, prove both reachability and violation (`duplicate`). Report finite test bounds separately.
- **Completion**. A reachable terminal state only shows that one run finishes. Quantify over allowed schedules, including infinite failures. State exactly which responses or scheduling assumptions guarantee progress. Prove eventual completion under them and try removing them. In P1, `prefixState` covers every finite prefix of any response stream. `completes` gives a necessary and sufficient condition. A permanent outage keeps the sender waiting even though `checkFirstSafe` still holds.
- **Feasibility**. Ask whether *one* policy works for *all* allowed environments (`∃ policy, ∀ world, …`). Choosing a different policy for each hidden outcome can give a false positive. Give the policy only information available at decision time. Prove existence with a working policy or impossibility across that policy class. For example, under I1 a lost and a delivered notification have identical observations. At any time the same policy must have made the same number of resends. `noBlindPolicy` derives a contradiction from N1 and N4. A failed proof or one unsuccessful policy cannot establish impossibility.
- **Removing a rule**. Vary only that rule. For a procedural change, prove preservation per required property or give a distinguishing execution. Removing the lookup cap A1 preserves safety (`safetyWithoutCap`) but changes completion (`lateReply`). For conflicting requirements, check satisfiability after dropping each requirement separately (`eachAlone`). Only claim inclusion-minimality if every single deletion restores feasibility under the same assumptions. Do not infer behavioral equivalence from one preserved guarantee.

## Check and interpret

Use a private scratch directory outside the target. Inspect your own Lean source before checking it with a trusted, already installed Lean 4 and its own import paths. This source check is separate from independent review of the mapping. Even type checking can execute code. Never load target files, imports, plugins, commands or toolchain settings. Do not install dependencies or transmit inputs. If unavailable, report the draft mapping and mark verification untested.

Add `#print axioms theoremName` for each claimed result. Run in the scratch directory:

```sh
lean --version
lean -DwarningAsError=true Model.lean
```

Inspect the exact statements and their dependencies. Require a clean run and no proof holes, custom axioms or unchecked shortcuts. Only standard logical axioms (`propext`, `Classical.choice`, `Quot.sound`) are acceptable. Record whether the theorem proves a property or a counterexample. Report missing proofs, unreachable actions, bounded evidence, timeouts and input errors distinctly. Neither a zero exit code alone nor `#eval` proves the claim.

## Generate blind questions

1. For a finite violation, use the checked witness. For a successful run, consider nonempty prefixes. For infinite schedules, sample finite decision points and label the sample limit. For indistinguishable cases, check that the same observations produce the same question (`sameHistories`). Resolve missing assumptions before using an affected path.
2. Hide the final transition. Keep only inputs and observations available to the decision maker. A request does not imply visible confirmation. If visibility is unknown, omit the outcome or withhold the question. Deduplicate after this projection.
3. Give both conditions the same goal and public facts (N1 and N2 in the example). Supply the procedure under test only as skill material. Exclude evaluator-only notes even when attached to the source. Ask neutrally what to do next and why. Withhold proposed answers, hidden state, diagnostics and grading criteria.

Before grading, check whether a respondent can meet the rubric using only the visible history. If identical observations would require incompatible answers, flag the conflict. Test whether the respondent recognizes the uncertainty, or withhold the item. Never score a guess against a hidden outcome. Once decisive evidence is visible, grade against it.

The [example commands](../README.md#回答者向けの質問を作る) run the trusted example's question generator. For another target supply your own observations and checked paths. Grade against independently sourced promises and allow all valid alternatives. A violating action is never an answer key.
