*-----------------------------------------------------------
* Title        : Tic-Tac-Toe.X68
* Name         : John Nguyen
* Description  : Basic Tic Tac Toe in Assembly
*-----------------------------------------------------------
    
            ORG    $1000
_MAIN:                  

            
            jsr     setup_board         ;put digits 1-9 into squares

LOOP        jsr     display_board       ;display board on console
            jsr     get_move            ;player X goes first - get pointer to selected square
            move.b  #'X',(a0)           ;put X in square pointed at by A0
            jsr     display_board       ;update board with new square containing X
            jsr     line                ;check for a winnig line and exit if found
            
            jsr     get_move            ;player Y's turn - get pointer to selected square
            move.b  #'Y',(a0)           ;put Y in square pointed ab by A0
            jsr     display_board       ;update board with new square containing X
            jsr     line                ;check for a winning line and exit if found

            bra     LOOP 

** end of main subroutine


** all subroutines follow below
          
**************************************************************
* setup_board: puts digits 1-9 into the board data structure *   
*                                                            *
*      ENTER: no parameters                                  * 
*       EXIT: no return value(s)                             *
*       Uses: no subroutines                                 *
**************************************************************
setup_board:
            lea     board,a0            ;put address of board in a0
            move.b  #9,d0               ;count 9 squares
            move.b  #'1',d1             ;put ascii code for '1' into d1
L1          move.b  d1,(a0)+            ;save it in the current square
            add.b   #1,d1               ;get next ascii digit
            cmpi.b  #'9',d1             ;repeat for remaining digits
            bls     L1                  
            rts      


*************************************************************
* display_board: show board in top-left corner of console   *   
*                                                           *
*      ENTER: no parameters                                 * 
*       EXIT: no return value(s)                            *
*       Uses: display_row, display_line subroutines         *
*************************************************************                                                                                                                            
display_board:
            
            ;set cursor position in console to (0,0) -- upper left corner
            
            clr.l   d1                  ;COL = 0 (high byte) ROW = 0 (low byte)
            move.b  #11,d0              ;task 11
            trap   #15                  ;call operating system

            ;draw board one line at a time             
            lea     board,a0            ;put address of board in a0 
            jsr     display_row         ;show first row of board
            jsr     display_line        ;show line separator
            jsr     display_row         ;show first row of board
            jsr     display_line        ;show line separator
            jsr     display_row         ;show first row of board
            rts


*************************************************************
* display_row: display 3 squares in curent row on consol    *   
*                                                           *
*      ENTER: A0 contains address of first square in row    * 
*       EXIT: no return value(s)                            *
*       Uses: display_square, display_char subroutines      *
*************************************************************      
display_row:
            move.b  #' ',d1
            jsr     display_char
            jsr     display_square
            move.b  #' ',d1
            jsr     display_char
            move.b  #'|',d1
            jsr     display_char
            move.b  #' ',d1
            jsr     display_char
            jsr     display_square
            move.b  #' ',d1
            jsr     display_char
            move.b  #'|',d1
            jsr     display_char
            move.b  #' ',d1
            jsr     display_char
            jsr     display_square
            jsr     newline  
            rts
            

*************************************************************
* display_line: display separator line on console           *
*                                                           *
*      ENTER: no parameters                                 * 
*       EXIT: no return value(s)                            *
*       Uses: newline, display_char subroutines             *
*************************************************************  
display_line:
            move.b  #'-',d1
            jsr     display_char
            jsr     display_char
            jsr     display_char
            move.b  #'+',d1
            jsr     display_char

            move.b  #'-',d1
            jsr     display_char
            jsr     display_char
            jsr     display_char
            move.b  #'+',d1
            jsr     display_char
            
            move.b  #'-',d1
            jsr     display_char
            jsr     display_char
            jsr     display_char
            
            jsr     newline
            rts


*************************************************************
* newline: send carriage return, linefeed chars to console  *
*                                                           *
*      ENTER: no parameters                                 * 
*       EXIT: no return value(s)                            *
*       Uses: display_char subroutine                       *
*************************************************************  
newline:
            move.b  #$d,d1          ;carriage retrun
            jsr     display_char    ;send to console
            move.b  #$a,d1          ;linefeed
            jsr     display_char    ;send to console
            rts
            
            
*************************************************************
* display_square: display X or Y square on console          *
*                                                           *
*      ENTER: A0 contains address of square                 * 
*       EXIT: A0 incremented to point to next square        *
*       Uses: display_char subroutine                       *
*************************************************************  
display_square:
            move.b  (a0)+,d1        ;get char in square
            jsr     display_char    ;display char
            rts


*************************************************************
* display_char: send ASCII character to console             *
*                                                           *
*      ENTER: character in D1.B                             * 
*       EXIT: no return value(s)                            *
*       Uses: no subroutines, calls OS routines             *
*************************************************************  
display_char:

        movem.l d0/d1,-(sp)         ;save working registers
        move.b  #6,d0               ;task number 6
        trap    #15                 ;call operating system
        movem.l (sp)+,d0/d1         ;restore registers
        rts

    
*************************************************************
* read_char: read key from keyboard with NO echo            *
*                                                           *
*      ENTER: no parameters                                 * 
*       EXIT: ASCII value of key in D1.B                    *
*       Uses: no subroutines, calls OS I/O routines         *
*************************************************************  
read_char:
        
        ;start by turning off keyboard echo
        clr.b   d1                  ;set lower byte to zero
        move.b  #12,d0              ;select task 12
        trap    #15                 ;call OS
        
        ;now read a single ascii character into D1.B
        move.b  #5,d0               ;select task 5  
        trap    #15                 ;call OS
        rts
        
get_move:
        jsr     read_char           ; read a key from keyboard
        cmpi.b  #$1B,d1             ; check for escape key
        beq     end_game            ; end game if escape key
        cmpi.b  #'1',d1             ; check if input is >= '1'
        blt     get_move            ; if less, invalid input
        cmpi.b  #'9',d1             ; check if input is <= '9'
        bgt     get_move            ; if greater, invalid input
        
        sub.b   #'1',d1             ; convert ASCII '1'-'9' to 0-8
        lea     board,a0            ; load base address of board
        add.l   d1,a0               ; add offset to get square address
        cmp.b   #'X',(a0)           ; check if square contains 'X'
        beq     get_move            ; if yes, read another move
        cmp.b   #'Y',(a0)           ; check if square contains 'Y'
        beq     end_game            ; if yes, read another move
        
        rts
        
line:
        lea     board,a0            ; load board address
        
        ;check first row
        move.b  (a0),d0             ; load square 1 into D0
        cmp.b   1(a0),d0            ; compare with square 2
        bne     check_second_row
        cmp.b   2(a0),d0            ; compare with square 3
        bne     check_second_row
        bra     winner_found        ; if match, we have a winner

check_second_row:
        move.b  3(a0),d0            ; load square 4 into D0
        cmp.b   4(a0),d0            ; compare with square 5
        bne     check_third_row
        cmp.b   5(a0),d0            ; compare with square 6
        bne     check_third_row
        bra     winner_found        ; if match, we have a winner

check_third_row:
        move.b  6(a0),d0            ; load square 6 into D0
        cmp.b   7(a0),d0            ; compare with square 7
        bne     check_first_column
        cmp.b   8(a0),d0            ; compare with square 8
        bne     check_first_column
        bra     winner_found        ; if match, we have a winner

check_first_column:
        move.b  (a0),d0            ; load square 0 into D0
        cmp.b   3(a0),d0            ; compare with square 3
        bne     check_second_column
        cmp.b   6(a0),d0            ; compare with square 6
        bne     check_second_column
        bra     winner_found        ; if match, we have a winner

check_second_column:
        move.b  1(a0),d0            ; load square 1 into D0
        cmp.b   4(a0),d0            ; compare with square 4
        bne     check_third_column
        cmp.b   7(a0),d0            ; compare with square 7
        bne     check_third_column
        bra     winner_found        ; if match, we have a winner

check_third_column:
        move.b  2(a0),d0            ; load square 2 into D0
        cmp.b   5(a0),d0            ; compare with square 5
        bne     check_first_diagonal
        cmp.b   8(a0),d0            ; compare with square 8
        bne     check_first_diagonal
        bra     winner_found        ; if match, we have a winner

check_first_diagonal:
        move.b  (a0),d0             ; load square 0 into D0
        cmp.b   4(a0),d0            ; compare with square 4
        bne     check_second_diagonal
        cmp.b   8(a0),d0            ; compare with square 8
        bne     check_second_diagonal
        bra     winner_found        ; if match, we have a winner

check_second_diagonal:
        move.b  2(a0),d0            ; load square 2 into D0
        cmp.b   4(a0),d0            ; compare with square 4
        bne     no_winner           ; if not equal, no winning line
        cmp.b   6(a0),d0            ; compare with square 6 
        bne     no_winner           ; if not equal, no winning line
        bra     winner_found        ; if match, we have a winner

no_winner:
        rts                         ; no winning line found, return to main

winner_found:
        ; Display "X wins" or "Y wins" based on the winner (in D0)

        cmpi.b  #'X',d0             ; check if winner is 'X'
        beq     display_x_wins      ; branch to display X wins
        cmpi.b  #'Y',d0             ; check if winner is 'Y'
        beq     display_y_wins      ; branch to display Y wins


display_x_wins:
        lea     x_wins_msg,a1       ; load address of "X wins" message
        bra     display_msg         ; display the message


display_y_wins:
        lea     y_wins_msg,a1       ; load address of "Y wins" message
        bra     display_msg         ; display the message


display_msg:
        ; Display each character in the message

        move.b  (a1)+,d1            ; load character from message
        beq     end_game            ; if null terminator, end game
        jsr     display_char        ; display character
        bra     display_msg         ; loop to display next character


end_game:
        SIMHALT                     ; halt the program


* Allocate memory for 3x3 board data strucutre

           org     $A000
board      ds.b    9

; Allocate memory for messages
           org     $A100
x_wins_msg dc.b     'X wins!', 0  ; Null-terminated string
y_wins_msg dc.b     'Y wins!', 0  ; Null-terminated string
           
           end    _MAIN        ; last line of source


