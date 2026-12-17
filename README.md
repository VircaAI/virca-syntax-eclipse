# VIRCA Editor for Eclipse (.book, .flow, .page)

Syntax highlighting for ActionBook (`.book` (`.act`)), ActionFlow (`.flow`) and ActionPage
(`.page` (`.actdoc`)) in Eclipse. It is a plugin without Java code: it registers three content types,
opens them in **VIRCA Editor** (the Generic Editor implementation under its own name and icon), and adds
TextMate grammars that **TM4E** draws.

| Files | Content type | Grammar |
|---|---|---|
| `.book`, `.act` | `ai.virca.open.book` | `source.actionbook` |
| `.flow` | `ai.virca.open.flow` | `source.actionflow` |
| `.page`, `.actdoc` | `ai.virca.open.page` | `text.html.markdown.actionpage` |

The grammars, language configurations and samples are copied from `../virca-syntax-vscode` by
`build.sh` (single source); see its README for what each grammar highlights. Do not edit the copies in
`syntaxes/`, `language-configurations/` or `samples/`.

## Requirements
Eclipse with TM4E and the Generic Editor. Eclipse IDE packages from 2023-12 on ship them.
Older Eclipse: install TM4E from `https://download.eclipse.org/tm4e/releases/latest/`.

## Build
```sh
./build.sh            # → ai.virca.open.editor_<version>.jar
```

## Install
1. Remove an older `ai.virca.open.editor_*.jar` from `dropins`, then copy the new jar into the Eclipse
   `dropins` folder (macOS: `Eclipse.app/Contents/Eclipse/dropins/`).
2. Restart Eclipse (`-clean` once if the editor does not change).
3. Open a `.book` / `.flow` / `.page` file; it opens in **VIRCA Editor**. If an old association wins,
   use *Open With → VIRCA Editor* once.

Colors: the plugin ships **VIRCA Light** (high contrast on a white editor) and associates it with these
grammars only; dark mode uses TM4E's Dark theme. Change it in *Preferences → TextMate → Theme*.

## Test
```sh
test/run.sh           # builds, tokenizes samples/ with the TM4E engine and checks the scopes
```
It needs the TM4E core bundles in the Eclipse shared bundle pool (`~/.p2/pool/plugins`, or set `P2_POOL`).

License: Apache-2.0 (`SPDX-License-Identifier: Apache-2.0`).

## License

Copyright (c) 2026 WhaTap Labs. The copyright is held by WhaTap Labs.
Licensed under the Apache License 2.0; see [LICENSE](LICENSE) and [NOTICE](NOTICE).
