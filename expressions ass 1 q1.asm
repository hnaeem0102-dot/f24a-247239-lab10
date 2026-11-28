; Program 1: Single-digit result
.MODEL TINY
.CODE
ORG 100h

START:
    ; Step 1: 5 * 2
    MOV AL, 5
    MOV BL, 2
    MUL BL            ; AX = 10

    MOV CX, AX        ; save result in CX

    ; Step 2: 8 - 6
    MOV AL, 8
    SUB AL, 6         ; AL = 2

    ; Step 3: Add results (10 + 2 = 12)
    ADD CX, AX        ; CX = 12

    ; Step 4: Divide by 4
    MOV AX, CX
    MOV BL, 4
    DIV BL            ; AL = 3

    ; Step 5: Convert to ASCII and print
    ADD AL, 30h
    MOV DL, AL
    MOV AH, 2
    INT 21h

    ; Exit
    MOV AH, 4Ch
    INT 21h
END START
