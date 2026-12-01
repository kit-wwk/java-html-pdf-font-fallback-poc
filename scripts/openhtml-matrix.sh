#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
"${MVN:-mvn}" -B -ntp -f openhtml-matrix/pom.xml compile exec:java \
  -Dexec.mainClass=example.pdf.OpenHtmlRender \
  "-Dexec.args=\"$root/src/main/resources/sample.xhtml\" \"$root/target/fonts\" \"$root/target/openhtml-matrix\""
