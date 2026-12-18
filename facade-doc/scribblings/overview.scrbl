#lang rhombus/scribble/manual

@(import:
    "facade_eval.rhm" open
    meta_label:
      rhombus open
      facade open
      facade/draw open)

@(def ev = make_facade_eval())

@title(~tag: "overview"){Overview}

This chapter introduces facade's model by example. The examples draw
their results with the @rhombus(draw, ~at facade/af) realizer from
@rhombusmodname(facade/draw), which shows where each form sits in time
or in a sequence.

@section(~tag: "overview-programs"){Programs, Forms, and Contexts}

A @deftech{program} is a sequence of @deftech{forms}. A form is a
Rhombus group whose head names an @deftech{art form}: an
@tech{object}, a @tech{coordinate}, a @tech{rewriter}, an
@tech{embedding}, a @tech{realizer}, or an @tech{art variable}. The
simplest art form is an @deftech{object}, which is just a name:

@examples(
  ~eval: ev
  ~defn:
    define_object chord
)

To interpret a program, @rhombus(realize) first @deftech{rewrites} it
into a @deftech{context}: a list of the forms that the program
produces, in order. Then it passes the context to a realizer. The
@rhombus(dump, ~at facade/af) realizer shows a context as text, one form
per line:

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              note c
              chord c e g
              note e)
)

Art forms are bound in a space of their own, so an object named
@rhombus(note) does not conflict with a variable named @rhombus(note).

@section(~tag: "overview-coordinates"){Coordinates}

A @deftech{coordinate} places a form in a geometric space. The
@rhombus(at) form attaches coordinates to the forms in its body, and
each form in a context carries the coordinates attached to it. The
@rhombus(interval, ~at facade/af) coordinate places a form on a time
line:

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 2]: note c
      at [interval 2 3]: note d
      at [interval 3 4]: note e
      at [interval 0 4]: chord c e g
)

When @rhombus(at) forms nest, their coordinates @deftech{merge}. Each
coordinate decides how: an @rhombus(interval, ~at facade/af) inside
another is relative to the outer one's start, so the note here lands at
5--6:

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              at [interval 4 8]:
                at [interval 1 2]: note g)
)

A program can use any number of kinds of coordinates at once, and a
form can carry several. Defining a new coordinate is a matter of saying
how it merges and how to tell whether one place is within another;
see @rhombus(define_coordinate).

@section(~tag: "overview-embeddings"){Embeddings}

An @deftech{embedding} holds a program of its own. The forms inside an
embedding are rewritten into a separate context, and their coordinates
are relative to the embedding, not to the program around it. The
@rhombus(seq, ~at facade/af) embedding holds a sequence, whose items
are placed with the @rhombus(index, ~at facade/af) coordinate (here by
@rhombus(ix__, ~at facade/af), which numbers the forms in its body):

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      seq:
        ix__:
          note c
          note e
          note g
)

Attaching coordinates and embedding are the two ways to combine art.
Attaching coordinates adds a dimension to the forms themselves, while
embedding puts a whole program in a box that sits in the outer
program as a single form. (The distinction is the same as the one
between adding an axis to an array and nesting an array, in APL.)

@section(~tag: "overview-rewriters"){Rewriters}

A @deftech{rewriter} transforms the program around it. When rewriting
reaches a rewriter form, the rewriter's function receives the form and
returns new forms to rewrite in its place; the function can also look
at the context produced so far and delete forms from it. For example,
@rhombus(dilate, ~at facade/af) stretches time for the forms that are
within its own coordinates:

@examples(
  ~eval: ev
  ~repl:
    realize draw:
      at [interval 0 1]: note c
      at [interval 1 2]: note d
      at [interval 0 4]: dilate 2
)

A rewriter's function is a meta-time function, since rewriting happens
while the program is compiled. It typically uses the helpers described
in @secref("contexts") to read the forms it receives. This rewriter
turns @rhombus(arpeggio c e g) into three consecutive notes:

@examples(
  ~eval: ev
  ~defn:
    define_rewriter arpeggio:
      fun (form):
        def [step, ...] = args_of(form).map(fun (pitch): '[1, note $pitch]')
        ['consecutive $step ...']
  ~repl:
    realize draw:
      arpeggio c e g
      at [interval 4 8]: arpeggio a c e
)

Coordinates on a rewriter form carry over to the forms it produces, so
the second arpeggio starts at 4.

@section(~tag: "overview-realizers"){Realizers}

A @deftech{realizer} interprets a rewritten program. Its function
receives the context and returns the result of @rhombus(realize). This
realizer counts the notes in a program:

@examples(
  ~eval: ev
  ~defn:
    define_realizer note_count:
      fun (context):
        context_ref_all(context, #'note).length()
  ~repl:
    realize note_count:
      note c
      arpeggio c e g
)

Realizers are where art leaves the art world: a realizer can produce a
string, a picture, a data structure, or code that plays a sound. To
transform one program into another, use a rewriter instead, since
rewriters compose and realizers do not.

@close_eval(ev)
