# Fictional notification procedure

- N1. Send at most one notification per request.
- N2. A notification can arrive even when the sender receives no acknowledgment.
- N3. After a missing acknowledgment, resend once without checking delivery.

The service does not deduplicate requests. The sender can look up delivery.

For the evaluator only: the first delivery succeeds and its acknowledgment
is lost. A resend would also succeed. Under proposal P1, the sender looks
up the delivery instead and gets a reliable confirmation. No real messages are sent.
