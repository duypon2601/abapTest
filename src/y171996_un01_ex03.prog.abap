*&---------------------------------------------------------------------*
*& Report Y171996_EX03
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN01_EX03.

PARAMETERS: p_n TYPE i.

DATA: fib_prev TYPE i VALUE 0,
      fib_curr TYPE i VALUE 1,
      fib_next TYPE i,
      i        TYPE i,
      result   TYPE i.

AT SELECTION-SCREEN.
  IF p_n > 20.
    MESSAGE 'Please input the number less than or equal to 20' TYPE 'E'.
  ELSEIF p_n < 0.
    MESSAGE 'Please input a non-negative number' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.

  IF p_n = 0.
    result = 0.
  ELSEIF p_n = 1.
    result = 1.
  ELSE.
    DO p_n - 1 TIMES.
      fib_next = fib_prev + fib_curr.
      fib_prev = fib_curr.
      fib_curr = fib_next.
    ENDDO.
    result = fib_curr.
  ENDIF.

  WRITE: / 'Fibonacci number at position', p_n, 'is:', result.
