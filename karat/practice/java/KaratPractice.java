import java.util.*;

/**
 * Karat-style Java practice: six problems in the multi-part format Karat often uses
 * (solve part 1, then the interviewer extends it). Each problem has a worked answer and
 * a check in main().
 *
 * Run (Java 11+, no build tool needed):   java KaratPractice.java
 *
 * How to practise: read the problem in problems.md, set a 20-minute timer, write your own
 * version in an empty file while talking out loud, then compare with the answer here.
 */
public class KaratPractice {

    // ------------------------------------------------------------------------------------
    // P1. Click counts by domain.
    // Input: lines like "900,google.com" and "60,mail.yahoo.com".
    // Part 1: total clicks for every domain AND every parent domain
    //         ("mail.yahoo.com" also counts toward "yahoo.com" and "com").
    // Part 2: the top N domains by clicks (ties broken alphabetically).
    // Time: O(lines x parts per domain).
    // ------------------------------------------------------------------------------------
    static Map<String, Integer> domainCounts(List<String> lines) {
        Map<String, Integer> counts = new HashMap<>();
        for (String line : lines) {
            String[] parts = line.split(",");
            int clicks = Integer.parseInt(parts[0].trim());
            String domain = parts[1].trim();
            while (true) {
                counts.merge(domain, clicks, Integer::sum);
                int dot = domain.indexOf('.');
                if (dot < 0) break;
                domain = domain.substring(dot + 1);
            }
        }
        return counts;
    }

    static List<String> topDomains(Map<String, Integer> counts, int n) {
        List<String> keys = new ArrayList<>(counts.keySet());
        keys.sort((a, b) -> counts.get(b).equals(counts.get(a))
                ? a.compareTo(b) : counts.get(b) - counts.get(a));
        return keys.subList(0, Math.min(n, keys.size()));
    }

    // ------------------------------------------------------------------------------------
    // P2. Badge log.
    // Input: records [name, "enter"|"exit"] in time order. Everyone starts outside and
    // should be outside at the end.
    // Return two sorted lists:
    //   [0] people who entered without exiting (entered twice in a row, or still inside at the end)
    //   [1] people who exited without entering (exit while already outside)
    // ------------------------------------------------------------------------------------
    static List<List<String>> badgeProblems(String[][] records) {
        Set<String> inside = new HashSet<>();
        Set<String> enterNoExit = new TreeSet<>();
        Set<String> exitNoEnter = new TreeSet<>();
        for (String[] r : records) {
            String name = r[0];
            if (r[1].equals("enter")) {
                if (!inside.add(name)) enterNoExit.add(name);   // already inside
            } else {
                if (!inside.remove(name)) exitNoEnter.add(name); // was not inside
            }
        }
        enterNoExit.addAll(inside); // never left
        return List.of(new ArrayList<>(enterNoExit), new ArrayList<>(exitNoEnter));
    }

    // ------------------------------------------------------------------------------------
    // P3. Shared courses.
    // Input: pairs [studentId, course]. For every pair of students, list the courses
    // both take (empty list if none). Key the result as "id1,id2" with id1 < id2.
    // ------------------------------------------------------------------------------------
    static Map<String, List<String>> sharedCourses(String[][] pairs) {
        Map<String, Set<String>> byStudent = new TreeMap<>();
        for (String[] p : pairs) byStudent.computeIfAbsent(p[0], k -> new TreeSet<>()).add(p[1]);
        List<String> ids = new ArrayList<>(byStudent.keySet());
        Map<String, List<String>> result = new TreeMap<>();
        for (int i = 0; i < ids.size(); i++) {
            for (int j = i + 1; j < ids.size(); j++) {
                Set<String> common = new TreeSet<>(byStudent.get(ids.get(i)));
                common.retainAll(byStudent.get(ids.get(j)));
                result.put(ids.get(i) + "," + ids.get(j), new ArrayList<>(common));
            }
        }
        return result;
    }

    // ------------------------------------------------------------------------------------
    // P4. Which word can be built from these letters? (each letter used at most once)
    // Return the first word in the list that fits, or null.
    // Uses a 26-slot count array; say "assuming lowercase a-z" out loud, it's a clarifying question.
    // ------------------------------------------------------------------------------------
    static String buildableWord(List<String> words, String letters) {
        int[] have = new int[26];
        for (char c : letters.toCharArray()) have[c - 'a']++;
        for (String w : words) {
            int[] need = new int[26];
            boolean ok = true;
            for (char c : w.toCharArray()) {
                if (++need[c - 'a'] > have[c - 'a']) { ok = false; break; }
            }
            if (ok) return w;
        }
        return null;
    }

    // ------------------------------------------------------------------------------------
    // P5. Longest common run of pages two users visited in the same order (contiguous).
    // Classic dynamic programming: dp[i][j] = length of the common run ending at a[i-1], b[j-1].
    // Time and space O(n*m).
    // ------------------------------------------------------------------------------------
    static List<String> longestCommonRun(List<String> a, List<String> b) {
        int[][] dp = new int[a.size() + 1][b.size() + 1];
        int best = 0, endA = 0;
        for (int i = 1; i <= a.size(); i++) {
            for (int j = 1; j <= b.size(); j++) {
                if (a.get(i - 1).equals(b.get(j - 1))) {
                    dp[i][j] = dp[i - 1][j - 1] + 1;
                    if (dp[i][j] > best) { best = dp[i][j]; endA = i; }
                }
            }
        }
        return a.subList(endA - best, endA);
    }

    // ------------------------------------------------------------------------------------
    // P6. Account balances from a transaction feed (close to Sudha's banking work).
    // Input: lines "accountId,amount" in time order; amounts are signed.
    // Part 1: final balance per account (start at 0), sorted by account id.
    // Part 2: accounts whose balance ever went below zero, in the order they first did.
    // Part 3 (talk about it): bad lines such as "A1,abc": skip and count them, don't crash.
    // ------------------------------------------------------------------------------------
    static Map<String, Long> balances(List<String> feed, List<String> wentNegative, List<String> badLines) {
        Map<String, Long> bal = new TreeMap<>();
        Set<String> seenNegative = new LinkedHashSet<>();
        for (String line : feed) {
            String[] p = line.split(",");
            if (p.length != 2) { badLines.add(line); continue; }
            long amount;
            try {
                amount = Long.parseLong(p[1].trim());
            } catch (NumberFormatException e) {
                badLines.add(line);
                continue;
            }
            long now = bal.merge(p[0].trim(), amount, Long::sum);
            if (now < 0) seenNegative.add(p[0].trim());
        }
        wentNegative.addAll(seenNegative);
        return bal;
    }

    // ------------------------------------------------------------------------------------
    // Checks. Run the file: every line should say PASS.
    // ------------------------------------------------------------------------------------
    public static void main(String[] args) {
        Map<String, Integer> dc = domainCounts(List.of(
                "900,google.com", "60,mail.yahoo.com", "10,mobile.sports.yahoo.com",
                "40,sports.yahoo.com", "300,yahoo.com", "10,stackoverflow.com", "2,en.wikipedia.org"));
        check("P1 com", dc.get("com"), 1320);
        check("P1 yahoo.com", dc.get("yahoo.com"), 410);
        check("P1 sports.yahoo.com", dc.get("sports.yahoo.com"), 50);
        check("P1 org", dc.get("org"), 2);
        check("P1 top 3", topDomains(dc, 3), List.of("com", "google.com", "yahoo.com"));

        String[][] log = {
                {"Ravi", "enter"}, {"Mei", "exit"}, {"Ravi", "exit"}, {"Ana", "enter"},
                {"Ana", "enter"}, {"Ana", "exit"}, {"Joe", "enter"}, {"Mei", "enter"}, {"Mei", "exit"}};
        List<List<String>> bp = badgeProblems(log);
        check("P2 entered without exit", bp.get(0), List.of("Ana", "Joe"));
        check("P2 exited without enter", bp.get(1), List.of("Mei"));

        Map<String, List<String>> sc = sharedCourses(new String[][]{
                {"58", "Linear Algebra"}, {"94", "Art History"}, {"94", "Operating Systems"},
                {"17", "Software Design"}, {"58", "Mechanics"}, {"58", "Economics"},
                {"17", "Linear Algebra"}, {"17", "Political Science"}, {"94", "Economics"}});
        check("P3 17,58", sc.get("17,58"), List.of("Linear Algebra"));
        check("P3 58,94", sc.get("58,94"), List.of("Economics"));
        check("P3 17,94", sc.get("17,94"), List.of());

        List<String> words = List.of("cat", "baby", "dog", "bird", "car", "ax");
        check("P4 tcabnihjs", buildableWord(words, "tcabnihjs"), "cat");
        check("P4 tbcanihjs", buildableWord(words, "tbcanihjs"), "cat");
        check("P4 baykkjl", buildableWord(words, "baykkjl"), null);
        check("P4 bbabylkkj", buildableWord(words, "bbabylkkj"), "baby");
        check("P4 ccc", buildableWord(words, "ccc"), null);
        check("P4 breadmaking", buildableWord(words, "breadmaking"), "bird");

        check("P5", longestCommonRun(
                List.of("/home", "/register", "/login", "/user", "/one", "/two"),
                List.of("/home", "/red", "/login", "/user", "/one", "/pink")),
                List.of("/login", "/user", "/one"));
        check("P5 none", longestCommonRun(List.of("/a"), List.of("/b")), List.of());

        List<String> neg = new ArrayList<>(), bad = new ArrayList<>();
        Map<String, Long> bal = balances(List.of(
                "A1,100", "B2,50", "A1,-150", "C3,-5", "B2,-20", "A1,80", "A1,abc", "C3,10", "oops"), neg, bad);
        check("P6 balances", bal.toString(), "{A1=30, B2=30, C3=5}");
        check("P6 went negative", neg, List.of("A1", "C3"));
        check("P6 bad lines", bad, List.of("A1,abc", "oops"));
    }

    static void check(String label, Object got, Object want) {
        System.out.println((Objects.equals(got, want) ? "PASS " : "FAIL ") + label
                + (Objects.equals(got, want) ? "" : "  got " + got + " want " + want));
    }
}
