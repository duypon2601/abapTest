*&---------------------------------------------------------------------*
*& Report Y171996_EX02
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN01_EX02.

PARAMETERS:
  p_num1    TYPE i,
  p_oper TYPE c LENGTH 5,
  p_num2    TYPE i.

DATA: lv_result TYPE string.

AT SELECTION-SCREEN.
  CASE p_oper.
    WHEN '+' OR '-' OR '' OR '*' OR '/' OR 'MID' OR 'MOD'.
      " Hợp lệ - cho phép tiếp tục
    WHEN OTHERS.
      MESSAGE 'Please input right operand' TYPE 'E'.
  ENDCASE.

START-OF-SELECTION.

  CASE p_oper.
    WHEN '+'.
      lv_result = p_num1 + p_num2.
    WHEN '-'.
      lv_result = p_num1 - p_num2.
    WHEN '*'.
      lv_result = p_num1 * p_num2.
    WHEN '**'.
      lv_result = p_num1 ** p_num2.
    WHEN '/'.
      IF p_num2 = 0.
        MESSAGE 'Division by zero is not allowed' TYPE 'E'.
      ENDIF.
      lv_result = p_num1 / p_num2.
    WHEN 'MID'.
      lv_result = ( p_num1 + p_num2 ) / 2.
    WHEN 'MOD'.
      IF p_num2 = 0.
        MESSAGE 'Division by zero is not allowed' TYPE 'E'.
      ENDIF.
      lv_result = p_num1 MOD p_num2.
  ENDCASE.

  WRITE: / 'Result:', lv_result.
