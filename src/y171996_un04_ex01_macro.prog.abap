*&---------------------------------------------------------------------*
*& Report Y171996_U04_EX01_MACRO
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN04_EX01_MACRO.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_num1 TYPE i OBLIGATORY,
            p_oper TYPE c LENGTH 3 OBLIGATORY,
            p_num2 TYPE i OBLIGATORY.
SELECTION-SCREEN END OF BLOCK b1.

DEFINE calculate.
  CASE &2.
    WHEN '+'.
      &4 = &1 + &3.
    WHEN '-'.
      &4 = &1 - &3.
    WHEN '*'.
      &4 = &1 * &3.
    WHEN '/'.
      IF &3 <> 0.
        &4 = &1 / &3.
      ELSE.
        MESSAGE 'Division by zero' TYPE 'E'.
      ENDIF.
    WHEN '**'.
      &4 = &1 ** &3.
    WHEN 'MOD'.
      IF &3 <> 0.
        &4 = &1 MOD &3.
      ELSE.
        MESSAGE 'Division by zero' TYPE 'E'.
      ENDIF.
    WHEN 'MID'.
      MESSAGE 'MID not implemented' TYPE 'E'.
  ENDCASE.
END-OF-DEFINITION.

START-OF-SELECTION.
  DATA: lv_result TYPE i.

  IF p_oper NA '+-*/MODMID'.
    MESSAGE 'Please input right operand' TYPE 'E'.
  ELSE.
    calculate p_num1 p_oper p_num2 lv_result.
    WRITE: / 'Result:', lv_result.
  ENDIF.
