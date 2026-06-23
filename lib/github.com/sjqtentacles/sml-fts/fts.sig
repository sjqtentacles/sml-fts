signature FTS =
sig
  type index
  val build : (int * string) list -> index
  val search : index -> string -> int list
end
