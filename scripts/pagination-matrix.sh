#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:+$JAVA_TOOL_OPTIONS }-Djava.awt.headless=true"
mvn_cmd="${MVN:-mvn}"
input="$root/pagination-matrix/pagination.xhtml"
fonts="$root/target/fonts"
out="$root/target/pagination-matrix"
mkdir -p "$out"
before="$(shasum -a 256 "$input")"
for profile in fs-r8 fs-10.8.0; do
  "$mvn_cmd" -B -ntp -f native-matrix/pom.xml -P"$profile" compile exec:java \
    -Dexec.mainClass=example.pdf.NativeRender \
    "-Dexec.args=\"$input\" \"$fonts\" \"$out/$profile.pdf\""
done
"$mvn_cmd" -B -ntp -f openhtml-matrix/pom.xml compile exec:java \
  -Dexec.mainClass=example.pdf.OpenHtmlRender \
  "-Dexec.args=\"$input\" \"$fonts\" \"$out\""
test "$before" = "$(shasum -a 256 "$input")"
printf 'Unchanged input: %s\n' "$before"
