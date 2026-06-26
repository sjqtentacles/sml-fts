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
  val () = checkStringList "stems each token" (["dog","runn"], F.analyze "dogs running")
  val () = checkStringList "empty -> []" ([], F.analyze "   ")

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
in Harness.run () end end
