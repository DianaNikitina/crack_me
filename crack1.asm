;simple vulnerability 

.model tiny
.code
org 100h

BEGIN_COMMAND_STR       equ 82h
END_CODE                equ 4c00h

Start:
                ;"Enter your password: "
                ; ah = 09h, enter phrase in dx on consol
                mov ah, 09h
                ; dx = phrase
                lea dx, enter_phrase
                ;interrupt dos func, watch in reg ax
                int 21h

                call  Get_password

                ;si = sp (stack pointer)
                mov si, [password_addres]
                ;di = adres correct_password
                lea di, correct_password

                call Compare

;======================================
;======================================
Get_password    proc

                ;allocate space in stack (sp - stack pointer) for buffer
                sub sp, 10 
                ;di = top stack 
                mov di, sp

                mov [password_addres], di
                
                ;max 10 symbols       
                mov cx, 13

                
password:       ;hiding password
                mov ah, 08h           
                int 21h
                ;al compare with enter
                cmp al, 13  
                ;if al == enter -> end of entering password            
                je password_done
                ;put ax in stack for save value
                push ax
                ;ah = 02h (output char in dl on consol)
                mov ah, 02h
                ;dl = '*'
                mov dl, '*'
                int 21h
                ;restore value ou tof stack
                pop ax
                
                ;else di[i] = al
                mov [di], al
                ;i++
                inc di
                ;return get_password label
                loop password
                
password_done:

                mov byte ptr [di], 0 
                
                mov ah, 02h
                mov dl, 13
                int 21h
                mov dl, 10
                int 21h

                add sp, 10

                ret
                endp
;======================================
;======================================

Compare         proc
                xor ah, ah
                ;al = value si (password in stack)
                mov al, ss:[si]
                ;bl = value di (input password)
                mov bl, [di]
                cmp al, 0
                ;if == goto true_password label
                je true_password
                ;compare al vs bl
                cmp al, bl
                ;if != goto wrong_password label
                jne wrong_password
                ;compare al vs 0 (ending correct password)
                ;si++
                inc si
                ;di++
                inc di
                ;goto compare label
                jmp compare
                
wrong_password: 
                mov ah, 09h
                lea dx, msg_pass_denied
                int 21h
                ;goto exit label
                jmp exit

true_password:  mov ah, 09h
                lea dx, msg_pass_granted
                int 21h


exit:           ;restore stack
                mov ax, END_CODE
                int 21h

                ret
                endp

Secret_function proc                    ;110 1 (6E 01)
                mov ah, 09h
                lea dx, msg_hacked
                int 21h
                mov ax, END_CODE
                int 21h
                
                ret 
                endp

msg_entered                     db 13, 10, "You entered:$" 
enter_phrase                    db "Enter your password:$" 
msg_pass_denied                 db 13, 10, "Access denied$" 
msg_pass_granted                db 13, 10, "Access granted!!!$"
correct_password                db "!Tea", 0
msg_hacked                      db "Hacked! Access granted!!!$"
password_addres                 dw 0

end             Start