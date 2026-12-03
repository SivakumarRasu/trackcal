# Zero-cost boundaries
Phase 1 makes zero Firebase calls. Spark requires no payment method. The documented free quota applies to one Firestore database per project and includes 1 GiB storage, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day and 10 GiB outbound transfer/month. Recheck at integration time. Daily limits reset around midnight Pacific time. TTL deletes, backups, PITR, restore and clone operations require billing and are excluded.

A sync quota failure leaves SQLite available. Resume bounded synchronization later. Never link billing for recovery. Review privacy, regional availability, current terms and provider quotas before enabling any provider.

[Firestore limits](https://firebase.google.com/docs/firestore/quotas) · [Firebase pricing plans](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)
