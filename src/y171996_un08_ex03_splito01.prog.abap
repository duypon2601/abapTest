*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX03_SPLITO01
*&---------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
  SET PF-STATUS 'S001'.
  SET TITLEBAR 'T001' WITH 'Test ALV Custom Container'.
ENDMODULE.

MODULE init_0100 OUTPUT.
  CHECK go_grid_01 IS NOT BOUND.

  PERFORM: alv_create_100_cont,
           alv_grid_display USING 'GO_GRID_01',
                             alv_grid_display USING 'GO_GRID_02',
                             alv_grid_display USING 'GO_GRID_03',
                             alv_grid_display USING 'GO_GRID_04',
                             alv_grid_display USING 'GO_GRID_05',
                             alv_grid_display USING 'GO_GRID_06'.

ENDMODULE.
