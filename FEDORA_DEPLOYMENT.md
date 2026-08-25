# Fedora Firefox 154 deployment branch

This branch starts from FlexFox v6.6.0 commit
`b250feb5371df03864f42ddd15992d17dd1108e1` and preserves the upstream
MIT license and history.

It records a Fedora GNOME/Wayland configuration that was tested with the RPM
build of Firefox 154. The branch intentionally uses Firefox native vertical
tabs, does not install Sidebery, and does not load FlexFox window-control CSS.

The root `user.js` contains the tested UI overrides plus one cache-only RAM
preference:

```javascript
user_pref("browser.cache.disk.parent_directory", "/run/user/1000/firefox");
```

Only disposable HTTP cache is placed on tmpfs. The Firefox profile, cookies,
history, credentials, extension data, site storage, sessionstore, and UI
configuration remain on persistent storage.

No profile-sync daemon, rsync loop, login/logout hook, cron job, or systemd
sync unit is used. This avoids conflicting RAM and disk copies during crashes,
suspend, logout, or reboot.

See [ram-cache/README.md](ram-cache/README.md) for the safety model and
[qa/cache-canary-results.md](qa/cache-canary-results.md) for isolated acceptance
data. The post-deployment checks are recorded in
[qa/production-runtime-results.md](qa/production-runtime-results.md).
