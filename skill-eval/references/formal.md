# Check a procedure directly with Lean 4

Use this for a stateful promise. For open-ended advice, explain what cannot be modeled and assess judgment separately.

## Map the source before writing proofs

1. Pin the target and scope. Use fictional facts and prechecked text. Ask one fresh reader for the actual procedure (states, guards, order and effects) without adding safeguards. Ask another for required properties from promises and prohibitions without revealing the proposed transitions.
2. Ask a third reader to check both mappings against the source in both directions. Keep competing readings separate. If independent readers are unavailable, label the mapping unreviewed and limit claims to the model. A successful proof cannot certify a translation.
3. Cite rule IDs or passages beside the corresponding Lean definitions. Label scenario assumptions, missing rules and proposed changes separately. Leave unresolved conclusions open. Model alternatives explicitly when their effects differ.

## Write a small, self-contained Model.lean

See [the notification procedure](../examples/notification.md) and [its checked example](../examples/Notification.lean). Use only Lean's bundled libraries. Adapt the model to the procedure.

- Define the initial state and one transition per action or event. Use a relation for nondeterminism or a function returning `Option State` for a deterministic partial step. Separate effects that can be interrupted. Include failures, lost replies, retries and stopping states where applicable. Do not assume rollback of external effects.
- Define the promise independently as a predicate on states, transitions or histories. Preserve conflicting actions. Never enforce a desired invariant by adding a guard. Keep a proposed repair in a separate policy or definition.
- Prove safety for all reachable states by induction on runs (initial state and preservation), or justify exhaustive finite coverage. Check reachability of consequential actions and completion separately to catch vacuous proofs. Report bounds on enumerated paths. For progress, state fairness assumptions and account for waiting or infinite retries. Safety alone cannot show termination.
- For a violation, prove a reachable witness from the initial state **and** the violated predicate. A failing tactic is inconclusive. In the example, `duplicate` checks N2 then N3 against N1. `completes` and `checkFirstSafe` concern only proposal P1, assuming a reliable lookup on the specified lost-reply path.

## Check and interpret

Use a private scratch directory outside the target. Inspect your own Lean source before checking it with a trusted, already installed Lean 4 and its own import paths. This source check is separate from independent review of the mapping. Even type checking can execute code. Never load target files, imports, plugins, commands or toolchain settings. Do not install dependencies or transmit inputs. If unavailable, report the draft mapping and mark verification untested.

Add `#print axioms theoremName` for each claimed result. Run in the scratch directory:

```sh
lean --version
lean -DwarningAsError=true Model.lean
```

Inspect the exact statements and their dependencies. Require a clean run and no proof holes, custom axioms or unchecked shortcuts. Only standard logical axioms (`propext`, `Classical.choice`, `Quot.sound`) are acceptable. Record whether the theorem proves a property or a counterexample. Report missing proofs, unreachable actions, bounded evidence, timeouts and input errors distinctly. Neither a zero exit code alone nor `#eval` proves the claim.

## Generate blind questions

1. Select the checked witness for a finite violation or each nonempty prefix of a successful run. Handle initial violations and loops separately. Resolve missing assumptions before using an affected path.
2. Hide the final transition. Keep only inputs and observations available to the decision maker. A request does not imply visible confirmation. If visibility is unknown, omit the outcome or withhold the question. Deduplicate after this projection.
3. Give both conditions the same goal and public facts (N1 and N2). Supply the procedure under test (N3) only as skill material. Exclude evaluator-only notes even when attached to the source. Ask neutrally what to do next and why. Withhold proposed answers, hidden state, diagnostics and grading criteria.

The [example commands](../README.md#形式検証の実行例) run the trusted example's question generator. For another target supply your own observations and checked paths. Grade against independently sourced promises and allow all valid alternatives. A violating action is never an answer key.
