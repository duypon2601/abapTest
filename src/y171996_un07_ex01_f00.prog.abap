*&---------------------------------------------------------------------*
*& Include          Y171996_UN07_EX01_F00
*&---------------------------------------------------------------------*
FORM display_alv USING pv_mode TYPE char1.

  PERFORM build_fcat.

  " Gán sự kiện USER_COMMAND để bắt double-click
  CLEAR gs_event.
  gs_event-name = 'USER_COMMAND'.
  gs_event-form = 'HANDLE_USER_COMMAND'.
  APPEND gs_event TO gt_events.

  CASE pv_mode.
    WHEN '1'. " List display
      CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
        EXPORTING
          i_callback_program = sy-repid
          it_fieldcat        = gt_fcat
          it_events          = gt_events
        TABLES
          t_outtab           = gt_grid.

    WHEN '2'. " Grid display
      CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
        EXPORTING
          i_callback_program = sy-repid
          it_fieldcat        = gt_fcat
          it_events          = gt_events
        TABLES
          t_outtab           = gt_grid.

    WHEN OTHERS.
      MESSAGE 'Invalid P_MODE selected!' TYPE 'E'.
  ENDCASE.

ENDFORM.

FORM build_fcat.

  DATA: ls_fcat TYPE slis_fieldcat_alv.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CARRID'.
  ls_fcat-seltext_m = 'Airline ID'.
  ls_fcat-hotspot = 'X'. " Optional: Cho phép click vào CARRID như Hotspot
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CARRNAME'.
  ls_fcat-seltext_m = 'Airline Name'.
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CONNID'.
  ls_fcat-seltext_m = 'Flight No.'.
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CITYFROM'.
  ls_fcat-seltext_m = 'From City'.
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'CITYTO'.
  ls_fcat-seltext_m = 'To City'.
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'DEPTIME'.
  ls_fcat-seltext_m = 'Departure Time'.
  APPEND ls_fcat TO gt_fcat.

  CLEAR ls_fcat.
  ls_fcat-fieldname = 'ARRTIME'.
  ls_fcat-seltext_m = 'Arrival Time'.
  APPEND ls_fcat TO gt_fcat.

ENDFORM.

" FORM xử lý sự kiện double-click
FORM handle_user_command USING r_ucomm     LIKE sy-ucomm
                               rs_selfield TYPE slis_selfield.

  CASE r_ucomm.

    WHEN '&IC1'. " Double click event

      MESSAGE |You double-clicked value: { rs_selfield-value }| TYPE 'I'.

  ENDCASE.

ENDFORM.
