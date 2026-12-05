MED360 — Historia de la medicina | parche de implementación provisional

Incluye 30 fichas, 5 colecciones, búsqueda, filtros, orden, diálogo ampliable,
créditos y leyendas (162–180 palabras). No incluye la pieza 26 por decisión del equipo.

PUBLICACIÓN DEL PARCHE
1. Haz copia de seguridad de app.js e index.html del repositorio antes de reemplazar.
2. En la raíz sube app.js, index.html, historia.css, historia.js,
   historia-data.js y historia-local.js. No subas los archivos de revisión .py/.json/.txt.
3. Confirma los cambios; abre Multimedia > Historia de la medicina y recarga.
   El acceso antiguo #multimedia/fotos también lleva a la nueva sección.
4. No se requiere eliminar archivos antiguos: pueden ser usados en módulos o fuentes.
   No se modifican data.js, data.json, podcasts.js, guías, atlas, Supabase ni config.js.
   Base: último app.js del parche Podcasts limpio e index.html del parche Kokoro.
   Si modificaste estos archivos por tu cuenta, combina las diferencias en vez de reemplazarlos.

ESTADO DE LOS ARCHIVOS HISTÓRICOS
No se han descargado imágenes en este entorno ni se han revalidado las licencias en vivo.
20 fichas tienen vista externa mediante el nombre exacto del archivo Commons de la investigación previa;
6 fichas institucionales (04,06,08,15,21,27) esperan el archivo exacto;
4 fichas (11,16,24,29) esperan comprobación territorial y no cargan vistas externas.
Las vistas externas no son copias locales y pueden fallar por conectividad, cambios de URL o límites del servidor.
La atribución debe completarse desde cada ficha original, en especial el autor de la fotografía 13.
No publiques como definitiva una colección con derechos sin comprobar.

INCORPORAR ARCHIVOS LOCALES (OPCIONAL, TRABAJO PENDIENTE)
El script preparar_imagenes.py usa la API pública de Commons en un equipo con Internet,
no requiere suscripción y descarga candidatos de las 20 fichas que ya tenían licencia abierta reportada.
No se ejecutó aquí; puede fallar ante cambios del servicio o restricciones de descarga.
Ejecuta python preparar_imagenes.py desde la carpeta descomprimida. Verifica visualmente cada candidato
contra su ficha, y comprueba autor, licencia, atribución y alcance territorial. No confíes solamente en el filtro automático.
Para las 10 piezas restantes visita sus fuentes originales (historia-manifest.json), verifica licencia y descarga el archivo autorizado.
Crea media/historia/ y copia únicamente los archivos autorizados. En historia-local.js establece:
window.MED360_HISTORY_LOCAL = {
  "01": {"approved":true,"file":"media/historia/01.jpg","credit":"Crédito exacto según ficha", "license":"Licencia exacta", "licenseUrl":"URL del texto de licencia", "source":"URL de ficha original"}
};
No uses valores de ejemplo en producción. Los candidatos del archivo revision.json tienen approved:false;
solo cambia a true después de la revisión individual, y copia el archivo en la ruta indicada.
Las fichas locales mostrarán el crédito/permiso registrado en historia-local.js.
Conserva la proporción original; no colorees ni alteres documentos históricos.
