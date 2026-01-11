*&---------------------------------------------------------------------*
*& Report Y171996_U04_EX2_FIBONACCI
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN04_EX02.


SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_n TYPE i LENGTH 2 OBLIGATORY.
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.
  DATA: lv_result  TYPE i,
        lv_message TYPE string.

  CALL FUNCTION 'Y171996_CALC_FIBONACCI'
    EXPORTING
      iv_n       = p_n
    IMPORTING
      ev_result  = lv_result
      ev_message = lv_message.

  IF lv_message IS NOT INITIAL.
    MESSAGE lv_message TYPE 'E'.
  ELSE.
    WRITE: / 'Number Fibonacci at position', p_n, 'is:', lv_result.
  ENDIF.
