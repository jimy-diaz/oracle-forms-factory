/**
 * Guia QA de PKG_RGSTRO_SNSTROS (forma IRGSTROSNSTROS).
 * Publica la guia como aplicacion web. Solo muestra fragmentos PL/SQL de referencia:
 * no se conecta a Oracle ni ejecuta nada. QA copia el bloque y lo corre en su cliente SQL.
 */

/**
 * Atiende la solicitud GET de la aplicacion web.
 * @return {GoogleAppsScript.HTML.HtmlOutput} la pagina de la guia.
 */
function doGet() {
  return HtmlService.createTemplateFromFile('Index')
    .evaluate()
    .setTitle('Guia QA - Registro de siniestros')
    .addMetaTag('viewport', 'width=device-width, initial-scale=1');
}

/**
 * Inserta el contenido de otro archivo HTML del proyecto sin evaluarlo.
 * @param {string} filename nombre del archivo, sin extension.
 * @return {string} contenido del archivo.
 */
function include(filename) {
  return HtmlService.createHtmlOutputFromFile(filename).getContent();
}
