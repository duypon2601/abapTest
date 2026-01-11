*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX01_DOCKINGF01
*&---------------------------------------------------------------------*
FORM DATA_FETCH.
SELECT *
FROM SPFLI
WHERE CARRID IN @P_CARR
INTO TABLE @GT_ALV1.
  ENDFORM.
