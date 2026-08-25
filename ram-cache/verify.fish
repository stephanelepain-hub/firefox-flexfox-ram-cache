#!/usr/bin/fish

function fail --argument-names message
    echo "FAIL: $message" >&2
    exit 1
end

if test (count $argv) -ne 1
    echo "Usage: verify.fish /path/to/active/firefox/profile" >&2
    exit 2
end

set -l profile_path (path resolve $argv[1])
set -l runtime_root /run/user/(id -u)
set -l expected_cache $runtime_root/firefox
set -l user_js $profile_path/user.js

test -d $profile_path; or fail "profile directory does not exist"
test -f $user_js; or fail "user.js does not exist"

set -l pref_line (rg -n 'user_pref\("browser[.]cache[.]disk[.]parent_directory"' $user_js)
test (count $pref_line) -eq 1; or fail "expected exactly one cache parent preference"
string match -q "*$expected_cache*" -- $pref_line; or fail "cache preference does not use $expected_cache"

set -l runtime_fstype (findmnt -n -T $runtime_root -o FSTYPE)
test "$runtime_fstype" = tmpfs; or fail "$runtime_root is not tmpfs"

echo "PASS: cache preference points to $expected_cache"
echo "PASS: $runtime_root is tmpfs"

if test -d $expected_cache
    set -l cache_fstype (findmnt -n -T $expected_cache -o FSTYPE)
    test "$cache_fstype" = tmpfs; or fail "$expected_cache is not on tmpfs"
    echo "PASS: live cache path is on tmpfs"
    echo "RAM_CACHE_BYTES "(du -sb $expected_cache | cut -f 1)
    echo "RAM_CACHE_FILES "(find $expected_cache -type f | wc -l)
else
    echo "PENDING: Firefox has not created $expected_cache yet"
end

echo "PROFILE_BYTES "(du -sb $profile_path | cut -f 1)
