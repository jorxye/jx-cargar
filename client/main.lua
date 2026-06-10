local activeCarry = nil
local pendingRequest = nil

local function L(key, ...)
    local locale = Locales[Config.Locale] or Locales['en'] or {}
    local text = locale[key] or key

    if select('#', ...) > 0 then
        return text:format(...)
    end

    return text
end

local function Notify(message)
    if Config.Notify == 'ox' and lib and lib.notify then
        lib.notify({ title = 'JX Cargar', description = message:gsub('%^%d', ''), type = 'inform' })
        return
    end

    if Config.Notify == 'esx' and ESX and ESX.ShowNotification then
        ESX.ShowNotification(message:gsub('%^%d', ''))
        return
    end

    if Config.Notify == 'qb' and QBCore and QBCore.Functions and QBCore.Functions.Notify then
        QBCore.Functions.Notify(message:gsub('%^%d', ''), 'primary')
        return
    end

    if Config.Notify == 'custom' then
        -- Añade aquí tu sistema propio de notificaciones si lo necesitas.
        -- Ejemplo: exports['qs-interface']:AddNotify(message:gsub('%^%d', ''), 'info')
        print(message:gsub('%^%d', ''))
        return
    end

    TriggerEvent('chat:addMessage', {
        args = { L('prefix'), message }
    })
end

local function Debug(message)
    if Config.Settings.Debug then
        print(('[jx-cargar] %s'):format(message))
    end
end

local function LoadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return true end

    RequestAnimDict(dict)

    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) do
        Wait(10)
        if GetGameTimer() > timeout then
            return false
        end
    end

    return true
end

local function PlayCarryAnim(data)
    if not data or not data.dict or not data.anim then return end
    if not LoadAnimDict(data.dict) then return end

    TaskPlayAnim(PlayerPedId(), data.dict, data.anim, 8.0, -8.0, -1, data.flag or 49, 0.0, false, false, false)
end

local function ClearCarryClient()
    local ped = PlayerPedId()
    DetachEntity(ped, true, false)
    ClearPedSecondaryTask(ped)
    ClearPedTasks(ped)
    activeCarry = nil
end

local function GetClosestPlayer(maxDistance)
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    local closestPlayer = nil
    local closestDistance = maxDistance or Config.Settings.MaxDistance

    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            local targetPed = GetPlayerPed(player)
            if DoesEntityExist(targetPed) then
                local distance = #(playerCoords - GetEntityCoords(targetPed))
                if distance <= closestDistance then
                    closestDistance = distance
                    closestPlayer = player
                end
            end
        end
    end

    return closestPlayer, closestDistance
end

local function CanUseCarry()
    local ped = PlayerPedId()

    if Config.Settings.BlockInVehicle and IsPedInAnyVehicle(ped, false) then
        Notify(L('in_vehicle'))
        return false
    end

    return true
end

local function RequestCarry(carryType)
    carryType = tonumber(carryType)

    if activeCarry then
        TriggerServerEvent('jx-cargar:server:stopCarry')
        return
    end

    if not CanUseCarry() then return end

    local closestPlayer = GetClosestPlayer(Config.Settings.MaxDistance)
    if not closestPlayer then
        Notify(L('no_player_nearby'))
        return
    end

    local targetServerId = GetPlayerServerId(closestPlayer)
    TriggerServerEvent('jx-cargar:server:requestCarry', targetServerId, carryType)
end

local function RespondPending(accepted)
    if not pendingRequest then
        Notify(L('invalid_request'))
        return
    end

    local requestId = pendingRequest.id
    pendingRequest = nil
    TriggerServerEvent('jx-cargar:server:respondRequest', requestId, accepted)
end

RegisterCommand(Config.Commands.Carry1, function()
    RequestCarry(1)
end, false)

RegisterCommand(Config.Commands.Carry2, function()
    RequestCarry(2)
end, false)

RegisterCommand(Config.Commands.Carry3, function()
    RequestCarry(3)
end, false)

RegisterCommand(Config.Commands.Accept, function()
    RespondPending(true)
end, false)

RegisterCommand(Config.Commands.Decline, function()
    RespondPending(false)
end, false)

RegisterCommand('+jx_cargar_accept', function()
    if pendingRequest then RespondPending(true) end
end, false)
RegisterCommand('-jx_cargar_accept', function() end, false)

RegisterCommand('+jx_cargar_decline', function()
    if pendingRequest then RespondPending(false) end
end, false)
RegisterCommand('-jx_cargar_decline', function() end, false)

RegisterKeyMapping('+jx_cargar_accept', L('accept_help'), 'keyboard', Config.Keys.Accept)
RegisterKeyMapping('+jx_cargar_decline', L('decline_help'), 'keyboard', Config.Keys.Decline)

RegisterNetEvent('jx-cargar:client:notify', function(message)
    Notify(message)
end)

RegisterNetEvent('jx-cargar:client:receiveRequest', function(requestId, sourceServerId, carryType)
    local carry = Config.CarryTypes[carryType]
    if not carry then return end

    pendingRequest = {
        id = requestId,
        source = sourceServerId,
        carryType = carryType,
        expiresAt = GetGameTimer() + (Config.Settings.RequestTimeoutSeconds * 1000)
    }

    Notify(L('request_received', sourceServerId, carry.label))

    CreateThread(function()
        local currentRequestId = requestId
        Wait(Config.Settings.RequestTimeoutSeconds * 1000)

        if pendingRequest and pendingRequest.id == currentRequestId then
            pendingRequest = nil
            Notify(L('request_timeout'))
        end
    end)
end)

RegisterNetEvent('jx-cargar:client:startCarrier', function(carryType, targetServerId)
    local carry = Config.CarryTypes[carryType]
    if not carry then return end

    activeCarry = {
        role = 'carrier',
        carryType = carryType,
        otherServerId = targetServerId
    }

    PlayCarryAnim(carry.carrier)
end)

RegisterNetEvent('jx-cargar:client:startTarget', function(carryType, carrierServerId)
    local carry = Config.CarryTypes[carryType]
    if not carry then return end

    local carrierPlayer = GetPlayerFromServerId(carrierServerId)
    if carrierPlayer == -1 then return end

    local carrierPed = GetPlayerPed(carrierPlayer)
    if not DoesEntityExist(carrierPed) then return end

    activeCarry = {
        role = 'target',
        carryType = carryType,
        otherServerId = carrierServerId
    }

    local ped = PlayerPedId()
    local attach = carry.target.attach

    AttachEntityToEntity(
        ped,
        carrierPed,
        attach.bone or 0,
        attach.x or 0.0,
        attach.y or 0.0,
        attach.z or 0.0,
        attach.rx or 0.0,
        attach.ry or 0.0,
        attach.rz or 0.0,
        false,
        false,
        false,
        false,
        2,
        false
    )

    PlayCarryAnim(carry.target)
end)

RegisterNetEvent('jx-cargar:client:stopCarry', function()
    ClearCarryClient()
end)

CreateThread(function()
    while true do
        if not activeCarry then
            Wait(750)
        else
            local ped = PlayerPedId()

            if Config.Settings.StopOnDeath and IsEntityDead(ped) then
                TriggerServerEvent('jx-cargar:server:stopCarry')
                Wait(1000)
            elseif Config.Settings.StopOnRagdoll and IsPedRagdoll(ped) then
                TriggerServerEvent('jx-cargar:server:stopCarry')
                Wait(1000)
            elseif Config.Settings.BlockInVehicle and IsPedInAnyVehicle(ped, false) then
                TriggerServerEvent('jx-cargar:server:stopCarry')
                Wait(1000)
            elseif Config.Settings.KeepAnimationsAlive then
                local carry = Config.CarryTypes[activeCarry.carryType]
                if carry then
                    local animData = activeCarry.role == 'carrier' and carry.carrier or carry.target
                    if animData and not IsEntityPlayingAnim(ped, animData.dict, animData.anim, 3) then
                        PlayCarryAnim(animData)
                    end
                end
                Wait(Config.Settings.AnimationCheckMs)
            else
                Wait(1000)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    ClearCarryClient()
end)
