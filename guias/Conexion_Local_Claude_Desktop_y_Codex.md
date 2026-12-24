<img src="images/man02-01-logo-gilbarco.png" alt="gilbarco.png" width="230">
<img src="images/man02-02-logo-datawallet.png" alt="datawallet.png" width="210">

**MANUAL DE CONEXIÓN · USUARIO DE LA ESTACIÓN**

# Conexión de Claude Desktop y Codex con DataWallet V2

Generación del token de acceso y configuración del servidor MCP local en
Claude Desktop y en la aplicación Codex

|                   |                                                                     |
|-------------------|---------------------------------------------------------------------|
| **Código**        | DW2-CTIA-MAN-02                                                     |
| **Versión**       | 1.0                                                                 |
| **Fecha**         | 16/12/2026                                                          |
| **Estado**        | Borrador para revisión                                              |
| **Producto**      | DataWallet V2 — módulo Connect to IA                                |
| **Destinatarios** | Administradores de la estación y usuarios de Claude Desktop o Codex |
| **Clasificación** | Uso del cliente                                                     |
| **Elaboró**       | DataOil SRL — Ingeniería y Proyectos                                |
| **Aprobó**        | Develop Level 3                                                     |

*Documento controlado. Las copias impresas no se actualizan: verificar
la versión vigente antes de usar.*

## Historial de revisiones

| **Versión** | **Fecha**  | **Descripción del cambio**                                                                                                                                                                                                                                                                | **Responsable** |
|-------------|------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------|
| 0.1         | —          | Versión orientativa inicial.                                                                                                                                                                                                                                                              | DataOil SRL     |
| 1.0         | 16/12/2026 | Primera versión formal. Se corrigen la aplicación indicada en la sección de Codex, el formato del encabezado Authorization y el prefijo del token; se agregan requisitos, ubicación del archivo de configuración, verificación de Node.js, seguridad del token y resolución de problemas. | DataOil SRL     |

## Contenido

- [1. Objetivo y alcance](#1-objetivo-y-alcance)
- [2. Requisitos](#2-requisitos)
- [3. Generar la conexión y el token](#3-generar-la-conexión-y-el-token)
- [4. Instalar Node.js](#4-instalar-nodejs)
- [5. Configurar Claude Desktop](#5-configurar-claude-desktop)
- [6. Configurar Codex](#6-configurar-codex)
- [7. Uso](#7-uso)
- [8. Seguridad y administración del token](#8-seguridad-y-administración-del-token)
- [9. Resolución de problemas](#9-resolución-de-problemas)

## 1. Objetivo y alcance

Este manual explica cómo conectar Claude Desktop o la aplicación de
escritorio Codex con DataWallet V2 para consultar, en lenguaje natural,
los datos de la estación: ventas, despachos, productos, analítica y
otros, según los permisos que se otorguen.

La conexión usa un token de acceso generado en DataWallet y el
componente mcp-remote, que se ejecuta en el equipo del usuario. Se
utiliza principalmente dentro de la red de la estación (Camino B).
También funciona contra la dirección pública del sitio puente cuando la
estación está publicada (Caminos A y C).

> [!NOTE]
> El acceso es de solo lectura: la IA no puede modificar datos, autorizar cargas, cambiar precios ni cerrar turnos.

## 2. Requisitos

- Usuario de DataWallet con acceso a **Configuración → Conexiones IA**.

- Claude Desktop o la aplicación Codex instalados, con la sesión
  iniciada. El procedimiento se validó con planes gratuitos.

- Node.js (versión LTS) instalado en el mismo equipo (sección 4).

- Equipo conectado a la red de la estación. Si la estación está
  publicada en internet, alcanza con acceso a internet.

- Conexión habilitada por DataOil en la estación (puente activo).

## 3. Generar la conexión y el token

1.  En DataWallet, ingresar a **Configuración → Conexiones IA** y
    presionar **Nueva conexión**.

2.  Completar el paso 1 de 2 y presionar **Permisos**.

<img src="images/man02-03-nueva-conexion-paso1.png" alt="Nueva conexión IA, paso 1 de 2." width="480">

**Figura 1.** *Nueva conexión IA, paso 1 de 2.*

| **Campo**  | **Qué completar**                                                                                                                          |
|------------|--------------------------------------------------------------------------------------------------------------------------------------------|
| Nombre     | Nombre que identifica la conexión en la auditoría. Se recomienda indicar herramienta y persona, por ejemplo "Claude Desktop · Juan Pérez". |
| Plataforma | Valores posibles: claude, chatgpt, gemini, grok, oss y otro. Elegir claude para Claude Desktop y chatgpt para Codex, que es de OpenAI.     |
| Vence el   | Fecha en la que la conexión deja de funcionar. Se sugieren 90 días; el máximo es 730.                                                      |
| Límites    | Dejar los valores por defecto. Protegen la base de datos frente a consultas excesivas y no generan costos.                                 |

3.  En el paso 2 de 2, marcar a qué datos tendrá acceso la IA. Por
    defecto quedan marcados catálogo, operación agregada y analítica.

<img src="images/man02-04-nueva-conexion-permisos.png" alt="Nueva conexión IA, paso 2 de 2: permisos." width="480">

**Figura 2.** *Nueva conexión IA, paso 2 de 2: permisos.*

> [!IMPORTANT]
> Otorgar solo los permisos necesarios. Los permisos marcados con el símbolo de advertencia exponen datos de personas o texto libre cargado por los operadores; habilitarlos solo si la consulta lo requiere.

4.  Presionar **Crear y generar token**.

5.  Copiar y guardar en un lugar seguro los dos datos de la pantalla: el
    **Token** (comienza con dwai\_) y la **URL del servidor MCP**.

6.  Presionar **Ya lo guardé, cerrar**.

<img src="images/man02-05-pantalla-token.png" alt="Pantalla del token (el valor del token se ocultó en la captura)." width="460">

**Figura 3.** *Pantalla del token (el valor del token se ocultó en la
captura).*

> [!WARNING]
> El token se muestra una sola vez. Si se pierde, se genera uno nuevo con la opción de rotar del listado de conexiones y se reemplaza en la configuración.
>
> Si el botón Copiar no funciona (sitio HTTP sin certificado), seleccionar el texto y copiarlo manualmente.

## 4. Instalar Node.js

Claude Desktop y Codex ejecutan mcp-remote mediante el comando npx, que
forma parte de Node.js. Sin Node.js el servidor no inicia.

1.  Descargar la versión **LTS** desde https://nodejs.org/en/download e
    instalarla con las opciones por defecto (incluye agregar Node.js al
    PATH).

2.  Abrir una ventana nueva de terminal (PowerShell o Símbolo del
    sistema) y verificar la instalación:

```powershell
node -v
npx -v
```

Ambos comandos deben mostrar un número de versión. Si Claude Desktop o
Codex estaban abiertos durante la instalación, cerrarlos por completo y
volver a abrirlos.

## 5. Configurar Claude Desktop

### 5.1 Abrir el archivo de configuración

1.  En Claude Desktop, ir a **Configuración → Desarrollador**.

2.  En **Servidores MCP locales**, presionar **Editar configuración**.

<img src="images/man02-06-claude-desktop-editar-configuracion.png" alt="Servidores MCP locales en Configuración → Desarrollador." width="420">

**Figura 4.** *Servidores MCP locales en Configuración → Desarrollador.*

Se abre el explorador de archivos con el archivo
claude_desktop_config.json seleccionado. Abrirlo con el Bloc de notas u
otro editor de texto. Ubicación del archivo:

| **Sistema** | **Ruta**                                                        |
|-------------|-----------------------------------------------------------------|
| Windows     | %APPDATA%\Claude\claude_desktop_config.json                     |
| macOS       | ~/Library/Application Support/Claude/claude_desktop_config.json |

### 5.2 Agregar el servidor DataWallet

**Si el archivo está vacío o no contiene la sección "mcpServers"**,
reemplazar todo su contenido por el bloque siguiente. **Si ya contiene
"mcpServers"** con otros servidores, agregar solo la entrada
"datawallet" dentro de esa sección, separada de la anterior por una
coma.

```json
{
  "mcpServers": {
    "datawallet": {
      "command": "npx",
      "args": [
        "-y", "mcp-remote@0.14.2",
        "<URL-DEL-SERVIDOR-MCP>",
        "--header", "Authorization:${DW_AUTH}"
      ],
      "env": { "DW_AUTH": "Bearer <TOKEN>" }
    }
  }
}
```

| **Reemplazar**           | **Por**                                                                                                |
|--------------------------|--------------------------------------------------------------------------------------------------------|
| \<URL-DEL-SERVIDOR-MCP\> | La URL del servidor MCP de la pantalla del token, por ejemplo https://\<servidor-de-la-estación\>/mcp. |
| \<TOKEN\>                | El token completo (dwai\_…). Mantener la palabra Bearer y el espacio que la sigue.                     |

> [!IMPORTANT]
> Si la URL comienza con `http://` (instalación sin certificado), agregar la línea "`--allow-http`", después de la URL. Con `https://` no se usa.
>
> Escribir "`Authorization:${DW_AUTH}`" sin espacio después de los dos puntos. En Windows, Claude Desktop divide mal los argumentos que contienen espacios.
>
> Respetar comillas, comas y llaves. Un error de formato impide que Claude Desktop cargue el archivo.

### 5.3 Reiniciar Claude Desktop

Guardar el archivo y cerrar Claude Desktop por completo. Cerrar la
ventana no alcanza, porque la aplicación sigue en ejecución: usar el
menú de la aplicación (ícono de tres líneas, arriba a la izquierda) →
**Archivo → Salir**. En macOS, **Claude → Salir de Claude**. Luego
volver a abrir la aplicación.

### 5.4 Verificar la conexión

Ir a **Configuración → Desarrollador**. Debe aparecer el servidor
**datawallet** con el estado **En ejecución**.

<img src="images/man02-07-claude-desktop-servidor-en-ejecucion.png" alt="Servidor datawallet en ejecución (captura de laboratorio con URL http y --allow-http)." width="460">

**Figura 5.** *Servidor datawallet en ejecución (captura de laboratorio
con URL http y --allow-http).*

Si la conexión falla, Claude Desktop suele mostrar un mensaje de error
al iniciar. La opción **Ver registros** muestra el detalle. Consultar la
sección 9.

## 6. Configurar Codex

1.  Abrir la aplicación **Codex**.

2.  Ir a **Configuración → Complementos**, presionar **Añadir** y elegir
    **Añadir servidor MCP**.

<img src="images/man02-08-codex-anadir-servidor.png" alt="Complementos de Codex: Añadir servidor MCP." width="460">

**Figura 6.** *Complementos de Codex: Añadir servidor MCP.*

3.  En el formulario **Conectar a un MCP personalizado**, completar los
    campos de la tabla.

| **Campo** | **Valor** |
|---|---|
| Nombre | DataWallet |
| Tipo | STDIO |
| Comando para iniciar | `npx` |
| Argumentos (uno por fila, en este orden) | `-y`<br>`mcp-remote@0.14.2`<br>`<URL-DEL-SERVIDOR-MCP>`<br>`--header`<br>`Authorization:${DW_AUTH}`<br>(Agregar `--allow-http` después de la URL solo si comienza con `http://`) |
| Variables del entorno | Clave: `DW_AUTH`<br>Valor: `Bearer <TOKEN>` |

<img src="images/man02-09-codex-formulario-mcp.png" alt="Formulario Conectar a un MCP personalizado (captura de laboratorio con URL http y --allow-http)." width="440">

**Figura 7.** *Formulario Conectar a un MCP personalizado (captura de
laboratorio con URL http y --allow-http).*

<img src="images/man02-10-codex-variable-entorno.png" alt="Variable de entorno DW_AUTH (el valor se ocultó en la captura)." width="440">

**Figura 8.** *Variable de entorno DW_AUTH (el valor se ocultó en la
captura).*

4.  Presionar **Guardar**. El servidor aparece en el listado
    **Servidores**.

5.  Presionar el botón **Reiniciar** (flechas circulares) y verificar
    que el interruptor de **datawallet** quede activado.

<img src="images/man02-11-codex-listado-servidores.png" alt="Servidor datawallet en el listado de Codex." width="440">

**Figura 9.** *Servidor datawallet en el listado de Codex.*

> [!NOTE]
> La versión inicial de este manual indicaba "`Authorization: ${DW_AUTH}`" con un espacio. Se corrige a "`Authorization:${DW_AUTH}`", igual que en Claude Desktop y que en la captura.

## 7. Uso

En una conversación nueva, mencionar el conector y hacer la consulta.
Ejemplos:

- Utilizá el conector datawallet y respondé: ¿cuánto vendí en agosto por
  producto?

- Con datawallet, compará las ventas de julio contra las de junio por
  producto.

- Con datawallet, mostrame la utilización de las caras de la última
  semana.

Las respuestas se limitan a los permisos otorgados a la conexión. Si una
consulta requiere datos no habilitados, la IA lo informa.

## 8. Seguridad y administración del token

- El token queda guardado en texto plano en el archivo de configuración
  del usuario. Debe tratarse como una contraseña: no enviarlo por correo
  ni por chat y no incluirlo nunca en una URL.

- Crear una conexión por persona o por equipo. Así se puede revocar el
  acceso de una sola persona sin afectar a las demás.

- Para cortar el acceso, revocar la conexión en **Configuración →
  Conexiones IA**. El corte rige desde la consulta siguiente, sin
  reiniciar nada.

- Al vencer la conexión, generar un token nuevo y reemplazarlo en la
  configuración.

## 9. Resolución de problemas

| **Síntoma**                                           | **Causa probable y solución**                                                                                                                          |
|-------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------|
| El servidor aparece en rojo o con error, sin detalle  | Node.js no está instalado o npx no está en el PATH. Instalar Node.js (sección 4) y cerrar la aplicación por completo antes de volver a abrirla.        |
| Error al conectar con una URL http://                 | Falta el argumento --allow-http.                                                                                                                       |
| Error de certificado (self-signed o unable to verify) | El certificado del sitio no es válido para el nombre usado en la URL. Usar el nombre que figura en la pantalla del token o consultar al administrador. |
| 401 o "no autorizado"                                 | Token mal copiado, falta "Bearer " delante del token, hay un espacio después de "Authorization:", o la conexión fue revocada o venció.                 |
| 403 modo_local                                        | El equipo no está en la red de la estación, o sale por una VPN o un proxy. Conectarse a la red de la estación.                                         |
| Tiempo de espera agotado o conexión rechazada         | URL o puerto incorrectos, firewall que bloquea el puerto, o sitio detenido. Consultar al administrador.                                                |
| 429 quota_exceeded                                    | Se alcanzó el límite de consultas de la conexión. Esperar el tiempo indicado o pedir que se ajusten los límites.                                       |
| Los cambios en la configuración no se aplican         | Claude Desktop no se cerró por completo. Salir desde el menú Archivo → Salir.                                                                          |
| La IA responde sin usar los datos de DataWallet       | Mencionar el conector en la consulta y verificar que esté activado en la aplicación.                                                                   |

Si el problema persiste, contactar a soporte de DataOil indicando el
síntoma, la hora aproximada y el nombre de la conexión. **Nunca enviar
el token.**
