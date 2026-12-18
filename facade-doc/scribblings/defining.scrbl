#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open)

@(def ev = make_facade_eval())

@title(~tag: "defining"){Defining Art Forms}

Each definition form in this section binds an @tech{art form} in
facade's own space. The functions that coordinates, rewriters,
embeddings, and realizers supply run at compile time, while programs
are rewritten and realized, so they are meta-time functions and use the
meta-time helpers described in @secref("contexts").

@doc(
  defn.macro 'define_object $id'
){

 Binds @rhombus(id) as an @tech{object}. A form whose head is
 @rhombus(id) is added to the context as is, with any terms after the
 head as its arguments.

@examples(
  ~eval: ev
  ~defn:
    define_object rest
  ~repl:
    println(realize dump:
              note c
              rest)
)

}

@doc(
  defn.macro 'define_coordinate $id'
  defn.macro 'define_coordinate $id:
                $clause
                ...'
  grammar clause
  | merge: $body; ...
  | within: $body; ...
  | nonhom: $body; ...
){

 Binds @rhombus(id) as a @tech{coordinate}. A coordinate is written as
 @rhombus(id) followed by arguments, as in @rhombus(interval 0 4), and
 is attached to forms with @rhombus(at). Each @rhombus(clause) supplies
 a function through its @rhombus(body)s; a missing clause takes the
 default described with it.

 @itemlist(

  @item{@rhombus(merge): A function of five arguments that combines two
   attachments of this coordinate when @rhombus(at) forms nest, and
   returns the combined coordinate. It receives the outer coordinate and
   the inner one (one of which may be @rhombus(#false)), the full lists
   of outer and inner coordinates, and the current context. The default
   keeps the inner coordinate when there is one, and otherwise the outer
   one.}

  @item{@rhombus(within): A function of five arguments that reports
   whether a form is within a region, as far as this coordinate is
   concerned. It receives the form's coordinate, the region's
   coordinate, the full lists of the form's and the region's
   coordinates, and the current context. It is called only when both
   have this coordinate. A form that has the coordinate is within a
   region that lacks it, and a form that lacks it is not within a
   region that has it. The default reports @rhombus(#true).}

  @item{@rhombus(nonhom): A function of three arguments that adjusts a
   merge involving this coordinate as a whole. It receives the outer
   coordinates, the merged coordinates, and the current context, and
   returns a new list of merged coordinates, so it can change or remove
   other coordinates. By default, the merged coordinates are used as
   they are.}

 )

 See @rhombus(merge_coordinates) and @rhombus(context_within) for how
 the functions are used.

@examples(
  ~eval: ev
  ~defn:
    define_coordinate voice:
      within:
        fun (coord, region_coord, _, _, _):
          args_of(coord)[0].unwrap() == args_of(region_coord)[0].unwrap()
  ~repl:
    realize draw:
      at [voice soprano, interval 0 2]: note e
      at [voice alto, interval 0 2]: note c
    realize draw:
      at [voice soprano, interval 0 2]: note e
      at [voice alto, interval 0 2]: note c
      at [voice alto]: zoom
)

}

@doc(
  defn.macro 'define_rewriter $id:
                $body
                ...'
){

 Binds @rhombus(id) as a @tech{rewriter}. The @rhombus(body)s produce a
 function that receives a form whose head is @rhombus(id) and returns a
 list of forms to run in its place.

 While the function runs, @rhombus(current_ctxt) returns the context
 produced so far, and @rhombus(lookup_ctxt) returns that context
 together with the contexts around it, if the rewriter is running inside
 @rhombus(rewrite_in). The function can delete forms from the context by
 returning the results of @rhombus(delete_expr) or
 @rhombus(delete_exprs) among its forms.

 Each returned form receives every coordinate of the rewriter form that
 it does not already have. The form passed to the function has an
 @tech{art id}.

@examples(
  ~eval: ev
  ~defn:
    define_rewriter octaves:
      fun (form):
        def [pitch] = args_of(form)
        ['note $pitch', 'at [name upper]: note $pitch']
  ~repl:
    println(realize dump:
              at [interval 0 2]: octaves c)
)

}

@doc(
  defn.macro 'define_mapping_rewriter $id over $head_id:
                $body
                ...'
){

 Binds @rhombus(id) as a @tech{rewriter} that replaces forms already in
 the context. The @rhombus(body)s produce a function of two arguments.
 When rewriting reaches a form whose head is @rhombus(id), every form
 in the context so far whose head is @rhombus(head_id) and that is
 within the coordinates of the @rhombus(id) form is deleted. The
 function is called with the @rhombus(id) form and each deleted form,
 and the lists of forms that it returns are run in order.

@examples(
  ~eval: ev
  ~defn:
    define_mapping_rewriter raise_to_e over note:
      fun (form, target):
        [set_ctxt('note e', get_ctxt(remove_from_id_ctxt(target, #'art_id)))]
  ~repl:
    realize draw:
      at [interval 0 1]: note c
      at [interval 1 2]: note d
      at [interval 2 3]: note c
      at [interval 1 3]: raise_to_e
)

}

@doc(
  defn.macro 'define_embedding $id:
                $body
                ...'
){

 Binds @rhombus(id) as an @tech{embedding}. The @rhombus(body)s produce
 a function that receives a form whose head is @rhombus(id) and returns
 the context that the form holds, usually by rewriting the form's body
 with @rhombus(rewrite). The form is added to the context holding
 that inner context, which @rhombus(inner_of) returns and
 @rhombus(rebuild_embedding) replaces.

@examples(
  ~eval: ev
  ~defn:
    define_embedding chorus:
      fun (form): rewrite(body_of(form))
  ~repl:
    realize draw:
      at [interval 0 1]: note c
      chorus:
        at [interval 0 2]: note g
)

}

@doc(
  defn.macro 'define_realizer $id:
                $body
                ...'
){

 Binds @rhombus(id) as a @tech{realizer}. The @rhombus(body)s produce a
 function that receives a rewritten context and returns the result of
 @rhombus(realize).

@examples(
  ~eval: ev
  ~defn:
    define_realizer pitches:
      fun (context):
        context_ref_all(context, #'note).map(fun (n): to_string(args_of(n)[0]))
  ~repl:
    realize pitches:
      at [interval 0 1]: note c
      at [interval 1 2]: note e
)

}

@close_eval(ev)
