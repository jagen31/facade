#lang info

(define collection "facade")

(define version "0.1")

(define deps
  '("base"))
(define build-deps
  '("facade-lib"
    "rhombus"
    "rhombus-lib"
    "rhombus-scribble-lib"
    "rhombus-pict"
    "rhombus-pict-lib"
    "scribble-lib"))

(define scribblings
  '(("scribblings/facade.scrbl" (multi-page) ("Rhombus Libraries"))))

(define pkg-desc "documentation part of \"facade\" -- Art 4, in Rhombus")

(define license 'MIT)
