Config = {}

--──────────────────────────────────────────────────────────────────────────────
-- Idioma
--──────────────────────────────────────────────────────────────────────────────
-- Idiomas incluidos: 'es', 'en'
Config.Locale = 'es'

--──────────────────────────────────────────────────────────────────────────────
-- Comandos
--──────────────────────────────────────────────────────────────────────────────
-- Cada comando inicia una variante distinta de cargar.
-- Si ya estás cargando o siendo cargado, usar cualquier comando vuelve a soltar.
Config.Commands = {
    Carry1 = 'cargar',
    Carry2 = 'cargar2',
    Carry3 = 'cargar3',

    -- Comandos internos para aceptar/rechazar petición.
    -- También tienen teclas asignadas abajo.
    Accept = 'aceptarcargar',
    Decline = 'rechazarcargar'
}

--──────────────────────────────────────────────────────────────────────────────
-- Teclas
--──────────────────────────────────────────────────────────────────────────────
-- No hay interfaz. El jugador objetivo acepta o rechaza con teclas.
-- Puede cambiarlas desde Ajustes > Key Bindings > FiveM.
Config.Keys = {
    Accept = 'Y',
    Decline = 'L'
}

--──────────────────────────────────────────────────────────────────────────────
-- Ajustes generales
--──────────────────────────────────────────────────────────────────────────────
Config.Settings = {
    -- Distancia máxima para solicitar cargar a otro jugador.
    MaxDistance = 3.0,

    -- Tiempo máximo para aceptar una petición.
    RequestTimeoutSeconds = 10,

    -- Anti-spam de peticiones por jugador.
    CooldownSeconds = 3,

    -- Bloquea el uso si el jugador está en un vehículo.
    BlockInVehicle = true,

    -- Cancela automáticamente si el jugador muere.
    StopOnDeath = true,

    -- Cancela automáticamente si entra en ragdoll.
    StopOnRagdoll = true,

    -- Mantiene/reinicia animaciones si GTA las corta.
    KeepAnimationsAlive = true,

    -- Intervalo de revisión de animaciones mientras se usa carry.
    AnimationCheckMs = 1000,

    -- Mensajes en consola para debug.
    Debug = false
}

--──────────────────────────────────────────────────────────────────────────────
-- Notificaciones
--──────────────────────────────────────────────────────────────────────────────
-- 'chat'   = sin dependencias, usa el chat de FiveM.
-- 'ox'     = ox_lib notify.
-- 'esx'    = ESX.ShowNotification.
-- 'qb'     = QBCore.Functions.Notify.
-- 'custom' = edita la función Notify() en client/main.lua.
Config.Notify = 'chat'

--──────────────────────────────────────────────────────────────────────────────
-- Variantes de cargar
--──────────────────────────────────────────────────────────────────────────────
-- Puedes ajustar animaciones/attach sin tocar el código principal.
-- Flags recomendados:
-- 33 = animación normal con upper body / control razonable.
-- 49 = upper body + repetir.
Config.CarryTypes = {
    [1] = {
        label = 'Cargar al hombro',
        carrier = {
            dict = 'missfinale_c2mcs_1',
            anim = 'fin_c2_mcs_1_camman',
            flag = 49
        },
        target = {
            dict = 'nm',
            anim = 'firemans_carry',
            flag = 33,
            attach = {
                bone = 0,
                x = 0.27, y = 0.15, z = 0.63,
                rx = 0.5, ry = 0.5, rz = 180.0
            }
        }
    },

    [2] = {
        label = 'Cargar a la espalda',
        carrier = {
            dict = 'anim@arena@celeb@flat@paired@no_props@',
            anim = 'piggyback_c_player_a',
            flag = 49
        },
        target = {
            dict = 'anim@arena@celeb@flat@paired@no_props@',
            anim = 'piggyback_c_player_b',
            flag = 33,
            attach = {
                bone = 0,
                x = 0.0, y = -0.07, z = 0.45,
                rx = 0.0, ry = 0.0, rz = 0.0
            }
        }
    },

    [3] = {
        label = 'Cargar frontal',
        carrier = {
            dict = 'anim@heists@box_carry@',
            anim = 'idle',
            flag = 49
        },
        target = {
            dict = 'amb@code_human_in_car_idles@generic@ps@base',
            anim = 'base',
            flag = 33,
            attach = {
                bone = 0,
                x = 0.0, y = 0.42, z = 0.35,
                rx = 0.0, ry = 0.0, rz = 180.0
            }
        }
    }
}
