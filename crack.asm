.model tiny
.code
org 100h

BEGIN_COMMAND_STR       equ 82h
END_CODE                equ 4c00h

Start:
                ;allocate space in stack (sp - stack pointer) for buffer
                sub sp, 20
                ;"Enter your password: "
                ; ah = 09h, enter phrase in dx on consol
                mov ah, 09h
                ; dx = phrase
                lea dx, enter_phrase
                ;interrupt dos func, watch in reg ax
                int 21h

                ;di = top stack 
                mov di, sp
                ;max 20 symbols       
                mov cx, 20              
            
get_password:
                ;hiding password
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
                loop get_password
                
password_done:
                mov byte ptr [di], 0
                
                mov ah, 02h
                mov dl, 13
                int 21h
                mov dl, 10
                int 21h

                ;push ax = 09h (enter phrase in dx on consol)
                mov ah, 09h
                ; dx = "You entered: " 
                lea dx, msg_entered
                ;interrupt 21h watch in reg ax
                int 21h

                mov si, sp
print_password:
                ;load char from stack in al
                lodsb
                ;compare al vs 0
                cmp al, 0
                ;if al == 0 jump to print_done label
                je print_done
                ;else ah = 02h (dos func reads ds and enter in consol)
                mov ah, 02h
                ;dl = al (current symbol password)
                mov dl, al
                ;dos interrupt watch in reg ax
                int 21h
                ;jump to print_password label
                jmp print_password
    
print_done:
                mov ah, 02h
                mov dl, 13
                int 21h
                mov dl, 10
                int 21h


                ;si = sp (stack pointer)
                mov si, sp
                ;di = adres correct_password
                lea di, correct_password

compare:        ;al = value si (password in stack)
                mov al, [si]
                ;bl = value di (input password)
                mov bl, [di]
                ;compare al vs bl
                cmp al, bl
                ;if != goto wrong_password label
                jne wrong_password
                ;compare al vs 0 (ending correct password)
                cmp al, 0
                ;if == goto true_password label
                je true_password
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
                add sp, 20
                mov ax, END_CODE
                int 21h

msg_entered                     db 13, 10, "You entered:$" 
enter_phrase                    db "Enter your password:$" 
msg_pass_denied                 db 13, 10, "Access denied$" 
msg_pass_granted                db 13, 10, "Access granted!!!$"
correct_password                db "!Tea", 0

end             Start





                