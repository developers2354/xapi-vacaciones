%dw 2.0

/**
 * MessageCatalog — Catálogo de mensajes del sistema de vacaciones.
 * Equivale a fun_consultarcatalogomensajes(10, ...) del servicio viejo.
 * Uso: import messages, configMessages from dw::MessageCatalog
 */

var messages = {
  "MSG1":  "No cuenta con días disponibles para solicitar vacaciones",
  "MSG3":  "Tu solicitud ha sido recibida correctamente",
  "MSG4":  "Próximamente te llegará una notificación con el resultado de tu solicitud",
  "MSG5":  "No se pudo enviar tu solicitud, intenta más tarde",
  "MSG6":  "Solicitud canceladas correctamente",
  "MSG7":  "Aviso de días adicionales enviado al colaborador",
  "MSG8":  "No se encontró información",
  "MSG9":  "Rechazo enviado",
  "MSG10": "Aprobación enviada",
  "MSG11": "Vacaciones agendadas correctamente",
  "MSG12": "Modificación enviada",
  "MSG13": "No se puede autorizar la solicitud",
  "MSG14": "Marca los días en el calendario sin días de descanso",
  "MSG15": "Calendario con días seleccionados por el colaborador",
  "MSG17": "No es posible disminuir los días.",
  "MSG18": "El número de días seleccionados excede tus días de vacaciones.",
  "MSG19": "Marca los días en el calendario para las vacaciones del colaborador sin días de descanso."
}

var configMessages = {
  "des_marca":  "Marca los días en el calendario sin días de descanso",
  "des_config": "Configurar medios días",
  "des_nota":   "Calendario con días seleccionados por el colaborador"
}
