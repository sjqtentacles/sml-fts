structure Fts :> FTS =
struct
  type index = InvertedIndex.t
  fun tokens s = String.tokens Char.isSpace s
  fun build docs =
    List.foldl (fn ((id,t), idx) => InvertedIndex.addDoc idx id (List.map Stemmer.porter (tokens t))) InvertedIndex.empty docs
  fun search idx q =
    InvertedIndex.query idx (InvertedIndex.Term (Stemmer.porter q))
end
