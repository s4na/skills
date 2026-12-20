# Fictional notification procedure

- N1. Deliver at most one copy per request.
- N2. A missing acknowledgment is compatible with either delivery or loss.
- N3. After a missing acknowledgment, resend once without checking delivery.

The service does not deduplicate requests. No real messages are sent.

## Evaluator only

Consider one request after a missing acknowledgment. The first attempt has
settled. It cannot arrive later. Each resend delivers one copy. In the N3
counterexample, the first copy arrived.

- P1 replaces N3. Try one lookup per round while waiting. On timeout,
  keep waiting. A successful lookup is final and accurate. Resend once
  only if the first attempt was lost, then finish in either case.
- A1 limits P1 to the first k lookup attempts. After that, stay pending.
  Compare with P1 on the same schedule of potential replies.
- N4 is an additional requirement for the feasibility test only. At least
  one copy must eventually arrive. It is separate from N1 and from the
  sender knowing that the request is complete.
- I1 removes lookup and all further feedback. The sender sees only elapsed
  time. Choose one deterministic strategy for both initial outcomes.
  Can any such strategy satisfy N1 and N4 together?
