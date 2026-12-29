structure Fts :> FTS =
struct
  type index = InvertedIndex.t

  (* Blank out the UTF-8 punctuation that ordinary prose mixes with ASCII words:
     U+0080-U+00BF except the letters U+00AA, U+00B5 and U+00BA (so no-break
     space and guillemets), and U+2000-U+206F except the word-internal joiners
     U+200C and U+200D (so curly quotes, dashes and the ellipsis). *)
  fun blankPunct s =
    let
      val n = String.size s
      fun at i = if i < n then Char.ord (String.sub (s, i)) else 0
      fun isCont b = b >= 0x80 andalso b <= 0xBF
      fun punctLen i =
        case at i of
            0xC2 =>
              let val b = at (i + 1)
              in if isCont b andalso b <> 0xAA andalso b <> 0xB5 andalso b <> 0xBA
                 then 2 else 0 end
          | 0xE2 =>
              let val b = at (i + 1) and c = at (i + 2)
              in if (b = 0x80 andalso isCont c andalso c <> 0x8C andalso c <> 0x8D)
                    orelse (b = 0x81 andalso c >= 0x80 andalso c <= 0xAF)
                 then 3 else 0 end
          | _ => 0
      fun go (i, acc) =
        if i >= n then String.implode (List.rev acc)
        else case punctLen i of
                 0 => go (i + 1, String.sub (s, i) :: acc)
               | k => go (i + k, #" " :: acc)
    in go (0, []) end

  (* Bytes >= 0x80 belong to UTF-8 letters and stay inside tokens untouched. *)
  fun isTokenChar c = Char.isAlphaNum c orelse Char.ord c >= 0x80

  (* The index treats the empty term as matching nothing, so a token that the
     stemmer would reduce to "" (the "s" of "dog's") is kept as it is. *)
  fun stem tok = case Stemmer.porter tok of "" => tok | t => t

  (* Split on separators, lowercase ASCII, drop empties, stem. *)
  fun analyze s =
    let val lowered = String.map Char.toLower (blankPunct s)
        val raw = String.tokens (not o isTokenChar) lowered
    in List.map stem raw end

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
