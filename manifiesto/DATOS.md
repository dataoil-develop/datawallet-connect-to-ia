# Qué datos ve DataWallet Connect To IA

**Sólo lectura.** El asistente de IA puede consultar; no puede modificar nada: no
autoriza cargas, no cambia precios, no cierra turnos, no crea ni borra usuarios.

**Sólo lo que el administrador habilitó.** Cada conexión tiene permisos. Por
defecto: catálogo de la estación, ventas agregadas y analítica. Todo lo demás
—despachos uno por uno, cierres, stock, calendario, auditoría, personas, puntajes, autorizaciones— lo
habilita a mano el administrador de DataWallet, conexión por conexión.

**Personas.** Por defecto no se ve ningún dato por persona. Si el
administrador habilita el permiso de personas anónimo, quien despacha aparece
con un seudónimo estable ("Despachante u_3f2a"). El nombre real sólo con otro
permiso aparte, que la pantalla de alta marca como sensible.

**Nunca viajan**: claves y correos de los usuarios de DataWallet, números de
tarjeta, identificadores de autorización con su token, tokens de integración,
la configuración de red de los equipos.

**Dónde están los datos.** En el servidor de la estación. DataOil no los
guarda ni los copia. El asistente de IA recibe la respuesta de
cada consulta y la usa según las políticas de su proveedor (Anthropic, OpenAI,
Google, xAI).

**Si la estación usa un túnel (Camino C).** Cuando la estación no tiene
IP fija, el tráfico entra por un túnel: Cloudflare o un servidor de
DataOil. El túnel descifra cada consulta para reenviarla a la estación y
no la registra: no guarda el contenido ni las credenciales.

**Registro.** Cada consulta queda registrada en la estación: qué conexión, qué
herramienta, cuándo y desde dónde. El detalle se guarda 30 días por defecto
(180 los rechazos y errores); el resumen diario, siempre.

**Cómo se corta.** Configuración → Conexiones IA → Revocar. Vale desde la
consulta siguiente, sin reiniciar nada.
