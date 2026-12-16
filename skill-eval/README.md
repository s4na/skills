# skill-eval

[日本語](README.ja.md) · [Installation](../README.md#install-from-a-checkout) · [Evaluation instructions](SKILL.md)

Audit what a skill actually prescribes, then test what an independent assistant would do. A good answer may conceal a bad procedure. In the [fictional example](examples/notification.md), a careful assistant might check delivery before retrying even though the instructions prescribe an unconditional resend.

## Try it

In Codex use `$skill-eval`. In Claude Code use `/skill-eval`. Supply the target document or its path and a request, for example:

- “Run a static audit of this procedure. Compare its promises and side effects.” No separate agents or additional software required.
- “Test this skill when a response is lost. Compare with and without the instructions.”
- “Is the table format necessary? Remove just that requirement in a temporary variant and test an unseen case.”
- “Use japanese2lean to check the delivery limit and derive a blind test question from a counterexample.”

Behavior tests require fresh subagents. A designer proposes cases, the parent freezes the rubric, and a separate judge grades anonymized answers. The report separates critical requirements, coverage, uncertainty and model-added safeguards. Repeated runs cost additional model calls. Scope a request to one failure mode to limit work.

Use only material you can share with the chosen client. Respondents are instructed to avoid tools after preparation. This does not enforce network or filesystem isolation. No real delivery, automatic skill routing or runtime side effect is verified.

## Formal example

This optional path needs [japanese2lean](https://github.com/s4na/japanese2lean) with `jpl audit` JSON version 1, its matching Lean toolchain, and Python 3.9+ for question generation. Build the trusted verifier following its README. Put its `bin` directory and the matching `lean` on PATH. Older versions without `audit` cannot run this example. See the [mapping protocol](references/formal.md) for the rules and limits.

If both repositories are checked out side by side and you use elan, select the verifier's toolchain for this shell. From the `skill-eval` directory:

```sh
JPL_ROOT="$(cd ../../japanese2lean && pwd)"
export ELAN_TOOLCHAIN="$(cat "$JPL_ROOT/lean-toolchain")"
export PATH="$JPL_ROOT/bin:$PATH"
lean --version
```

Then run this example from the same directory in a POSIX shell:

```sh
(
  set -eu
  scratch=$(mktemp -d)
  trap 'rm -rf "$scratch"' EXIT
  code=0
  jpl audit examples/resend.jpl > "$scratch/report.json" || code=$?
  test "$code" -eq 1
  python3 scripts/scenarios.py "$scratch/report.json" examples/facts.json
  jpl audit examples/check-first.jpl > "$scratch/proposal.json"
  python3 scripts/scenarios.py "$scratch/proposal.json" examples/facts.json
)
```

The first model violates N1 after delivery succeeds, an acknowledgment is lost and the sender retries. It returns a counterexample with two deliveries. The second models a proposed lookup instead. It should verify for the specified path. The helper emits one candidate question for the counterexample and two for the proposal. Review the questions before use. Neither a successful model check nor a plausible answer proves the source was translated correctly.

## References

- [mizchi/skills, empirical-prompt-tuning, revision 845c301](https://github.com/mizchi/skills/blob/845c3019037b7dcd40c248e5967df05f43b6618c/empirical-prompt-tuning/SKILL.md) informed the upfront consistency check, separate minimum and coverage measures, diagnostics and held-out cases. This skill keeps the rubric hidden from respondents and asks for diagnostic notes only after the answer is frozen.
- [japanese2lean](https://github.com/s4na/japanese2lean) supplies the optional state model verifier. No upstream skill installation is required.
