*&---------------------------------------------------------------------*
*& Report Y171996_U04_EX2_BILL
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN04_EX2_BILL.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_userid TYPE string OBLIGATORY,
            p_ordid  TYPE string,
            p_purdat TYPE d,
            p_purd2  TYPE d,  " Đổi từ p_purdat2 thành p_purd2
            p_deldat TYPE d,  " Đổi từ p_delidat thành p_deldat
            p_deld2  TYPE d,  " Đổi từ p_delidat2 thành p_deld2
            p_email  TYPE string,
            p_addr   TYPE string.  " Đổi từ p_address thành p_addr
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS: p_create RADIOBUTTON GROUP g1,
            p_update RADIOBUTTON GROUP g1,
            p_delete RADIOBUTTON GROUP g1,
            p_disp   RADIOBUTTON GROUP g1 DEFAULT 'X'.  " Đổi từ p_display thành p_disp
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF BLOCK b1.
