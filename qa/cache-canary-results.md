# Firefox 154 RAM-cache canary

## Environment

- Fedora RPM Firefox 154
- GNOME/Wayland
- Disposable profile and cache under tmpfs
- Bubblewrap network namespace with loopback only
- Local cacheable workload; no internet access

## Results

- `browser.cache.disk.enable`: `true`
- `browser.cache.memory.enable`: `true`
- `browser.cache.memory.capacity`: `-1` (automatic)
- Cache parent preference matched the disposable tmpfs path.
- Initial workload: 50 requests and 4,200,998 response bytes.
- Created RAM cache: 4,268,095 bytes and 51 files under `cache2/`.
- No matching cache directory appeared under the persistent disk-cache root.
- After a full Firefox stop and restart, the same workload loaded with zero
  server requests and zero transferred server bytes.
- Two further navigations used 33 cached resources each with zero transfer
  bytes and 3,147,542 decoded bytes.

## Stability conclusion

The cache survived a Firefox restart within the same login session without
copying or synchronizing the profile. Persistent Firefox state was never moved
to RAM. Logout or reboot discards only cache data, which is expected and safe.
