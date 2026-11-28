include emu8086.inc

.MODEL SMALL
.STACK 100H

.DATA
    ; --- UI Strings ---
    MSG_WELCOME DB "=== 5-STAR CAFE BILLING ===", 0Dh, 0Ah, "$"
    MSG_LOGIN   DB "System Password (4 chars): $"
    MSG_VIP     DB 0Dh, 0Ah, "Enter VIP Phone (4 chars, 0000 to skip): $"
    MSG_VIP_OK  DB 0Dh, 0Ah, " > VIP Verified! Discount Active.", 0Dh, 0Ah, "$"
    
    MSG_NAME    DB 0Dh, 0Ah, "Enter Customer Name: $"
    MSG_TABLE   DB 0Dh, 0Ah, "Reserve Table No (1 to 5): $"
    MSG_TBL_ERR DB " > Table Occupied! Try another.", 0Dh, 0Ah, "$"
    MSG_TBL_OK  DB " > Table Reserved Successfully.", 0Dh, 0Ah, "$"
    
    ; --- CATEGORY MENU ---
    MSG_MAIN    DB 0Dh, 0Ah, "--- MAIN CATEGORIES ---"
                DB 0Dh, 0Ah, "1. Coffee Varieties"
                DB 0Dh, 0Ah, "2. Fresh Juices"
                DB 0Dh, 0Ah, "3. Fast Food"
                DB 0Dh, 0Ah, "4. Sweets & Ice Cream"
                DB 0Dh, 0Ah, "9. CHECKOUT & PRINT BILL"
                DB 0Dh, 0Ah, "Select Category (1-4, or 9): $"

    ; --- SUB-MENUS (Flavors & Types) ---
    MSG_COFFEE  DB 0Dh, 0Ah, "-- COFFEE FLAVORS --"
                DB 0Dh, 0Ah, "11. Espresso   (Rs.50)"
                DB 0Dh, 0Ah, "12. Mocha      (Rs.70)"
                DB 0Dh, 0Ah, "13. Cappuccino (Rs.90)"
                DB 0Dh, 0Ah, "Enter Item Code: $"

    MSG_JUICE   DB 0Dh, 0Ah, "-- FRESH JUICES --"
                DB 0Dh, 0Ah, "21. Apple Juice (Rs.40)"
                DB 0Dh, 0Ah, "22. Mango Juice (Rs.50)"
                DB 0Dh, 0Ah, "23. Orange Jc   (Rs.60)"
                DB 0Dh, 0Ah, "Enter Item Code: $"

    MSG_FOOD    DB 0Dh, 0Ah, "-- FAST FOOD --"
                DB 0Dh, 0Ah, "31. Beef Burger (Rs.150)"
                DB 0Dh, 0Ah, "32. Chk Pizza   (Rs.200)"
                DB 0Dh, 0Ah, "33. Fries       (Rs.80)"
                DB 0Dh, 0Ah, "Enter Item Code: $"

    MSG_SWEET   DB 0Dh, 0Ah, "-- SWEETS & ICE CREAM --"
                DB 0Dh, 0Ah, "41. Choco Cake   (Rs.100)"
                DB 0Dh, 0Ah, "42. Vanilla Ice  (Rs.80)"
                DB 0Dh, 0Ah, "43. Mango Ice    (Rs.90)"
                DB 0Dh, 0Ah, "Enter Item Code: $"

    MSG_QTY     DB "Enter Quantity: $"
    MSG_ERR     DB 0Dh, 0Ah, "Invalid Entry! Try again.", 0Dh, 0Ah, "$"
    
    ; --- Wait Messages ---
    MSG_WAIT    DB 0Dh, 0Ah, " > Please wait, adding to order...$"
    MSG_LOAD    DB 0Dh, 0Ah, "Processing Final Bill $"
    
    ; --- Receipt Strings ---
    MSG_BILL    DB 0Dh, 0Ah, "======================="
                DB 0Dh, 0Ah, "   FINAL RECEIPT       "
                DB 0Dh, 0Ah, "=======================$"
    MSG_C_NAME  DB 0Dh, 0Ah, "Customer : $"
    MSG_TBL_PRT DB 0Dh, 0Ah, "Table No : $"
    MSG_TOTAL   DB 0Dh, 0Ah, "Sub-Total: Rs.$"
    MSG_TAX     DB 0Dh, 0Ah, "Tax(12.5%):Rs.$"
    MSG_DISC    DB 0Dh, 0Ah, "VIP Disc : Rs.$"
    MSG_FINAL   DB 0Dh, 0Ah, "GRAND TOTAL: Rs.$"
    MSG_ID      DB 0Dh, 0Ah, "Trans ID : $"
    
    ; --- Arrays for SCASW (Inventory & Prices) ---
    ITEM_CODES  DW 11, 12, 13, 21, 22, 23, 31, 32, 33, 41, 42, 43
    ITEM_PRICES DW 50, 70, 90, 40, 50, 60, 150, 200, 80, 100, 80, 90
    
    ; --- State Management Arrays & Buffers ---
    TABLE_STATUS DB 0, 1, 0, 0, 0    
    VIP_STORE   DW '33', '44'        
    SYS_PASS    DW '12', '34'        
    INPUT_BUF   DW 2 DUP(?)
    CUST_NAME   DB 15 DUP('$')       
    
    ; --- Variables ---
    VIP_FLAG    DW 0                 
    SEL_TABLE   DW 0
    TOTAL_BILL  DW 0
    CURR_ITEM   DW 0
    CURR_QTY    DW 0
    TAX_AMT     DW 0
    DISC_AMT    DW 0
    FINAL_AMT   DW 0
    TRANS_ID    DW 0

.CODE

MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV ES, AX          

    CALL CLEAR_SCREEN
    LEA DX, MSG_WELCOME
    CALL PRINT_STR

    CALL LOGIN_SYSTEM
    CALL VERIFY_VIP
    
    LEA DX, MSG_NAME
    CALL PRINT_STR
    CALL GET_STRING_INPUT
    
    CALL RESERVE_TABLE

MAIN_MENU_LOOP:
    CALL CLEAR_SCREEN
    LEA DX, MSG_MAIN
    CALL PRINT_STR
    CALL GET_INPUT      
    
    CMP AX, 9          
    JE  DO_BILLING
    CMP AX, 1
    JE  CAT_COFFEE
    CMP AX, 2
    JE  CAT_JUICE
    CMP AX, 3
    JE  CAT_FOOD
    CMP AX, 4
    JE  CAT_SWEET
    
    JMP ERR_LBL

CAT_COFFEE:
    LEA DX, MSG_COFFEE
    CALL PRINT_STR
    JMP PROCESS_ITEM
CAT_JUICE:
    LEA DX, MSG_JUICE
    CALL PRINT_STR
    JMP PROCESS_ITEM
CAT_FOOD:
    LEA DX, MSG_FOOD
    CALL PRINT_STR
    JMP PROCESS_ITEM
CAT_SWEET:
    LEA DX, MSG_SWEET
    CALL PRINT_STR
    JMP PROCESS_ITEM

PROCESS_ITEM:
    CALL GET_INPUT
    MOV CURR_ITEM, AX
    CALL SEARCH_ITEM    
    CMP CURR_ITEM, 0    
    JE  ERR_LBL
    
    LEA DX, MSG_QTY
    CALL PRINT_STR
    CALL GET_INPUT
    MOV CURR_QTY, AX    
    
    CALL CALC_ITEM_PRICE
    
    LEA DX, MSG_WAIT
    CALL PRINT_STR
    CALL SHORT_DELAY    
    
    JMP MAIN_MENU_LOOP

ERR_LBL:
    CALL PRINT_ERROR
    JMP MAIN_MENU_LOOP

DO_BILLING:
    CALL LOADING_ANIM
    CALL APPLY_DISCOUNT
    CALL CALC_TAX
    CALL GENERATE_ID
    CALL PRINT_BILL
    CALL EXIT_PROG
MAIN ENDP

GET_STRING_INPUT PROC
    LEA DI, CUST_NAME
    MOV CX, 14
STR_LP:
    MOV AH, 01H
    INT 21H
    CMP AL, 0Dh         
    JE STR_DONE
    STOSB               
    LOOP STR_LP
STR_DONE:
    CALL NEW_LINE
    RET
GET_STRING_INPUT ENDP

LOGIN_SYSTEM PROC
    LEA DX, MSG_LOGIN
    CALL PRINT_STR
    CALL READ_4_CHARS
    CALL NEW_LINE
    LEA SI, SYS_PASS
    LEA DI, INPUT_BUF
    MOV CX, 2           
    CLD
    REPE CMPSW
    JNE BAD_LOGIN
    RET
BAD_LOGIN:
    CALL PRINT_ERROR
    JMP LOGIN_SYSTEM
LOGIN_SYSTEM ENDP

VERIFY_VIP PROC
    LEA DX, MSG_VIP
    CALL PRINT_STR
    CALL READ_4_CHARS
    CALL NEW_LINE
    LEA SI, VIP_STORE
    LEA DI, INPUT_BUF
    MOV CX, 2
    CLD
    REPE CMPSW
    JNE NOT_VIP
    MOV VIP_FLAG, 1     
    LEA DX, MSG_VIP_OK
    CALL PRINT_STR
NOT_VIP:
    RET
VERIFY_VIP ENDP

RESERVE_TABLE PROC
TBL_LOOP:
    LEA DX, MSG_TABLE
    CALL PRINT_STR
    CALL GET_INPUT
    CMP AX, 1
    JL  TBL_ERR
    CMP AX, 5
    JG  TBL_ERR
    MOV SEL_TABLE, AX   
    DEC AX              
    MOV BX, AX
    MOV AL, TABLE_STATUS[BX]
    CMP AL, 1           
    JE  TBL_ERR
    MOV TABLE_STATUS[BX], 1 
    LEA DX, MSG_TBL_OK
    CALL PRINT_STR
    RET
TBL_ERR:
    LEA DX, MSG_TBL_ERR
    CALL PRINT_STR
    JMP TBL_LOOP
RESERVE_TABLE ENDP

READ_4_CHARS PROC
    MOV CX, 4
    LEA SI, INPUT_BUF
    MOV BX, 0
RD_LP:
    MOV AH, 01H
    INT 21H
    MOV BYTE PTR [SI+BX], AL
    INC BX
    LOOP RD_LP
    RET
READ_4_CHARS ENDP

GET_INPUT PROC
    XOR BX, BX
INPUT_LOOP:
    MOV AH, 01H
    INT 21H
    CMP AL, 0Dh
    JE END_INPUT
    SUB AL, '0'
    MOV AH, 0
    PUSH AX
    MOV AX, BX
    MOV CX, 10
    MUL CX
    POP DX
    ADD AX, DX
    MOV BX, AX
    JMP INPUT_LOOP
END_INPUT:
    CALL NEW_LINE
    MOV AX, BX
    RET
GET_INPUT ENDP

INT_TO_ASCII PROC
    MOV CX, 0
    MOV BX, 10
DIV_LP:
    MOV DX, 0
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE DIV_LP
PRT_LP:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LOOP PRT_LP
    RET
INT_TO_ASCII ENDP

SEARCH_ITEM PROC
    MOV AX, CURR_ITEM
    LEA DI, ITEM_CODES
    MOV CX, 12          
    CLD
    REPNE SCASW
    JNE NOT_FOUND
    SUB DI, 2
    LEA BX, ITEM_CODES
    SUB DI, BX
    MOV BX, DI
    MOV AX, ITEM_PRICES[BX]
    MOV CURR_ITEM, AX   
    RET
NOT_FOUND:
    MOV CURR_ITEM, 0
    RET
SEARCH_ITEM ENDP

CALC_ITEM_PRICE PROC
    MOV AX, CURR_ITEM
    MOV BX, CURR_QTY
    MUL BX
    ADD TOTAL_BILL, AX
    RET
CALC_ITEM_PRICE ENDP

APPLY_DISCOUNT PROC
    MOV AX, TOTAL_BILL
    CMP VIP_FLAG, 1
    JNE NO_DISC
    MOV BX, 10
    MOV DX, 0
    DIV BX              
    MOV DISC_AMT, AX
    MOV AX, TOTAL_BILL
    SUB AX, DISC_AMT
NO_DISC:
    MOV FINAL_AMT, AX
    RET
APPLY_DISCOUNT ENDP

CALC_TAX PROC
    MOV AX, FINAL_AMT
    SHR AX, 3           
    MOV TAX_AMT, AX
    ADD FINAL_AMT, AX
    RET
CALC_TAX ENDP

GENERATE_ID PROC
    MOV AX, TOTAL_BILL
    ADD AX, 5678h
    ROL AX, 4
    XOR AX, 0F0Fh
    MOV TRANS_ID, AX
    RET
GENERATE_ID ENDP

; --- FIX: PUSH CX & POP CX IN DELAY ---
SHORT_DELAY PROC
    PUSH CX             ; PUSH: Bahar wali LOOP ki ginti ko save karega
    MOV CX, 0500h       ; Thora sa delay (ab safe hai)
SD_LOOP:
    NOP
    LOOP SD_LOOP
    POP CX              ; POP: Bahar wali LOOP ki ginti wapis layega
    RET
SHORT_DELAY ENDP

LOADING_ANIM PROC
    CALL CLEAR_SCREEN
    LEA DX, MSG_LOAD
    CALL PRINT_STR
    MOV CX, 3           ; Yeh hai wo loop jo 3 dafa chalna chahiye tha
ANIM_LOOP:
    MOV AH, 02H
    MOV DL, '.'
    INT 21H
    CALL SHORT_DELAY    ; Ab ye delay CX ko kharab nahi karega!
    LOOP ANIM_LOOP
    RET
LOADING_ANIM ENDP
; ---------------------------------------------

PRINT_BILL PROC
    CALL CLEAR_SCREEN
    LEA DX, MSG_BILL
    CALL PRINT_STR
    
    LEA DX, MSG_C_NAME
    CALL PRINT_STR
    LEA DX, CUST_NAME
    CALL PRINT_STR
    
    LEA DX, MSG_TBL_PRT
    CALL PRINT_STR
    MOV AX, SEL_TABLE
    CALL INT_TO_ASCII
    
    LEA DX, MSG_TOTAL
    CALL PRINT_STR
    MOV AX, TOTAL_BILL
    CALL INT_TO_ASCII
    
    CMP VIP_FLAG, 1
    JNE SKIP_DISC_PRT
    LEA DX, MSG_DISC
    CALL PRINT_STR
    MOV AX, DISC_AMT
    CALL INT_TO_ASCII
SKIP_DISC_PRT:
    
    LEA DX, MSG_TAX
    CALL PRINT_STR
    MOV AX, TAX_AMT
    CALL INT_TO_ASCII
    
    LEA DX, MSG_FINAL
    CALL PRINT_STR
    MOV AX, FINAL_AMT
    CALL INT_TO_ASCII
    
    LEA DX, MSG_ID
    CALL PRINT_STR
    MOV AX, TRANS_ID
    CALL INT_TO_ASCII
    CALL NEW_LINE
    RET
PRINT_BILL ENDP

CLEAR_SCREEN PROC
    MOV AX, 0600H
    MOV BH, 07H
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H
    MOV AH, 02H
    MOV BH, 0
    MOV DX, 0
    INT 10H
    RET
CLEAR_SCREEN ENDP

PRINT_STR PROC
    MOV AH, 09H
    INT 21H
    RET
PRINT_STR ENDP

NEW_LINE PROC
    MOV AH, 02H
    MOV DL, 0Dh
    INT 21H
    MOV DL, 0Ah
    INT 21H
    RET
NEW_LINE ENDP

BEEP_SOUND PROC
    MOV AH, 02H
    MOV DL, 07H
    INT 21H
    RET
BEEP_SOUND ENDP

PRINT_ERROR PROC
    LEA DX, MSG_ERR
    CALL PRINT_STR
    CALL BEEP_SOUND
    RET
PRINT_ERROR ENDP

EXIT_PROG PROC
    MOV AH, 4CH
    INT 21H
EXIT_PROG ENDP

END MAIN