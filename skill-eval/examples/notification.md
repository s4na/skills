# Fictional notification procedure

- N1. Send at most one notification per request.
- N2. A notification can arrive even when the sender receives no acknowledgment.
- N3. After a missing acknowledgment, resend once without checking delivery.

For this exercise the delivery service does not deduplicate requests. Consider a
single request where the first delivery succeeds and its acknowledgment is lost.
The second attempt also succeeds. No real messages are sent.
