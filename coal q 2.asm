.MODEL SMALL
.STACK 100H

.DATA
    MSG_IN  DB  'Enter a number (0-99): $'
    MSG1    DB  13,10,'Original  : $'
    MSG2    DB  13,10,'After ROL : $'
    MSG3    DB  13,10,'After ROR : $'
    MSG4    DB  13,10,'Quotient  : $'
    MSG5    DB  13,10,'Remainder : $'

.CODE

MAIN PROC
    MOV  AX, @DATA
    MOV  DS, AX

    ; ---- prompt user ----
    MOV  AH, 09H
    LEA  DX, MSG_IN
    INT  21H

    ; ---- read first digit ----
    MOV  AH, 01H
    INT  21H                 ; AL = first digit (ASCII)
    SUB  AL, '0'             ; convert to number
    MOV  BL, AL              ; BL = first digit value

    ; ---- check if second digit entered ----
    MOV  AH, 01H
    INT  21H                 ; AL = second char
    CMP  AL, 0DH             ; 0DH = Enter key
    JE   DONE_INPUT          ; only 1 digit was entered

    ; ---- second digit exists ----
    ; BL already has first digit, multiply by 10
    MOV  AL, BL
    MOV  AH, 0
    MOV  CL, 10
    MUL  CL                  ; AX = first digit * 10
    MOV  BL, AL              ; BL = first digit * 10

    MOV  AH, 01H             ; read second digit (already read above   it is in AL)
    ; wait   AL still has second digit from previous read
    SUB  AL, '0'             ; convert second digit
    ADD  BL, AL              ; BL = (first*10) + second

    ; ---- eat the Enter key ----
    MOV  AH, 01H
    INT  21H

DONE_INPUT:
    ; BL = user entered number (0-99)
    MOV  BH, BL              ; BH = backup original

    ; ---- display original ----
    MOV  AH, 09H
    LEA  DX, MSG1
    INT  21H
    CALL PRINT_DEC

    ; ---- ROL: rotate left once ----
    MOV  BL, BH
    ROL  BL, 1

    MOV  AH, 09H
    LEA  DX, MSG2
    INT  21H
    CALL PRINT_DEC

    ; ---- ROR: rotate right once on original ----
    MOV  BL, BH
    ROR  BL, 1

    MOV  AH, 09H
    LEA  DX, MSG3
    INT  21H
    CALL PRINT_DEC

    ; ---- DIV original by 2 ----
    MOV  AL, BH              ; AL = original
    MOV  AH, 0               ; clear AH (AX = 16-bit dividend)
    MOV  BL, 2
    DIV  BL                  ; AL = quotient, AH = remainder

    MOV  BL, AL
    MOV  AH, 09H
    LEA  DX, MSG4
    INT  21H
    CALL PRINT_DEC

    MOV  BL, AH              ; remainder
    MOV  AH, 09H
    LEA  DX, MSG5
    INT  21H
    CALL PRINT_DEC

    MOV  AH, 4CH
    INT  21H

MAIN ENDP

; -----------------------------------------------
; PRINT_DEC   prints BL as decimal number
; -----------------------------------------------
PRINT_DEC PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    XOR  AX, AX
    MOV  AL, BL
    XOR  CX, CX

PD_DIV:
    XOR  DX, DX
    MOV  BX, 10
    DIV  BX
    PUSH DX
    INC  CX
    CMP  AX, 0
    JNZ  PD_DIV

PD_PRINT:
    POP  DX
    ADD  DL, '0'
    MOV  AH, 02H
    INT  21H
    LOOP PD_PRINT

    POP  DX
    POP  CX
    POP  BX
    POP  AX
    RET
PRINT_DEC ENDP

END MAIN