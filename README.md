# datawallet-connect-to-ia
DataWallet Connect To IA: consulta de sólo lectura sobre los datos de la estación, con skills de análisis en español.

## Que es ##
DataWallet Connect To IA es un repositorio en donde se encuentra la documentación para conectar el producto DataWallet a un Cliente de Inteligencia Artificial (ChatGTP, Claude, Gemini, etc).

## Requisitos ##
1. En producto DataWallet instalado en la estación
2. Un Cliente de Inteligencia Artificial
3. Windows Server 2016 o posterior para conexión OAuth. El script de certificados OAuth no funciona en Windows Server 2012 R2.
4. Camino A: IP fija del cliente y registro DNS <cliente>.ia.dataoil.com.ar creado por DataOil.
5. Camino C1: zona dataoil.com.ar administrada en Cloudflare. Camino C2: relay del VPS de DataOil operativo.
6. OAuth: salida HTTPS desde el servidor de la estación hacia claude.ai y chatgpt.com, sin proxy corporativo obligatorio. El servidor   descarga de esos sitios el documento de identificación del cliente.

### Requisitos para Conexión Local ###
1. Usuario de DataWallet con acceso a Configuración → Conexiones IA.
2. Claude Desktop o la aplicación Codex instalados, con la sesión iniciada. El procedimiento se validó con planes gratuitos.
3. Node.js (versión LTS) instalado en el mismo equipo (sección 4).
4. Equipo conectado a la red de la estación. Si la estación está publicada en internet, alcanza con acceso a internet.
5. Conexión habilitada por DataOil en la estación (puente activo).

### Requisitos para Conexión Cliente Web ###
1. Estación publicada por DataOil (Camino A o C) con OAuth activado.
2. URL del servidor MCP, con el formato https://<cliente>.ia.dataoil.com.ar/mcp. Se obtiene en DataWallet, en Configuración → Conexiones IA, o la informa DataOil. Claude solo acepta el puerto HTTPS estándar 443.
3. Usuario de DataWallet asignado a la estación configurada para OAuth, cuyo grupo tenga el permiso de Configuración → Conexiones IA.

## Cómo instalar el plugin ##
La instalación del Plugin depende del Cliente de IA que va a usarse. Remitirse a las [Guías](guias) de cada IA para saber el modo de instalación.

## Guías ##
Las guías se encuentran en el apartado [Guías](guias)
 

