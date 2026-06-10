# jx-cargar

Sistema ligero para cargar jugadores en FiveM. Recurso hecho para funcionar sin interfaz, sin NUI y sin menús.

## Características

- 3 tipos de cargar:
  - `/cargar`
  - `/cargar2`
  - `/cargar3`
- Sin interfaz visual.
- Sin HTML, CSS ni JS.
- Sin dependencia obligatoria de ESX/QBCore.
- Aceptar/rechazar petición con teclas.
- Validación server-side de distancia.
- Cooldown anti-spam.
- Limpieza automática al desconectarse.
- Cancelación configurable por muerte, ragdoll o vehículo.
- Locales en español e inglés.
- Configuración clara y comentada.

## Instalación

1. Mete la carpeta `jx-cargar` en tu carpeta `resources`.
2. Añade esto en tu `server.cfg`:

```cfg
ensure jx-cargar
```

3. Reinicia el servidor o ejecuta:

```cfg
refresh
ensure jx-cargar
```

## Uso

### Comandos principales

```txt
/cargar
/cargar2
/cargar3
```

Cada comando envía una solicitud al jugador más cercano.

Si ya estás cargando o siendo cargado, usar cualquiera de los comandos intentará soltar la acción.

### Aceptar o rechazar

Por defecto:

```txt
Y = aceptar
L = rechazar
```

También existen comandos manuales:

```txt
/aceptarcargar
/rechazarcargar
```

Las teclas se pueden cambiar desde los ajustes de FiveM en Key Bindings.

## Configuración

Todo está en `config.lua`.

### Idioma

```lua
Config.Locale = 'es'
```

Idiomas incluidos:

```txt
es
en
```

### Notificaciones

```lua
Config.Notify = 'chat'
```

Opciones incluidas:

```txt
chat   = sin dependencias
ox     = ox_lib
esx    = ESX.ShowNotification
qb     = QBCore.Functions.Notify
custom = editable en client/main.lua
```

Por defecto está en `chat` para que el script sea lo más ligero posible.

### Ajustes importantes

```lua
Config.Settings = {
    MaxDistance = 3.0,
    RequestTimeoutSeconds = 10,
    CooldownSeconds = 3,
    BlockInVehicle = true,
    StopOnDeath = true,
    StopOnRagdoll = true,
    KeepAnimationsAlive = true,
    AnimationCheckMs = 1000,
    Debug = false
}
```

Recomendado dejar `Debug = false` en producción.

## Locales

Los textos están separados en:

```txt
locales/es.lua
locales/en.lua
```

Puedes editar mensajes sin tocar la lógica del script.

## Estructura

```txt
jx-cargar/
├── client/
│   └── main.lua
├── server/
│   └── main.lua
├── locales/
│   ├── es.lua
│   └── en.lua
├── config.lua
├── fxmanifest.lua
└── README.md
```

## Seguridad

El recurso valida en servidor:

- Que el jugador objetivo exista.
- Que no sea el mismo jugador.
- Que el tipo de cargar sea válido.
- Que ambos jugadores no estén ocupados.
- Que estén dentro de la distancia máxima configurada.
- Que haya cooldown antes de mandar otra solicitud.

## Rendimiento

El script está pensado para consumir muy poco:

- No usa NUI.
- No usa interfaz.
- No hay bucles pesados.
- El loop principal duerme cuando no hay carry activo.
- Las animaciones solo se revisan mientras alguien está cargando o siendo cargado.

## Créditos

Desarrollado para JX Store / Jorxye Scripts.

Recurso: `jx-cargar`
