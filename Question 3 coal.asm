; Compare two strings using CMPSW in EMU8086
.model small
.stack 100h
.data
str1 dw 'ABCD','$'      ; First string (array of words)
str2 dw 'ABCD','$'      ; Second string (array of words)

msg_equal db 13,10,'Strings are EQUAL.$'
msg_notequal db 13,10,'Strings are NOT equal.$'

.code
main proc
    mov ax,@data
    mov ds,ax           ; Initialize DS segment
    mov es,ax           ; Initialize ES segment (same segment for demo)

    lea si,str1         ; SI points to first string
    lea di,str2         ; DI points to second string

    mov cx,2            ; Number of words to compare (length of string)
    repe cmpsw          ; Compare words while equal

    jcxz equal          ; If CX=0, all words matched
    ; If mismatch
    lea dx,msg_notequal
    mov ah,9
    int 21h
    jmp endprog

equal:
    lea dx,msg_equal
    mov ah,9
    int 21h

endprog:
    mov ah,4Ch
    int 21h
main endp
end main
