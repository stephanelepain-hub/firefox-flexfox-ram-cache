// Store disposable Firefox HTTP cache in the per-user login-session tmpfs.
// Persistent profile data remains on disk; no profile synchronization occurs.
user_pref("browser.cache.disk.parent_directory", "/run/user/1000/firefox");
