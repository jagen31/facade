#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    "art_doc.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open)

@(def ev = make_facade_eval())

@title(~tag: "time"){Rewriting Time}

These @tech{rewriters} place and move forms on the time line of the
@rhombus(interval, ~at facade/af) and @rhombus(instant, ~at facade/af)
coordinates. Except for @rhombus(consecutive, ~at facade/af), each one
affects the forms in the context so far that are within its own
coordinates, so @rhombus(at) limits its reach. Only
@rhombus(retrograde, ~at facade/af) looks inside @tech{embeddings}; to
apply the others to embedded forms, use
@rhombus(rewrite_nested, ~at facade/af).

@doc(
  art.rewriter 'consecutive [$length, $form, ...] ...'
  art.rewriter 'consecutive $start [$length, $form, ...] ...'
){

 Places each bracketed group of @rhombus(form)s on its own interval,
 one after another: the first group spans @rhombus(length) time units
 from @rhombus(start) (or from 0), and each later group starts where the
 one before it ends.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      consecutive [2, note c] [1, note d] [1, note e]
      consecutive 4 [3, note g, note b]
)

}

@doc(
  art.rewriter 'dilate $factor'
){

 Scales the times of forms by @rhombus(factor), about the start of the
 @rhombus(dilate, ~at facade/af) form's own interval (or about 0 when
 it has none). An interval's start and end both scale, so its length
 does too.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 1]: note c
      at [interval 1 2]: note d
      at [interval 2 3]: note e
      at [interval 1 3]: dilate 2
)

}

@doc(
  art.rewriter 'quantize $step'
){

 Moves instants and the ends of intervals to the nearest multiple of
 @rhombus(step). An interval whose end would land on its start keeps a
 length of one @rhombus(step).

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [interval 0.1 1.9]: note c
              at [interval 2.2 2.3]: note d
              at [instant 3.4]: note e
              quantize 0.5)
)

}

@doc(
  art.rewriter 'retrograde'
){

 Reverses time. The span reversed runs from the start of the
 @rhombus(retrograde, ~at facade/af) form's own interval (or 0) to the
 latest end among the forms it affects, and each time @rhombus(t) in
 that span moves to @rhombus(start + end - t). Unlike the other
 rewriters in this section, @rhombus(retrograde, ~at facade/af) reaches
 into @tech{embeddings}, so the contents of an embedding reverse along
 with the rest of the span instead of each embedding reversing on its
 own.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 1]: note c
      at [interval 1 2]: note d
      at [interval 2 4]: note e
      retrograde
)

}

@doc(
  art.rewriter 'zoom'
){

 Deletes every form in the context so far that is not within the
 @rhombus(zoom, ~at facade/af) form's coordinates.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 2]: note c
      at [interval 2 4]: note d
      at [interval 4 6]: note e
      at [interval 2 5]: zoom
)

}

@close_eval(ev)
