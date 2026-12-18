#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    meta_label:
      rhombus open
      facade open)

@(def ev = make_facade_eval(~interp: #true))

@title(~tag: "interp"){The Engine at Run Time}

@docmodule(facade/interp)

Facade's rewriting engine is ordinary Rhombus code that works on syntax
objects as values, so it can run at any phase. The
@rhombusmodname(facade) library runs it at compile time, inside
@rhombus(realize). The @rhombusmodname(facade/interp) library provides
the functions described in @secref("contexts") and
@secref("coordinate-accessors") as ordinary run-time bindings, so a
program can rewrite art while it runs---for example, art that arrives
as data.

The one thing the engine needs from its surroundings is a way to find
the @tech{art form} that a name refers to. At compile time, facade
looks names up in its own space. At run time, a program supplies the
lookup with @rhombus(kind_lookup) or @rhombus(with_kind_lookup).

This example rewrites a program with a run-time table of art forms:

@examples(
  ~eval: ev
  ~defn:
    def kinds = {
      #'note: ObjectKind(),
      #'twice: RewriterKind(fun (form):
                             def [pitch] = args_of(form)
                             ['note $pitch', 'note $pitch'])
    }
    fun lookup(id): kinds.get(id.unwrap(), #false)
  ~repl:
    def context = with_kind_lookup(lookup, fun (): rewrite(['twice c', 'note e']))
    context.map(head_of)
    context.map(fun (form): args_of(form)[0])
)

@close_eval(ev)
