# Principles of Programming Languages (CMPS 550) Class Projects

## About

Class projects and files for Principles of Programming Languages (CMPS 550) in the Spring of 2009.

## Context

The class used the book *Essentials of Programming Languages*, third edition, by Daniel P. Friedman and Mitchell Wand (EOPL3). The book has interpreters in Scheme for the `eopl` language of DrScheme (now Racket). The exercises change these interpreters. The last two projects are object-oriented languages that extend the IMPLICIT-REFS language of the book.

| Folder | Contents |
|---|---|
| [chapter01](#chapter-1-exercises) | Recursive list procedures |
| [chapter02](#chapter-2-exercises) | Data abstraction: environments, stacks, lambda-calculus expressions, binary trees, and a prefix-list parser |
| [chapter03](#chapter-3-exercises) | Changes to the LET, LETREC, LEXADDR, and PROC interpreters |
| [chapter04](#chapter-4-exercises) | A statement-based language on IMPLICIT-REFS |
| [chapter09/classless_oo_lang_ex9.29](#exercise-929-prototype-language) | Exercise 9.29: an object-oriented language without classes |
| [python_oo](#pythonish-language) | Design of an object-oriented language that models Python's object model |
| [examples](#class-examples) | Class examples (see [Credits](#credits)) |
| [chapter04/zhipeng-statement-based-language](#chapter-4-exercises) | A statement-based language by Zhipeng (see [Credits](#credits)) |
| [book_chapter1](book_chapter1) to [book_chapter9](book_chapter9) | The book's interpreters (see [Credits](#credits)) |

## Run the interpreters

The interpreters need Racket with the `eopl` language. Each interpreter folder has a `top.scm` file:

1. Open `top.scm` in DrRacket and run it.
2. To run all tests in `tests.scm`, enter `(run-all)`.
3. To run one program, enter `(run "program")`.

## [Chapter 1 exercises](chapter01)

Each file has the procedures of one exercise. Each procedure has a contract and a usage comment:

- [exercise_1.16.scm](chapter01/exercise_1.16.scm): `invert` reverses each 2-element list in a list.
- [exercise_1.18.scm](chapter01/exercise_1.18.scm): `swapper` swaps two symbols everywhere in an s-list.
- [exercise_1.24.scm](chapter01/exercise_1.24.scm): `every?` returns true if all elements of a list satisfy a predicate.
- [exercise_1.26.scm](chapter01/exercise_1.26.scm): `up` removes one level of parentheses from each top-level element.
- [exercise_1.27.scm](chapter01/exercise_1.27.scm): `flatten` removes all inner parentheses.

## [Chapter 2 exercises](chapter02)

- [exercise_2.10.scm](chapter02/exercise_2.10.scm): `extend-env*` for the environment interface. A [test transcript](chapter02/exercise_2.10.scm.test) shows the results.
- [exercise_2.12.scm](chapter02/exercise_2.12.scm): a stack data type (`empty-stack`, `push`, `pop`, `top`, and `empty-stack?`). A [test transcript](chapter02/exercise_2.12.scm.test) shows the results.
- [exercise_2.15.scm](chapter02/exercise_2.15.scm): constructors, predicates, and extractors for lambda-calculus expressions.
- [exercise_2.19.scm](chapter02/exercise_2.19.scm) and [exercise_2.24.scm](chapter02/exercise_2.24.scm): a binary tree interface and the procedure `bintree-to-list`.
- [exercise_2.27.jpg](chapter02/exercise_2.27.jpg) ([Dia](chapter02/exercise_2.27.dia)): abstract syntax trees of two lambda-calculus expressions.
- [exercise_2.31.scm](chapter02/exercise_2.31.scm): a parser for prefix lists such as `(- - 3 2 - 4 - 12 7)`.

## [Chapter 3 exercises](chapter03)

Each folder is a copy of an interpreter from the book, with my changes:

- [let-lang](chapter03/let-lang): adds lists (`cons`, `car`, `cdr`, `null?`, and `emptylist`). [results.txt](chapter03/let-lang/results.txt) shows how the new expressions parse.
- [proc-lang/ds-rep](chapter03/proc-lang/ds-rep) and [proc-lang/proc-rep](chapter03/proc-lang/proc-rep): a procedure uses the environment of its call (dynamic binding). Both representations of procedures have this change.
- [letrec-lang](chapter03/letrec-lang): `extend-env-rec` keeps the procedure value in a vector in the environment. Thus the interpreter makes the procedure value only one time.
- [lexaddr-lang](chapter03/lexaddr-lang): adds `letrec` to the translator and to the interpreter (`nameless-letrec-exp` and `nameless-letrec-var-exp`). The translator changes variable names to lexical addresses.

## [Chapter 4 exercises](chapter04)

- [implicit-refs](chapter04/implicit-refs): adds statements to IMPLICIT-REFS (assignment, `print`, blocks, `if`, `while`, and `var` declarations). It also adds the operators `+`, `*`, and `not`.
- [statement-language](chapter04/statement-language): the statement language with my interpreter and the grammar of Zhipeng's version ([lang.scm](chapter04/statement-language/lang.scm)). The [README](chapter04/statement-language/README.txt) shows the results of the 11 tests:
  - `(run-all)` reports all tests as incorrect. A program does not return a value, but the test framework compares values.
  - The printed values agree with the expected values.
- [zhipeng-statement-based-language](chapter04/zhipeng-statement-based-language): Zhipeng's version. His [readme](chapter04/zhipeng-statement-based-language/readme.txt) describes his changes.

## [Exercise 9.29: Prototype language](chapter09/classless_oo_lang_ex9.29)

The exercise ([requirements](chapter09/classless_oo_lang_ex9.29/requirements.pdf), [ODT](chapter09/classless_oo_lang_ex9.29/requirements.odt)) is to design and make an object-oriented language without classes. Each object has its own methods and fields. An object is a prototype for other objects.

The language extends IMPLICIT-REFS. It adds procedures with more than one argument, `letrec` with more than one declaration, `begin`, `set`, and lists. It also adds these object constructs:

- `extend object field ... method ...` makes a new object from a prototype, with more fields and methods.
- `clone` copies an object.
- `send`, `super`, and `self` call methods.

The design document ([PDF](chapter09/classless_oo_lang_ex9.29/documentation.pdf), [ODT](chapter09/classless_oo_lang_ex9.29/documentation.odt)) has the syntax, the informal and formal semantics, the expressed and denoted values, and example programs. [tests.scm](chapter09/classless_oo_lang_ex9.29/tests.scm) has the test cases. A comment tells what each test case tests.

Known limitation, from the document: the language does not initialize objects. The program must call its own initialization method.

## [Pythonish language](python_oo)

The final project ([requirements](python_oo/requirements.pdf), [ODT](python_oo/requirements.odt)) has three steps:

1. Select a language.
2. Study its object model.
3. Design a variation of IMPLICIT-REFS with the object-oriented constructs and semantics of that language.

The design document ([PDF](python_oo/documentation.pdf), [ODT](python_oo/documentation.odt)) has two parts:

- Notes on the data model, the execution model, and the classes of Python.
- The design of the language: the expressed and denoted values, the syntax, the informal and formal semantics, the interfaces, and example programs.

Known limitation: the interpreter is not complete, as the document says. The Scheme files in the folder are the CLASSES interpreter of the book, without changes.

The PDF files of the two requirements documents and of this design document are later exports of the ODT documents.

## [Class examples](examples)

Examples from chapters 1 and 2 of the book: [list-length](examples/001_list-length.scm), [nth-element](examples/002_nth_element.scm), [define-datatype](examples/003_defining_datatypes.scm), and [lambda-calculus expressions](examples/004_lcexp.scm) with a [test transcript](examples/004_lcexp.scm.test).

## Credits

- [book_chapter1](book_chapter1) to [book_chapter9](book_chapter9) are the interpreters from *Essentials of Programming Languages*, third edition, by Daniel P. Friedman and Mitchell Wand (MIT Press, 2008). My exercises in [chapter03](chapter03), [chapter04](chapter04), [chapter09](chapter09), and [python_oo](python_oo) start from copies of these files.
- [chapter04/zhipeng-statement-based-language](chapter04/zhipeng-statement-based-language) is by Zhipeng, a classmate. [chapter04/statement-language](chapter04/statement-language) uses his grammar.
- [examples](examples) are class examples.
- The requirements of Exercise 9.29 and of the final project are from the class.
