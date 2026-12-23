---
name: revision-cierre-turno
description: Revisa cierres de turno de DataWallet (qué tiene que cerrar, qué diferencias son normales y cuáles mirar). Usala cuando pidan revisar el último cierre, uno puntual o una serie de cierres.
---

# Revisión de cierres

Los cierres son **contables**: ven todo lo que registró el equipo de playa, sin
las exclusiones de la analítica (`_calidad.origen = "contable"`). Por eso sus
totales no se comparan con los de `ventas_*`.

## Procedimiento

1. `describe_dataset` con `cierres` la primera vez: qué trae cada cierre y en
   qué unidad.
2. Según lo que pida el usuario:
   - el último: `cierre_ultimo`;
   - uno puntual: `cierres_listar` para ubicarlo, después `cierre_detalle`;
   - una serie: `cierres_listar` con el rango; detalle sólo de los que se
     destaquen.
   - en una serie de cierres, pedí sólo los bloques que la pregunta necesita con
     `secciones` (por ejemplo `secciones: ["por_tipo_pago"]`). Sin `secciones`,
     `cierre_detalle` devuelve todos los bloques y cada cierre cuesta varias veces más.
3. **Qué tiene que cerrar dentro de un cierre**: el total por producto contra
   la suma de sus mangueras; el total por tipo de pago contra el total
   general; el volumen de los totalizadores (diferencia entre lectura final e
   inicial) contra el volumen despachado. Si el cierre trae esas partes,
   verificalas; si alguna no viene, no la supongas.
4. **Qué comparar entre cierres**: el mismo turno, del mismo día de la
   semana, en las semanas anteriores; no el turno anterior (la demanda cambia
   por hora y por día). DataWallet sólo tiene cierres de turno: si piden "el
   cierre del día" o "del mes", armalo con los turnos del rango y decilo.

## Diferencias

- Diferencias chicas por redondeo entre subtotales: normales. Reportalas sólo
  si el usuario pide exactitud.
- Totalizadores que no coinciden con lo despachado, un tipo de pago que
  aparece o desaparece, un turno sin despachos en horario de atención: para
  mirar. Decí qué y cuánto, y que se revisa en DataWallet → Cierres.
- No expliques una diferencia contable con datos analíticos, ni al revés.

## Personas

Con permiso de personas anónimo, los montos por persona van con seudónimo. Sin
ese permiso, respondé por totales y decí que el detalle por persona requiere
que el administrador lo habilite.
