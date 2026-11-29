#!/usr/bin/env bash
# Reject commits and tags whose author, committer or tagger email is not on the
# allowlist, so a private address cannot be published by mistake.
#
# Usage:
#   check_commit_emails.sh                   check the identity the next commit would use
#   check_commit_emails.sh <rev-range|rev>   check every commit in a range (CI)
#   check_commit_emails.sh --tag <tag>       check an annotated tag's tagger
#
# Offending addresses are never printed: CI logs for this repository are public.
set -euo pipefail

# GitHub noreply addresses (people and bots), GitHub's own web-commit address,
# and the maintainers' cod.ebu.sh domain. Matching is case-insensitive.
ALLOWED='(@users\.noreply\.github\.com|@cod\.ebu\.sh)$|^noreply@github\.com$'

allowed() {
    printf '%s\n' "$1" | grep -Eqi -- "$ALLOWED"
}

fail=0

report() {
    # $1 = what was checked, $2 = how to inspect it locally
    echo "::error::$1 uses an email address outside the allowlist. Inspect locally with: $2"
    fail=1
}

if [ "$#" -eq 0 ]; then
    for kind in AUTHOR COMMITTER; do
        if ! ident=$(git var "GIT_${kind}_IDENT" 2>/dev/null); then
            echo "No ${kind,,} identity is configured for this repository."
            echo "  Set user.name and user.email (see CONTRIBUTING.md) and try again."
            exit 1
        fi
        email=${ident#*<}
        email=${email%%>*}
        if ! allowed "$email"; then
            echo "The configured ${kind,,} email is not on the allowlist."
            echo "  Use your GitHub noreply address: git config --local user.email <id+login@users.noreply.github.com>"
            fail=1
        fi
    done
    exit "$fail"
fi

if [ "$1" = "--tag" ]; then
    tag=${2:?tag name required}
    email=$(git for-each-ref --format='%(taggeremail)' "refs/tags/${tag}")
    email=${email#<}
    email=${email%>}
    # Lightweight tags have no tagger; the commit check covers them.
    if [ -n "$email" ] && ! allowed "$email"; then
        report "Tag ${tag} (tagger)" "git for-each-ref --format='%(taggeremail)' refs/tags/${tag}"
    fi
    exit "$fail"
fi

range=$1
case "$range" in
    *..*) args=("$range") ;;
    *) args=(-1 "$range") ;;
esac

while read -r sha author committer; do
    [ -n "$sha" ] || continue
    short=${sha:0:7}
    if ! allowed "$author"; then
        report "Commit ${short} (author)" "git log -1 --format=%ae ${short}"
    fi
    if ! allowed "$committer"; then
        report "Commit ${short} (committer)" "git log -1 --format=%ce ${short}"
    fi
done < <(git log --format='%H %ae %ce' "${args[@]}")

if [ "$fail" -eq 0 ]; then
    echo "Commit emails OK"
fi
exit "$fail"
