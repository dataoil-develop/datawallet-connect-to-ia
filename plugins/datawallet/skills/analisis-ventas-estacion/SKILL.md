---
name: analisis-ventas-estacion
description: Analiza ventas de combustible en DataWallet (totales, evolución, productos, horarios, surtidores). Usala cuando pregunten cuánto se vendió, qué rinde más o cómo se compara un período con otro.
---

# Análisis de ventas de la estación

## Antes de consultar

1. `contexto_estacion` si no se llamó todavía: unidad, moneda, zona horaria,
   productos, controladores y etiqueta local.
2. Si la estación tiene más de un controlador, preguntá o usá `controlador`
   en cada consulta. **Nunca sumes controladores por tu cuenta**: pueden ser
   operaciones distintas (livianos, pesados, GNC).
3. `describe_dataset` con `ventas` la primera vez.

## Qué herramienta para qué

| Pregunta | Herramienta | No uses |
|---|---|---|
| Totales de un período | `ventas_resumen`; por producto, `ventas_por_periodo` con `granularidad` mes y `agrupar_por` producto | `despachos_detalle` |
| Evolución día a día, semana o mes | `ventas_por_periodo` con `granularidad` dia/semana/mes (y `agrupar_por` para abrir por producto, cara o tipo de pago) | — |
| Patrón por hora del día | `ventas_por_periodo` con `hora` o `franja2h` (es un patrón agregado, no una serie) | — |
| El mejor / el peor producto, surtidor, tipo de pago | `ranking` (ordena de mayor a menor: para el peor, `top` alto y leé el último puesto) | varias consultas y ordenar vos |
| Este período contra otro | `comparar_periodos` | restar dos `ventas_por_periodo` |
| Uso de surtidores y horas ociosas | `utilizacion_caras`, `tiempos_muertos` | — |
| Qué pasó un día puntual | `detalle_dia` | — |
| Un despacho concreto que ya identificaste | `despachos_detalle`, con `limite` chico | para calcular totales |

## Cómo razonar

- **Precio promedio: ponderado por volumen.** `ppu_promedio` ya viene así. Un
  promedio simple de precios da un precio que nunca existió.
- **Comparar períodos es comparar composiciones.** Un mes con cinco sábados no
  es comparable directo con uno de cuatro. `comparar_periodos` ajusta por
  feriados, días especiales y días de la semana: citá `delta_ajustada_pct` y
  su banda (`banda_lo` a `banda_hi`). Si la banda incluye el 0, el cambio no
  se distingue del ruido: decilo así. Si `delta_ajustada_pct.datos_insuficientes` es true, no
  hay historia para ajustar: decilo y, si sirve, mostrá la diferencia cruda
  aclarando que no está ajustada. Por defecto `datos` trae sólo los días atípicos; para ver día por día dónde
  está la diferencia, pasá `serie: "completa"`.
- **No mezcles tipos de operación** en un promedio.
- **Si `_meta` trae una `nota`** (degradación de granularidad, truncado),
  seguila antes de concluir.
- **Si `_calidad.periodo_con_datos` no cubre lo que pediste**, decilo antes de
  dar un total: "hay datos desde el 12, no desde el 1".
- Fechas en la zona horaria de la estación; `hasta` incluye todo el día.

## Cómo responder

Primero la cifra que se pidió, con unidad y período. Después, como mucho, dos
observaciones que la expliquen (producto, día, horario). Si algo no se puede
afirmar con los datos, decilo. No agregues recomendaciones comerciales que el
usuario no pidió.
