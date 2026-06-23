# sml-fts

[![CI](https://github.com/sjqtentacles/sml-fts/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-fts/actions/workflows/ci.yml)

A small full-text search index for Standard ML. Tokenizes documents, applies
**Porter stemming** (via `sml-stemmer`), and stores postings in an inverted
index (`sml-invertedindex`) so single-term queries return the matching document
ids.

## API

```sml
val idx = Fts.build [(1, "quick fox"), (2, "slow dog"), (3, "quick dog")]
Fts.search idx "quick"   (* [1, 3] *)
Fts.search idx "dogs"    (* [2, 3] — query is stemmed: "dogs" -> "dog" *)
```

- `build docs` — index a list of `(docId, text)` pairs.
- `search idx term` — stem the query term and return the ids of documents
  containing it.

Both documents and queries pass through the same Porter stemmer, so
`"dogs"` matches a document containing `"dog"`.

## Scope and limitations

- **Single-term queries.** There is no boolean/phrase query language exposed
  here (the underlying inverted index supports more, but `search` takes one
  term). Multi-word strings are stemmed as a single token.
- Whitespace tokenization only; no punctuation stripping, case folding beyond
  the stemmer, or stop-word removal.
- Returns matching document ids (no BM25/TF-IDF score is exposed by this facade).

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
  fts.sml      tokenize + stem + inverted-index search
  fts.mlb
test/
  test.sml     term search, absent terms, empty index, stemming
```

## License

MIT. See [LICENSE](LICENSE).
