#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    meta_label:
      rhombus open
      facade open)

@(def ev = make_facade_eval(~interp: #true))

@title(~tag: "contexts"){Forms and Contexts}

The functions in this chapter are the toolkit for writing
@tech{coordinates}, @tech{rewriters}, @tech{embeddings}, and
@tech{realizers}. The @rhombusmodname(facade) library provides them for
meta-time code, and @rhombusmodname(facade/interp) provides the same
functions as ordinary bindings (see @secref("interp")). Examples in
this chapter use @rhombusmodname(facade/interp).

A @tech{form} is a syntax object for a group. The coordinates attached
to a form are stored with it as a list of coordinate forms, its
@deftech{identity context}. A @tech{context} is a list of forms.

@section(~tag: "forms"){Forms}

@doc(
  ~meta
  fun head_of(form :: Syntax) :: maybe(Symbol)
  fun head_id_of(form :: Syntax) :: maybe(Identifier)
){

 Returns the head of @rhombus(form) as a symbol or as an identifier, or
 @rhombus(#false) if @rhombus(form) does not start with an identifier.

@examples(
  ~eval: ev
  ~repl:
    head_of('note c 0 4')
    head_of('[1, 2]')
)

}

@doc(
  ~meta
  fun args_of(form :: Syntax) :: List.of(Syntax)
  fun body_of(form :: Syntax) :: List.of(Syntax)
){

 Returns the terms after the head of @rhombus(form), or the groups in
 the block that ends @rhombus(form). If @rhombus(form) has no block,
 @rhombus(body_of) returns @rhombus([]).

@examples(
  ~eval: ev
  ~repl:
    args_of('note c 0 4')
    body_of('seq: note c; note e')
)

}

@doc(
  ~meta
  fun get_ctxt(form :: Syntax) :: List.of(Syntax)
  fun set_ctxt(form :: Syntax, coords :: List.of(Syntax)) :: Syntax
){

 Returns the @tech{identity context} of @rhombus(form), or a copy of
 @rhombus(form) whose identity context is @rhombus(coords).

@examples(
  ~eval: ev
  ~repl:
    def n = set_ctxt('note c', ['interval 0 2', 'name melody'])
    get_ctxt(n)
    get_ctxt('note c')
)

}

@doc(
  ~meta
  fun remove_from_id_ctxt(form :: Syntax, name :: Symbol) :: Syntax
  fun put_in_id_ctxt(form :: Syntax, coord :: Syntax) :: Syntax
){

 Returns a copy of @rhombus(form) without the coordinate named
 @rhombus(name) in its identity context, or with @rhombus(coord) in its
 identity context in place of any coordinate with the same name.

@examples(
  ~eval: ev
  ~repl:
    def n = set_ctxt('note c', ['interval 0 2', 'name melody'])
    get_ctxt(remove_from_id_ctxt(n, #'name))
    get_ctxt(put_in_id_ctxt(n, 'interval 4 6'))
)

}

@section(~tag: "context-functions"){Contexts}

@doc(
  ~meta
  fun context_ref(context :: List.of(Syntax), name :: Symbol)
    :: maybe(Syntax)
  fun context_ref_all(context :: List.of(Syntax), name :: Symbol)
    :: List.of(Syntax)
){

 Returns the first form in @rhombus(context) whose head is
 @rhombus(name) (or @rhombus(#false) if there is none), or all such
 forms. Since an identity context is a list of coordinate forms, these
 functions also look up coordinates.

@examples(
  ~eval: ev
  ~repl:
    context_ref(['interval 0 2', 'name melody'], #'name)
    context_ref_all(['note c', 'rest', 'note e'], #'note)
)

}

@doc(
  ~meta
  fun context_ref_all_nested(context :: List.of(Syntax), name :: Symbol)
    :: List.of(Syntax)
){

 Like @rhombus(context_ref_all), but also returns matching forms inside
 @tech{embeddings} in @rhombus(context), at any depth. Each form found
 inside an embedding has the embedding's coordinates merged into its
 own, so its coordinates are relative to @rhombus(context).

}

@doc(
  ~meta
  fun context_ref_surrounding(context :: List.of(Syntax),
                              coords :: List.of(Syntax),
                              name :: Symbol)
    :: List.of(Syntax)
  fun context_ref_within(context :: List.of(Syntax),
                         coords :: List.of(Syntax),
                         name :: Symbol)
    :: List.of(Syntax)
){

 Returns the forms in @rhombus(context) whose head is @rhombus(name)
 and that surround the place described by @rhombus(coords), innermost
 first, or that are within it. See @rhombus(context_within).

}

@doc(
  ~meta
  fun find_coordinate(context :: List.of(Syntax),
                      form :: Syntax,
                      name :: Symbol)
    :: maybe(Syntax)
  fun require_coordinate(context :: List.of(Syntax),
                         form :: Syntax,
                         name :: Symbol)
    :: Syntax
){

 Returns the coordinate named @rhombus(name) in the identity context of
 @rhombus(form). If @rhombus(form) has none, returns the innermost form
 in @rhombus(context) whose head is @rhombus(name) and that surrounds
 @rhombus(form), so that, for example, a form that sets a key over an
 interval applies to the forms in that interval. If neither is found,
 @rhombus(find_coordinate) returns @rhombus(#false) and
 @rhombus(require_coordinate) raises an exception.

}

@doc(
  ~meta
  fun remove_from_ctxt(coords :: List.of(Syntax), name :: Symbol)
    :: List.of(Syntax)
  fun put_in_ctxt(coords :: List.of(Syntax), coord :: Syntax)
    :: List.of(Syntax)
){

 Returns @rhombus(coords) without the coordinates named
 @rhombus(name), or with @rhombus(coord) in place of any coordinates
 with the same name.

@examples(
  ~eval: ev
  ~repl:
    remove_from_ctxt(['interval 0 2', 'name melody'], #'name)
    put_in_ctxt(['interval 0 2', 'name melody'], 'interval 4 6')
)

}

@doc(
  ~meta
  fun merge_coordinates(outer :: List.of(Syntax),
                        inner :: List.of(Syntax),
                        context :: List.of(Syntax))
    :: List.of(Syntax)
){

 Merges the coordinates @rhombus(outer) into the coordinates
 @rhombus(inner), as @rhombus(at) does. For each coordinate name that
 appears in either list, the coordinate's @rhombus(merge) function
 combines the two (see @rhombus(define_coordinate)), and then its
 @rhombus(nonhom) function, if any, adjusts the result. Names that are
 not bound as coordinates are left as they are in @rhombus(inner).
 The @rhombus(context) is passed along to the coordinates' functions.

}

@doc(
  ~meta
  fun context_within(coords :: List.of(Syntax),
                     region :: List.of(Syntax),
                     context :: List.of(Syntax))
    :: Boolean
){

 Reports whether the place described by @rhombus(coords) is within the
 region described by @rhombus(region). The result is @rhombus(#true)
 when, for every coordinate name that appears in either list, the
 coordinate's @rhombus(within) function accepts the pair (see
 @rhombus(define_coordinate)). A name that appears only in
 @rhombus(coords) is accepted, a name that appears only in
 @rhombus(region) is not, and names that are not bound as coordinates
 are ignored.

}

@section(~tag: "rewriting"){Rewriting}

@doc(
  ~meta
  fun rewrite(forms :: List.of(Syntax)) :: List.of(Syntax)
  fun rewrite_in(context :: List.of(Syntax), forms :: List.of(Syntax))
    :: List.of(Syntax)
){

 Rewrites the program of @rhombus(forms) into a context, starting from
 an empty context or from @rhombus(context). An @tech{embedding}'s
 function typically calls @rhombus(rewrite) on the embedding's body; a
 rewriter calls @rhombus(rewrite_in) to run forms inside a context that
 it took apart, such as the items of a sequence.

}

@doc(
  ~meta
  fun current_ctxt() :: List.of(Syntax)
  fun lookup_ctxt() :: List.of(Syntax)
){

 Returns the context produced so far, while a @tech{rewriter}'s
 function runs, or that context together with the contexts around it
 when rewriting inside @rhombus(rewrite_in).

}

@doc(
  ~meta
  fun ensure_id(form :: Syntax) :: Syntax
  fun art_id_of(form :: Syntax) :: maybe(Syntax)
){

 Returns @rhombus(form) with an @tech{art id}, adding a new one if it
 has none, or returns the art id's number as a syntax object
 (@rhombus(#false) if @rhombus(form) has no art id).

}

@doc(
  ~meta
  fun delete_expr(form :: Syntax) :: Syntax
  fun delete_exprs(forms :: List.of(Syntax)) :: Syntax
){

 Returns a form that, when returned by a @tech{rewriter}, deletes
 @rhombus(form), or all of @rhombus(forms), from the context by their
 @tech{art ids}. Use @rhombus(delete_exprs) to delete many forms at
 once, since it removes them in a single pass over the context.

}

@doc(
  ~meta
  fun inner_of(form :: Syntax) :: List.of(Syntax)
  fun rebuild_embedding(form :: Syntax, inner :: List.of(Syntax)) :: Syntax
){

 Returns the context held by the @tech{embedding} form @rhombus(form),
 or @rhombus([]) if @rhombus(form) is not an embedding; or returns a
 copy of @rhombus(form), with an @tech{art id}, whose context is
 @rhombus(inner).

 A rewriter that changes what an embedding holds takes it apart with
 @rhombus(inner_of) and returns the rebuilt form in place of the
 original, most easily with @rhombus(define_mapping_rewriter).

@examples(
  ~eval: ev
  ~repl:
    def chorus = rebuild_embedding('chorus', ['note c', 'note g'])
    inner_of(chorus)
    inner_of('note c')
)

}

@doc(
  ~meta
  fun value_to_syntax(v :: Any, ctx :: Syntax) :: Syntax
){

 Converts the result of a realizer's function to a syntax object, as
 described for @rhombus(realize), using the lexical context of
 @rhombus(ctx) for literals.

}

@section(~tag: "kinds"){Art-Form Kinds}

The value bound to an @tech{art form} in facade's space is an instance
of one of these classes. The definition forms in @secref("defining")
create them.

@doc(
  ~meta
  fun kind_of(id :: Identifier) :: Any
){

 Returns the value bound to @rhombus(id) as an art form, using
 @rhombus(kind_lookup), or @rhombus(#false) if @rhombus(id) is not bound
 as one.

}

@doc(
  ~meta
  def kind_lookup :: Parameter
  fun with_kind_lookup(lookup :: Function.of_arity(1),
                       thunk :: Function.of_arity(0))
    :: Any
){

 A parameter whose value is a function that maps an identifier to the
 kind of art form it refers to---an instance of one of the classes in
 @secref("kinds")---or to @rhombus(#false). The @rhombus(with_kind_lookup)
 function calls @rhombus(thunk) with @rhombus(kind_lookup) set to
 @rhombus(lookup).

 At compile time, the parameter's default looks names up in facade's
 space. At run time, it has no useful default, so a program sets it
 before rewriting; see @secref("interp").

}

@doc(
  ~meta
  class ObjectKind()
  class CoordinateKind(merge, within, nonhom)
  class RewriterKind(body)
  class EmbeddingKind(compile)
  class RealizerKind(body)
  class ArtVarKind(exprs)
){

 The kinds of art forms. The fields of @rhombus(CoordinateKind) hold
 the functions described for @rhombus(define_coordinate), or
 @rhombus(#false) for a default. @rhombus(RewriterKind),
 @rhombus(EmbeddingKind), and @rhombus(RealizerKind) hold the functions
 supplied to @rhombus(define_rewriter), @rhombus(define_embedding), and
 @rhombus(define_realizer). @rhombus(ArtVarKind) holds the rewritten
 forms of an @tech{art variable}.

}

@close_eval(ev)
