*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX01_DOCKINGI01
*&---------------------------------------------------------------------*
MODULE USER_COMMAND_0100 INPUT.

  CASE GV_OKCODE.
    WHEN 'EXIT' OR 'BACK' OR 'CANCEL'.
      LEAVE PROGRAM.
  ENDCASE.

  CLEAR GV_OKCODE.

ENDMODULE.
