*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX02_CUSTOMF00
*&---------------------------------------------------------------------*
FORM alv_create_100_cont.
  CREATE OBJECT go_custom_cont_01
    EXPORTING
      container_name = 'GO_CUSTOM_CONT_01'.


  CREATE OBJECT go_grid_01
    EXPORTING
      i_parent = go_custom_cont_01.

ENDFORM.


FORM alv_grid_display USING pv_grid_nm TYPE fieldname.
  PERFORM: alv_layout       USING pv_grid_nm,
           alv_variant      USING pv_grid_nm,
           alv_toolbar      USING pv_grid_nm,
           alv_fieldcatalog USING pv_grid_nm,
           alv_event        USING pv_grid_nm,
           alv_outtab_display USING pv_grid_nm.
ENDFORM.


FORM alv_layout USING pv_grid_nm TYPE fieldname.
  CLEAR: gv_grid_title, gs_layout.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'.
      gs_layout-no_rowmark = abap_false.
  ENDCASE.

  PERFORM alv_set_gridtitle USING pv_grid_nm.

  gs_layout = VALUE #(
    no_rowins  = abap_on
    sel_mode   = 'D'
    stylefname = 'STYLE'
    smalltitle = abap_on
    cwidth_opt = abap_on
    grid_title = gv_grid_title ).
ENDFORM.


FORM alv_set_gridtitle USING pv_grid_nm TYPE fieldname.
  DATA: lv_entry TYPE i,
        lv_title TYPE itex132.

  CLEAR: lv_title, lv_entry.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'.
      lv_title = 'ALV use Docking Container'.
      lv_entry = lines( gt_alv1 ).
  ENDCASE.

  PERFORM set_alv_title_with_total USING lv_title lv_entry
                                   CHANGING gv_grid_title.
ENDFORM.


FORM set_alv_title_with_total USING    pv_title TYPE itex132
                                       pv_entry TYPE i
                              CHANGING pv_alvtl TYPE lvc_title.
  CONSTANTS: lc_total_text  TYPE string VALUE ' (total : ',
             lc_right_paren TYPE string VALUE ') '.

  CLEAR pv_alvtl.
  WRITE pv_entry TO pv_alvtl.
  CONDENSE pv_alvtl.

  pv_alvtl = |{ pv_title } { lc_total_text } { pv_alvtl } { lc_right_paren } |.
ENDFORM.


FORM alv_variant USING pv_grid_nm TYPE fieldname.
  CLEAR gs_variant.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'.
      gs_variant = VALUE #(
        report   = sy-repid
        username = sy-uname
        handle   = '01' ).
  ENDCASE.
ENDFORM.


FORM alv_toolbar USING pv_grid_nm TYPE fieldname.
  CLEAR gt_exclude.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'.
      PERFORM get_alv_exclude_tb_func USING gt_exclude.
  ENDCASE.
ENDFORM.


FORM get_alv_exclude_tb_func USING pt_exclude TYPE ui_functions.
  pt_exclude = VALUE #(
    ( cl_gui_alv_grid=>mc_fc_check )
    ( cl_gui_alv_grid=>mc_fc_refresh )
    ( cl_gui_alv_grid=>mc_fc_loc_cut )
    ( cl_gui_alv_grid=>mc_fc_loc_paste )
    ( cl_gui_alv_grid=>mc_fc_loc_paste_new_row )
    ( cl_gui_alv_grid=>mc_fc_loc_undo )
    ( cl_gui_alv_grid=>mc_fc_loc_append_row )
    ( cl_gui_alv_grid=>mc_fc_loc_insert_row )
    ( cl_gui_alv_grid=>mc_fc_loc_delete_row )
    ( cl_gui_alv_grid=>mc_fc_loc_copy_row )
    ( cl_gui_alv_grid=>mc_fc_print )
    ( cl_gui_alv_grid=>mc_fc_print_prev )
    ( cl_gui_alv_grid=>mc_fc_view_grid )
    ( cl_gui_alv_grid=>mc_fc_view_excel )
    ( cl_gui_alv_grid=>mc_fc_view_crystal )
    ( cl_gui_alv_grid=>mc_fc_word_processor )
    ( cl_gui_alv_grid=>mc_fc_pc_file )
    ( cl_gui_alv_grid=>mc_fc_send )
    ( cl_gui_alv_grid=>mc_fc_to_office )
    ( cl_gui_alv_grid=>mc_fc_call_abc )
    ( cl_gui_alv_grid=>mc_fc_expcrdesig )
    ( cl_gui_alv_grid=>mc_fc_expcrtempl )
    ( cl_gui_alv_grid=>mc_fc_html )
    ( cl_gui_alv_grid=>mc_fc_url_copy_to_clipboard )
    ( cl_gui_alv_grid=>mc_fc_variant_admin )
    ( cl_gui_alv_grid=>mc_fc_graph )
    ( cl_gui_alv_grid=>mc_fc_info )
    ( cl_gui_alv_grid=>mc_fc_loc_copy ) ).
ENDFORM.


FORM alv_fieldcatalog USING pv_grid_nm TYPE fieldname.
  CLEAR gt_fieldcat.

  CASE pv_grid_nm.
    WHEN 'GO_GRID_01'.
      PERFORM alv_fieldcatalog_01 CHANGING gt_fieldcat.
  ENDCASE.
ENDFORM.


FORM alv_fieldcatalog_01 CHANGING pt_fieldcat TYPE lvc_t_fcat.
  DATA lt_fcat TYPE slis_t_fieldcat_alv.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name       = 'SPFLI'
    CHANGING
      ct_fieldcat            = lt_fcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  IF sy-subrc EQ 0.
    pt_fieldcat = CORRESPONDING #( lt_fcat ).
  ENDIF.

  DEFINE _mapping_fieldcat.
    WHEN &1.
      <lfs_fieldcat>-col_opt    = &2.
      <lfs_fieldcat>-coltext    = &3.
      <lfs_fieldcat>-seltext    = &4.
      <lfs_fieldcat>-tooltip    = &4.
      <lfs_fieldcat>-scrtext_l  = &4.
      <lfs_fieldcat>-scrtext_m  = &4.
      <lfs_fieldcat>-scrtext_s  = &4.
      <lfs_fieldcat>-fix_column = &5.
  END-OF-DEFINITION.

  LOOP AT pt_fieldcat ASSIGNING FIELD-SYMBOL(<lfs_fieldcat>).
    CASE <lfs_fieldcat>-fieldname.
        _mapping_fieldcat:
          'CARRID'     'C' abap_on  'Airline Code'        abap_on,
          'CONNID'     'C' abap_on  'Flight No.'          abap_on,
          'COUNTRYFR'  'C' abap_on  'Country From'        abap_off,
          'CITYFROM'   'L' abap_on  'Depart City'         abap_off,
          'AIRPFROM'   'L' abap_on  'Depart Airport'      abap_off,
          'COUNTRYTO'  'L' abap_on  'Country To'          abap_off,
          'CITYTO'     'L' abap_on  'Arrival City'        abap_off,
          'AIRPTO'     'L' abap_on  'Destination Airport' abap_off,
          'FLTIME'     'L' abap_on  'Flight time'         abap_off.

      WHEN OTHERS.
        <lfs_fieldcat>-tech = abap_on.
    ENDCASE.
  ENDLOOP.
ENDFORM.


FORM alv_event USING pv_grid_nm TYPE fieldname.
ENDFORM.


FORM alv_outtab_display USING pv_grid_nm TYPE fieldname.

  CHECK go_grid_01 IS BOUND.

  go_grid_01->set_ready_for_input( i_ready_for_input = 0 ).
  go_grid_01->set_table_for_first_display(
    EXPORTING
      i_buffer_active        = abap_true
      i_bypassing_buffer     = abap_true
      i_save                 = 'A'
      i_default              = abap_true
      is_layout              = gs_layout
      is_variant             = gs_variant
      it_toolbar_excluding   = gt_exclude
    CHANGING
      it_outtab              = gt_alv1
      it_fieldcatalog        = gt_fieldcat ).

  cl_gui_control=>set_focus( control = go_grid_01 ).
  cl_gui_cfw=>flush( ).
ENDFORM.
