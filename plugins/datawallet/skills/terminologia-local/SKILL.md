---
name: terminologia-local
description: Vocabulario de la estación conectada con DataWallet. Usala siempre que respondas con sus datos, para nombrar a quien despacha, surtidores, productos y pagos como los llama la estación.
---

# Terminología local de la estación

Las herramientas de DataWallet usan nombres canónicos y estables. El usuario
habla con los de su estación. Traducí siempre, en las dos direcciones.

## La persona que despacha

- En las consultas la dimensión se llama siempre `despachante`.
- Al usuario hablale con `etiqueta_local`, que te da `contexto_estacion`
  (y `datawallet://glosario`). En Argentina suele ser "playero"; en otros
  países, "atendedor", "bombero", "pistero". **No la adivines: leela.**
- Si el usuario dice "playero", "bombero" o su equivalente, es `despachante`.

## Otros términos que se confunden

| Dice el usuario | En las herramientas |
|---|---|
| surtidor, bomba, isla | `cara` (una cara tiene varias mangueras) |
| pico | `manguera` |
| nafta, gasoil, GNC, el nombre comercial | `producto` (usá el nombre que devuelve `catalogo_productos`) |
| turno, cierre | `cierre` de turno (DataWallet sólo expone cierres de turno; un día o un mes se arma con los turnos del rango) |
| livianos, pesados | `tipo_operacion` |
| precio | `ppu` (precio por unidad), siempre ponderado por volumen |

## Reglas

- No muestres códigos internos (ids, `CodProducto`) salvo que el usuario los pida.
- Cifras en el formato del país de la estación: en Argentina, coma decimal y
  punto de miles (1.234,56).
- La unidad de volumen la da `contexto_estacion`. No asumas litros.
- Con permiso anónimo, las personas son seudónimos estables ("Despachante
  u_3f2a"). No intentes deducir quién es: no hay forma y no corresponde.
