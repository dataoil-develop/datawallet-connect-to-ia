<img src="images/man04-01-gilbarco.png" alt="gilbarco.png" width="230">
<img src="images/man04-02-datawallet.png" alt="datawallet.png" width="210">

**MANUAL DE CONEXIÓN · USUARIO DE LA ESTACIÓN**

# Conexión de ChatGPT web con DataWallet V2 mediante OAuth

Alta del servidor MCP personalizado en ChatGPT, autorización con el
usuario de DataWallet, uso y administración de la conexión

| **Código**        | DW2-CTIA-MAN-04                                      |
|-------------------|------------------------------------------------------|
| **Versión**       | 1.0                                                  |
| **Fecha**         | 16/12/2026                                           |
| **Estado**        | Borrador para revisión                               |
| **Producto**      | DataWallet V2 — módulo Connect to IA                 |
| **Destinatarios** | Administradores de la estación y usuarios de ChatGPT |
| **Clasificación** | Uso del cliente                                      |
| **Elaboró**       | DataOil SRL — Ingeniería y Proyectos                 |
| **Aprobó**        | Develop Level 3                                      |

*Documento controlado. Las copias impresas no se actualizan: verificar
la versión vigente antes de usar.*

## Historial de revisiones

| **Versión** | **Fecha**  | **Descripción del cambio**                                                                                                                                                                                   | **Responsable** |
|-------------|------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------|
| 0.1         | —          | Versión orientativa inicial.                                                                                                                                                                                 | DataOil SRL     |
| 1.0         | 16/12/2026 | Primera versión formal. Se agregan título, objetivo, requisitos de plan y de usuario, formato exacto de la URL del servidor, administración y resolución de problemas; se unifica el nombre del complemento. | DataOil SRL     |

## Contenido

- [1. Objetivo y alcance](#1-objetivo-y-alcance)
- [2. Requisitos](#2-requisitos)
- [3. Agregar el servidor MCP](#3-agregar-el-servidor-mcp)
- [4. Autorizar el acceso en DataWallet](#4-autorizar-el-acceso-en-datawallet)
- [5. Uso](#5-uso)
- [6. Administración de la conexión en DataWallet](#6-administración-de-la-conexión-en-datawallet)
- [7. Resolución de problemas](#7-resolución-de-problemas)

## 1. Objetivo y alcance

Este manual explica cómo conectar ChatGPT (chatgpt.com) con DataWallet
V2 mediante OAuth para consultar en lenguaje natural los datos de la
estación. Con OAuth no se maneja ningún token: el usuario inicia sesión
con su usuario de DataWallet, elige hasta cuándo autoriza el acceso y
acepta.

> [!NOTE]
> El acceso es de solo lectura: ChatGPT no puede modificar datos,
> autorizar cargas, cambiar precios ni cerrar turnos.

## 2. Requisitos

- Estación publicada por DataOil (Camino A o C) con OAuth activado.

- **URL del servidor MCP**, con el formato
  https://\<cliente\>.ia.dataoil.com.ar/mcp. Se obtiene en DataWallet,
  en **Configuración → Conexiones IA**, o la informa DataOil.

- Usuario de DataWallet asignado a la estación configurada para OAuth,
  cuyo grupo tenga el permiso de **Configuración → Conexiones IA**.

- Cuenta de ChatGPT. El procedimiento se validó en diciembre de 2026 con
  el plan gratuito, en el que la conexión por URL funciona solo con
  autenticación OAuth. El servidor se agrega desde la web, no desde la
  aplicación móvil.

- En los espacios de trabajo, el administrador debe habilitar el permiso
  "Crear complementos con MCP". En Business solo administradores y
  propietarios crean el complemento; en Enterprise/Edu el administrador
  puede delegarlo por roles.

> [!NOTE]
> Las condiciones de cada plan cambian con frecuencia: la ayuda de
> OpenAI describe esta función para Business y Enterprise/Edu.
> Verificarlas antes de comprometer la conexión con un cliente.

## 3. Agregar el servidor MCP

1.  En chatgpt.com, seleccionar **Complementos** en el menú lateral.

<img src="images/man04-03-menu-lateral-de-chatgpt-complementos.png" alt="Menú lateral de ChatGPT: Complementos." width="260">

**Figura 1.** *Menú lateral de ChatGPT: Complementos.*

2.  Presionar **Añadir** y elegir **Añadir servidor MCP personalizado**.

<img src="images/man04-04-anadir-anadir-servidor-mcp-personalizado.png" alt="Añadir → Añadir servidor MCP personalizado." width="270">

**Figura 2.** *Añadir → Añadir servidor MCP personalizado.*

3.  Completar el formulario:

| **Campo**                  | **Valor**                                                                              |
|----------------------------|----------------------------------------------------------------------------------------|
| Icono (opcional)           | Logo de Gilbarco provisto con la documentación (PNG, 256 × 256 px o más, hasta 10 KB). |
| Nombre                     | DataWallet                                                                             |
| Descripción (opcional)     | Consulta de solo lectura de los datos de la estación.                                  |
| Conexión                   | URL del servidor: la URL del servidor MCP                                              |
| Autenticación              | OAuth                                                                                  |
| Ajustes avanzados de OAuth | No modificar                                                                           |

<img src="images/man04-05-formulario-servidor-mcp.png" alt="Formulario Añadir servidor MCP personalizado." width="401">

**Figura 3.** *Formulario Añadir servidor MCP personalizado (captura de
laboratorio).*

> [!NOTE]
> Las capturas corresponden al entorno de laboratorio, con la URL
> lab.dataoil.com.ar:443. En la estación se usa la URL sin
> puerto.

4.  Leer la advertencia, marcar **Lo entiendo y quiero continuar** y
    presionar **Crear como complemento**.

<img src="images/man04-06-confirmacion-y-creacion-del-complemento.png" alt="Confirmación y creación del complemento." width="430">

**Figura 4.** *Confirmación y creación del complemento.*

## 4. Autorizar el acceso en DataWallet

1.  En la ventana que aparece, presionar **Continuar a DataWallet**.

<img src="images/man04-07-continuar-a-datawallet.png" alt="Continuar a DataWallet." width="280">

**Figura 5.** *Continuar a DataWallet.*

2.  En la pantalla de inicio de sesión de DataWallet, ingresar el
    **usuario** y la **contraseña** de la web de DataWallet y presionar
    **Ingresar**.

<img src="images/man04-08-inicio-de-sesion-de-datawallet-para-auto.png" alt="Inicio de sesión de DataWallet para autorizar la herramienta de IA." width="330">

**Figura 6.** *Inicio de sesión de DataWallet para autorizar la
herramienta de IA.*

3.  Revisar la pantalla de autorización:

| **Sección**    | **Contenido**                                                                                                                                                                                |
|----------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Va a poder ver | Datos a los que tendrá acceso ChatGPT. Desmarcar los que no se quieran compartir.                                                                                                            |
| No va a poder  | Recordatorio de que el acceso es de solo lectura.                                                                                                                                            |
| Hasta cuándo   | Fecha de vencimiento del acceso. Se propone una fecha a 90 días y puede modificarse dentro del máximo configurado en la estación. Después de esa fecha, ChatGPT debe volver a pedir permiso. |

4.  Presionar **Aceptar**. El navegador vuelve a ChatGPT y muestra la
    ficha del complemento.

<img src="images/man04-09-pantalla-de-autorizacion-de-datawallet-p.png" alt="Pantalla de autorización de DataWallet (parte superior)." width="300">

**Figura 7.** *Pantalla de autorización de DataWallet (parte superior).*

<img src="images/man04-10-pantalla-de-autorizacion-de-datawallet-p.png" alt="Pantalla de autorización de DataWallet (parte inferior)." width="300">

**Figura 8.** *Pantalla de autorización de DataWallet (parte inferior).*

<img src="images/man04-11-ficha-del-complemento.png" alt="Ficha del complemento creado." width="490">

**Figura 9.** *Ficha del complemento creado.*

## 5. Uso

En una conversación, escribir **@**, seleccionar el complemento
DataWallet y luego escribir la consulta. Ejemplos:

- @DataWallet ¿quiénes vendieron más en agosto?

- @DataWallet ¿cuánto vendí en julio, en litros, por producto?

<img src="images/man04-12-seleccion-con-arroba.png" alt="Selección del complemento con @." width="548">

**Figura 10.** *Selección del complemento con @.*

<img src="images/man04-13-consulta-y-respuesta-de-chatgpt-con-dato.png" alt="Consulta y respuesta de ChatGPT con datos de DataWallet." width="470">

**Figura 11.** *Consulta y respuesta de ChatGPT con datos de
DataWallet.*

## 6. Administración de la conexión en DataWallet

La conexión aparece en **Configuración → Conexiones IA** con la marca
**OAuth · chatgpt.com** y el nombre "ChatGPT · \<usuario\> · \<fecha\>".
El listado muestra plataforma, estado, permisos, consultas del día,
último uso y vencimiento.

<img src="images/man04-14-conexion-oauth-de-chatgpt-en-el-listado.png" alt="Conexión OAuth de ChatGPT en el listado de Conexiones IA." width="470">

**Figura 12.** *Conexión OAuth de ChatGPT en el listado de Conexiones
IA.*

- Para cortar el acceso, revocar la conexión. El corte rige desde la
  consulta siguiente.

- Al vencer la conexión, ChatGPT solicita volver a autenticarse y se
  repite la sección 4.

- Cada consulta queda registrada en **Actividad IA**.

## 7. Resolución de problemas

| **Síntoma**                                                          | **Causa probable y solución**                                                                                                                   |
|----------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|
| No aparece la opción Añadir servidor MCP personalizado               | El plan no lo admite, el administrador del espacio de trabajo no habilitó "Crear complementos con MCP", o se intenta desde la aplicación móvil. |
| ChatGPT no puede conectarse al servidor                              | URL incorrecta: debe terminar en /mcp. Si la URL es correcta, OAuth puede no estar activo en la estación: contactar a DataOil.                  |
| "Usuario y/o contraseña inválidos" con un usuario que entra a la web | El usuario no está asignado a la estación configurada para OAuth. Solicitar la asignación al administrador.                                     |
| "No tiene permiso para autorizar"                                    | El grupo del usuario no tiene el permiso de Conexiones IA.                                                                                      |
| El inicio de sesión se repite sin avanzar                            | El navegador bloquea cookies del sitio. Permitir cookies para el dominio de la estación y reintentar.                                           |
| Funcionaba y dejó de responder                                       | La conexión venció o fue revocada. Volver a autenticar desde Complementos.                                                                      |

Si el problema persiste, contactar a soporte de DataOil indicando el
síntoma, la hora aproximada y el usuario de DataWallet utilizado.
