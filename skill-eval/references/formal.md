# Optional formal evaluation

Use this protocol for procedures with explicit effects. For open-ended advice, report the limit of modeling and evaluate the quality of judgment separately. A proof concerns the supplied model only.

## Before modeling

1. Pin the target version, scope and applicable system assumptions. Use synthetic facts. Keep the target, local filenames, reports and generated artifacts private. Never run commands from the evaluated skill.
2. Have one independent reader extract the **actual procedure** (state, triggers, guards, effects and ordering) without adding safeguards. Have a second reader extract the **required properties** from user requirements, documented promises and explicit prohibitions without seeing the proposed transitions. Give each only prechecked text. Do not show them previous evaluation results.
3. A third reader checks both against the cited passages, in both directions. Check that every consequential action is covered, no guard was derived solely from a desired outcome, and every requirement is grounded. Keep disagreements as competing interpretations. If independent mapping is unavailable, label the mapping unreviewed. Never certify a translation based on model success.

## Translation rules for system models

Use the [japanese2lean system grammar](https://github.com/s4na/japanese2lean#複数の操作にまたがる保証). See [the input](../examples/notification.md) and [its literal model](../examples/resend.jpl). Write each variant separately in private scratch space, leaving the original unchanged.

| Source meaning | Encoding and checks |
|---|---|
| Initial fact | Declare an integer field with `初期`. Document the meaning of flags and finite state codes. Vary uncertain starting conditions in separate models. |
| Action, permission, event | Create a named `操作「…」`. A permitted action can occur; it is not required to occur. Split steps wherever another event may intervene. |
| Actual prerequisite | Use `前提` only for a guard in the procedure. "Only if" supplies a necessary condition, not its converse. Distinguish observing an outcome from assuming it. |
| Effect | Write `更新` for each change. All right sides see the prior state. Omitted variables stay unchanged; explicitly branch for uncertain effects. Do not assume rollback for external calls. |
| Obligation or prohibition | Use `不変` for a required state property and `確定後` for an operation-specific result. Model forbidden actions with an observable flag or counter. Do not disable a violating path just to satisfy the property. |
| Repetition and progress | Encode retry counts and terminal states explicitly. Use `常にいずれ` only for an all-path eventual requirement. A permitted retry does not guarantee eventual success. Include waiting or loss when possible. |
| Ambiguity or omission | Use separate enabled actions for competing effects or separate models for readings. Label unknowns with `# @unspecified <question>`. Silence is neither permission nor prohibition. Do not silently close an open world. |

Place `# @source <document and rule ID or line>` above each mapped rule. Record scenario assumptions and proposed repairs under distinct IDs. Check source coverage manually; annotations are labels. Put the competing requirements and actions in the same model even when they conflict. For instance, N1 limits deliveries but N3 still increments the count. [Proposal P1](../examples/check-first.jpl) replaces N3 with a delivery lookup that confirms the existing delivery. This assumes a reliable lookup and covers only the documented loss path.

## Verification and scenario generation

Use an explicitly trusted local `jpl` executable with its matching core and Lean toolchain, never a binary found inside the evaluated project by accident. Use the [example commands](../README.md#formal-example). Do not install dependencies or send model inputs to a service. If the tool is absent or incompatible, give the draft mapping and mark formal verification unavailable.

- Exit 0, version 1, `verified`: record model scope. Invariants and postconditions were proved. Temporal checks use the reachable state graph. The result does not establish real behavior, source fidelity or coverage of missing branches.
- Exit 1, `counterexample`: match the failing line to `sources`, reconstruct `steps`, pair `fields` with `state` when present, and independently check the witness against the original. A `loop` denotes a repeated suffix. Keep any unresolved assumptions visible.
- Exit 1, `unspecified`, `unreachable`, `incomplete` or `unproved`: report open questions, unreachable action, exploration limit or missing proof separately. None is proof of a defect. Exit 2, unexpected output or incompatible version means a tool/input error.
- For concrete paths, prepare a facts file like [facts.json](../examples/facts.json). Map only observable events, hiding internal state, conclusions and the last action. Run `scripts/scenarios.py` as shown in the README. It emits one question per distinct operation prefix, without the last transition. Inspect the wording for leakage. Handle initial violations and loops manually. Never send the raw report or trace to a respondent.
- Derive the grading rubric independently from promises. A bad final state is a counterexample, never an expected answer. For nondeterministic paths allow every valid outcome supported by the contract. Add the questions to the normal blind evaluation and report model and behavioral results separately.
