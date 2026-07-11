(* demo.sml - full-text search: tokenize/stem, build an inverted index over a
   small in-memory corpus, and run single-term, AND, OR, and phrase queries.
   Deterministic: identical output on every run and both compilers. *)

fun ints xs = String.concatWith "," (List.map Int.toString xs)

val () = print "FTS demo\n"

val () = print ("analyze \"Quick Foxes running!\" = ["
                ^ String.concatWith "," (Fts.analyze "Quick Foxes running!") ^ "]\n")

val docs =
  [ (1, "The quick brown fox jumps over the lazy dog")
  , (2, "A quick brown dog barks at the lazy fox")
  , (3, "The dog sleeps all day")
  , (4, "Foxes and dogs rarely get along")
  ]
val idx = Fts.build docs

val () = print ("search \"fox\"              = [" ^ ints (Fts.search idx "fox") ^ "]\n")
val () = print ("searchAll \"quick fox\"     = [" ^ ints (Fts.searchAll idx "quick fox") ^ "]\n")
val () = print ("searchAny \"cat fox\"       = [" ^ ints (Fts.searchAny idx "cat fox") ^ "]\n")
val () = print ("searchPhrase \"lazy dog\"   = [" ^ ints (Fts.searchPhrase idx "lazy dog") ^ "]\n")
val () = print ("searchPhrase \"lazy fox\"   = [" ^ ints (Fts.searchPhrase idx "lazy fox") ^ "]\n")
val () = print ("searchAll \"\" (empty query) = [" ^ ints (Fts.searchAll idx "") ^ "]\n")
