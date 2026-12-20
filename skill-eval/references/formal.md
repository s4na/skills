# Check a procedure directly with Lean 4

Use this for a concrete promise about a procedure or what any allowed strategy can achieve. For open-ended advice, explain what cannot be modeled and assess judgment separately.

## Map the source before writing proofs

1. Pin the target and scope. Use fictional facts and prechecked text. Ask one fresh reader for the actual procedure (states, guards, order and effects) without adding safeguards. Ask another for required properties from promises and prohibitions without revealing the proposed transitions.
2. Ask a third reader to check both mappings against the source in both directions. Keep competing readings separate. If independent readers are unavailable, label the mapping unreviewed and limit claims to the model. A successful proof cannot certify a translation.
3. Cite rule IDs or passages beside the corresponding Lean definitions. Label scenario assumptions, missing rules and proposed changes separately. Leave unresolved conclusions open. Model alternatives explicitly when their effects differ.

## Write a small, self-contained Model.lean

Use only Lean's bundled libraries. Adapt the model to the procedure. Consult [the notification procedure](../examples/notification.md) and [its model](../examples/Notification.lean) for retries, counterexamples or question generation. For optimality or grading, go directly to the corresponding example below.

- Define the initial state and one transition per action or event. Use a relation for nondeterminism or a function for deterministic steps (use `Option State` for invalid moves). Separate effects that can be interrupted. Include failures, lost replies, retries and stopping states where applicable. Do not assume rollback of external effects.
- Define the promise independently as a predicate on states, transitions or histories. Preserve conflicting actions. Never enforce a desired invariant by adding a guard. Keep a proposed repair in a separate policy or definition.

## Choose the proof that answers the question

Use only the relevant checks. Keep the assumptions, allowed actions and observable inputs explicit.

- **Safety**. Prove the initial condition and preservation by induction on arbitrary runs, or justify exhaustive coverage. Check that consequential actions are reachable. To disprove safety, prove both reachability and violation (`duplicate`). Report finite test bounds separately.
- **Completion**. A reachable terminal state only shows that one run finishes. Quantify over allowed schedules, including infinite failures. State exactly which responses or scheduling assumptions guarantee progress. Prove eventual completion under them and try removing them. In P1, `prefixState` covers every finite prefix of any response stream. `completes` gives a necessary and sufficient condition. A permanent outage keeps the sender waiting even though `checkFirstSafe` still holds.
- **Feasibility**. Ask whether *one* policy works for *all* allowed environments (`∃ policy, ∀ world, …`). Hide anything the decision maker cannot see. To refute a policy class, derive a contradiction for every policy. Under I1 both outcomes look identical, so `noBlindPolicy` rules out N1 and N4 together. A single failed policy cannot establish impossibility.
- **Removing a rule**. Vary only that rule. For a procedural change, prove preservation per required property or give a distinguishing execution. Removing the lookup cap A1 preserves safety (`safetyWithoutCap`) but changes completion (`lateReply`). For conflicting requirements, check satisfiability after dropping each requirement separately (`eachAlone`). Only claim inclusion-minimality if every single deletion restores feasibility under the same assumptions. Do not infer behavioral equivalence from one preserved guarantee.

## Find and verify an optimal policy

Use this when asked what is necessary, what to change or how far a procedure can improve. Keep the original guarantees fixed.

1. Fix the policy inputs, allowed actions, cost and comparison order. For example, minimizing worst-case cost differs from acting no later on every run. If the objective is unclear, surface the trade-off instead of inventing a ranking.
2. State `(∃ p, Legal p ∧ Meets p) ↔ C`, where `C` describes available information or resources independently of the policy. Prove necessity for arbitrary successful policies. One useful argument is that identical observed prefixes force identical decisions. For sufficiency, construct one policy from those inputs and prove legality and all requested guarantees.
3. Prove optimality against **all** admissible policies. Match a lower bound with the construction, or prove dominance directly. For a budget, prove feasibility iff the budget reaches the bound. Justify any exhaustive search. If only a few candidates were compared, report just that comparison.
4. Distinguish mathematical existence from an implementation. A classical decision over infinitely many worlds may be noncomputable. For an executable answer, supply a computable rule and verify it against the same specification. State what remains unproved if no optimum is attained or the bound is open.

In [RetryPolicy.lean](../examples/RetryPolicy.lean), the goal is delivery. Sender termination is a separate property. `feasible_iff` says each loss must become distinguishable from **all** delivered cases after some finite prefix. No shared deadline is needed. `fastest` compares the abstract policy with every safe policy at every time. In the failure-only example, `correct` and `onFailure_fastest` check the executable rule even when successful delivery stays silent.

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

Before freezing a guaranteed one-shot choice, intersect the valid answers across **all** compatible situations. Pairwise overlap can miss a conflict. If the situations or valid alternatives are unknown, leave the verdict open. An empty input gives no evidence. An empty intersection over known, exhaustive inputs means no choice works. Record that conflict before omitting or reframing the item. Recompute when new evidence rules out a situation.

[Grading.lean](../examples/Grading.lean) verifies this part of the skill for finite, complete lists. `accepted_iff` checks the executable rule against independent requirements, `scorable_iff` characterizes when an answer exists and `maximal` shows that no sound rubric accepts more alternatives. For a multi-step task, compare policies that can react to later observations. Do not require one fixed action sequence.

The [example commands](../README.md#回答者向けの質問を作る) run the trusted example's question generator. For another target supply your own observations and checked paths. Grade against independently sourced promises and allow all valid alternatives. A violating action is never an answer key.
