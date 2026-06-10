local active = {}
local pending = {}
local cooldowns = {}
local requestCounter = 0

local function Debug(message)
    if Config.Settings.Debug then
        print(('[jx-cargar] %s'):format(message))
    end
end

local function L(key, ...)
    local locale = Locales[Config.Locale] or Locales['en'] or {}
    local text = locale[key] or key

    if select('#', ...) > 0 then
        return text:format(...)
    end

    return text
end

local function Notify(source, key, ...)
    TriggerClientEvent('jx-cargar:client:notify', source, L(key, ...))
end

local function IsBusy(source)
    return active[source] ~= nil
end

local function IsValidCarryType(carryType)
    return type(carryType) == 'number' and Config.CarryTypes[carryType] ~= nil
end

local function IsOnCooldown(source)
    local now = os.time()
    local expires = cooldowns[source]

    if expires and expires > now then
        return true
    end

    cooldowns[source] = now + Config.Settings.CooldownSeconds
    return false
end

local function GetDistanceBetweenPlayers(source, target)
    local sourcePed = GetPlayerPed(source)
    local targetPed = GetPlayerPed(target)

    if not sourcePed or not targetPed or sourcePed == 0 or targetPed == 0 then
        return nil
    end

    local sourceCoords = GetEntityCoords(sourcePed)
    local targetCoords = GetEntityCoords(targetPed)

    if not sourceCoords or not targetCoords then
        return nil
    end

    return #(sourceCoords - targetCoords)
end

local function ClearPendingForTarget(target, notifyTarget)
    local request = pending[target]
    if not request then return end

    pending[target] = nil

    if notifyTarget then
        Notify(target, 'request_timeout')
    end
end

local function StopCarry(source, silent)
    local other = active[source]
    if not other then return false end

    active[source] = nil
    active[other] = nil

    TriggerClientEvent('jx-cargar:client:stopCarry', source)
    TriggerClientEvent('jx-cargar:client:stopCarry', other)

    if not silent then
        Notify(source, 'stopped')
        Notify(other, 'stopped_by_other')
    end

    Debug(('Stopped carry pair %s <-> %s'):format(source, other))
    return true
end

RegisterNetEvent('jx-cargar:server:requestCarry', function(target, carryType)
    local source = source
    target = tonumber(target)
    carryType = tonumber(carryType)

    if StopCarry(source, false) then return end

    if not target or target == source or not GetPlayerName(target) or not IsValidCarryType(carryType) then
        Notify(source, 'invalid_request')
        return
    end

    if IsOnCooldown(source) then
        Notify(source, 'cooldown')
        return
    end

    if IsBusy(source) then
        Notify(source, 'already_busy')
        return
    end

    if IsBusy(target) then
        Notify(source, 'target_busy')
        return
    end

    if pending[target] then
        Notify(source, 'target_busy')
        return
    end

    local distance = GetDistanceBetweenPlayers(source, target)
    if not distance or distance > Config.Settings.MaxDistance then
        Notify(source, 'too_far')
        return
    end

    requestCounter = requestCounter + 1
    local requestId = requestCounter

    pending[target] = {
        id = requestId,
        source = source,
        target = target,
        carryType = carryType,
        expiresAt = os.time() + Config.Settings.RequestTimeoutSeconds
    }

    Notify(source, 'request_sent', target)
    TriggerClientEvent('jx-cargar:client:receiveRequest', target, requestId, source, carryType)

    SetTimeout(Config.Settings.RequestTimeoutSeconds * 1000, function()
        local request = pending[target]
        if request and request.id == requestId then
            pending[target] = nil
            Notify(target, 'request_timeout')
            Notify(source, 'request_timeout')
        end
    end)
end)

RegisterNetEvent('jx-cargar:server:respondRequest', function(requestId, accepted)
    local target = source
    local request = pending[target]

    if not request or request.id ~= requestId then
        Notify(target, 'invalid_request')
        return
    end

    pending[target] = nil

    local carrier = request.source
    local carryType = request.carryType

    if not GetPlayerName(carrier) then
        Notify(target, 'invalid_request')
        return
    end

    if not accepted then
        Notify(target, 'request_declined')
        Notify(carrier, 'target_declined')
        return
    end

    if IsBusy(carrier) or IsBusy(target) then
        Notify(target, 'already_busy')
        Notify(carrier, 'target_busy')
        return
    end

    local distance = GetDistanceBetweenPlayers(carrier, target)
    if not distance or distance > Config.Settings.MaxDistance then
        Notify(target, 'too_far')
        Notify(carrier, 'too_far')
        return
    end

    active[carrier] = target
    active[target] = carrier

    TriggerClientEvent('jx-cargar:client:startCarrier', carrier, carryType, target)
    TriggerClientEvent('jx-cargar:client:startTarget', target, carryType, carrier)

    Notify(carrier, 'started_carrier')
    Notify(target, 'started_target')

    Debug(('Started carry type %s pair %s -> %s'):format(carryType, carrier, target))
end)

RegisterNetEvent('jx-cargar:server:stopCarry', function()
    StopCarry(source, false)
end)

AddEventHandler('playerDropped', function()
    local source = source

    StopCarry(source, true)
    pending[source] = nil
    cooldowns[source] = nil

    for target, request in pairs(pending) do
        if request.source == source or request.target == source then
            pending[target] = nil
        end
    end
end)
