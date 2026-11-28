.model small
.stack 100h

.data
msg1 db 13,10,'Enter a number (0-9): $'
msg2 db 13,10,'Original Number: $'
msg3 db 13,10,'After SHL (Shift Left): $'
msg4 db 13,10,'After SHR (Shift Right): $'

original db ?

.code
main proc

    mov ax,@data
    mov ds,ax

    ; Input
    lea dx,msg1
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h

    sub al,30h
    mov original,al

    ; Original Number
    lea dx,msg2
    mov ah,09h
    int 21h

    mov al,original
    call PrintNum

    ; SHL
    lea dx,msg3
    mov ah,09h
    int 21h

    mov al,original
    shl al,1
    call PrintNum

    ; SHR
    lea dx,msg4
    mov ah,09h
    int 21h

    mov al,original
    shr al,1
    call PrintNum

    mov ah,4Ch
    int 21h

main endp
PrintNum proc

    aam             ; AH=tens, AL=ones

    mov bx,ax

    cmp bh,0
    je ones_only

    mov dl,bh
    add dl,'0'
    mov ah,02h
    int 21h

ones_only:

    mov dl,bl
    add dl,'0'
    mov ah,02h
    int 21h

    ret

PrintNum endp

end main