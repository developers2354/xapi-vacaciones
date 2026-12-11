%dw 2.0

/**
 * StatusColors — Mapping de estatus de Oracle HCM a colores y constantes visuales.
 * Uso: import lookupColor, COLOR_MARCA, COLOR_GERENTE, COLOR_COLABORADOR from dw::StatusColors
 *
 * Los colores reales vienen de PostgreSQL (cat_estatus_colores).
 * Este módulo provee el mapping Oracle → idu_estatus y las constantes hardcoded.
 */

// Constantes de color hardcoded (no en tabla)
var COLOR_MARCA       = "#00CCFF"
var COLOR_GERENTE     = "#000000"
var COLOR_COLABORADOR = "#0000FF"

// Mapping de absenceDispStatus de Oracle → idu_estatus de PostgreSQL
var oracleStatusMap = {
  "Submitted":  1,
  "Enviada":    1,
  "In Process": 1,
  "En proceso": 1,
  "Approved":   2,
  "Aprobada":   2,
  "Rejected":   3,
  "Rechazada":  3,
  "Cancelled":  4,
  "Cancelada":  4,
  "Completed":  5,
  "Completada": 5,
  "Edited":     6,
  "Editada":    6,
  "Expired":    7,
  "Expirada":   7
}

// Default cuando no hay match
var DEFAULT_STATUS_ID = 8

/**
 * Busca el color correspondiente a un estatus de Oracle, dado un array de colores de PG.
 * @param oracleStatus - El valor de absenceDispStatus de Oracle HCM
 * @param colorsFromPg - Array de registros de cat_estatus_colores
 * @return Objeto con idu_estatus, nom_estatus, des_color, des_colorletra
 */
fun lookupColor(oracleStatus: String, colorsFromPg: Array) = do {
    var statusId = oracleStatusMap[oracleStatus] default DEFAULT_STATUS_ID
    var matched = (colorsFromPg filter ($.idu_estatus == statusId))[0]
    ---
    if (matched != null) matched
    else {
        "idu_estatus":    statusId,
        "nom_estatus":    oracleStatus default "Desconocido",
        "des_color":      COLOR_COLABORADOR,
        "des_colorletra": "#FFFFFF"
    }
}
