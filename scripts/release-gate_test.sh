#!/usr/bin/env bash
# jq variables in fixture expressions must reach jq without shell expansion.
# shellcheck disable=SC2016
set -uo pipefail

gate=${BASH_SOURCE[0]%/*}/release-gate.sh
now=1735862400
old=2025-01-01T00:00:00Z
recent=2025-01-02T23:00:00Z
fixture='{"tag_name":"v1.2.4","draft":false,"prerelease":false,"published_at":"2025-01-01T00:00:00Z","assets":[{"created_at":"2025-01-01T00:00:00Z","updated_at":"2025-01-01T00:00:00Z"}]}'
update=$'skip=false\ntag=v1.2.4\n'
skip=$'skip=true\n'
failures=0
input_mode=plain

feed() {
  if [[ $input_mode == escaped ]]; then printf '%b' "$1"; else printf '%s' "$1"; fi
}

row() {
  local name=$1 input=$2 expected_status=$3 expected_output=$4 stderr_match=$5
  local captured status output diagnostic
  name=${name//$'\n'/\\n}
  shift 5
  captured=$(feed "$input" | "$BASH" "$gate" "$@" 2>/dev/null; printf '\nSTATUS=%s' "$?")
  status=${captured##*$'\nSTATUS='}
  output=${captured%$'\nSTATUS='*}
  diagnostic=$({ feed "$input" | "$BASH" "$gate" "$@" >/dev/null; } 2>&1)
  if [[ $status == "$expected_status" && $output == "$expected_output" && $diagnostic == *"$stderr_match"* && -n $diagnostic ]]; then
    printf 'PASS %s\n' "$name"
  else
    printf 'FAIL %s (status=%s, stdout=%q, stderr=%q)\n' "$name" "$status" "$output" "$diagnostic"
    failures=$((failures + 1))
  fi
}

valid() { row "$1" "$2" 0 "$3" "$4" "${5:-1.2.3}" "${6:-24}" "${7:-false}" "${8:-$now}"; }
invalid() { row "$1" "$2" 1 '' '' "${3-1.2.3}" "${4-24}" "${5-false}" "${6-$now}"; }
change() { printf '%s' "$fixture" | jq -c --arg recent "$recent" --arg old "$old" "$1"; }

valid newer "$fixture" "$update" Updating
valid equal "$(change '.tag_name="v1.2.3"')" "$skip" 'already at'
for force in false true; do
  valid "lower-patch-$force" "$(change '.tag_name="v1.2.2"')" "$skip" '::warning::' 1.2.3 24 "$force"
  valid "lower-minor-$force" "$(change '.tag_name="v1.9.9"')" "$skip" '::warning::' 1.10.0 24 "$force"
  valid "lower-major-$force" "$(change '.tag_name="v1.99.99"')" "$skip" '::warning::' 2.0.0 24 "$force"
done
valid numeric "$(change '.tag_name="v1.10.0"')" $'skip=false\ntag=v1.10.0\n' Updating 1.9.0
valid newer-major "$(change '.tag_name="v2.0.0"')" $'skip=false\ntag=v2.0.0\n' Updating
valid newer-minor "$(change '.tag_name="v1.3.0"')" $'skip=false\ntag=v1.3.0\n' Updating
valid release-before-boundary "$(change '.published_at="2025-01-02T00:00:01Z"')" "$skip" 'release and is within'
valid release-at-boundary "$(change '.published_at="2025-01-02T00:00:00Z"')" "$update" Updating
valid updated-recent "$(change '.assets[0].updated_at=$recent')" "$skip" 'asset and is within'
valid updated-force "$(change '.assets[0].updated_at=$recent')" "$update" Updating 1.2.3 24 true
valid created-recent "$(change '.assets[0].created_at=$recent')" "$skip" 'asset and is within'
valid later-asset "$(change '.assets += [{created_at:$recent,updated_at:$old}]')" "$skip" 'asset and is within'
valid later-asset-updated "$(change '.assets += [{created_at:$old,updated_at:$recent}]')" "$skip" 'asset and is within'
valid future "$(change '.published_at="2025-01-03T00:00:01Z"')" "$skip" 'release and is within'
valid future-zero-hold "$(change '.published_at="2025-01-03T00:00:01Z"')" "$skip" 'release and is within' 1.2.3 0
valid future-force "$(change '.published_at="2025-01-03T00:00:01Z"')" "$update" Updating 1.2.3 24 true
valid zero-hold "$(change '.published_at="2025-01-03T00:00:00Z"')" "$update" Updating 1.2.3 0
valid release-force "$(change '.published_at="2025-01-03T00:00:00Z"')" "$update" Updating 1.2.3 24 true
valid leading-zero-arguments "$fixture" "$update" Updating 1.2.3 000024 false 001735862400
valid decimal-hold "$(change '.published_at="2025-01-02T02:00:00Z"')" "$skip" 'release and is within' 1.2.3 000024
valid decimal-epoch "$fixture" "$update" Updating 1.2.3 24 false 001735862400
valid zero-version "$(change '.tag_name="v0.0.1"')" $'skip=false\ntag=v0.0.1\n' Updating 0.0.0
valid maximum-components "$(change '.tag_name="v999999999.999999999.999999999"')" $'skip=false\ntag=v999999999.999999999.999999999\n' Updating

for tag in '1.2.4' 'v1.2' 'v1.2.4-rc1' 'v01.2.4' 'v1.02.4' 'v1.2.04' 'v1000000000.2.4' $'v1.2.4\n' 'v1.2.4"'; do
  invalid "tag-$tag" "$(printf '%s' "$fixture" | jq -c --arg tag "$tag" '.tag_name=$tag')"
done
for edit in \
  '.tag_name=null' '.tag_name=124' '.draft=true' 'del(.draft)' '.draft="false"' \
  '.prerelease=true' 'del(.prerelease)' '.prerelease="false"' \
  '.assets=[]' 'del(.assets)' '.assets={}' '.assets={file:.assets[0]}' '.assets=null' \
  'del(.assets[0].updated_at)' 'del(.assets[0].created_at)' \
  '.assets[0].updated_at=null' '.assets[0].created_at=1' \
  '.published_at=null' '.published_at=1' \
  '.published_at="2025-01-01T00:00:00+00:00"' \
  '.published_at="2025-01-01T00:00:00.000Z"' \
  '.published_at="2025-01-01T00:00:00Z\n"' \
  '.published_at="2025-1-1T00:00:00Z"' \
  '.published_at="2025-99-01T00:00:00Z"' \
  '.assets[0].created_at="invalid"' '.assets[0].updated_at="invalid"' \
  '.assets[0].created_at="2025-99-01T00:00:00Z"' \
  '.assets[0].updated_at="2025-99-01T00:00:00Z"' \
  '.assets += [{created_at:"invalid",updated_at:"invalid"}]'; do
  invalid "json-$edit" "$(change "$edit")"
done
invalid not-json 'not JSON'
for number in 01 -01 .1 1. +1 NaN Infinity -Infinity; do
  invalid "non-json-number-$number" "${fixture%\}},\"id\":$number}"
done
valid json-numbers-and-escapes "${fixture%\}},\"id\":-1.25e+2,\"body\":\"a\\\"b\\\\c\\n\\u0000\"}" "$update" Updating
invalid invalid-utf8 "${fixture%\}},\"body\":\""$'\377'"\"}"
valid unicode-replacement "${fixture%\}},\"body\":\""$'\357\277\275'"\"}" "$update" Updating
input_mode=escaped
invalid raw-nul "$fixture\\000"
input_mode=plain
invalid empty ''
invalid array '[]'
invalid array-containing-release "[$fixture]"
invalid scalar 'null'
invalid multiple "$fixture $fixture"
for current in '1.2' '01.2.3' '1.02.3' '1.2.03' '1000000000.2.3' $'1.2.3\n' ''; do
  invalid "current-$current" "$fixture" "$current"
done
for hours in abc -1 1.5 1000000 ''; do invalid "hours-$hours" "$fixture" 1.2.3 "$hours"; done
for force in yes TRUE ''; do invalid "force-$force" "$fixture" 1.2.3 24 "$force"; done
for epoch in abc -1 1.5 1000000000000 ''; do invalid "epoch-$epoch" "$fixture" 1.2.3 24 false "$epoch"; done
row missing-arguments "$fixture" 2 '' Usage 1.2.3 24 false
row extra-arguments "$fixture" 2 '' Usage 1.2.3 24 false "$now" extra

(( failures == 0 ))
