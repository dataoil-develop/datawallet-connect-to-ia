---
name: control-stock
description: Revisa el stock de combustible de DataWallet al último cierre (existencia por tanque, movimientos y conciliación). Usala cuando pregunten cuánto hay, si falta o sobra, o cómo se movió el stock.
---

# Control de stock (al cierre de turno)

**Qué hay y qué no hay.** El stock de DataWallet sale del **último cierre de
turno**, no de una medición en tiempo real: cada respuesta trae `medido_en`
con la fecha y la antigüedad en horas. Decilo siempre: "según el cierre de
hoy a las 14:00". No hay alertas automáticas ni series de telemedición en esta
versión: no las prometas.

## Procedimiento

1. `describe_dataset` con `stock` la primera vez.
2. **Existencia**: `stock_actual`. Por tanque y producto, con su capacidad y
   la antigüedad de la medición. Si la antigüedad es de más de un día, avisá
   que puede no reflejar lo actual.
3. **Movimientos en un período**: `stock_movimientos` devuelve los
   movimientos registrados de **recepción** (descargas) y **baja**. Las
   salidas por venta no están ahí: están en la conciliación.
4. **Conciliación**: `stock_conciliacion` compara, por tanque y turno, lo
   vendido por los surtidores (`ventas_surtidor`) contra lo que bajó el tanque
   según la telemedición (`salidas_telemedicion`). `diferencia` y
   `variacion_x_mil` los calcula el controlador: citalos, no los recalcules.

## Cómo leer la conciliación

- Una diferencia chica y de signo variable día a día: normal (temperatura,
  redondeo de mediciones).
- Una diferencia que se acumula siempre en el mismo sentido: para mirar
  (posible pérdida, calibración, descargas mal registradas). Decí cuánto y
  desde cuándo.
- Los umbrales de los tanques (`extra.umbrales` en `stock_actual`) vienen
  **sin comparar**: su unidad no está confirmada. No digas "está por debajo
  del mínimo" a partir de ellos.

## Mundo contable

El stock es contable (`_calidad.origen = "contable"`). Las ventas de
`ventas_*` son analíticas. Si no cierran exacto, es de diseño: no lo presentes
como faltante sin mirar `auditoria_resumen`.
