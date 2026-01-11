*&---------------------------------------------------------------------*
*& Report Y171996_U08_EX02
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN08_EX02.
INCLUDE YZ171996_UN08_EX02_customt01.
INCLUDE Y171996_UN08_EX02_customf00.
INCLUDE Y171996_UN08_EX02_customf01.
INCLUDE Y171996_UN08_EX02_customo01.
INCLUDE Y171996_UN08_EX02_customi01.

START-OF-SELECTION.
  PERFORM DATA_FETCH.

END-OF-SELECTION.
  CALL SCREEN 100.
