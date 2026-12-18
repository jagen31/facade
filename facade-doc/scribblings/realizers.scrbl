#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    "art_doc.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open
      pict.Pict)

@(def ev = make_facade_eval())

@title(~tag: "realizers"){Showing Programs}

Facade provides two general-purpose @tech{realizers} for looking at a
rewritten program: @rhombus(dump, ~at facade/af) shows it as text, and
@rhombus(draw, ~at facade/af) shows it as a picture.

@doc(
  art.realizer 'dump'
){

 Produces a string that shows a context one form per line: each form's
 head and arguments, followed by @litchar{@"@"} and its coordinates.
 @tech{Art ids} are omitted. The forms inside an @tech{embedding} are
 shown indented beneath it.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [interval 0 2, name melody]: note c
              seq:
                ix__:
                  note e
                  note g)
)

}

@section(~tag: "draw"){Drawing}

@docmodule(facade/draw)

The @rhombusmodname(facade/draw) library provides a realizer that
produces a @rhombus(Pict, ~annot), drawn in the style of art3's drawing
realizer.

@doc(
  art.realizer 'draw'
){

 Produces a @rhombus(Pict, ~annot) that shows a context:

 @itemlist(

  @item{Forms with an @rhombus(index, ~at facade/af) coordinate are
   laid out in a grid: one row for a single position, and rows and
   columns for two. Each cell is labeled with its index. Indexes with
   more than two positions are not supported.}

  @item{Forms with an @rhombus(interval, ~at facade/af) or
   @rhombus(instant, ~at facade/af) coordinate are laid out on a time
   line over a numbered axis, with an interval drawn as a bracket and an
   instant as a dot. Forms that would overlap are placed in separate
   lanes.}

  @item{A @rhombus(seq, ~at facade/af) is drawn as a box around a
   drawing of its items. Any other @tech{embedding} is drawn as a box
   around a drawing of its context, labeled with its name.}

  @item{Any other form is drawn as its head and arguments, with its
   remaining coordinates beneath, unless a drawer for its head is
   registered with @rhombus(define_drawer).}

 )

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 3]: note c
      at [interval 1 2, name melody]: note e
      at [instant 3]: note g
      seq:
        ix__:
          note c
          note d
)

}

@doc(
  decl.macro 'define_drawer $head_id:
                $body
                ...'
){

 Registers a drawer for forms whose head is @rhombus(head_id), used by
 @rhombus(draw, ~at facade/af) in place of the default text. The
 @rhombus(body)s produce a meta-time function that receives a form and
 returns a syntax object for an expression that produces a
 @rhombus(Pict, ~annot); the expression is evaluated where the
 @rhombus(realize) form appears. A drawer registered by a module takes
 effect in modules that import it.

@examples(
  ~eval: ev
  ~defn:
    import: pict
    define_drawer note:
      fun (form):
        def pitch = Syntax.make(to_string(args_of(form)[0]), args_of(form)[0])
        'pict.overlay(pict.circle(~size: 24, ~fill: "gold"), pict.text($pitch))'
  ~repl:
    realize draw:
      seq:
        ix__:
          note c
          note e
          note g
)

}

@close_eval(ev)
