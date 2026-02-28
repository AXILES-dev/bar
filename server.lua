local ESX = exports['es_extended']:getSharedObject()

local businessDuty = {}      -- [src] = true/false
local djState = {}           -- [barKey] = { playing, url, volume, paused }

local function RegisterBarStashes()
    for barKey, bar in pairs(Config.Bars) do
        -- Stashes (job)
        for _, s in ipairs(bar.stashes or {}) do
            local stashName = ('bar_%s_%s'):format(barKey, s.id)

            local groups = nil
            if s.groups then
                groups = { [bar.job] = 0 }
            end

            exports.ox_inventory:RegisterStash(
                stashName,
                ('%s - %s'):format(bar.label, s.label),
                s.slots or 50,
                s.weight or 200000,
                false,
                groups
            )
        end

        -- Trays (public)
        for _, t in ipairs(bar.trays or {}) do
            local trayName = ('bar_%s_%s'):format(barKey, t.id)

            exports.ox_inventory:RegisterStash(
                trayName,
                ('%s - %s'):format(bar.label, t.label),
                t.slots or 10,
                t.weight or 25000,
                false,
                nil
            )
        end
    end
end

CreateThread(function()
    Wait(1500)
    RegisterBarStashes()

    -- Load DJ persistence
    if Config.DJ.enabled and Config.DJ.persist then
        for barKey, _ in pairs(Config.Bars) do
            local key = ('ox_bar:dj:%s'):format(barKey)
            local raw = GetResourceKvpString(key)

            if raw then
                local ok, data = pcall(json.decode, raw)
                if ok and data then
                    djState[barKey] = data
                end
            end
        end
    end
end)

local function SaveDJ(barKey)
    if not (Config.DJ.enabled and Config.DJ.persist) then return end
    local key = ('ox_bar:dj:%s'):format(barKey)
    SetResourceKvp(key, json.encode(djState[barKey] or {}))
end

-- ===== Duty =====
lib.callback.register('ox_bar:getDuty', function(source)
    return businessDuty[source] == true
end)

RegisterNetEvent('ox_bar:toggleDuty', function(barKey)
    local src = source
    local bar = Config.Bars[barKey]
    if not bar then return end

    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer or not xPlayer.job or xPlayer.job.name ~= bar.job then
        TriggerClientEvent('ox_lib:notify', src, { title = bar.label, description = "Tu ne travailles pas ici.", type = 'error' })
        return
    end

    businessDuty[src] = not businessDuty[src]

    TriggerClientEvent('ox_lib:notify', src, {
        title = bar.label,
        description = businessDuty[src] and "Tu es en service ✅" or "Tu es hors service ⛔",
        type = businessDuty[src] and 'success' or 'error'
    })
end)

AddEventHandler('playerDropped', function()
    businessDuty[source] = nil
end)

-- ===== DJ =====
lib.callback.register('ox_bar:getDJState', function(source, barKey)
    return djState[barKey] or { playing = false, volume = Config.DJ.defaultVolume, paused = false }
end)

local function BroadcastDJ(barKey)
    TriggerClientEvent('ox_bar:djSync', -1, barKey, djState[barKey] or {})
end

local function IsBarEmployee(src, bar)
    local xPlayer = ESX.GetPlayerFromId(src)
    return xPlayer and xPlayer.job and xPlayer.job.name == bar.job
end

RegisterNetEvent('ox_bar:djPlayUrl', function(barKey, url)
    local src = source
    local bar = Config.Bars[barKey]
    if not bar then return end

    if not IsBarEmployee(src, bar) then
        TriggerClientEvent('ox_lib:notify', src, { title = bar.label, description = "Tu ne travailles pas ici.", type = 'error' })
        return
    end

    djState[barKey] = djState[barKey] or {}
    djState[barKey].playing = true
    djState[barKey].paused = false
    djState[barKey].url = url
    djState[barKey].volume = djState[barKey].volume or Config.DJ.defaultVolume

    SaveDJ(barKey)
    BroadcastDJ(barKey)
end)

RegisterNetEvent('ox_bar:djTogglePause', function(barKey)
    local src = source
    local bar = Config.Bars[barKey]
    if not bar then return end
    if not IsBarEmployee(src, bar) then return end

    djState[barKey] = djState[barKey] or {}
    djState[barKey].paused = not djState[barKey].paused

    SaveDJ(barKey)
    BroadcastDJ(barKey)
end)

RegisterNetEvent('ox_bar:djStop', function(barKey)
    local src = source
    local bar = Config.Bars[barKey]
    if not bar then return end
    if not IsBarEmployee(src, bar) then return end

    local vol = (djState[barKey] and djState[barKey].volume) or Config.DJ.defaultVolume
    djState[barKey] = { playing = false, paused = false, volume = vol }

    SaveDJ(barKey)
    BroadcastDJ(barKey)
end)

RegisterNetEvent('ox_bar:djSetVolume', function(barKey, volume)
    local src = source
    local bar = Config.Bars[barKey]
    if not bar then return end
    if not IsBarEmployee(src, bar) then return end

    volume = tonumber(volume) or Config.DJ.defaultVolume
    if volume < 0.0 then volume = 0.0 end
    if volume > (Config.DJ.maxVolume or 1.0) then volume = Config.DJ.maxVolume or 1.0 end

    djState[barKey] = djState[barKey] or {}
    djState[barKey].volume = volume

    SaveDJ(barKey)
    BroadcastDJ(barKey)
end)
