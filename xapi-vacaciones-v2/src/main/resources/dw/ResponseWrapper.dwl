%dw 2.0
import mergeWith from dw::core::Objects

/**
 * ResponseWrapper — Envuelve cualquier payload en la estructura estándar del servicio de vacaciones.
 * Uso: import wrap, wrapError from dw::ResponseWrapper
 *
 * Response format:
 * {
 *   "data": { "response": <payload> },
 *   "meta": { "status": "SUCCESS", "time_elapsed": "123ms", "id_transaction": "vacaciones_v1_<uuid>" }
 * }
 */

fun elapsed(startTime) =
    ((now() - startTime) as Number {unit: "milliseconds"}) as String ++ "ms"

/**
 * result — patrón unificado: envuelve cualquier payload con el status indicado.
 *   result(payload, startTime, txnId, "SUCCESS"|"ERROR")
 * Conveniencias: resultOk (SUCCESS) y resultError (ERROR).
 * En error, el payload suele ser { error: {...} } → queda data.response.error.{...}.
 */
fun result(responsePayload, startTime, txnId, status) = {
    "data": {
        "response": responsePayload
    },
    "meta": {
        "status": status,
        "time_elapsed": elapsed(startTime),
        "id_transaction": "vacaciones_v1_" ++ (txnId default uuid())
    }
}
fun resultOk(responsePayload, startTime, txnId) = result(responsePayload, startTime, txnId, "SUCCESS")
fun resultOk(responsePayload, startTime)        = result(responsePayload, startTime, null, "SUCCESS")

/**
 * normalizeError — Lleva CUALQUIER payload de error a un objeto `error` canónico (8 claves SIEMPRE
 * presentes), preservando el detalle real de Oracle (oracleStatus/oracleResponse) y campos extra.
 * - Si p = { error: {...} } → toma ese error y completa las claves faltantes.
 * - Si p es String / vacío / null / cualquier otra cosa → arma un error genérico (NUNCA response:"").
 */
fun normalizeError(p, txnId) = do {
    var e0   = if (p is Object) (p.error default {}) else {}
    var e    = if (e0 is Object) e0 else { message: (e0 as String) }
    var desc = (e.description default e.message default
                (if (p is String) p
                 else if (p is Object) (p.message default p.description default "")
                 else (p default "") as String)) as String
    var canonicalBase = {
        "id"            : "API-500",
        "code"          : 5000,
        "title"         : "ERROR",
        "message"       : "Ocurrió un error procesando la solicitud.",
        "description"   : (if (desc != "") desc else "Error no especificado."),
        "traceId"       : (txnId default ""),
        "oracleStatus"  : null,
        "oracleResponse": null
    }
    ---
    { "error": canonicalBase mergeWith e }
}

fun resultError(responsePayload, startTime, txnId) = result(normalizeError(responsePayload, txnId), startTime, txnId, "ERROR")
fun resultError(responsePayload, startTime)        = result(normalizeError(responsePayload, null), startTime, null, "ERROR")

fun wrap(responsePayload, startTime) =
    wrap(responsePayload, startTime, null)

fun wrap(responsePayload, startTime, txnId) = {
    "data": {
        "response": responsePayload
    },
    "meta": {
        "status": "SUCCESS",
        "time_elapsed": elapsed(startTime),
        "id_transaction": "vacaciones_v1_" ++ (txnId default uuid())
    }
}

fun wrapError(errorMessage: String, startTime) =
    wrapError(errorMessage, startTime, null)

fun wrapError(errorMessage: String, startTime, txnId) = {
    "data": {
        "response": errorMessage
    },
    "meta": {
        "status": "ERROR",
        "time_elapsed": elapsed(startTime),
        "id_transaction": "vacaciones_v1_" ++ (txnId default uuid())
    }
}

/**
 * wrapAccepted — Para respuestas 202 Accepted (async jobs).
 * Retorna { data: { jobId, status, message }, meta: { status: "ACCEPTED", ... } }
 */
fun wrapAccepted(jobId: String, message: String, startTime) =
    wrapAccepted(jobId, message, startTime, null)

fun wrapAccepted(jobId: String, message: String, startTime, txnId) = {
    "data": {
        "jobId"  : jobId,
        "status" : "PROCESSING",
        "message": message
    },
    "meta": {
        "status"        : "ACCEPTED",
        "time_elapsed"  : elapsed(startTime),
        "id_transaction": "vacaciones_v1_" ++ (txnId default uuid())
    }
}

/**
 * wrapJobStatus — Para respuestas de polling GET /vacations/action/status/{jobId}.
 * Retorna { data: { jobId, status, message, ... }, meta: { status: "SUCCESS", ... } }
 */
fun wrapJobStatus(jobData: Object, startTime) =
    wrapJobStatus(jobData, startTime, null)

fun wrapJobStatus(jobData: Object, startTime, txnId) = {
    "data": jobData,
    "meta": {
        "status"        : "SUCCESS",
        "time_elapsed"  : elapsed(startTime),
        "id_transaction": "vacaciones_v1_" ++ (txnId default uuid())
    }
}
