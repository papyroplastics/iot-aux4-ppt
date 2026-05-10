#import "@preview/touying:0.7.1": *
#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge, shapes

#set text(lang: "es")

#show: themes.metropolis.metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: "CC5326 - IoT",
  config-info(
    title: "Ayudantía 4",
    subtitle: "Descriptores y notificaciones de GATT",
    author: "Lucas Llort B.",
    date: datetime(year: 2026, month: 5, day: 8),
    institution: "Departamento de Ciencias de la Computación, Universidad de Chile",
    logo: image("images/bluetooth-logo.svg", height: 16%),
  ),
)

#themes.metropolis.title-slide()

#let code-block(lang: none, body) = rect(
  fill: rgb("#23373b").darken(40%),
  inset: 20pt,
  radius: 5%,
  text(
    fill: color.white,
    raw(lang: lang, body)
  )
)

#let command-slice(body) = box(
  //fill: rgb("#23373b").lighten(66%),
  fill: rgb("#23373b").lighten(5%),
  outset: (y: 0.2em),
  inset: (x: 0.3em),
  radius: 20%,
  text(
    fill: color.white,
    raw(body)
  )
)


== Descriptores <descriptors>

#align(center, stack(
  dir: ltr,
  spacing: 1em,
  image("images/ble-gatt-architecture.png"),
  box(
    width: 55%,
    align(left, par(justify: true, [
      Los descriptores son atributos que representan información asociada al valor de una cierta característica, se identifican con un UUID y pueden ser escritos y leídos, al igual que las características.
    ]))
  )
))

== Descriptores vs Característica

#let edge-options = (
 stroke: color.black.lighten(27%),
)

#let node-options = (
  corner-radius: 5pt,
  outset: 5pt
)

#let characteristic-node = (
  ..node-options,
  stroke: color.lime.lighten(20%) + 2pt,
  fill: color.lime.lighten(60%),
)

#let descriptor-node = (
  ..node-options,
  stroke: color.blue.lighten(50%) + 2pt,
  fill: color.blue.lighten(80%),
)

#let client-node = (
  ..node-options,
  stroke: color.yellow.lighten(50%) + 2pt,
  fill: color.yellow.lighten(80%),
)

#let server-node = (
  ..node-options,
  stroke: color.teal.lighten(50%) + 2pt,
  fill: color.teal.lighten(80%),
)

#align(center, diagram(
  spacing: (2em, 1em),
  node((0,0), [Característica (0x0001):\ Temperatura], corner-radius: 2pt),
  node((0,1), [Descriptor (0x0002):\ Unidad de medida (C° o F°)], ..descriptor-node),
  node(enclose: ((0,0), (0,1)), ..characteristic-node),

  node((0,3), [Característica (0x0003):\ Configuración de Presión Atmosférica\ (kPa o ATM)], 
    corner-radius: 2pt, ..characteristic-node),
  node((0,4), [Característica (0x0004):\ Presión Atmosférica],
    corner-radius: 2pt, ..characteristic-node),

  node((2,2), "Cliente", ..client-node),

  edge((2,2), (0,1), "-|>", corner: left,  shift: (-5mm, 0), ..edge-options,
    label: "Configura", label-side: left, label-pos: 0.2
  ),
  edge((0,0), (2,2), "-|>", corner: right, shift: (0, -5mm), ..edge-options,
    label: [Responde con C° o F° según\ el valor del descriptor 0x0002.], label-side: left, label-pos: 0.6
  ),

  edge((2,2), (0,3), "-|>", corner: right,  shift: (5mm, 0), ..edge-options,
    label: "Configura", label-side: right, label-pos: 0.2
  ),
  edge((0,4), (2,2), "-|>", corner: left, shift: (0, 5mm), ..edge-options,
    label: [Responde con kPa o ATM\ según el valor de la\ característica 0x0003.],
    label-side: right, label-pos: 0.6
  ),
))

== Descriptores Estándar


#align(center, box(width: 90%,
  table(columns: (3.5fr, 1fr),
    inset: 9pt,
    table.cell("UUID", fill: color.blue.lighten(85%)), 
    table.cell("Nombre", fill: color.blue.lighten(85%)), 
    [Characteristic Extended Properties],  "0x2900", 
    [Characteristic User Description],     "0x2901", 
    [Client Characteristic Configuration], "0x2902", 
    [Server Characteristic Configuration], "0x2903", 
    [Characteristic Presentation Format],  "0x2904", 
    [Characteristic Aggregate Format],     "0x2905", 
  )
))

== Client Characteristic Configuration Descriptor (CCCD)

Es una máscara de bits, cada bit representa una acción, mientras el bit esté activo el servidor debe realizar la acción correspondiente:

#align(center, box(width: 70%,
  table(columns: (1fr, 2fr),
    inset: 9pt,
    table.cell("Bit", fill: color.blue.lighten(85%)), 
    table.cell("Acción", fill: color.blue.lighten(85%)), 
    "0", "notificación",
    "1", "Indicación", 
  )
))

#par(justify: true, [
  El CCCD es muy importante ya que es el mecanismo que le permite a un cliente decirle al servidor que desea recibir notificaciones sobre una característica, generalmente las APIs de BLE tienen abstracciones para la funcionalidad entregada por los descriptores estándar, por lo que es muy poco común interactuar con descriptores directamente, así que no lo vamos a ver en clase, si es de su interés, pueden ver un ejemplo de uso directo de descriptores en #text(fill: blue.lighten(15%), link("https://github.com/papyroplastics/iot-aux4-descriptor", "este repositorio de git")).
])

== Notificaciones

#align(center, stack(dir: ltr, spacing: 2em,
  box(width: 40%,
    diagram(
      spacing: (2em, 1em),
      node((0,0), [Cliente], ..client-node),
      node((4,0), [Servidor], ..server-node),

      edge((0,0), (4,0), "-|>", ..edge-options,
        label: align(center, [Escribe 0b01\ en CCCD]), label-side: left, label-pos: 0.5
      ),

      node((0,4), [Cliente], ..client-node),
      node((4,4), [Servidor], ..server-node),

      edge((4,4), (0,4), "-|>", ..edge-options, shift: -3mm,
        label: [Notificaciones], label-side: right, label-pos: 0.5
      ),
      edge((4,4), (0,4), "-|>", ..edge-options),
      edge((4,4), (0,4), "-|>", ..edge-options, shift: 3mm),

    ),
  ),
  box(width: 40%, align(left,
    par(justify: true,
      "Los clientes pueden activar notificaciones para una cierta característica, esto hace que el servidor envíe el valor de esa característica regularmente, el servidor decide cuando enviar las notificaciones, puede ser en intervalos regulares, en respuesta a cierto evento o de cualquier otra forma."
    )
  ))
))

== Indicaciones

#align(center, stack(dir: ltr, spacing: 2em,
  box(width: 40%,
    diagram(
      spacing: (2em, 1em),
      node((0,0), [Cliente], ..client-node),
      node((4,0), [Servidor], ..server-node),

      edge((0,0), (4,0), "-|>", ..edge-options,
        label: align(center, [Escribe 0b10\ en CCCD]), label-side: left, label-pos: 0.5
      ),

      node((0,4), [#v(1em) Cliente #v(1em)], shape: rect, ..client-node),
      node((4,4), [#v(1em) Servidor #v(1em)], shape: rect, ..server-node),

      edge((4,4), (0,4), "-|>", ..edge-options, shift: -8mm,
        label: [Indicaciones], label-side: right, label-pos: 0.5
      ),
      edge((0,4), (4,4), "-|>", ..edge-options, shift: 5mm),

      edge((4,4), (0,4), "-|>", ..edge-options, shift: -2mm),
      edge((0,4), (4,4), "-|>", ..edge-options, shift: -1mm),

      edge((4,4), (0,4), "-|>", ..edge-options, shift: 4mm),
      edge((0,4), (4,4), "-|>", ..edge-options, shift: -7mm),

    ),
  ),
  box(width: 40%, align(left, par(justify: true,
    "Las indicaciones son como las notificaciones pero el cliente debe responder con un ACK para confirmar que el valor fue procesado por la aplicación, esto es manejado por el stack de BLE del sistema operativo, por lo que en la práctica no hay mucha diferencia entre usar notificaciones e indicaciones"
  )))
))

= Ejemplo práctico
