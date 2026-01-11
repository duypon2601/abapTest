*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX03_SPLITF00
*&---------------------------------------------------------------------*
FORM alv_create_100_cont.

  DATA(lo_custom_cont) = NEW cl_gui_custom_container(
    repid           = sy-repid
    dynnr           = sy-dynnr
    container_name  = 'GO_CUSTOM_CONT_01' "Container defined by USER
  ).

  DATA(lo_splitter1) = NEW cl_gui_splitter_container(
    parent   = lo_custom_cont
    rows     = 2
    columns  = 1 ).

  "-- Container 1
  DATA(lo_cont_top1)    = lo_splitter1->get_container( row = 1 column = 1 ).
  DATA(lo_cont_bottom1) = lo_splitter1->get_container( row = 2 column = 1 ).

  DATA(lo_splitter2) = NEW cl_gui_splitter_container(
    parent   = lo_cont_bottom1
    rows     = 1
    columns  = 2 ).

  "-- Container 2
  DATA(lo_cont_left2)  = lo_splitter2->get_container( row = 1 column = 1 ).
  DATA(lo_cont_right2) = lo_splitter2->get_container( row = 1 column = 2 ).

  DATA(lo_splitter3) = NEW cl_gui_splitter_container(
    parent   = lo_cont_right2
    rows     = 2
    columns  = 1 ).

  "-- Container 3
  DATA(lo_cont_top3)    = lo_splitter3->get_container( row = 1 column = 1 ).
  DATA(lo_cont_bottom3) = lo_splitter3->get_container( row = 2 column = 1 ).

  DATA(lo_splitter4) = NEW cl_gui_splitter_container(
    parent   = lo_cont_top3
    rows     = 1
    columns  = 2 ).

  "-- Container 4
  DATA(lo_cont_left4)  = lo_splitter4->get_container( row = 1 column = 1 ).
  DATA(lo_cont_right4) = lo_splitter4->get_container( row = 1 column = 2 ).

  DATA(lo_splitter5) = NEW cl_gui_splitter_container(
    parent   = lo_cont_left4
    rows     = 2
    columns  = 1 ).

  "-- Container 5
  DATA(lo_cont_top5)    = lo_splitter5->get_container( row = 1 column = 1 ).
  DATA(lo_cont_bottom5) = lo_splitter5->get_container( row = 2 column = 1 ).

  "-- Set width or height
  lo_splitter1->set_row_height( id = 1 height = 20 ).
  lo_splitter2->set_column_width( id = 1 width = 20 ).
  lo_splitter3->set_row_height( id = 2 height = 30 ).

  go_grid_01 = NEW #( i_parent = lo_cont_top1 ).
  go_grid_02 = NEW #( i_parent = lo_cont_left2 ).
  go_grid_03 = NEW #( i_parent = lo_cont_bottom3 ).
  go_grid_04 = NEW #( i_parent = lo_cont_right4 ).
  go_grid_05 = NEW #( i_parent = lo_cont_top5 ).
  go_grid_06 = NEW #( i_parent = lo_cont_bottom5 ).

ENDFORM.

FORM alv_grid_display USING pv_grid_nm TYPE fieldname.

  PERFORM alv_layout        USING pv_grid_nm.
  PERFORM alv_variant       USING pv_grid_nm.
  PERFORM alv_fieldcatalog  USING pv_grid_nm.
  PERFORM alv_outtab_display USING pv_grid_nm.

ENDFORM.
FORM alv_layout USING pv_grid_nm TYPE fieldname.
  gs_layout = VALUE lvc_s_layo(
    no_rowins   = abap_true
    sel_mode    = 'D'
    cwidth_opt  = abap_true
    smalltitle  = abap_true
    grid_title  = pv_grid_nm ).

ENDFORM.
FORM alv_set_gridtitle USING pv_grid_nm TYPE fieldname.

  DATA: lv_entry TYPE i,
        lv_title TYPE itex132.

  CLEAR: lv_title, lv_entry.

  lv_title = COND #(
      WHEN pv_grid_nm = 'GO_GRID_01' THEN 'ALV 1'
      WHEN pv_grid_nm = 'GO_GRID_02' THEN 'ALV 2'
      WHEN pv_grid_nm = 'GO_GRID_03' THEN 'ALV 3'
      WHEN pv_grid_nm = 'GO_GRID_04' THEN 'ALV 4'
      WHEN pv_grid_nm = 'GO_GRID_05' THEN 'ALV 5'
      WHEN pv_grid_nm = 'GO_GRID_06' THEN 'ALV 6' ).

  lv_entry = lines( COND #(
      WHEN pv_grid_nm = 'GO_GRID_01' THEN gt_alv1
      WHEN pv_grid_nm = 'GO_GRID_02' THEN gt_alv2
      WHEN pv_grid_nm = 'GO_GRID_03' THEN gt_alv3
      WHEN pv_grid_nm = 'GO_GRID_04' THEN gt_alv4
      WHEN pv_grid_nm = 'GO_GRID_05' THEN gt_alv5
      WHEN pv_grid_nm = 'GO_GRID_06' THEN gt_alv6 ) ).

  PERFORM set_alv_title_with_total USING lv_title lv_entry
                                   CHANGING gv_grid_title.

ENDFORM.
FORM set_alv_title_with_total
    USING    pv_title  TYPE itex132
             pv_entry  TYPE i
    CHANGING pv_alvtl  TYPE lvc_title.

  CONSTANTS: lc_total_text  TYPE string VALUE '(total : ',
             lc_right_paren TYPE string VALUE ')'.

  CLEAR pv_alvtl.
  WRITE pv_entry TO pv_alvtl.
  CONDENSE pv_alvtl.

  " Grid Title (Total : 20,100)
  pv_alvtl = |{ pv_title } { lc_total_text } { pv_alvtl } { lc_right_paren }|.

ENDFORM.
FORM alv_variant USING pv_grid_nm TYPE fieldname.
  gs_variant = VALUE disvariant(
    report   = sy-repid
    username = sy-uname
    handle   = pv_grid_nm ).
ENDFORM.
FORM alv_toolbar USING pv_grid_nm TYPE fieldname.

  CLEAR gt_exclude.
  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'.
      PERFORM get_alv_exclude_tb_func USING gt_exclude.
    WHEN OTHERS.
  ENDCASE.

ENDFORM.
FORM get_alv_exclude_tb_func USING pt_exclude TYPE ui_functions.

  DATA ls_exclude TYPE ui_func.

  ls_exclude = cl_gui_alv_grid=>mc_fc_refresh.
  APPEND ls_exclude TO pt_exclude.

  ls_exclude = cl_gui_alv_grid=>mc_fc_info.
  APPEND ls_exclude TO pt_exclude.

  " Loại bỏ nút Export Excel
  ls_exclude = '&XXL'. " Export to Excel
  APPEND ls_exclude TO pt_exclude.

ENDFORM.
FORM alv_fieldcatalog USING pv_grid_nm TYPE fieldname.
  CLEAR gt_fieldcat.

  DATA: ls_fcat TYPE lvc_s_fcat.

  ls_fcat = VALUE #( fieldname = 'CARRID' coltext = 'Airline' outputlen = 8 ).
  APPEND ls_fcat TO gt_fieldcat.

  ls_fcat = VALUE #( fieldname = 'CONNID' coltext = 'Flight No' outputlen = 8 ).
  APPEND ls_fcat TO gt_fieldcat.

  ls_fcat = VALUE #( fieldname = 'CITYFROM' coltext = 'From' outputlen = 15 ).
  APPEND ls_fcat TO gt_fieldcat.

  ls_fcat = VALUE #( fieldname = 'CITYTO' coltext = 'To' outputlen = 15 ).
  APPEND ls_fcat TO gt_fieldcat.

  ls_fcat = VALUE #( fieldname = 'FLTIME' coltext = 'Time' outputlen = 6 ).
  APPEND ls_fcat TO gt_fieldcat.

  ls_fcat = VALUE #( fieldname = 'DISTANCE' coltext = 'Distance' outputlen = 8 ).
  APPEND ls_fcat TO gt_fieldcat.

  ls_fcat = VALUE #( fieldname = 'PLANETYPE' coltext = 'Plane' outputlen = 10 ).
  APPEND ls_fcat TO gt_fieldcat.
ENDFORM.

FORM alv_fieldcatalog_01 CHANGING pt_fieldcat TYPE lvc_t_fcat.
  " Dummy fieldcatalog example
  DATA ls_fcat TYPE lvc_s_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'FIELD1'.
  ls_fcat-coltext   = 'Field 1'.
  ls_fcat-outputlen = 20.
  APPEND ls_fcat TO pt_fieldcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'FIELD2'.
  ls_fcat-coltext   = 'Field 2'.
  ls_fcat-outputlen = 15.
  APPEND ls_fcat TO pt_fieldcat.
ENDFORM.
FORM alv_event USING pv_grid_nm TYPE fieldname.

ENDFORM.
FORM alv_outtab_display USING pv_grid_nm TYPE fieldname.

  DATA lo_grid TYPE REF TO cl_gui_alv_grid.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'. lo_grid = go_grid_01.
    WHEN 'GO_GRID_02'. lo_grid = go_grid_02.
    WHEN 'GO_GRID_03'. lo_grid = go_grid_03.
    WHEN 'GO_GRID_04'. lo_grid = go_grid_04.
    WHEN 'GO_GRID_05'. lo_grid = go_grid_05.
    WHEN 'GO_GRID_06'. lo_grid = go_grid_06.
    WHEN OTHERS. RETURN.
  ENDCASE.

  DATA: lt_data TYPE STANDARD TABLE OF spfli.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'. lt_data = gt_alv1.
    WHEN 'GO_GRID_02'. lt_data = gt_alv2.
    WHEN 'GO_GRID_03'. lt_data = gt_alv3.
    WHEN 'GO_GRID_04'. lt_data = gt_alv4.
    WHEN 'GO_GRID_05'. lt_data = gt_alv5.
    WHEN 'GO_GRID_06'. lt_data = gt_alv6.
  ENDCASE.

  lo_grid->set_table_for_first_display(
    EXPORTING
      i_structure_name     = ''
      is_layout            = gs_layout
      is_variant           = gs_variant
      i_save               = 'A'
    CHANGING
      it_outtab            = lt_data
      it_fieldcatalog      = gt_fieldcat ).

ENDFORM.
