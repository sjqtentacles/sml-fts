structure Fts :> FTS =
struct
  type index = InvertedIndex.t

  (* Split on any non-alphanumeric character, lowercase, drop empties, stem. *)
  fun analyze s =
    let val lowered = String.map Char.toLower s
        val raw = String.tokens (fn c => not (Char.isAlphaNum c)) lowered
    in List.map Stemmer.porter raw end

  fun build docs =
    List.foldl (fn ((id, t), idx) => InvertedIndex.addDoc idx id (analyze t))
               InvertedIndex.empty docs

  fun search idx q =
    case analyze q of
        [] => []
      | t :: _ => InvertedIndex.postings idx t

  fun searchAll idx q =
    case analyze q of
        [] => InvertedIndex.query idx (InvertedIndex.Not (InvertedIndex.Term "\000nope\000"))
      | t :: ts =>
          let val expr = List.foldl
                (fn (term, acc) => InvertedIndex.And (acc, InvertedIndex.Term term))
                (InvertedIndex.Term t) ts
          in InvertedIndex.query idx expr end

  fun searchAny idx q =
    case analyze q of
        [] => []
      | t :: ts =>
          let val expr = List.foldl
                (fn (term, acc) => InvertedIndex.Or (acc, InvertedIndex.Term term))
                (InvertedIndex.Term t) ts
          in InvertedIndex.query idx expr end

  fun searchPhrase idx q =
    InvertedIndex.query idx (InvertedIndex.Phrase (analyze q))
end
