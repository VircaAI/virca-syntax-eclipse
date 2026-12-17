// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 WhaTap Labs
import org.eclipse.tm4e.core.grammar.*;
import org.eclipse.tm4e.core.registry.*;
import java.nio.file.*;
import java.util.*;

/** Tokenize a file with the plugin grammars (same engine as Eclipse TM4E) and check expectations. */
public class Tokenize {
    public static void main(String[] a) throws Exception {
        Path syn = Path.of(a[0]);
        Map<String, Path> g = Map.of(
            "source.actionbook", syn.resolve("actionbook.tmLanguage.json"),
            "source.actionflow", syn.resolve("actionflow.tmLanguage.json"),
            "text.html.markdown.actionpage", syn.resolve("actionpage.tmLanguage.json"));
        Registry reg = new Registry(new IRegistryOptions() {
            @Override public IGrammarSource getGrammarSource(String scope) {
                Path p = g.get(scope); return p == null ? null : IGrammarSource.fromFile(p);
            }
        });
        IGrammar gr = reg.loadGrammar(a[1]);
        List<String> lines = Files.readAllLines(Path.of(a[2]));
        boolean dump = a.length > 3 && a[3].equals("dump");
        IStateStack st = null;
        // collected: text -> innermost scopes (first occurrence)
        Map<String, String> seen = new LinkedHashMap<>();
        for (int n = 0; n < lines.size(); n++) {
            String line = lines.get(n);
            ITokenizeLineResult<IToken[]> r = gr.tokenizeLine(line, st, null);
            st = r.getRuleStack();
            for (IToken t : r.getTokens()) {
                String text = line.substring(t.getStartIndex(), Math.min(t.getEndIndex(), line.length()));
                if (text.isBlank()) continue;
                List<String> sc = t.getScopes();
                String inner = String.join(" > ", sc.subList(Math.max(1, sc.size() - 2), sc.size()));
                seen.putIfAbsent((n + 1) + ":" + text.strip(), String.join(" ", sc));
                if (dump) System.out.printf("%3d %-28s %s%n", n + 1, "'" + text + "'", inner);
            }
        }
        if (dump) return;
        int fail = 0;
        for (int i = 3; i + 1 < a.length; i += 2) {
            String want = a[i], scopePart = a[i + 1];
            Optional<Map.Entry<String, String>> hit = seen.entrySet().stream()
                .filter(e -> e.getKey().substring(e.getKey().indexOf(':') + 1).equals(want)).findFirst();
            boolean ok = hit.isPresent() && (scopePart.startsWith("!") ? !hit.get().getValue().contains(scopePart.substring(1)) : hit.get().getValue().contains(scopePart));
            if (!ok) fail++;
            System.out.printf("%s %-22s %-40s %s%n", ok ? "ok  " : "FAIL", want, scopePart, hit.map(e -> e.getKey() + "  [" + e.getValue() + "]").orElse("(not found)"));
        }
        System.exit(fail == 0 ? 0 : 1);
    }
}
