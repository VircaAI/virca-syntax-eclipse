#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 WhaTap Labs
# Build the Eclipse plugin jar. Grammars, language configurations and samples are copied from
# ../virca-syntax-vscode (the single source) so the editors never drift.
set -e
cd "$(dirname "$0")"
V=../virca-syntax-vscode
for g in actionbook actionflow actionpage; do
  cp "$V/syntaxes/$g.tmLanguage.json" "syntaxes/$g.tmLanguage.json"
done
cp "$V/language-configuration.json" language-configurations/book.language-configuration.json
cp "$V/language-configuration.json" language-configurations/flow.language-configuration.json
cp "$V/page-language-configuration.json" language-configurations/page.language-configuration.json
cp "$V/samples/example.book" "$V/samples/example.flow" "$V/samples/example.page" samples/
VERSION=$(sed -n 's/^Bundle-Version: *//p' META-INF/MANIFEST.MF | tr -d '\r')
OUT=ai.virca.open.editor_${VERSION}.jar
rm -f "$OUT"
jar cfm "$OUT" META-INF/MANIFEST.MF plugin.xml syntaxes language-configurations samples icons themes
echo "built $OUT"
