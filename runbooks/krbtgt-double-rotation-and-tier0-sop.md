# KRBTGT Safe Double-Rotation & Tier-0 Hygiene SOP

1. Verify `repadmin /replsummary` shows 0 replication failures across all Domain Controllers before touching `krbtgt`.
2. Execute **Rotation #1** of `krbtgt` password and confirm full AD replication across all sites.
3. Wait at least **10 hours** (exceeding default 10-hour Kerberos TGT lifetime) so all active TGTs renew naturally.
4. Execute **Rotation #2** to invalidate any previously stolen Golden Ticket material without user disruption.
