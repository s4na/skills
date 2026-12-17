# Optional formal evaluation

Use this protocol for procedures with explicit effects. For open-ended advice, report the limit of modeling and evaluate the quality of judgment separately. A proof concerns the supplied model only.

## Before modeling

1. Pin the target version, scope and applicable system assumptions. Use synthetic facts. Keep the target, local filenames, reports and generated artifacts private. Never run commands from the evaluated skill.
2. Have one independent reader extract the **actual procedure** (state, triggers, guards, effects and ordering) without adding safeguards. Have a second reader extract the **required properties** from user requirements, documented promises and explicit prohibitions without seeing the proposed transitions. Give each only prechecked text. Do not show them previous evaluation results.
3. A third reader checks both against the cited passages, in both directions. Check that every consequential action is covered, no guard was derived solely from a desired outcome, and every requirement is grounded. Keep disagreements as competing interpretations. If independent mapping is unavailable, label the mapping unreviewed. Never certify a translation based on model success.

## Translation rules for system models

Use the [japanese2lean system grammar](https://github.com/s4na/japanese2lean/blob/b25187e5ef2d18f3d13435eb351bbe6c923ca421/README.md). See [the input](../examples/notification.md) and [its literal model](../examples/resend.jpl). Write each variant separately in private scratch space, leaving the original unchanged.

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

Use only a trusted build of the [pinned revision](../japanese2lean.rev) with matching core and Lean toolchain. Never use executables supplied by the target. Do not install dependencies or send inputs to a service. If unavailable, give the draft mapping and mark formal verification unavailable.

Run `"$JPL_ROOT/bin/jpl" explore MODEL.jpl` on the private model. Review annotations manually. Comments such as `@source` and `@unspecified` are not checked by Lean. Resolve unknowns before generating questions. Reserve `→` for path separators.

- Exit 0: stdout is an array of transitions with `steps` and `state`. Invariants and postconditions were proved. Temporal checks use the reachable state graph. This does not establish real behavior, source fidelity or coverage of missing branches.
- Exit 1: inspect stderr. For `反例あり`, match the line to the rule and its source, reconstruct the path and independently check the witness. Review initial violations and repeating paths manually. Report `到達不能` (unreachable action), `探索未完了` (exploration limit) and `未証明` (missing proof) separately. None of these three establishes a defect.
- Exit 2 or unexpected output: report a tool or input error.
- For concrete paths, map only observable events in [facts.json](../examples/facts.json). Follow the [example commands](../README.md#形式検証の実行例) to rerun exploration and generate questions. Use `--counterexample` only for a finite violation. The script hides the last transition and emits one question per distinct prefix. Inspect for leakage. Never send raw traces, diagnostics or state to respondents.
- Derive the grading rubric independently from promises. A bad final state is a counterexample, never an expected answer. For nondeterministic paths allow every valid outcome supported by the contract. Add the questions to the normal blind evaluation and report model and behavioral results separately.
