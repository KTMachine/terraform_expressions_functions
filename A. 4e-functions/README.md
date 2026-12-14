# 4e: Expressions and Functions

Predict-then-check drills in `terraform console`, then a provider-free config using locals, for expressions, cidrsubnet, lookup and merge.

## Run it
    cd "A. 4e-functions"
    terraform console < drills/part-1.txt

## Drills
- [Part 1: strings and numbers](drills/part-1.txt) ✅
- [Part 2: collections](drills/part-2.txt) ✅
- Part 3: cidrsubnet / cidrhost
- Part 4: conditionals, for, splat, templates

## What I got wrong (and the fix)
- `format("%s-%03d", web, 7)` → *Invalid reference*: bare `web` is read as a resource. Strings need quotes.
- `%3d` vs `%03d`: without the `0` it pads with spaces (`"web-  7"`); with it, zeros (`"web-007"`).
- `max([3, 9, 2]..)` → error. Expanding a list into arguments takes three dots: `max([3, 9, 2]...)`.

- `element(["a", "b", "c"][4])` → *Not enough function arguments*. element takes two arguments: `element(list, index)`.
- `["a", "b", "c"]{4}` → *Extra characters*. Indexing uses square brackets: `[4]`. Curly braces are for maps/objects.