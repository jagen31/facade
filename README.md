# facade

A Rhombus library for building *art languages*: notations for works of
art whose terms are placed in a geometric space.

A program of forms is rewritten into a context. Coordinates place each
form somewhere (a time span, a position in a sequence, a named
section), rewriters transform the program according to where things
are, and realizers turn the result into a drawing, a score, a sound, or
any other value. Facade is the fourth version of Art; the third,
[art3](https://github.com/jagen31/art3), is a Racket library.

```
#lang rhombus/and_meta
import:
  facade open
  facade/draw open

define_object note

realize draw:
  consecutive [2, note c] [1, note d] [1, note e]
  at [interval 1 3]: dilate 2
```

## Documentation

The manual, *Facade: Art in Rhombus*, is at
<https://docs.racket-lang.org/facade/>. To read it locally, install the
package and run `raco docs facade`.

## Installing

```
raco pkg install facade
```

To work on a checkout instead:

```
raco pkg install --link facade-lib/ facade-doc/ facade/
raco test facade-lib/tests
```

The repository holds three packages: `facade-lib` (the library),
`facade-doc` (the manual), and `facade`, which installs both.

## License

MIT; see [LICENSE.md](LICENSE.md).
