*&---------------------------------------------------------------------*
*& Report Y171996_UN08_EX03
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN08_EX03.

INCLUDE Y171996_UN08_EX03_splitt01.  "Top Include
INCLUDE Y171996_UN08_EX03_splitf00.  "ALV Method Routine
INCLUDE Y171996_UN08_EX03_splitf01.  "Business Logic Routine
INCLUDE Y171996_UN08_EX03_splito01.  "Process Before Output
INCLUDE Y171996_UN08_EX03_spliti01.  "Process After Input

START-OF-SELECTION.
  PERFORM data_fetch.

END-OF-SELECTION.
  CALL SCREEN 100.
