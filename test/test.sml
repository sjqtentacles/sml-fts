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
  (* "dogs" stems to "dog", matching docs 2 and 3 *)
  val () = checkIntList "plural query stems" ([2,3], F.search idx "dogs")
in Harness.run () end end
