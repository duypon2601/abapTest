*&---------------------------------------------------------------------*
*& Include          Y171996_UN07_EX01_F01
*&---------------------------------------------------------------------*
FORM get_data.

  CLEAR gt_grid.

  SELECT
    scarr~carrid
    scarr~carrname
    spfli~connid
    spfli~cityfrom
    spfli~cityto
    spfli~deptime
    spfli~arrtime
    INTO TABLE gt_grid
    FROM scarr
    INNER JOIN spfli
    ON scarr~carrid = spfli~carrid.

ENDFORM.
