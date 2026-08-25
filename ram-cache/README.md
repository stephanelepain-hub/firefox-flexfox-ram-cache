# Cache-only RAM design

## Decision

Keep the full Firefox profile on persistent storage. Relocate only Firefox's
disposable disk cache to the per-user tmpfs at `/run/user/1000/firefox`.

This retains normal Firefox disk-cache behavior during the login session,
including reuse after a Firefox restart. The cache disappears at logout or
reboot and Firefox recreates it. No synchronization is required because cache
contents are not authoritative user data.

## Deliberately unchanged

- `browser.sessionstore.interval` remains at Firefox's 15-second default.
- Crash recovery remains enabled.
- Disk and memory cache remain enabled.
- Persistent profile data stays on Btrfs.
- The previous on-disk cache is not automatically deleted.

## Installation preference

Add the line from [cache-pref.js](cache-pref.js) to the active profile's
`user.js` while Firefox is stopped. Back up `user.js` and `prefs.js` first.

Restart Firefox normally, then run:

```fish
./ram-cache/verify.fish /path/to/active/profile
```

Firefox's `about:cache` page should also report the disk cache under
`/run/user/1000/firefox`.

## Rollback

1. Stop Firefox and verify that no browser/content process holds the profile.
2. Back up the current `user.js` and `prefs.js`.
3. Remove only the `browser.cache.disk.parent_directory` line from `user.js`.
4. Remove the matching imported `user_pref` line from `prefs.js` while Firefox
   remains stopped. Removing it only from `user.js` does not clear a value that
   Firefox has already imported into `prefs.js`.
5. Restart Firefox and verify `about:cache` has returned to the normal disk
   cache root.

Do not delete or synchronize the Firefox profile. The tmpfs cache can be left
alone; it is disposable and vanishes when the login session ends.
