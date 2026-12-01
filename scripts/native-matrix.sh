#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
mvn_cmd="${MVN:-mvn}"
mkdir -p target/native-matrix
for profile in fs-10.8.0 fs-r8; do
  for kind in unchanged control; do
    if [[ "$kind" == unchanged ]]; then input="$root/src/main/resources/sample.xhtml"
    else input="$root/native-matrix/control.xhtml"; fi
    "$mvn_cmd" -B -ntp -f native-matrix/pom.xml -P"$profile" compile exec:java \
      -Dexec.mainClass=example.pdf.NativeRender \
      "-Dexec.args=\"$input\" \"$root/target/fonts\" \"$root/target/native-matrix/$profile-$kind.pdf\""
  done
done
