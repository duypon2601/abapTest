*&---------------------------------------------------------------------*
*& Include          Y171996_UN08_EX03_SPLITF01
*&---------------------------------------------------------------------*
FORM data_fetch .
  SELECT *
  FROM spfli
  WHERE carrid IN @p_carr
  INTO TABLE @gt_alv1 .
  gt_alv2 = gt_alv1.
  gt_alv3 = gt_alv1.
  gt_alv4 = gt_alv1.
  gt_alv5 = gt_alv1.
  gt_alv6 = gt_alv1.
ENDFORM.
