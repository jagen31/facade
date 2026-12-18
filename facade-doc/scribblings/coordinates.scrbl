#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    "art_doc.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open)

@(def ev = make_facade_eval(~interp: #true))

@title(~tag: "coordinates"){Standard Coordinates}

Facade provides five general-purpose @tech{coordinates}. Art languages
can use them directly or define their own with
@rhombus(define_coordinate).

@doc(
  art.coordinate 'interval $start $end'
){

 Places a form on a time line, from @rhombus(start) to @rhombus(end),
 where both are numbers. An inner interval is relative to the start of
 an outer one: merging @rhombus(interval 1 2) inside
 @rhombus(interval 4 8) produces @rhombus(interval 5 6). An outer
 interval does not clip an inner one. A form is within an interval when
 its start is at or after the interval's start and before its end.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 4]:
        at [interval 0 1]: note c
        at [interval 2 6]: note e
)

}

@doc(
  art.coordinate 'index $position ...'
){

 Places a form in a sequence, possibly a multi-dimensional one, by its
 @rhombus(position)s, which are numbers. An inner index extends an
 outer one: merging @rhombus(index 1) inside @rhombus(index 2)
 produces @rhombus(index 2 1). A form is within an index when the
 index's positions are a prefix of the form's.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [index 0 0]: note c
      at [index 0 1]: note e
      at [index 1 0]: note g
      at [index 1 1]: note b
)

}

@doc(
  art.coordinate 'instant $time'
){

 Places a form at a single point in time. An inner instant replaces an
 outer one. A form is within an instant when its instant is the same.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 4]: note c
      at [instant 2]: note d
)

}

@doc(
  art.coordinate 'name $id ...'
){

 Places a form in a hierarchy of names, such as the sections of a
 piece. An inner name extends an outer one: merging
 @rhombus(name verse) inside @rhombus(name song) produces
 @rhombus(name song verse). A form is within a name when the name's
 @rhombus(id)s are a prefix of the form's.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [name song]:
                at [name verse]: note c
                at [name chorus]: note g
              at [name song chorus]: zoom)
)

}

@doc(
  art.coordinate 'subset $tag ...'
){

 Gives a form a set of tags. Merging two subsets takes their union,
 keeping the first occurrence of each tag. A form is within a subset
 when the form's tags include all of the subset's tags.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [subset loud]:
                note c
                at [subset short]: note d
              at [subset short]: zoom)
)

}

@section(~tag: "coordinate-accessors"){Reading Coordinates}

These meta-time functions read a standard coordinate from a form, for
use in rewriters and realizers. The examples call them at run time
through @rhombusmodname(facade/interp), which provides the same
functions as ordinary bindings.

@doc(
  ~meta
  fun expr_interval(form :: Syntax) :: maybe(List.of(Real))
  fun expr_start(form :: Syntax) :: Real
  fun expr_end(form :: Syntax) :: maybe(Real)
){

 Returns the @rhombus(interval, ~at facade/af) coordinate of
 @rhombus(form) as a list of its start and end, its start, or its end.
 If @rhombus(form) has no interval, @rhombus(expr_interval) and
 @rhombus(expr_end) return @rhombus(#false), and @rhombus(expr_start)
 returns @rhombus(0).

@examples(
  ~eval: ev
  ~repl:
    def n = set_ctxt('note c', ['interval 2 3'])
    expr_interval(n)
    expr_start(n)
    expr_end('note c')
)

}

@doc(
  ~meta
  fun expr_index(form :: Syntax) :: List.of(Real)
  fun expr_single_index(form :: Syntax) :: maybe(Real)
){

 Returns the positions of the @rhombus(index, ~at facade/af) coordinate
 of @rhombus(form), or its first position. If @rhombus(form) has no
 index, the results are @rhombus([]) and @rhombus(#false).

@examples(
  ~eval: ev
  ~repl:
    expr_index(set_ctxt('note c', ['index 1 2']))
    expr_single_index('note c')
)

}

@doc(
  ~meta
  fun expr_instant(form :: Syntax) :: maybe(Real)
  fun expr_names(form :: Syntax) :: List.of(Symbol)
  fun expr_subset(form :: Syntax) :: List
){

 Returns the time of the @rhombus(instant, ~at facade/af) coordinate of
 @rhombus(form) (or @rhombus(#false)), the identifiers of its
 @rhombus(name, ~at facade/af) coordinate as symbols, or the tags of its
 @rhombus(subset, ~at facade/af) coordinate. The last two return
 @rhombus([]) when @rhombus(form) lacks the coordinate.

@examples(
  ~eval: ev
  ~repl:
    expr_names(set_ctxt('note c', ['name song verse']))
)

}

@close_eval(ev)
