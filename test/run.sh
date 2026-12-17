#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 WhaTap Labs
# Tokenize the samples with the plugin grammars using the TM4E engine Eclipse uses, and check scopes.
# Needs TM4E core and its deps in the Eclipse shared bundle pool (default ~/.p2/pool/plugins).
set -e
cd "$(dirname "$0")"
POOL=${P2_POOL:-$HOME/.p2/pool/plugins}
pick() { ls "$POOL" | grep "^$1_" | sort -V | tail -1; }
CP=""
for b in org.eclipse.tm4e.core com.google.gson org.jcodings org.joni org.snakeyaml.engine org.apache.batik.css org.apache.batik.util; do
  j=$(pick $b); [ -n "$j" ] || { echo "missing bundle $b in $POOL"; exit 1; }
  CP="$CP:$POOL/$j"
done
(cd .. && ./build.sh >/dev/null)
javac -d out -cp "$CP" Tokenize.java
run() { java -cp "$CP:out" Tokenize ../syntaxes "$@"; }
run source.actionbook ../samples/example.book \
  '@name' keyword.other.documentation \
  'ACTION' keyword.control.block \
  'STEP' keyword.control.block \
  'lock' variable.parameter.step-option \
  'let' storage.type.actionbook \
  'param' support.function.builtin \
  'disk_used_pct' entity.name.function \
  '"""' string.quoted.triple \
  '>=' keyword.operator.comparison \
  'ROLLBACK' keyword.control.block
run source.actionflow ../samples/example.flow \
  'book_start' support.function.builtin.actionflow \
  'book_wait' support.function.builtin.actionflow \
  'timeout' variable.parameter.step-option
run text.html.markdown.actionpage ../samples/example.page \
  '{%@' keyword.control.directive \
  '@name' storage.type.annotation \
  'host_disk_review' string.unquoted.directive-value \
  '// SPDX-License-Identifier: Apache-2.0' comment.line \
  'let' storage.type.actionbook \
  'query' support.function.page \
  'has %} inside string' string.quoted.double.actionbook \
  'Disk Review —' markup.heading \
  '{%=' keyword.control.template \
  'oname' source.actionbook.embedded \
  '**bold**' markup.bold \
  '[!WARNING]' keyword.other.alert \
  'fmt' support.function.page \
  'for' keyword.control.actionbook \
  '!' keyword.operator.logical \
  '`{% not code %}`' markup.inline.raw \
  '\{%' constant.character.escape \
  '{"v":1, "x": "{% not code %}"}' markup.raw.block \
  '***' meta.separator \
  'table' support.function.page \
  '-' punctuation.definition.list \
  'report' entity.name.function.actionpage
