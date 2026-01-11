*&---------------------------------------------------------------------*
*& Report Y171996_U08_EX1
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT Y171996_UN08_EX01.
  INCLUDE Y171996_UN08_EX01_dockingt01. "Top Include
  INCLUDE Y171996_UN08_EX01_dockingf00. "ALV Method Routine
  INCLUDE Y171996_UN08_EX01_dockingf01. "Business Logic Routine
  INCLUDE Y171996_UN08_EX01_dockingo01. "Process Before Output
  INCLUDE Y171996_UN08_EX01_dockingi01. "Process After Input

  START-OF-SELECTION.
    PERFORM data_fetch.

  END-OF-SELECTION.
    CALL SCREEN 100.
