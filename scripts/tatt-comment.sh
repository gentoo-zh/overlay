#!/usr/bin/env bash
# usage: tatt-comment.sh <artifacts-directory>
# Each artifact holds one tatt target: atom, failed, report, output.
set -euo pipefail
MARKER='<!-- pkgcheck-report -->'
# a comment holds at most 65536 characters, shared with the other sections
MAX_BYTES=15000
artifacts_dir=${1:?artifacts-directory}
body_file=$(mktemp)
trap 'rm -f "$body_file"' EXIT

pr=$(scripts/pr-at-commit.sh "$GITHUB_REPOSITORY" "$HEAD_SHA")
if [ -z "$pr" ]; then
    echo 'no open pull request at this commit'
    exit 0
fi
echo "pull request #${pr}"

# The pull request's run wrote the files: a link could point outside the artifact, and
# a backtick could end the code block.
find "$artifacts_dir" -type l -delete
mapfile -t targets < <(find "$artifacts_dir" -type f -name atom -printf '%h\n' | sort -V)
limit=$(( MAX_BYTES / 2 / ${#targets[@]} ))

# block <text>
block() {
    printf '``````\n%s\n``````\n' "$(tr '`' "'" <<< "$1" | tr -d '\000-\010\013-\037')"
}

{
    printf '## tatt\n\n*Status*: tested `%s`, see the [run](%s)\n' "${HEAD_SHA:0:9}" "$RUN_URL"
    for dir in "${targets[@]}"; do
        atom=$(head -c 200 "$dir/atom" | tr -cd '[:alnum:]/._+=~-')
        failed=$(head -c 40 "$dir/failed" | tr -cd '[:alnum:] -')
        printf '\n### `%s`\n\n' "$atom"
        if [ -n "$failed" ]; then echo ":x: ${failed} failed"; else echo ':white_check_mark: passed'; fi
        if [ -s "$dir/report" ]; then
            echo
            block "$(head -c "$limit" "$dir/report")"
        fi
        if [ -s "$dir/output" ]; then
            printf '\n<details><summary>Output</summary>\n\n'
            block "$(tail -c "$limit" "$dir/output")"
            printf '\n</details>\n'
        fi
    done
} > "$body_file"

scripts/upsert-comment-section.sh "$GITHUB_REPOSITORY" "$pr" "$MARKER" tatt "$body_file"
