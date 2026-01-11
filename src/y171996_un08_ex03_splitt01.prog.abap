*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX03_SPLITT01
*&---------------------------------------------------------------------*
TABLES: spfli.

DATA: gv_okcode TYPE sy-ucomm,
      gt_alv1   TYPE STANDARD TABLE OF spfli,
      gt_alv2   TYPE STANDARD TABLE OF spfli,
      gt_alv3   TYPE STANDARD TABLE OF spfli,
      gt_alv4   TYPE STANDARD TABLE OF spfli,
      gt_alv5   TYPE STANDARD TABLE OF spfli,
      gt_alv6   TYPE STANDARD TABLE OF spfli.

DATA: gv_grid_title TYPE lvc_title,
      gs_layout     TYPE lvc_s_layo,
      gs_variant    TYPE disvariant,
      gt_exclude    TYPE ui_functions,
      gt_sort       TYPE lvc_t_sort,
      gt_filter     TYPE lvc_t_filt,
      gt_fieldcat   TYPE lvc_t_fcat.

DATA: go_grid_01 TYPE REF TO cl_gui_alv_grid,
      go_grid_02 TYPE REF TO cl_gui_alv_grid,
      go_grid_03 TYPE REF TO cl_gui_alv_grid,
      go_grid_04 TYPE REF TO cl_gui_alv_grid,
      go_grid_05 TYPE REF TO cl_gui_alv_grid,
      go_grid_06 TYPE REF TO cl_gui_alv_grid.

SELECT-OPTIONS: p_carr FOR spfli-carrid.
