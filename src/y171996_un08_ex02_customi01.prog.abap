*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX02_CUSTOMI01
*&---------------------------------------------------------------------*
MODULE user_command_0100 INPUT.

  CASE gv_okcode.
    WHEN 'EXIT' OR 'BACK' OR 'CANCEL'.
      LEAVE PROGRAM.
  ENDCASE.

  CLEAR gv_okcode.

ENDMODULE.
