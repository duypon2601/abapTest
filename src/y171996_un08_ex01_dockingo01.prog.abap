*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX01_DOCKINGO01
*&---------------------------------------------------------------------*
MODULE status_0100 OUTPUT.

  SET PF-STATUS 'S001'.
  SET TITLEBAR 'T001' WITH 'Test ALV Docking Container'.

ENDMODULE.


MODULE init_0100 OUTPUT.
  CHECK go_grid_01 IS NOT BOUND.
  PERFORM: alv_create_100_cont,
           alv_grid_display USING 'GO_GRID_01'.
    cl_gui_cfw=>flush( ).
    cl_gui_control=>set_focus( control = go_grid_01 ).
ENDMODULE.
