#!/usr/bin/env bash
set -euo pipefail

reject() { printf '%s\n' "$1" >&2; exit 1; }

if [ "$#" -ne 4 ]; then
  printf 'Usage: %s CURRENT_VERSION MIN_AGE_HOURS FORCE NOW_EPOCH\n' "$0" >&2
  exit 2
fi

version_pattern='(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})'
[[ $1 =~ ^${version_pattern}$ ]] || reject 'Invalid current version.'
[[ $2 =~ ^[0-9]{1,6}$ ]] || reject 'Invalid hold hours.'
[[ $3 == true || $3 == false ]] || reject 'Invalid force value.'
[[ $4 =~ ^[0-9]{1,12}$ ]] || reject 'Invalid current epoch.'
current=$1
hold_seconds=$((10#$2 * 3600))
force=$3
now=$((10#$4))

# Keep the original bytes because jq replaces malformed UTF-8 when reading text.
if IFS= read -r -d '' input; then
  reject 'NUL bytes are not valid JSON text.'
fi

# jq accepts some non-JSON numbers, so check tokens before decoding.
if ! release=$(printf '%s' "$input" | jq -Rers --arg version "$version_pattern" '
  def require($ok; $message): if $ok then . else error($message) end;
  def json_string:
    "\"([^\"\\\\\u0000-\u001f]|\\\\([\"\\\\/bfnrt]|u[0-9a-fA-F]{4}))*\"";
  def json_number:
    "-?(0|[1-9][0-9]*)(\\.[0-9]+)?([eE][+-]?[0-9]+)?(?=[ \\t\\r\\n,\\]}]|\\z)";
  def timestamp:
    require(test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z\\z"); "invalid timestamp format")
    | fromdateiso8601;
  . as $raw
  | require(test("\\A([ \\t\\r\\n\\[\\]{},:]|" + json_string + "|" + json_number + "|true|false|null)*\\z"); "invalid JSON tokens")
  | fromjson
  | require(.tag_name | test("^v" + $version + "\\z"); "invalid tag")
  | require(.draft == false; "release must not be a draft")
  | require(.prerelease == false; "release must not be a prerelease")
  | require(.assets | type == "array"; "assets must be an array")
  | require(.assets | length > 0; "assets must not be empty")
  | . as $release
  | ([{epoch: (.published_at | timestamp), source: "release"}]
     + [.assets[] | {epoch: (.created_at | timestamp), source: "asset"}]
     + [.assets[] | {epoch: (.updated_at | timestamp), source: "asset"}])
  | max_by(.epoch)
  | $raw + "\u0001" + ([$release.tag_name, .epoch, .source] | @tsv)
'); then
  reject 'Release data could not be validated.'
fi

# Valid JSON text cannot contain the literal SOH separator used here.
[[ ${release%$'\001'*} == "$input" ]] || reject 'Invalid UTF-8 in JSON text.'
release=${release##*$'\001'}
IFS=$'\t' read -r tag newest source < <(printf '%s\n' "$release")
IFS=. read -r -a current_parts < <(printf '%s\n' "$current")
IFS=. read -r -a next_parts < <(printf '%s\n' "${tag#v}")
comparison=0
for index in 0 1 2; do
  if (( next_parts[index] > current_parts[index] )); then comparison=1; break; fi
  if (( next_parts[index] < current_parts[index] )); then comparison=-1; break; fi
done

if (( comparison == 0 )); then
  printf 'Formula already at %s.\n' "$tag" >&2
  printf 'skip=true\n'
elif (( comparison < 0 )); then
  printf '::warning::Upstream latest %s is older than formula v%s; formula left alone.\n' "$tag" "$current" >&2
  printf 'skip=true\n'
elif [[ $force == false ]] && (( now - newest < hold_seconds )); then
  printf 'Newest timestamp is from the %s and is within the %sh hold.\n' "$source" "$2" >&2
  printf 'skip=true\n'
else
  printf 'Updating formula from v%s to %s.\n' "$current" "$tag" >&2
  printf 'skip=false\ntag=%s\n' "$tag"
fi
