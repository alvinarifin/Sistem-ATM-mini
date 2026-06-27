                                                     ORG 100h
JMP START

;=========================================================
; DATA LOGIN
;=========================================================

PIN         DB '1234'
INPUT_PIN   DB 4 DUP(?)
PIN_BARU    DB 4 DUP(?)
PIN_LAMA    DB 4 DUP(?)
KESEMPATAN  DB 3

;=========================================================
; DATA NASABAH
;=========================================================

NAMA        DB 'ALFIN','$'
NOREK       DB '1234567890','$'
JENIS       DB 'TABUNGAN','$'                                                                 
STATUS      DB 'AKTIF','$'

SALDO       DW 10000

;=========================================================
; BUFFER INPUT
;=========================================================

BUFFER      DB 6 DUP(?)
NOMINAL     DW 0

;=========================================================
; STRINGS
;=========================================================
MSG_WELCOME DB 13,10
            DB '====================================',13,10
            DB '        SELAMAT DATANG DI',13,10
            DB '             ATM MINI',13,10
            DB '====================================',13,10
            DB ' Silakan Masukkan PIN Anda',13,10
            DB ' Untuk Melanjutkan Transaksi',13,10
            DB '====================================',13,10,'$'                                          
                                          
                                          
MSG_LOGIN   DB 13,10,'=== LOGIN ATM ===$'
MSG_PIN     DB 13,10,'Masukkan PIN: $'
MSG_OK      DB 13,10,'Login Berhasil$'
MSG_SALAH   DB 13,10,'PIN Salah$'
MSG_BLOCK   DB 13,10,'ATM DIBLOKIR$'

MENU DB 13,10
     DB '===== ATM MINI =====',13,10
     DB '1. Cek Saldo',13,10
     DB '2. Tarik Tunai',13,10
     DB '3. Setor Tunai',13,10
     DB '4. Transfer',13,10
     DB '5. Ganti PIN',13,10
     DB '6. Informasi Nasabah',13,10
     DB '7. Keluar',13,10
     DB 'Pilih: $'

MSG_SALDO DB 13,10,'Saldo: Rp $'
MSG_TARIK DB 13,10,'Tarik Tunai: $'
MSG_SETOR DB 13,10,'Setor Tunai: $'
MSG_TRF   DB 13,10,'No Rek Tujuan: $'
MSG_TRF2  DB 13,10,'Nominal Transfer: $'
MSG_PINBARU DB 13,10,'PIN Baru: $'
MSG_PINLAMA DB 13,10,'PIN Lama: $'

MSG_OKTX  DB 13,10,'Transaksi Berhasil$'
MSG_SISA  DB 13,10,'Saldo Tersisa : Rp $'
MSG_FAIL  DB 13,10,'Saldo Tidak Cukup$'
MSG_LOGIN_LAGI DB 13,10
               DB 'PIN berhasil diubah.'
               DB 13,10
               DB 'Silakan login kembali...$'
MSG_INV   DB 13,10,'Menu Tidak Valid$'
MSG_ENTER DB 13,10,'ENTER untuk lanjut...$'
MSG_INFO DB 13,10
         DB '========================================',13,10
         DB '        INFORMASI NASABAH',13,10
         DB '========================================$'

MSG_NAMA DB 13,10,'Nama            : $'
MSG_REK  DB 13,10,'No Rekening     : $'
MSG_JNS  DB 13,10,'Jenis Rekening  : $'
MSG_STS  DB 13,10,'Status Rekening : $'

;=========================================================
; START
;=========================================================

START:
MOV AX,CS
MOV DS,AX

MOV AH,09H
LEA DX,MSG_WELCOME
INT 21H

JMP LOGIN

;=========================================================
; LOGIN
;=========================================================

LOGIN:
MOV AH,09H
LEA DX,MSG_LOGIN
INT 21H

MOV AH,09H
LEA DX,MSG_PIN
INT 21H

LEA SI,INPUT_PIN
MOV CX,4

LP_PIN:
MOV AH,01H
INT 21H
MOV [SI],AL
INC SI
LOOP LP_PIN

; CEK PIN
LEA SI,INPUT_PIN
LEA DI,PIN
MOV CX,4

CEK:
MOV AL,[SI]
CMP AL,[DI]
JNE SALAH
INC SI
INC DI
LOOP CEK

JMP MENU_UTAMA

SALAH:
DEC KESEMPATAN
MOV AH,09H
LEA DX,MSG_SALAH
INT 21H

CMP KESEMPATAN,0
JE BLOK

JMP LOGIN

BLOK:
MOV AH,09H
LEA DX,MSG_BLOCK
INT 21H
JMP EXIT

;=========================================================
; MENU
;=========================================================

MENU_UTAMA:
MOV AH,09H
LEA DX,MENU
INT 21H

MOV AH,01H
INT 21H

CMP AL,'1'
JE CEK_SALDO

CMP AL,'2'
JE TARIK 

CMP AL,'3'
JE SETOR 

CMP AL,'4'
JE TRANSFER 

CMP AL,'5'
JE GANTI  

CMP AL,'6'
JE INFO_NASABAH   

CMP AL,'7'
JE EXIT

MOV AH,09H
LEA DX,MSG_INV
INT 21H
JMP MENU_UTAMA

;=========================================================
; INPUT ANGKA MULTI DIGIT
;=========================================================

INPUT_ANGKA PROC

    MOV NOMINAL,0

BACA:
    MOV AH,01H
    INT 21H

    CMP AL,13
    JE SELESAI

    CMP AL,'0'
    JB BACA

    CMP AL,'9'
    JA BACA

    SUB AL,'0'

    MOV BL,AL
    XOR BH,BH

    MOV AX,NOMINAL

    MOV CX,10
    MUL CX

    ADD AX,BX

    MOV NOMINAL,AX

    JMP BACA

SELESAI:
    MOV AX,NOMINAL
    RET

INPUT_ANGKA ENDP

;=========================================================
; CEK SALDO
;=========================================================

CEK_SALDO:
MOV AH,09H
LEA DX,MSG_SALDO
INT 21H

MOV AX,SALDO
CALL CETAK

CALL ENTER
JMP MENU_UTAMA

;=========================================================
; TARIK
;=========================================================

TARIK:
    MOV AH,09H
    LEA DX,MSG_TARIK
    INT 21H

CALL INPUT_ANGKA

MOV CX,AX

MOV AX,SALDO

CMP AX,CX
JB GAGAL

SUB AX,CX

MOV SALDO,AX  

; Tampilkan Transaksi Berhasil
MOV AH,09H
LEA DX,MSG_OKTX
INT 21H 
       
MOV AH,09H
LEA DX,MSG_SISA
INT 21H

MOV AX,SALDO
CALL CETAK

CALL ENTER

JMP MENU_UTAMA

;=========================================================
; SETOR
;=========================================================

SETOR:
MOV AH,09H
LEA DX,MSG_SETOR
INT 21H

CALL INPUT_ANGKA
ADD SALDO,AX

MOV AH,09H
LEA DX,MSG_OKTX
INT 21H

MOV AH,09H
LEA DX,MSG_SISA
INT 21H

MOV AX,SALDO
CALL CETAK

CALL ENTER
JMP MENU_UTAMA

;=========================================================
; TRANSFER
;=========================================================

TRANSFER:

MOV AH,09H
LEA DX,MSG_TRF
INT 21H

CALL INPUT_ANGKA       ; nomor rekening

MOV AH,09H
LEA DX,MSG_TRF2
INT 21H

CALL INPUT_ANGKA       ; nominal
MOV CX,AX

MOV AX,SALDO
CMP AX,CX
JB GAGAL

SUB AX,CX
MOV SALDO,AX

MOV AH,09H
LEA DX,MSG_OKTX
INT 21H 

MOV AH,09H
LEA DX,MSG_SISA
INT 21H

MOV AX,SALDO
CALL CETAK

CALL ENTER

JMP MENU_UTAMA

;=========================================================
; GANTI PIN (verifikasi dulu)
;=========================================================

GANTI:
MOV AH,09H
LEA DX,MSG_PINLAMA
INT 21H

LEA SI,INPUT_PIN
MOV CX,4

LP_CEK2:
MOV AH,01H
INT 21H
CMP AL,[SI]
JNE MENU_UTAMA
INC SI
LOOP LP_CEK2

MOV AH,09H
LEA DX,MSG_PINBARU
INT 21H

LEA SI,PIN
MOV CX,4

LP_NEW:
MOV AH,01H
INT 21H
MOV [SI],AL
INC SI
LOOP LP_NEW  

MOV AH,09H
LEA DX,MSG_LOGIN_LAGI
INT 21H

MOV KESEMPATAN,3

JMP LOGIN  

;=========================================================
; INFORMASI NASABAH
;=========================================================

INFO_NASABAH:

MOV AH,09H
LEA DX,MSG_INFO
INT 21H

MOV AH,09H
LEA DX,MSG_NAMA
INT 21H

MOV AH,09H
LEA DX,NAMA
INT 21H

MOV AH,09H
LEA DX,MSG_REK
INT 21H

MOV AH,09H
LEA DX,NOREK
INT 21H

MOV AH,09H
LEA DX,MSG_JNS
INT 21H

MOV AH,09H
LEA DX,JENIS
INT 21H

MOV AH,09H
LEA DX,MSG_STS
INT 21H

MOV AH,09H
LEA DX,STATUS
INT 21H

MOV AH,09H
LEA DX,MSG_SISA
INT 21H

MOV AX,SALDO
CALL CETAK

CALL ENTER

JMP MENU_UTAMA

;=========================================================
; SALDO GAGAL
;=========================================================

GAGAL:
MOV AH,09H
LEA DX,MSG_FAIL
INT 21H

MOV AH,09H
LEA DX,MSG_SISA
INT 21H

MOV AX,SALDO
CALL CETAK

CALL ENTER
JMP MENU_UTAMA

;=========================================================
; CETAK ANGKA
;=========================================================

CETAK PROC
PUSH AX
PUSH BX
PUSH CX
PUSH DX

MOV BX,10
XOR CX,CX

LP1:
XOR DX,DX
DIV BX
PUSH DX
INC CX
CMP AX,0
JNE LP1

LP2:
POP DX
ADD DL,'0'
MOV AH,02H
INT 21H
LOOP LP2

POP DX
POP CX
POP BX
POP AX
RET
CETAK ENDP

;=========================================================
; ENTER
;=========================================================

ENTER PROC
MOV AH,09H
LEA DX,MSG_ENTER
INT 21H

WAIT:
MOV AH,01H
INT 21H
CMP AL,13
JNE WAIT
RET
ENTER ENDP

;=========================================================
; EXIT
;=========================================================

EXIT:
MOV AH,4CH
INT 21H