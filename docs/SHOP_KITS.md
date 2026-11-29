# Catálogo de tienda y kits

`oShopKits` ofrece `/shop [pagina|id]` y `/kits [pagina|id]` con respuestas dirigidas al jugador que ejecutó el comando. Muestra entradas y condiciones configuradas, acepta argumentos y mayúsculas ASCII, y dispone de pausa, reanudación, parada y recarga cooperativa. Cada respuesta indica que el catálogo es informativo y que compras/entregas aún no están disponibles. No registra `/buy` ni `/kit`: falta una ruta nativa verificada que entregue objetos y demuestre el resultado.

## Configuración del catálogo

Se inicia deshabilitado y exige una instancia permitida. Se lee una vez durante Init; editar y recargar publica una nueva generación del catálogo. No hay trabajadores privados, operaciones de disco desde callbacks ni llamadas UE. La configuración JSON admite únicamente estas claves; rechaza duplicados, campos desconocidos, números negativos/fraccionarios, IDs duplicados y textos UTF-8 inválidos.

```json
{
  "enabled": false,
  "allow_all_instances": false,
  "instance_allowlist": [],
  "catalog_revision": "operator-catalog-v1",
  "shop": [
    {"id": "starter", "name": "Paquete inicial", "description": "Describe el contenido que deseas ofrecer.", "price": 25}
  ],
  "kits": [
    {"id": "welcome", "name": "Bienvenida", "description": "Describe el kit que deseas ofrecer.", "max_claims": 1, "cooldown_seconds": 3600}
  ]
}
```

Las entradas del ejemplo son material de configuración, no evidencia de una entrega en ARK. `shop` y `kits` admiten hasta 64 entradas cada uno; los precios son unidades enteras no negativas hasta INT64_MAX. Un kit tiene límite cero para ilimitado y espera cero para ausencia de cooldown. IDs: 1–64 caracteres ASCII minúsculos, dígitos, guion o guion bajo, con letra inicial. Nombre: 80 bytes; descripción: 256 bytes; revisión: 128 bytes. Configuración: 32768 bytes. Se paginan tres entradas y la respuesta está acotada a 1024 bytes.
