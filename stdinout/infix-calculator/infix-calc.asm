calc        START       0x0
main        STL         stanjeL
            JSUB        callinit
            LDL         stanjeL

            STL         stanjeL
            JSUB        stackinit
            LDL         stanjeL

            STL         stanjeL
            JSUB        queueinit
            LDL         stanjeL

            J           program 
           
callinit    +LDA        #call . initialize callstack pointer
            +STA        callptr
            RSUB

stackinit   +LDA        #stack . initialize opstack pointer
            +STA        stackptr
            RSUB

queueinit   +LDA        #queue . initialize queue head
            +STA        queuehead
            +LDA        #queue . initialize queue tail
            +STA        queuetail
            RSUB

callpush    STA         stanjeA
            +LDA        callptr
            +ADD        #3
            +COMP       #calltop . overflow
            JGT         halt
            +STA        callptr
            LDA         stanjeA
            RSUB

callpop     STA         stanjeA
            +LDA        callptr
            +SUB        #3
            +COMP       #call . underflow
            JLT         halt
            +STA        callptr
            LDA         stanjeA
            RSUB

stackpush   STA         stanjeA
            +LDA        stackptr
            +ADD        #3
            +COMP        #stacktop . overflow
            JGT         halt
            +STA        stackptr
            LDA         stanjeA
            RSUB

stackpop    STA         stanjeA
            +LDA        stackptr
            +SUB        #3
            +COMP        #stack . underflow
            JLT         halt
            +STA        stackptr
            LDA         stanjeA
            RSUB

queuepush   STA         stanjeA
            +LDA        queuetail
            +ADD        #3
            +COMP        #queuetop . overflow
            JGT         halt
            +STA        queuetail
            LDA         stanjeA
            RSUB

queuepop    STA         stanjeA
            +LDA        queuehead
            +ADD        #3
            +COMP        #queuetail
            JGT         halt
            +STA        queuehead
            LDA         stanjeA
            RSUB

jvsot       . obravnavamo dve stevili s sklada
            STL         @callptr
            JSUB        callpush

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDT         @stackptr . z vrha sklada preberemo v T

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDS         @stackptr . z vrha sklada preberemo v S

            JSUB        vsot
            STA         stanjeA

            JSUB        callpop
            LDL         @callptr
            J           endcomp

jrazl       STL         @callptr
            JSUB        callpush

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDT         @stackptr . z vrha sklada preberemo v T

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDS         @stackptr . z vrha sklada preberemo v S

            JSUB        razl
            STA         stanjeA

            JSUB        callpop
            LDL         @callptr
            J           endcomp

jzmno       STL         @callptr
            JSUB        callpush
            
            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDT         @stackptr . z vrha sklada preberemo v T

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDS         @stackptr . z vrha sklada preberemo v S

            JSUB        zmno
            STA         stanjeA

            JSUB        callpop
            LDL         @callptr
            J           endcomp

jkvoc       STL         @callptr
            JSUB        callpush

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDT         @stackptr . z vrha sklada preberemo v T

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDS         @stackptr . z vrha sklada preberemo v S

            JSUB        kvoc
            STA         stanjeA

            JSUB        callpop
            LDL         @callptr
            J           endcomp

vsot        RMO         S,A
            ADDR        T,A
            RSUB

razl        RMO         S,A
            SUBR        T,A
            RSUB

zmno        RMO         S,A
            MULR        T,A
            RSUB

kvoc        RMO         S,A
            DIVR        T,A
            RSUB

obdelaj     . shrani se trenutno prebrano stevilo v queue
            LDA         hasdigit
            COMP        #1
            JLT         obdelajst

            . pred tem smo brali stevilo k ga pushamo v queue
            +LDA        NUMBER
            +STA        @queuetail . na konec vrste zapisemo A
            JSUB        queuepush . povecamo kazalec na konec vrste
            
            LDA         #0
            STA         hasdigit

obdelajst   CLEAR       A
            STA         NUMBER

flushstack  +LDA        stackptr
            +COMP       #stack
            JEQ         evalstart

            . dokler so na stacku operatorji
            . pop from stack and push to queue
            
            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDA        @stackptr . z vrha sklada preberemo v A

            +STA        @queuetail . na konec vrste zapisemo A
            JSUB        queuepush . povecamo kazalec na konec vrste

            J           flushstack

evalstart   . na zdaj prazen stack pushamo dokler ne pridemo do operatorja
            . preverimo ali je vrsta prazna
            +LDA        queuehead
            +COMP       queuetail
            JEQ         evalend    

            . pop element z vrste in push na stack
            . preverimo ce je operator
            STL         @callptr
            JSUB        callpush

            +LDA         @queuehead . z zacetka vrste zapisemo v A
            JSUB         queuepop . povecamo kazalec na zacetek vrste

            COMP        PLUS
            JEQ         jvsot

            COMP        MINUS
            JEQ        jrazl

            COMP        STAR
            JEQ        jzmno

            COMP        SLASH
            JEQ        jkvoc

            . push stevilo na sklad
            +STA        @stackptr . na vrh sklada zapišemo A
            JSUB        stackpush . povečamo kazalec na vrh sklada
            J           evalstart

            JSUB        callpop
            LDL         @callptr

endcomp     . rezultat pushamo na sklad
            LDA         stanjeA
            +STA         @stackptr . na vrh sklada zapišemo A
            JSUB        stackpush . povečamo kazalec na vrh sklada
            
            J           evalstart
       
evalend     . izpis na stdout
            STA         @callptr
            JSUB        callpush
            STX         @callptr
            JSUB        callpush
            STS         @callptr
            JSUB        callpush

            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDA        @stackptr . z vrha sklada preberemo v A

            JSUB        numizpis

            JSUB        callpop
            LDS         @callptr
            JSUB        callpop
            LDX         @callptr
            JSUB        callpop
            LDA         @callptr

            CLEAR       T
            CLEAR       A
            STA         NUMBER

            J           program    

numizpis    CLEAR       X
            . ali je stevilo 0
            COMP        ZERO
            JGT         numloop
            . izpis nicle
            CLEAR       A
            LDCH        ZEROCHAR
            WD          stdout
            J           numend       

numloop     COMP        ZERO
            JEQ         numprint

            RMO         A,S
            DIV         TEN
            RMO         A,T
            
ost         MUL         TEN
            SUBR        A,S
            CLEAR       A
            RMO         S,A
            STCH        digits,X
            TIX         ZERO . increment offset
            RMO         T,A
            J           numloop

numprint    CLEAR       A
            COMPR       X,A
            JEQ         numend

            LDA         #1
            SUBR        A,X

            CLEAR       A
            LDCH        digits,X
            ADD         #48
            WD          stdout

            J           numprint
            
numend      CLEAR       A
            LDCH        newline
            WD          stdout
            RSUB

program     CLEAR       X
readloop    CLEAR       A
            RD          stdin

            COMP        CR
            JEQ         readloop

            COMP        LF
            JEQ         obdelaj

            COMP        PLUS
            JEQ         isoperator

            COMP        MINUS
            JEQ         isoperator

            COMP        STAR
            JEQ         isoperator

            COMP        SLASH
            JEQ         isoperator

            COMP        OPBRACK
            JEQ         isoperator

            COMP        CLBRACK
            JEQ         isoperator

            J           isdigit

isoperator  STCH        operator

            LDA         hasdigit
            COMP        #1
            JLT         op

            . pred tem smo brali stevilo k ga pushamo v queue
            +LDA        NUMBER
            +STA        @queuetail . na konec vrste zapisemo A
            JSUB        queuepush . povecamo kazalec na konec vrste
            
            . ponastavi
            CLEAR       A
            STA         NUMBER
            STA         hasdigit

op          LDCH        operator
            
            . zagotavjanje racunanja od leve proti desni
            . ce je sklad prazen samo pushamo
            +LDA        stackptr
            +COMP       #stack
            JEQ         oppush

            . ce sklad ni prazen preverimo kaj je gor
            . nas operator je (+,-)
opcheck     . ce je sklad prazen samo pushamo
            +LDA        stackptr
            +COMP       #stack
            JEQ         oppush

            CLEAR       A
            LDCH        operator

            . nas operator je (parentheses)
            COMP        OPBRACK
            JEQ         oppush
            COMP        CLBRACK
            JEQ         opbrack
        
            . nas operator je (+,-)
            COMP        PLUS
            JEQ         oplow
            COMP        MINUS
            JEQ         oplow

            . nas operator je (+,-)
            LDCH        operator
            COMP        STAR
            JEQ         ophigh
            COMP        SLASH
            JEQ         ophigh

oplow       . imamo (+,-) operator z manjso al enako prioriteto prvo dol
            . pop it off and enqueue it
            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDA        @stackptr . z vrha sklada preberemo v A
            STA         topop

            COMP        PLUS
            JEQ         oplowqueue
            COMP        MINUS
            JEQ         oplowqueue
            COMP        STAR
            JEQ         oplowqueue
            COMP        SLASH
            JEQ         oplowqueue

            J           oprestore

oplowqueue  LDA         topop
            +STA        @queuetail . na konec vrste zapisemo A
            JSUB        queuepush . povecamo kazalec na konec vrste

            J           opcheck         
            
ophigh      . imamo (*,/) operator z manjso al enako prioriteto prvo dol
            JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDA        @stackptr . z vrha sklada preberemo v A
            STA         topop

            . top operator je (+,-) ne zamenjamo
            COMP        PLUS
            JEQ         oprestore
            
            COMP        MINUS
            JEQ         oprestore

            . top operator je (*,/), zamenjamo
            LDA         topop
            COMP        STAR
            JEQ         ophighqueue
            COMP        SLASH
            JEQ         ophighqueue

            J           oprestore

ophighqueue LDA         topop
            +STA        @queuetail . na konec vrste zapisemo A
            JSUB        queuepush . povecamo kazalec na konec vrste

            J           opcheck  

opbrack     JSUB        stackpop . zmanjšamo kazalec na vrh sklada
            +LDA        @stackptr . z vrha sklada preberemo v A
            STA         topop

            COMP        OPBRACK
            JEQ         opend

            +STA        @queuetail . na konec vrste zapisemo A
            JSUB        queuepush . povecamo kazalec na konec vrste
            J           opbrack

oprestore   LDA         topop
            +STA        @stackptr . na vrh sklada zapišemo A
            JSUB        stackpush . povečamo kazalec na vrh sklada
            
oppush      CLEAR       A
            LDCH        operator
            +STA         @stackptr . na vrh sklada zapišemo A
            JSUB        stackpush . povečamo kazalec na vrh sklada  

opend       LDA         #0
            STA         hasdigit

            J           readloop

isdigit     SUB         #48
            
            STA         in
            LDA         NUMBER
            MUL         TEN
            ADD         in
            STA         NUMBER

            LDA         #1
            STA         hasdigit
            J           readloop

halt        J           halt
            END         main

. callstack
call        RESW        1000 . rezerviraj prostor za sklad
calltop    EQU         *
callptr    RESW        1

. sklad za racunanje
stack       RESW        1000 . rezerviraj prostor za sklad
stacktop    EQU         *
stackptr    RESW        1

. vrsta
queue       RESW        1000 . rezerviraj prostor za vrsto
queuetop    EQU         *
queuehead   RESW        1 . kaze na prvo polno mesto
queuetail   RESW        1 . kaze na prvo prazno mesto

. naprave
stdin       BYTE        X'00'
stdout      BYTE        X'01'

. stanje registrov
stanjeA     RESW        1
stanjeL     RESW        1

. supported operations
PLUS        WORD        43. +
MINUS       WORD        45. -
STAR        WORD        42. *
SLASH       WORD        47. /
OPBRACK     WORD        40 . (
CLBRACK     WORD        41 . )

operator    RESB        1
NUMBER      RESW        1
numa        RESW        1
numb        RESW        1

ZERO        WORD        0
ONE         WORD        1
TEN         WORD        10
ZEROCHAR    BYTE        X'30'
digits      RESB        10
in          RESW        1
hasdigit    RESW        1
topop       RESW        1

. newline
CR          WORD        X'00000D'
LF          WORD        X'00000A'
newline     BYTE        X'0A'