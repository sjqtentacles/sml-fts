structure Fts :> FTS =
struct
  type index = InvertedIndex.t

  (* Code points that separate words although they are not ASCII: punctuation,
     symbols and emoji that appear next to ASCII words in ordinary text. *)
  fun isSeparator cp =
    let fun within (lo, hi) = cp >= lo andalso cp <= hi
    in
      (within (0x80, 0xBF)                (* Latin-1, but not its letters *)
         andalso cp <> 0xAA andalso cp <> 0xB5 andalso cp <> 0xBA)
      orelse cp = 0xD7 orelse cp = 0xF7   (* multiplication, division signs *)
      orelse within (0x2000, 0x2BFF)      (* punctuation, currency, arrows... *)
      orelse within (0x3000, 0x3003) orelse within (0x3008, 0x3020)
      orelse cp = 0x3030                  (* CJK space and punctuation *)
      orelse within (0xFE00, 0xFE6F)      (* variation selectors, small forms *)
      orelse cp = 0xFEFF                  (* byte order mark *)
      orelse within (0xFF01, 0xFF0F) orelse within (0xFF1A, 0xFF20)
      orelse within (0xFF3B, 0xFF40) orelse within (0xFF5B, 0xFF65)
      orelse within (0xFFE0, 0xFFFD)      (* fullwidth forms, specials *)
      orelse within (0x1F000, 0x1FAFF)    (* emoji and pictographs *)
    end

  (* Replace each UTF-8 separator by a space. The joiners U+200C and U+200D are
     part of a word when they follow one of its characters. *)
  fun blankPunct s =
    let
      val n = String.size s
      fun at i = if i < n then Char.ord (String.sub (s, i)) else 0
      (* The code point at `i` and its length; (0, 1) if not well-formed. *)
      fun decode i =
        let
          val b = at i
          fun tail (k, len, cp) =
            if k = len then (cp, len)
            else let val c = at (i + k)
                 in if c >= 0x80 andalso c <= 0xBF
                    then tail (k + 1, len, cp * 64 + (c - 0x80)) else (0, 1) end
        in
          if b >= 0xC2 andalso b <= 0xDF then tail (1, 2, b - 0xC0)
          else if b >= 0xE0 andalso b <= 0xEF then tail (1, 3, b - 0xE0)
          else if b >= 0xF0 andalso b <= 0xF4 then tail (1, 4, b - 0xF0)
          else (0, 1)
        end
      fun inWord (c :: _) = Char.isAlphaNum c orelse Char.ord c >= 0x80
        | inWord [] = false
      fun copy (_, 0, acc) = acc
        | copy (i, k, acc) = copy (i + 1, k - 1, String.sub (s, i) :: acc)
      fun go (i, acc) =
        if i >= n then String.implode (List.rev acc)
        else
          let
            val (cp, len) = decode i
            val joins = (cp = 0x200C orelse cp = 0x200D) andalso inWord acc
          in
            if isSeparator cp andalso not joins then go (i + len, #" " :: acc)
            else go (i + len, copy (i, len, acc))
          end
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
