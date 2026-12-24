<img src="images/logo-gilbarco.png" alt="gilbarco.png" width="230">
<img src="images/logo-datawallet.png" alt="datawallet.png" width="210">

**MANUAL DE CONEXIÓN · USUARIO DE LA ESTACIÓN**

# Conexión de Claude web con DataWallet V2 mediante OAuth

Alta del conector personalizado en claude.ai, autorización con el
usuario de DataWallet, uso y administración de la conexión

|                   |                                                     |
|-------------------|-----------------------------------------------------|
| **Código**        | DW2-CTIA-MAN-03                                     |
| **Versión**       | 1.0                                                 |
| **Fecha**         | 16/12/2026                                          |
| **Estado**        | Borrador para revisión                              |
| **Producto**      | DataWallet V2 — módulo Connect to IA                |
| **Destinatarios** | Administradores de la estación y usuarios de Claude |
| **Clasificación** | Uso del cliente                                     |
| **Elaboró**       | DataOil SRL — Ingeniería y Proyectos                |
| **Aprobó**        | Develop Level 3                                     |

*Documento controlado. Las copias impresas no se actualizan: verificar
la versión vigente antes de usar.*

## Historial de revisiones

| **Versión** | **Fecha**  | **Descripción del cambio**                                                                                                                                                                       | **Responsable** |
|-------------|------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------|
| 0.1         | —          | Versión orientativa inicial.                                                                                                                                                                     | DataOil SRL     |
| 1.0         | 16/12/2026 | Primera versión formal. Se agregan objetivo, requisitos de plan y de usuario, formato exacto de la URL del servidor, administración y resolución de problemas; se corrigen errores de redacción. | DataOil SRL     |

## Contenido

- [1. Objetivo y alcance](#1-objetivo-y-alcance)
- [2. Requisitos](#2-requisitos)
- [3. Agregar el conector](#3-agregar-el-conector)
- [4. Autorizar el acceso en DataWallet](#4-autorizar-el-acceso-en-datawallet)
- [5. Verificar el conector](#5-verificar-el-conector)
- [6. Uso](#6-uso)
- [7. Administración de la conexión en DataWallet](#7-administración-de-la-conexión-en-datawallet)
- [8. Resolución de problemas](#8-resolución-de-problemas)

## 1. Objetivo y alcance

Este manual explica cómo conectar Claude (claude.ai) con DataWallet V2
mediante OAuth para consultar en lenguaje natural los datos de la
estación. Con OAuth no se maneja ningún token: el usuario inicia sesión
con su usuario de DataWallet, elige hasta cuándo autoriza el acceso y
acepta.

> [!NOTE]
> El acceso es de solo lectura: Claude no puede modificar datos,
> autorizar cargas, cambiar precios ni cerrar turnos.

## 2. Requisitos

- Estación publicada por DataOil (Camino A o C) con OAuth activado.

- **URL del servidor MCP**, con el formato
  https://\<cliente\>.ia.dataoil.com.ar/mcp. Se obtiene en DataWallet,
  en **Configuración → Conexiones IA**, o la informa DataOil. Claude
  solo acepta el puerto HTTPS estándar 443.

- Usuario de DataWallet asignado a la estación configurada para OAuth,
  cuyo grupo tenga el permiso de **Configuración → Conexiones IA**.

- Cuenta de Claude con un plan que admita conectores personalizados.
  Según la ayuda de Anthropic (consultada el 16/12/2026), están
  disponibles en los planes Free (hasta un conector personalizado), Pro,
  Max, Team y Enterprise. El procedimiento se validó con el plan Free.

- En los planes Team y Enterprise, el conector lo agrega un propietario
  de la organización (en Enterprise, también un rol con acceso para
  administrar bibliotecas). Después, cada miembro se conecta en forma
  individual.

## 3. Agregar el conector

1.  En claude.ai, seleccionar **Plugins** en el menú lateral.

<img src="images/01-menu-plugins.png" alt="Menú lateral de Claude: Plugins." width="230">

**Figura 1.** *Menú lateral de Claude: Plugins.*

2.  Presionar **Agregar** y elegir **Agregar conector personalizado**.

<img src="images/02-agregar-conector.png" alt="Agregar → Agregar conector personalizado." width="320">

**Figura 2.** *Agregar → Agregar conector personalizado.*

3.  En **URL del servidor**, pegar la URL del servidor MCP y presionar
    **Continuar**.

<img src="images/03-url-servidor.png" alt="Ingreso de la URL del servidor." width="470">

**Figura 3.** *Ingreso de la URL del servidor.*

> [!NOTE]
> La captura corresponde al entorno de laboratorio
> (lab.dataoil.com.ar:443). En la estación se usa la URL sin puerto, por
> ejemplo https://\<cliente\>.ia.dataoil.com.ar/mcp, exactamente como
> la muestra DataWallet.

4.  Completar los datos y presionar **Agregar**:

| **Campo**                  | **Valor**                                 |
|----------------------------|-------------------------------------------|
| Nombre                     | DataWallet                                |
| Método de inicio de sesión | OAuth (Claude lo detecta automáticamente) |
| Cliente OAuth              | Cliente OAuth de Claude (CIMD)            |
| Otras opciones             | No agregar encabezados adicionales        |

<img src="images/04-datos-conector.png" alt="Datos del conector personalizado." width="470">

**Figura 4.** *Datos del conector personalizado.*

> [!IMPORTANT]
> No elegir "Registro automático (DCR)" ni "Tu propio cliente OAuth":
> DataWallet solo admite el cliente OAuth de Claude (CIMD).

## 4. Autorizar el acceso en DataWallet

1.  Tras unos segundos se abre la pantalla de inicio de sesión de
    DataWallet. Ingresar el **usuario** y la **contraseña** de la web de
    DataWallet y presionar **Ingresar**.

<img src="images/05-login.png" alt="Inicio de sesión de DataWallet para autorizar la herramienta de IA." width="330">

**Figura 5.** *Inicio de sesión de DataWallet para autorizar la
herramienta de IA.*

2.  Revisar la pantalla de autorización:

| **Sección**    | **Contenido**                                                                                                                                                                               |
|----------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Va a poder ver | Datos a los que tendrá acceso Claude. Desmarcar los que no se quieran compartir.                                                                                                            |
| No va a poder  | Recordatorio de que el acceso es de solo lectura.                                                                                                                                           |
| Hasta cuándo   | Fecha de vencimiento del acceso. Se propone una fecha a 90 días y puede modificarse dentro del máximo configurado en la estación. Después de esa fecha, Claude debe volver a pedir permiso. |

3.  Presionar **Aceptar**. El navegador vuelve a Claude.

<img src="images/06-autorizacion.png" alt="Pantalla de autorización de DataWallet." width="325">

**Figura 6.** *Pantalla de autorización de DataWallet.*

## 5. Verificar el conector

En **Plugins**, bajo **Tus plugins**, aparece el conector DataWallet.

<img src="images/07-conector-en-plugins.png" alt="Conector DataWallet en Tus plugins." width="360">

**Figura 7.** *Conector DataWallet en Tus plugins.*

Al seleccionarlo se muestran dos solapas: **Resumen**, con la URL del
conector y las herramientas disponibles (todas de solo lectura), y
**Permisos**, donde se define qué herramientas puede usar Claude. Cada
herramienta da acceso a un tipo de dato distinto.

<img src="images/08-resumen-conector.png" alt="Resumen del conector DataWallet." width="560">

**Figura 8.** *Resumen del conector DataWallet.*

## 6. Uso

En una conversación nueva, mencionar DataWallet en la consulta.
Ejemplos:

- En DataWallet decime cuánto vendí en julio, en litros, por producto.

- En DataWallet decime quién vendió más en junio, por cantidad de
  despachos y por importe.

<img src="images/09-consulta.png" alt="Consulta a DataWallet desde Claude." width="560">

**Figura 9.** *Consulta a DataWallet desde Claude.*

Si Claude no utiliza el conector, verificar que esté habilitado en el
menú de herramientas de la conversación.

## 7. Administración de la conexión en DataWallet

La conexión aparece en **Configuración → Conexiones IA** con la marca
**OAuth · claude.ai** y el nombre "Claude · \<usuario\> · \<fecha\>". El
listado muestra plataforma, estado, permisos, consultas del día, último
uso y vencimiento.

<img src="images/10-conexiones-ia.png" alt="Conexión OAuth de Claude en el listado de Conexiones IA." width="560">

**Figura 10.** *Conexión OAuth de Claude en el listado de Conexiones
IA.*

- Para cortar el acceso, revocar la conexión. El corte rige desde la
  consulta siguiente.

- Al vencer la conexión, Claude solicita volver a conectar y se repite
  la sección 4.

- Cada consulta queda registrada en **Actividad IA**.

## 8. Resolución de problemas

| **Síntoma**                                                          | **Causa probable y solución**                                                                                                                                      |
|----------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Claude no puede conectarse al servidor                               | URL incorrecta: debe terminar en /mcp y no indicar otro puerto que el 443. Si la URL es correcta, OAuth puede no estar activo en la estación: contactar a DataOil. |
| "Usuario y/o contraseña inválidos" con un usuario que entra a la web | El usuario no está asignado a la estación configurada para OAuth. Solicitar la asignación al administrador.                                                        |
| "No tiene permiso para autorizar"                                    | El grupo del usuario no tiene el permiso de Conexiones IA.                                                                                                         |
| El inicio de sesión se repite sin avanzar                            | El navegador bloquea cookies del sitio. Permitir cookies para el dominio de la estación y reintentar.                                                              |
| Funcionaba y dejó de responder                                       | La conexión venció o fue revocada. Volver a conectar desde Plugins.                                                                                                |
| No se puede agregar el conector (plan Free)                          | El plan Free admite un solo conector personalizado.                                                                                                                |
| No aparece la opción de agregar conectores (Team o Enterprise)       | Solo los propietarios de la organización pueden agregarlo.                                                                                                         |

Si el problema persiste, contactar a soporte de DataOil indicando el
síntoma, la hora aproximada y el usuario de DataWallet utilizado.
