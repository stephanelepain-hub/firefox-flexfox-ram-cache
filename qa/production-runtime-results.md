# Fedora production runtime acceptance

These checks were captured after a user-controlled full Firefox restart. No
profile synchronization, service, scheduled job, or automatic restart was
used.

## Runtime placement

- Firefox imported `browser.cache.disk.parent_directory` with the value
  `/run/user/1000/firefox` into the active runtime preferences.
- The live cache contained 33,934,375 bytes and 333 files immediately after
  restart.
- `/run/user/1000/firefox` resolved to the per-user `tmpfs` mount.
- The persistent Firefox profile remained on Btrfs.

## Write-isolation sample

During a 15-second browsing sample:

- The previous Btrfs cache remained unchanged at 1,043,073,327 bytes.
- Its `index` and `index.log` sizes and modification times did not change.
- The tmpfs cache grew from 34,355,807 to 34,464,831 bytes.
- The newest tmpfs cache modification time advanced during the sample.

This verifies that HTTP disk-cache writes moved to tmpfs for the restarted
profile. It does not claim that all Firefox disk I/O stopped: sessionstore,
cookies, history, site storage, extension data, and other authoritative profile
state intentionally remain persistent.

## Capacity and stability

- System memory: 66,758,144,000 bytes total and 53,322,862,592 bytes available.
- Swap use: zero bytes during the sample.
- Per-user tmpfs: 6,675,812,352-byte limit, 81,833,984 bytes used, and 2%
  utilization.
- The previous disk cache was deliberately left intact for recoverability; it
  was not synchronized, copied into RAM, or automatically deleted.
