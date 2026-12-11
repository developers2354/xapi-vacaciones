%dw 2.0
/**
 * Headers base de toda llamada xapi -> bapi.
 * La identidad viaja SOLO en x-caller-email, que sale del token ya validado por
 * xapi-authenticate-subflow; nunca se copia un header de identidad enviado por el cliente.
 */
fun bapiHeaders(traceId, callerEmail) = {
    "x-trace-id"      : traceId,
    ("x-caller-email" : callerEmail) if (!isEmpty(callerEmail)),
    "Referer"         : "local",
    "Accept-Language" : "en-US,en;q=0.9"
}
