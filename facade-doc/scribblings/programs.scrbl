#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    "art_doc.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open)

@(def ev = make_facade_eval())

@title(~tag: "programs"){Programs}

A @tech{program} is a sequence of @tech{forms}. Rewriting a program
runs its forms in order, starting from an empty @tech{context}:

@itemlist(

 @item{An @tech{object} form or a standalone @tech{coordinate} form is
  added to the context, along with the coordinates attached to it.}

 @item{An @tech{embedding} form is added to the context, holding the
  context that the embedding produces from its body.}

 @item{A @tech{rewriter} form is replaced by the forms that the
  rewriter's function returns, and those forms are run in turn.}

 @item{A reference to an @tech{art variable} is replaced by the
  forms of the variable's program.}

 @item{One of the built-in forms described in
  @secref("built-in-forms") adjusts the context directly.}

)

Each form added to a context also receives an @deftech{art id}: a
coordinate named @litchar{art_id} with a number that is unique to the
form, so that rewriters can delete it later (see
@rhombus(delete_expr)). The @rhombus(dump, ~at facade/af) and
@rhombus(draw, ~at facade/af) realizers do not show art ids.

@doc(
  expr.macro 'realize $realizer_id:
                $form
                ...'
){

 Rewrites the program of @rhombus(form)s into a @tech{context} and
 passes the context to the @tech{realizer} bound to
 @rhombus(realizer_id). The result of the realizer's function becomes
 the result of the @rhombus(realize) expression:

 @itemlist(

  @item{A syntax object is used as an expression in place of the
   @rhombus(realize) form.}

  @item{A list becomes an expression that produces a list, with each
   element converted in the same way.}

  @item{Any other value is used as a literal, so it should be a value
   that can be written as one, such as a number, string, or boolean.}

 )

 Rewriting and the realizer's function both run at compile time, when
 the @rhombus(realize) form is expanded.

@examples(
  ~eval: ev
  ~repl:
    realize dump:
      at [interval 0 1]: note c
    println(realize dump:
              at [interval 0 1]: note c)
)

}

@doc(
  defn.macro 'define_art $id:
                $form
                ...'
){

 Defines @rhombus(id) as an @deftech{art variable}: a name for the
 program of @rhombus(form)s. The program is rewritten once, when
 @rhombus(id) is defined. Using @rhombus(id) as a form in another program
 splices in the rewritten forms, merging the coordinates attached to
 the use into each of them.

@examples(
  ~eval: ev
  ~defn:
    define_art motif:
      at [interval 0 1]: note c
      at [interval 1 2]: note e
  ~repl:
    realize draw:
      motif
      at [interval 4 8]: motif
)

}

@doc(
  art.rewriter 'rewrite_nested:
                  $form
                  ...'
){

 Runs the @rhombus(form)s where @rhombus(rewrite_nested, ~at facade/af)
 appears, and also inside every @tech{embedding} in the context so far,
 including embeddings nested inside other embeddings. Use it to apply a
 rewriter such as @rhombus(dilate, ~at facade/af), which affects only
 the context it runs in, to the contents of embeddings.

@examples(
  ~eval: ev
  ~defn:
    define_embedding phrase:
      fun (form): rewrite(body_of(form))
  ~repl:
    realize draw:
      phrase:
        at [interval 0 1]: note c
        at [interval 1 2]: note d
      rewrite_nested:
        dilate 2
)

}

@section(~tag: "built-in-forms"){Built-in Forms}

A few forms are recognized directly by the rewriting engine instead of
being bound as art forms. They can appear anywhere a form can.

@rhombusblock(
  at [coordinate, ...]:
    form
    ...
)

Attaches the @rhombus(coordinate)s to each @rhombus(form). The listed
coordinates are first merged into any coordinates attached to the
@rhombus(at) form itself, and the result is merged into the coordinates
of each @rhombus(form), with the @rhombus(form)'s own coordinates on the
inside. See @rhombus(merge_coordinates) for how coordinates merge. It
is a syntax error if a @rhombus(coordinate)'s name is not bound as a
coordinate.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [interval 2 6, name melody]:
                note c
                at [interval 1 2]: note d)
)

@rhombusblock(
  .
)

Produces no forms. A @litchar{.} can stand in for a part of a program
that is not written yet.

@rhombusblock(
  delete_by_id art_id
  delete_by_ids [art_id, ...]
)

Removes from the context so far every form whose @tech{art id} is
@rhombus(art_id), or is one of the @rhombus(art_id)s. A rewriter
produces these forms with @rhombus(delete_expr) and
@rhombus(delete_exprs) instead of writing them directly.

@rhombusblock(
  replace_full_context:
    form
    ...
)

Discards the context so far and rewrites the @rhombus(form)s, starting
from an empty context, in its place.

@close_eval(ev)
