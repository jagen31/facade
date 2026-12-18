#lang rhombus/scribble/manual

@(import:
    meta_label:
      rhombus open
      facade open)

@title(~category: #'#{other-library}){Facade: Art in Rhombus}

@docmodule(facade)

The @rhombusmodname(facade) library is a framework for building
@deftech{art languages}: notations for works of art whose terms are
placed in a geometric space. A work is a @tech{program} of
@tech{forms}. @tech{Coordinates} attached to a form place it in the
space, @tech{rewriters} transform a program according to where its
forms are, and @tech{realizers} interpret the rewritten program---as a
drawing, a score, a sound, or any other value.

Facade is the fourth version of Art. The third, art3, is a Racket
library; facade keeps its model and reimplements it in Rhombus.

The examples in this manual use an object named @rhombus(note), defined
by

@rhombusblock(
  define_object note
)

This manual describes version 0.1 of @rhombusmodname(facade). Its
interface may change in later versions.

@table_of_contents()

@include_section("overview.scrbl")
@include_section("programs.scrbl")
@include_section("defining.scrbl")
@include_section("coordinates.scrbl")
@include_section("time.scrbl")
@include_section("sequences.scrbl")
@include_section("realizers.scrbl")
@include_section("contexts.scrbl")
@include_section("interp.scrbl")
