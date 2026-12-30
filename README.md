# sml-fts

[![CI](https://github.com/sjqtentacles/sml-fts/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-fts/actions/workflows/ci.yml)

A small full-text search index for Standard ML. Analyzes documents
(lowercasing, punctuation-stripping tokenization, and **Porter stemming** via
`sml-stemmer`) and stores postings in an inverted index (`sml-invertedindex`),
supporting single-term, boolean AND/OR, and phrase queries.

## API

```sml
val idx = Fts.build [(1, "quick fox"), (2, "slow dog"), (3, "quick dog")]
Fts.search idx "quick"   (* [1, 3] *)
Fts.search idx "dogs"    (* [2, 3] — query is stemmed: "dogs" -> "dog" *)
```

- `analyze text` — the normalization pipeline (lowercase, split on
  punctuation and spaces, Porter-stem). Applied identically to documents and
  queries. A token the stemmer would erase (the `s` of `dog's`) is kept as is.
- `build docs` — index a list of `(docId, text)` pairs.
- `search idx term` — single-term lookup; returns ids of documents containing it.
- `searchAll idx q` — documents containing **all** of `q`'s terms (AND). An empty
  query matches every indexed document.
- `searchAny idx q` — documents containing **any** of `q`'s terms (OR). An empty
  query matches nothing.
- `searchPhrase idx q` — documents containing `q`'s terms as a contiguous,
  in-order run.

```sml
Fts.analyze "Quick, FOXES!"      (* ["quick", "fox"]  — lowercased, depunctuated, stemmed *)

Fts.searchAll idx "quick dog"    (* [3]      — both terms *)
Fts.searchAny idx "fox slow"     (* [1, 2]   — either term *)

val phr = Fts.build [(1, "the quick brown fox"), (2, "a quick fox")]
Fts.searchPhrase phr "quick brown"   (* [1] *)
Fts.searchPhrase phr "quick fox"     (* [2] *)
```

Both documents and queries pass through the same analyzer, so `"Dogs!"` matches
a document containing `"dog"`.

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
tokenizes a string, builds an inverted index over a small in-memory corpus,
and runs single-term, AND, OR, and phrase queries against it (output is
byte-identical under MLton and Poly/ML):

```
FTS demo
analyze "Quick Foxes running!" = [quick,foxe,runn]
search "fox"              = [1,2]
searchAll "quick fox"     = [1,2]
searchAny "cat fox"       = [1,2]
searchPhrase "lazy dog"   = [1]
searchPhrase "lazy fox"   = [2]
searchAll "" (empty query) = [1,2,3,4]
```

## Scope and limitations

- Returns matching document ids only; no BM25/TF-IDF score is exposed by this
  facade (use `sml-bm25` for ranking).
- Tokenization splits on non-alphanumeric ASCII characters and on non-ASCII
  punctuation, symbols and emoji (curly quotes, dashes, no-break space, `€`,
  `™`, arrows, CJK and fullwidth punctuation). Other UTF-8 characters stay in their word byte for byte, without case folding or
  normalization, so text in a script without spaces is one term; there is no
  stop-word removal, no Unicode-aware segmentation, and the Porter stemmer is
  the `sml-stemmer` subset (e.g. `"running"` -> `"runn"`).

## Installing with smlpkg

```sh
smlpkg add github.com/sjqtentacles/sml-fts
smlpkg sync
```

Reference from your `.mlb`:

```
lib/github.com/sjqtentacles/sml-fts/fts.mlb
```

## Building and testing

```sh
make test        # MLton
make test-poly   # Poly/ML
make all-tests   # both
make clean
```

## Project layout

```
sml.pkg
Makefile
lib/github.com/sjqtentacles/sml-fts/
  fts.sig
  fts.sml      analyze (tokenize + stem) + AND/OR/phrase search
  fts.mlb
test/
  test.sml     term/all/any/phrase search, analyze, punctuation, stemming
```

## License

MIT. See [LICENSE](LICENSE).
