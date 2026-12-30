structure Tests = struct open Harness structure F = Fts
fun run () = let
  val idx = F.build [(1,"quick fox"),(2,"slow dog"),(3,"quick dog")]
  val () = section "term search over inverted index"
  val () = checkIntList "docs with quick" ([1,3], F.search idx "quick")
  val () = checkIntList "docs with dog" ([2,3], F.search idx "dog")
  val () = checkIntList "docs with fox" ([1], F.search idx "fox")
  val () = checkIntList "docs with slow" ([2], F.search idx "slow")

  val () = section "absent term and empty index"
  val () = checkIntList "missing term -> none" ([], F.search idx "cat")
  val () = checkIntList "empty index -> none" ([], F.search (F.build []) "quick")

  val () = section "porter stemming is applied to query and docs"
  val () = checkIntList "plural query stems" ([2,3], F.search idx "dogs")

  val () = section "analyze: lowercase + strip punctuation + stem"
  val () = checkStringList "lowercases" (["quick","fox"], F.analyze "Quick FOX")
  val () = checkStringList "strips punctuation" (["dog","cat"], F.analyze "dog, cat!")
  val () = checkStringList "stems each token" (["dog","run"], F.analyze "dogs running")
  val () = checkStringList "empty -> []" ([], F.analyze "   ")

  val () = checkIntList "plural in -es" ([1], F.search (F.build [(1,"foxes"),(2,"box")]) "fox")
  val () = checkIntList "short words are not cut to one letter" ([], F.search (F.build [(1,"red")]) "ring")

  val () = section "punctuation in indexed docs is matched"
  val pidx = F.build [(1,"Hello, World!"),(2,"goodbye world")]
  val () = checkIntList "world matches both despite punctuation"
             ([1,2], F.search pidx "world")
  val () = checkIntList "hello matches doc 1" ([1], F.search pidx "Hello")

  val () = section "searchAll (AND)"
  val () = checkIntList "quick AND dog -> [3]" ([3], F.searchAll idx "quick dog")
  val () = checkIntList "quick AND fox -> [1]" ([1], F.searchAll idx "quick fox")
  val () = checkIntList "dog AND cat -> []" ([], F.searchAll idx "dog cat")
  val () = checkIntList "empty query matches all" ([1,2,3], F.searchAll idx "")

  val () = section "searchAny (OR)"
  val () = checkIntList "fox OR slow -> [1,2]" ([1,2], F.searchAny idx "fox slow")
  val () = checkIntList "quick OR dog -> [1,2,3]" ([1,2,3], F.searchAny idx "quick dog")
  val () = checkIntList "cat OR bird -> []" ([], F.searchAny idx "cat bird")
  val () = checkIntList "empty query matches none" ([], F.searchAny idx "")

  val () = section "searchPhrase"
  val phr = F.build [(1,"the quick brown fox"),(2,"a quick fox"),(3,"brown quick fox")]
  val () = checkIntList "phrase 'quick brown' -> [1]" ([1], F.searchPhrase phr "quick brown")
  val () = checkIntList "phrase 'quick fox' -> [2,3]" ([2,3], F.searchPhrase phr "quick fox")
  val () = checkIntList "phrase 'brown fox' -> [1]" ([1], F.searchPhrase phr "brown fox")

  val () = section "tokens the stemmer would erase are kept"
  val poss = F.build [(1,"the dog's bone"),(2,"dog bone"),(3,"cat")]
  val () = checkStringList "possessive" (["dog","s"], F.analyze "dog's")
  val () = checkStringList "s, ed, ing" (["s","ed","ing"], F.analyze "S ed ing")
  val () = checkIntList "searchAll possessive" ([1], F.searchAll poss "dog's")
  val () = checkIntList "searchPhrase possessive" ([1], F.searchPhrase poss "dog's bone")
  val () = checkIntList "searchAny possessive" ([1,2], F.searchAny poss "dog's")
  val () = checkIntList "dotted abbreviation" ([1], F.searchAll (F.build [(1,"U.S. law"),(2,"law")]) "U.S. law")
  val () = checkIntList "query 'ing' is not match-all" ([], F.searchAll poss "ing")

  val () = section "UTF-8 letters stay in terms"
  val () = checkStringList "accented word is one term" (["na\195\175v"], F.analyze "Na\195\175ve")
  val () = checkIntList "accented search" ([1], F.search (F.build [(1,"na\195\175ve"),(2,"na ve")]) "na\195\175ve")
  val () = checkIntList "non-ASCII searchAll is not match-all" ([], F.searchAll idx "\230\157\177\228\186\172")
  val () = checkIntList "non-ASCII searchPhrase is not match-all" ([], F.searchPhrase idx "\230\157\177\228\186\172")
  val () = checkStringList "curly quotes and dashes separate"
             (["dog","s","quick","fox"], F.analyze "dog\226\128\153s \226\128\156quick\226\128\157\226\128\148fox\226\128\166")
  val () = checkStringList "no-break space and guillemets separate"
             (["a","b"], F.analyze "\194\171a\194\160b\194\187")
  val () = checkStringList "truncated UTF-8 at end is kept" (["a\226\128"], F.analyze "a\226\128")

  val () = section "symbols, emoji and other punctuation separate"
  fun splits name (want, text) = checkStringList name (want, F.analyze text)
  val () = splits "byte order mark" (["hello","world"], "\239\187\191hello world")
  val () = splits "trademark and euro" (["java","5"], "Java\226\132\162 5\226\130\172")
  val () = splits "arrow" (["a","b"], "a\226\134\146b")
  val () = splits "multiplication and division signs" (["3","4","5"], "3\195\1514\195\1835")
  val () = splits "emoji" (["hello","x"], "hello\240\159\145\141x")
  val () = splits "emoji joined by U+200D" (["hello"], "hello \240\159\145\169\226\128\141\240\159\146\187")
  val () = splits "ideographic space and full stop" (["hello","world"], "hello\227\128\128world\227\128\130")
  val () = splits "fullwidth exclamation mark" (["hi"], "hi\239\188\129")
  val () = splits "U+200D inside a word is kept" (["a\226\128\141b"], "a\226\128\141b")
  val () = splits "iteration mark U+3005 is a letter" (["\228\186\186\227\128\133"], "\228\186\186\227\128\133")
  val () = splits "letters around the separators are kept"
             (["\195\150\195\152","\226\176\128","\239\188\161"], "\195\150\195\152 \226\176\128 \239\188\161")
in Harness.run () end end
