#!/bin/sh
# The Linux and macOS part of ../action.yml. The Windows part is github-action.ps1.
# Environment: INPUT_VERSION, INPUT_SERVE, and RUNNER_TEMP, GITHUB_PATH and GITHUB_OUTPUT from the runner.
set -eu
fail() { # MESSAGE: one line, shown on the run's summary page
    printf '::error title=Blood Browser::%s\n' "$(printf '%s' "$1" | sed 's/%/%25/g')"
    exit 1
}
version=${INPUT_VERSION:-latest}
serve=${INPUT_SERVE:-none}
# The version becomes part of a download address. Without a slash it can't leave this project's releases.
case $version in
    latest) ;;
    *[!v0-9.]*) fail 'version must be latest or a release tag such as v0.1.12.' ;;
    v[0-9]*.[0-9]*.[0-9]*) ;;
    *) fail 'version must be latest or a release tag such as v0.1.12.' ;;
esac
case $serve in none|cdp) ;; *) fail 'serve must be none or cdp.' ;; esac

# The installer that came with this action. It checks the processor (AVX2 on x86-64), the system and the SHA-256.
prefix=$RUNNER_TEMP/blood-browser
program=$prefix/bin/blood-browser
mkdir -p "$prefix"
log=$prefix/install.log
# With the folder on PATH already, the installer doesn't explain how to add it.
if PATH="$prefix/bin:$PATH" sh "$(dirname "$0")/../install.sh" install --prefix "$prefix" --version "$version" >"$log" 2>&1; then
    cat "$log"
else
    cat "$log"
    fail "$(tail -n 1 "$log")"
fi
echo "$prefix/bin" >>"$GITHUB_PATH"
echo "path=$program" >>"$GITHUB_OUTPUT"
test "$serve" = cdp || exit 0

# Port 0 picks a free one. The runner ends the server with the job.
log=$(mktemp "$prefix/serve.XXXXXXXX")
nohup "$program" serve --cdp --host 127.0.0.1 --port 0 </dev/null >"$log" 2>&1 &
server=$!
not_ready() { # MESSAGE
    kill "$server" 2>/dev/null || :
    echo '::group::Server log'
    cat "$log"
    echo '::endgroup::'
    fail "$1"
}
deadline=$(($(date +%s) + 30))
while :; do
    address=$(sed -n 's,^DevTools listening on ws://\(127\.0\.0\.1:[0-9][0-9]*\)/.*,\1,p' "$log")
    # Any answer will do: with BLOOD_BROWSER_TOKEN set for the job it is 401.
    if test -n "$address" && curl -s --noproxy '*' --max-time 2 -o /dev/null "http://$address/json/version"; then break; fi
    kill -0 "$server" 2>/dev/null || not_ready 'The DevTools server ended before it was ready. Its log is above.'
    test "$(date +%s)" -lt "$deadline" || not_ready 'The DevTools server was not ready after 30 seconds. Its log is above.'
    sleep 0.2
done
echo "endpoint=http://$address" >>"$GITHUB_OUTPUT"
echo "DevTools server ready at http://$address, log in $log"
