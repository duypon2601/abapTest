*&---------------------------------------------------------------------*
*& Report Y171996_EX01
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN01_EX01.

PARAMETERS: p_input TYPE string LOWER CASE.

DATA: lv_reversed TYPE string,
      lv_len     TYPE i,
      lv_index   TYPE i.

START-OF-SELECTION.

  lv_len = strlen( p_input ).

  DO lv_len TIMES.
    lv_index = lv_len - sy-index.
    lv_reversed = lv_reversed && p_input+lv_index(1).
  ENDDO.

  WRITE: / 'Reversed string:', lv_reversed.
