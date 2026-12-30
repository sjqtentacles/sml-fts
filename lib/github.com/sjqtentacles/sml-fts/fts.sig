signature FTS =
sig
  type index

  (* Tokenize text into lowercased, punctuation-stripped, Porter-stemmed terms.
     The same normalization is applied to documents and queries. Terms are
     never empty. Non-ASCII UTF-8 letters are kept in terms byte for byte (only
     ASCII is lowercased). ASCII, Latin-1, CJK and fullwidth punctuation,
     symbols (currency, arrows, trademark...), emoji and a byte order mark
     separate terms. *)
  val analyze : string -> string list

  (* `build docs` indexes a list of (docId, text) pairs. *)
  val build : (int * string) list -> index

  (* Single-term search (the query is analyzed; only its first term is used if
     it produces several). Doc ids ascending. *)
  val search : index -> string -> int list

  (* `searchAll idx q` returns docs containing ALL of the query's terms (AND).
     An empty query matches every indexed document. *)
  val searchAll : index -> string -> int list

  (* `searchAny idx q` returns docs containing ANY of the query's terms (OR).
     An empty query matches nothing. *)
  val searchAny : index -> string -> int list

  (* `searchPhrase idx q` returns docs containing the query's terms as a
     contiguous, in-order run. *)
  val searchPhrase : index -> string -> int list
end
