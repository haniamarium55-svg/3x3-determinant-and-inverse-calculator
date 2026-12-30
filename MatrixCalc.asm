; ============================================================
; Project 2 : 3x3 Determinant & Inverse Calculator (MASM x86)
; Language  : MASM only (32-bit, Irvine32)
; Features  : manual input validation, Det via cofactor expansion
;             (first row, reuses Det2x2), inverse via adjugate,
;             singular check, fractions reduced with GCD
; ============================================================
INCLUDE Irvine32.inc          ; Irvine32.inc already sets .386 / .model flat,stdcall

; ---------- Prototypes (needed for INVOKE) ----------
Det2x2           PROTO, m1:SDWORD, m2:SDWORD, m3:SDWORD, m4:SDWORD
GCD              PROTO, x:DWORD, y:DWORD
ValidateAndParse PROTO, pStr:PTR BYTE, pOut:PTR SDWORD
DisplayMatrix    PROTO, pMat:PTR SDWORD
PrintFraction    PROTO, num:SDWORD, den:SDWORD
ShowInverse      PROTO, dv:SDWORD

; ---------- Macros ----------
; Set overflow flag variable if the last arithmetic op overflowed
CHKOVF MACRO
    LOCAL ok
    jno ok
    mov ovfFlag, 1
ok:
ENDM

; mdst = matA[mr][mc]  (uses EAX)
GETEL MACRO mdst, mr, mc
    mov eax, mr
    lea eax, [eax+eax*2]          ; row*3
    add eax, mc                   ; + col
    mov mdst, matA[eax*4]
ENDM

.data
matA     SDWORD 9 DUP(0)          ; the matrix entered by user (row-major)
cofM     SDWORD 9 DUP(0)          ; cofactor matrix
adjM     SDWORD 9 DUP(0)          ; adjugate = transpose of cofactor matrix
othr     BYTE 1,2, 0,2, 0,1       ; "the other two indices" for k = 0,1,2
detVal   SDWORD 0
tmpVal   SDWORD 0
ovfFlag  DWORD 0                  ; 1 if 32-bit overflow happened
inBuf    BYTE 64 DUP(0)           ; input string buffer

msgTitle  BYTE "=== 3x3 Determinant & Inverse Calculator (MASM x86) ===",0Dh,0Ah,0
msgEnter  BYTE "Enter matrix A (9 integers, row by row):",0Dh,0Ah,0
msgA      BYTE "  A[",0
msgMid    BYTE "][",0
msgEq     BYTE "] = ",0
msgBad    BYTE "  Invalid input! Must be a number within signed 32-bit range. Try again.",0Dh,0Ah,0
msgShown  BYTE 0Dh,0Ah,"Matrix A as entered:",0Dh,0Ah,0
msgMenu   BYTE 0Dh,0Ah,"----- MENU -----",0Dh,0Ah
          BYTE "1) Determinant",0Dh,0Ah
          BYTE "2) Inverse",0Dh,0Ah
          BYTE "3) Re-enter matrix",0Dh,0Ah
          BYTE "4) Exit",0Dh,0Ah
          BYTE "Choice: ",0
msgBadCh  BYTE "Invalid choice. Press 1, 2, 3 or 4.",0Dh,0Ah,0
msgDet    BYTE "Determinant |A| = ",0
msgSing   BYTE "|A| = 0 -> No inverse exists (matrix is singular)",0Dh,0Ah,0
msgOvf    BYTE "Result exceeds the 32-bit range (overflow). Use smaller values.",0Dh,0Ah,0
msgAdj    BYTE "Adjugate adj(A):",0Dh,0Ah,0
msgInv    BYTE "Inverse A^-1 = (1/|A|) * adj(A):",0Dh,0Ah,0
msgBye    BYTE "Goodbye!",0Dh,0Ah,0
msgL      BYTE "| ",0
msgR      BYTE "|",0

.code

; ------------------------------------------------------------
; Det2x2: returns m1*m4 - m2*m3 in EAX (flags overflow)
; ------------------------------------------------------------
Det2x2 PROC USES ebx, m1:SDWORD, m2:SDWORD, m3:SDWORD, m4:SDWORD
    mov eax, m1
    imul eax, m4                  ; m1*m4
    CHKOVF
    mov ebx, m2
    imul ebx, m3                  ; m2*m3
    CHKOVF
    sub eax, ebx                  ; m1*m4 - m2*m3
    CHKOVF
    ret
Det2x2 ENDP

; ------------------------------------------------------------
; Det3x3: cofactor expansion along first row, uses Det2x2
; det = a11*M11 - a12*M12 + a13*M13 ; result in EAX
; ------------------------------------------------------------
Det3x3 PROC USES ebx ecx edx
    LOCAL m11:SDWORD, m12:SDWORD, m13:SDWORD
    INVOKE Det2x2, matA[16], matA[20], matA[28], matA[32]   ; minor of a11
    mov m11, eax
    INVOKE Det2x2, matA[12], matA[20], matA[24], matA[32]   ; minor of a12
    mov m12, eax
    INVOKE Det2x2, matA[12], matA[16], matA[24], matA[28]   ; minor of a13
    mov m13, eax

    mov eax, matA[0]
    imul eax, m11                 ; a11*M11
    CHKOVF
    mov ebx, matA[4]
    imul ebx, m12                 ; a12*M12
    CHKOVF
    mov ecx, matA[8]
    imul ecx, m13                 ; a13*M13
    CHKOVF
    sub eax, ebx                  ; a11*M11 - a12*M12
    CHKOVF
    add eax, ecx                  ; + a13*M13
    CHKOVF
    ret
Det3x3 ENDP

; ------------------------------------------------------------
; CofactorMatrix: fills cofM using Det2x2 and sign (-1)^(i+j)
; ------------------------------------------------------------
CofactorMatrix PROC USES eax ebx ecx edx esi edi
    LOCAL i:DWORD, j:DWORD, r1:DWORD, r2:DWORD, c1:DWORD, c2:DWORD
    mov i, 0
cfRow:
    mov eax, i
    movzx ebx, othr[eax*2]        ; first remaining row
    mov r1, ebx
    movzx ebx, othr[eax*2+1]      ; second remaining row
    mov r2, ebx
    mov j, 0
cfCol:
    mov eax, j
    movzx ebx, othr[eax*2]        ; first remaining column
    mov c1, ebx
    movzx ebx, othr[eax*2+1]      ; second remaining column
    mov c2, ebx
    GETEL ebx, r1, c1
    GETEL ecx, r1, c2
    GETEL esi, r2, c1
    GETEL edi, r2, c2
    INVOKE Det2x2, ebx, ecx, esi, edi       ; minor in EAX
    mov edx, i
    add edx, j
    test edx, 1                   ; odd (i+j) -> negative sign
    jz cfPos
    neg eax
cfPos:
    mov edx, i
    lea edx, [edx+edx*2]
    add edx, j                    ; index = i*3 + j
    mov cofM[edx*4], eax
    inc j
    cmp j, 3
    jb cfCol
    inc i
    cmp i, 3
    jb cfRow
    ret
CofactorMatrix ENDP

; ------------------------------------------------------------
; Adjugate: adjM[j][i] = cofM[i][j]  (transpose)
; ------------------------------------------------------------
Adjugate PROC USES eax ebx ecx edx
    xor ebx, ebx                  ; i
adRow:
    xor ecx, ecx                  ; j
adCol:
    lea edx, [ebx+ebx*2]
    add edx, ecx                  ; i*3+j
    mov eax, cofM[edx*4]
    lea edx, [ecx+ecx*2]
    add edx, ebx                  ; j*3+i
    mov adjM[edx*4], eax
    inc ecx
    cmp ecx, 3
    jb adCol
    inc ebx
    cmp ebx, 3
    jb adRow
    ret
Adjugate ENDP

; ------------------------------------------------------------
; GCD: Euclid on unsigned values (pass absolute values), result in EAX
; ------------------------------------------------------------
GCD PROC USES ebx edx, x:DWORD, y:DWORD
    mov eax, x
    mov ebx, y
gcdLoop:
    cmp ebx, 0
    je gcdDone
    xor edx, edx
    div ebx                       ; EDX = EAX mod EBX
    mov eax, ebx
    mov ebx, edx
    jmp gcdLoop
gcdDone:
    ret
GCD ENDP

; ------------------------------------------------------------
; PrintFraction: prints num/den reduced to lowest terms,
; sign handled correctly, denominator 1 is not shown
; ------------------------------------------------------------
PrintFraction PROC USES eax ebx ecx edx, num:SDWORD, den:SDWORD
    LOCAL an:DWORD, dn:DWORD, sgn:DWORD
    mov eax, num
    cmp eax, 0
    jne pfNonZero
    call WriteDec                 ; EAX = 0 -> prints "0"
    jmp pfDone
pfNonZero:
    mov sgn, 0
    mov ebx, den
    cmp eax, 0
    jge pfA
    neg eax                       ; |num|
    xor sgn, 1
pfA:
    cmp ebx, 0
    jge pfB
    neg ebx                       ; |den|
    xor sgn, 1
pfB:
    mov an, eax
    mov dn, ebx
    INVOKE GCD, an, dn
    mov ebx, eax                  ; g
    mov eax, an
    xor edx, edx
    div ebx
    mov an, eax                   ; |num| / g
    mov eax, dn
    xor edx, edx
    div ebx
    mov dn, eax                   ; |den| / g
    cmp sgn, 0
    je pfPos
    mov al, '-'
    call WriteChar
pfPos:
    mov eax, an
    call WriteDec
    cmp dn, 1
    je pfDone
    mov al, '/'
    call WriteChar
    mov eax, dn
    call WriteDec
pfDone:
    ret
PrintFraction ENDP

; ------------------------------------------------------------
; ValidateAndParse: string -> signed 32-bit integer
; returns EAX = 1 (valid, value stored at pOut) or 0 (invalid)
; accepts: spaces, optional +/-, digits, trailing spaces
; ------------------------------------------------------------
ValidateAndParse PROC USES ebx ecx edx esi edi, pStr:PTR BYTE, pOut:PTR SDWORD
    LOCAL dig:DWORD
    mov esi, pStr
    xor edi, edi                  ; EDI = negative flag
    xor ebx, ebx                  ; EBX = accumulator (unsigned)
    xor ecx, ecx                  ; ECX = digit count
vpSkip:
    mov al, [esi]
    cmp al, ' '
    jne vpSign
    inc esi
    jmp vpSkip
vpSign:
    cmp al, '-'
    jne vpPlus
    mov edi, 1
    inc esi
    jmp vpDigits
vpPlus:
    cmp al, '+'
    jne vpDigits
    inc esi
vpDigits:
    movzx eax, BYTE PTR [esi]
    cmp al, '0'
    jb vpEnd
    cmp al, '9'
    ja vpEnd
    sub eax, '0'
    mov dig, eax
    mov eax, ebx
    mov edx, 10
    mul edx                       ; acc*10 (CF=1 if > 32 bits)
    jc vpBad
    add eax, dig
    jc vpBad
    mov ebx, eax
    inc ecx
    inc esi
    jmp vpDigits
vpEnd:
    cmp ecx, 0                    ; no digits at all -> invalid
    je vpBad
vpTrail:
    mov al, [esi]
    cmp al, ' '
    jne vpChk
    inc esi
    jmp vpTrail
vpChk:
    cmp al, 0                     ; anything else left -> invalid
    jne vpBad
    cmp edi, 0
    jne vpNeg
    cmp ebx, 7FFFFFFFh            ; positive max
    ja vpBad
    mov eax, ebx
    jmp vpStore
vpNeg:
    cmp ebx, 80000000h            ; negative max magnitude
    ja vpBad
    mov eax, ebx
    neg eax
vpStore:
    mov edx, pOut
    mov [edx], eax
    mov eax, 1
    ret
vpBad:
    xor eax, eax
    ret
ValidateAndParse ENDP

; ------------------------------------------------------------
; ReadMatrix: reads 9 integers as strings, validates each one
; ------------------------------------------------------------
ReadMatrix PROC USES eax ebx ecx edx
    mov edx, OFFSET msgEnter
    call WriteString
    xor ebx, ebx                  ; element number 0..8
rmLoop:
    cmp ebx, 9
    jae rmDone
rmAsk:
    mov edx, OFFSET msgA
    call WriteString
    mov eax, ebx
    xor edx, edx
    mov ecx, 3
    div ecx                       ; EAX = row, EDX = col
    push edx
    inc eax
    call WriteDec                 ; row+1
    mov edx, OFFSET msgMid
    call WriteString
    pop eax
    inc eax
    call WriteDec                 ; col+1
    mov edx, OFFSET msgEq
    call WriteString
    mov edx, OFFSET inBuf
    mov ecx, SIZEOF inBuf - 1
    call ReadString               ; read as text
    INVOKE ValidateAndParse, ADDR inBuf, ADDR tmpVal
    cmp eax, 0
    jne rmOk
    mov edx, OFFSET msgBad
    call WriteString
    jmp rmAsk                     ; ask the same element again
rmOk:
    mov eax, tmpVal
    mov matA[ebx*4], eax
    inc ebx
    jmp rmLoop
rmDone:
    ret
ReadMatrix ENDP

; ------------------------------------------------------------
; DisplayMatrix: prints a 3x3 SDWORD matrix (pointer in pMat)
; ------------------------------------------------------------
DisplayMatrix PROC USES eax ebx ecx edx esi, pMat:PTR SDWORD
    mov esi, pMat
    mov ebx, 3
dmRow:
    mov edx, OFFSET msgL
    call WriteString
    mov ecx, 3
dmCol:
    mov eax, [esi]
    call WriteInt
    mov al, 9                     ; TAB
    call WriteChar
    add esi, 4
    loop dmCol
    mov edx, OFFSET msgR
    call WriteString
    call Crlf
    dec ebx
    jnz dmRow
    ret
DisplayMatrix ENDP

; ------------------------------------------------------------
; ShowInverse: prints adjM[i][j] / dv as reduced fractions
; ------------------------------------------------------------
ShowInverse PROC USES eax ebx ecx edx esi, dv:SDWORD
    mov esi, OFFSET adjM
    mov ebx, 3
siRow:
    mov edx, OFFSET msgL
    call WriteString
    mov ecx, 3
siCol:
    INVOKE PrintFraction, SDWORD PTR [esi], dv
    mov al, 9
    call WriteChar
    add esi, 4
    loop siCol
    mov edx, OFFSET msgR
    call WriteString
    call Crlf
    dec ebx
    jnz siRow
    ret
ShowInverse ENDP

; ------------------------------------------------------------
; ShowEntered: confirmation display of matrix A
; ------------------------------------------------------------
ShowEntered PROC USES edx
    mov edx, OFFSET msgShown
    call WriteString
    INVOKE DisplayMatrix, OFFSET matA
    ret
ShowEntered ENDP

; ------------------------------------------------------------
; ShowMenu: prints the main menu
; ------------------------------------------------------------
ShowMenu PROC USES edx
    mov edx, OFFSET msgMenu
    call WriteString
    ret
ShowMenu ENDP

; ------------------------------------------------------------
; main
; ------------------------------------------------------------
main PROC
    mov edx, OFFSET msgTitle
    call WriteString
    call ReadMatrix
    call ShowEntered

menuLoop:
    call ShowMenu
    call ReadChar                 ; single key choice
    call WriteChar
    call Crlf
    cmp al, '1'
    je doDet
    cmp al, '2'
    je doInv
    cmp al, '3'
    je doRe
    cmp al, '4'
    je doExit
    mov edx, OFFSET msgBadCh
    call WriteString
    jmp menuLoop

doDet:
    mov ovfFlag, 0
    call Det3x3
    cmp ovfFlag, 0
    jne showOvf
    mov edx, OFFSET msgDet
    call WriteString
    call WriteInt                 ; EAX still holds determinant
    call Crlf
    jmp menuLoop

doInv:
    mov ovfFlag, 0
    call Det3x3
    mov detVal, eax
    cmp ovfFlag, 0
    jne showOvf
    cmp eax, 0
    jne invOk
    mov edx, OFFSET msgSing       ; singular: no division
    call WriteString
    jmp menuLoop
invOk:
    call CofactorMatrix
    cmp ovfFlag, 0
    jne showOvf
    call Adjugate
    mov edx, OFFSET msgDet
    call WriteString
    mov eax, detVal
    call WriteInt
    call Crlf
    mov edx, OFFSET msgAdj
    call WriteString
    INVOKE DisplayMatrix, OFFSET adjM
    mov edx, OFFSET msgInv
    call WriteString
    INVOKE ShowInverse, detVal
    jmp menuLoop

doRe:
    call ReadMatrix
    call ShowEntered
    jmp menuLoop

showOvf:
    mov edx, OFFSET msgOvf
    call WriteString
    jmp menuLoop

doExit:
    mov edx, OFFSET msgBye
    call WriteString
    exit
main ENDP
END main
