#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    "art_doc.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open)

@(def ev = make_facade_eval())

@title(~tag: "sequences"){Sequences}

A sequence is an ordered collection of forms, held by the
@rhombus(seq, ~at facade/af) @tech{embedding} and placed with the
@rhombus(index, ~at facade/af) coordinate. Sequences have no timing of
their own; a @rhombus(rhythm, ~at facade/af) lays a sequence out on the
time line.

@doc(
  art.embedding 'seq:
                   $form
                   ...'
){

 Holds the context produced by the @rhombus(form)s. The forms are
 usually placed with @rhombus(index, ~at facade/af), most easily by
 @rhombus(ix__, ~at facade/af).

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      seq:
        ix__:
          note c
          note e
          seq:
            ix__:
              note g
              note b
)

}

@doc(
  art.rewriter 'ix__:
                  $form
                  ...'
){

 Places each @rhombus(form) at the next @rhombus(index, ~at facade/af),
 counting from 0.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              ix__:
                note c
                note e)
)

}

@doc(
  art.rewriter 'rewrite_in_seq:
                  $form
                  ...'
){

 Runs the @rhombus(form)s inside each @rhombus(seq, ~at facade/af) in
 the context so far that is within the coordinates of the
 @rhombus(rewrite_in_seq, ~at facade/af) form, as if they appeared at
 the end of the sequence's body.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      seq:
        ix__:
          note c
          note e
          note g
      rewrite_in_seq:
        at [index 1]: zoom
)

}

@doc(
  art.rewriter 'loop $size:
                  $form
                  ...'
){

 Repeats the @rhombus(form)s to fill the @rhombus(loop, ~at facade/af)
 form's own interval: each copy is placed on the next interval of
 length @rhombus(size), as many times as fit whole. A
 @rhombus(loop, ~at facade/af) without an interval produces nothing.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 7]:
        loop 2:
          at [interval 0 1]: note c
          at [interval 1 2]: note g
)

}

@doc(
  art.object 'rhythm $duration ...'
){

 Records a sequence of @rhombus(duration)s, for
 @rhombus(apply_rhythm, ~at facade/af) to lay a sequence out with.

}

@doc(
  art.rewriter 'apply_rhythm'
){

 Lays out sequences according to rhythms. For each
 @rhombus(rhythm, ~at facade/af) in the context so far that is within
 the @rhombus(apply_rhythm, ~at facade/af) form's coordinates, finds
 the innermost @rhombus(seq, ~at facade/af) that surrounds the rhythm,
 replaces the sequence with its items in index order, and gives the
 items consecutive intervals with the rhythm's durations, starting at
 the start of the rhythm's own interval (or 0). The items also receive
 the rhythm's other coordinates. Items beyond the last duration are
 dropped.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      seq:
        ix__:
          note c
          note e
          note g
      rhythm 2 1 1
      apply_rhythm
)

}

@doc(
  art.rewriter 'uniform_rhythm $duration'
){

 Produces a @rhombus(rhythm, ~at facade/af) that repeats
 @rhombus(duration) as many times as fit whole in the
 @rhombus(uniform_rhythm, ~at facade/af) form's own interval. Without an
 interval, it produces nothing.

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      seq:
        ix__:
          note c
          note d
          note e
          note f
      at [interval 0 2]: uniform_rhythm 0.5
      apply_rhythm
)

}

@doc(
  ~meta
  fun seq_items(seq_form :: Syntax) :: List.of(Syntax)
  fun rebuild_seq(seq_form :: Syntax,
                  items :: List.of(Syntax)) :: Syntax
){

 Returns the items of a @rhombus(seq, ~at facade/af) form, or a new
 @rhombus(seq, ~at facade/af) form with @rhombus(items) and the
 coordinates of @rhombus(seq_form). A rewriter that changes a sequence
 deletes the old form and returns the rebuilt one.

@examples(
  ~eval: ev
  ~defn:
    define_mapping_rewriter end_on_tonic over seq:
      fun (form, target):
        def items = seq_items(target)
        def next = Syntax.make(items.length())
        [rebuild_seq(target, items ++ [set_ctxt('note c', ['index $next'])])]
  ~repl:
    realize draw:
      seq:
        ix__:
          note e
          note d
      end_on_tonic
)

}

@close_eval(ev)
