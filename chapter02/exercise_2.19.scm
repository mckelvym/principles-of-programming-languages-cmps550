; Exercise 2.19

; Bintree ::= ()
;         ::= (Int Bintree Bintree)

; constructors
; leaf: () -> Bintree
; node: Int x Bintree x Bintree -> Bintree

; observers
; leaf?: Bintree -> Bool
; node?: Bintree -> Bool

; extractors
; node->number: Bintree -> Int
; node->left-child: Bintree -> Bintree
; node->right-child: Bintree -> Bintree

; implementation of the client
; (number->bintree n) = (node n (leaf) (leaf))
; (current-element b) = (and (node? b) (node->number b))
; (move-to-left b) = (node->left-child b)
; (move-to-right b) = (node->right-child b)
; (at-left? b) = (left? b)


