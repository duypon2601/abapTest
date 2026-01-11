*&---------------------------------------------------------------------*
*& Report Y171996_U04_EX01_SUBROUTINE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN04_EX01_SUBROUTINE.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_num1 TYPE i OBLIGATORY,
            p_oper TYPE c LENGTH 3 OBLIGATORY,
            p_num2 TYPE i OBLIGATORY.
SELECTION-SCREEN END OF BLOCK b1.

START-OF-SELECTION.
  DATA: lv_result TYPE i.

  IF p_oper NA '+-*/MODMID'.
    MESSAGE 'Please input right operand' TYPE 'E'.
  ELSE.
    PERFORM calculate USING p_num1 p_oper p_num2 CHANGING lv_result.
    WRITE: / 'Result:', lv_result.
  ENDIF.

FORM calculate USING pv_num1 TYPE i
                     pv_oper TYPE c
                     pv_num2 TYPE i
            CHANGING pv_result TYPE i.
  CASE pv_oper.
    WHEN '+'.
      pv_result = pv_num1 + pv_num2.
    WHEN '-'.
      pv_result = pv_num1 - pv_num2.
    WHEN '*'.
      pv_result = pv_num1 * pv_num2.
    WHEN '/'.
      IF pv_num2 <> 0.
        pv_result = pv_num1 / pv_num2.
      ELSE.
        MESSAGE 'Division by zero' TYPE 'E'.
      ENDIF.
    WHEN '**'.
      pv_result = pv_num1 ** pv_num2.
    WHEN 'MOD'.
      IF pv_num2 <> 0.
        pv_result = pv_num1 MOD pv_num2.
      ELSE.
        MESSAGE 'Division by zero' TYPE 'E'.
      ENDIF.
    WHEN 'MID'.
      MESSAGE 'MID not implemented' TYPE 'E'.
  ENDCASE.
ENDFORM.
