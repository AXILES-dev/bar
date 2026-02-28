local ESX = exports['es_extended']:getSharedObject()

local djCache = {} -- [barKey] state

local function Notify(title, msg, ntype)
    lib.notify({ title = title, description = msg, type = ntype or 'inform' })
end

-- ===== Boss Menu (IMPORTANT: local client event, pas server) =====
local function OpenBossMenu(barKey)
    local bar = Config.Bars[barKey]
    if not bar then return end

    if not Config.BossMenu.enabled then
        Notify(bar.label, "Boss menu désactivé dans la config.", "error")
        return
    end

    if not Config.BossMenu.useEsxSociety then
        Notify(bar.label, "Boss menu: esx_society désactivé dans la config.", "error")
        return
    end

    if GetResourceState('esx_society') ~= 'started' then
        Notify(bar.label, "esx_society n'est pas démarré.", "error")
        return
    end

    local pdata = ESX.GetPlayerData()
    if not pdata or not pdata.job or pdata.job.name ~= bar.job then
        Notify(bar.label, "Tu ne travailles pas ici.", "error")
        return
    end

    local required = (Config.BossMenu.requiredGradeName or 'boss')
    if pdata.job.grade_name ~= required then
        Notify(bar.label, "Accès boss refusé.", "error")
        return
    end

    -- ✅ C’EST ÇA QUI ÉVITE LE “not safe for net”
    TriggerEvent('esx_society:openBossMenu', bar.job, function(data, menu) end, { wash = false })
end

-- ===== DJ / xSound =====
local function HasXSound()
    return Config.DJ.enabled and Config.DJ.useXSound and GetResourceState('xsound') == 'started'
end

local function GetSoundId(barKey)
    return ('bar_dj_%s'):format(barKey)
end

local function ApplyDJ(barKey)
    local bar = Config.Bars[barKey]
    if not bar or not bar.dj then return end

    local state = djCache[barKey] or {}
    local soundId = GetSoundId(barKey)

    if not HasXSound() then return end

    if state.playing and state.url and state.url ~= '' then
        exports.xsound:PlayUrlPos(soundId, state.url, state.volume or Config.DJ.defaultVolume, bar.dj.soundCoords)
        exports.xsound:Distance(soundId, Config.DJ.distance or 25.0)

        if state.paused then
            exports.xsound:Pause(soundId)
        else
            exports.xsound:Resume(soundId)
        end
    else
        exports.xsound:Destroy(soundId)
    end
end

RegisterNetEvent('ox_bar:djSync', function(barKey, state)
    djCache[barKey] = state or {}
    ApplyDJ(barKey)
end)

CreateThread(function()
    Wait(1500)
    for barKey, _ in pairs(Config.Bars) do
        lib.callback('ox_bar:getDJState', false, function(state)
            djCache[barKey] = state or {}
            ApplyDJ(barKey)
        end, barKey)
    end
end)

-- ===== DJ Menu =====
local function OpenDJMenu(barKey)
    local bar = Config.Bars[barKey]
    if not bar or not bar.dj then return end

    if not HasXSound() then
        Notify(bar.label, "xSound n'est pas démarré (obligatoire pour le DJ).", "error")
        return
    end

    local st = djCache[barKey] or {}
    local volumePct = math.floor(((st.volume or Config.DJ.defaultVolume) * 100) + 0.5)
    local playingTxt = st.playing and (st.paused and "En pause ⏸️" or "En lecture ▶️") or "Arrêté ⛔"

    local options = {
        { title = "Statut", description = playingTxt, icon = 'music' },

        {
            title = "Jouer une URL YouTube",
            description = "Colle une URL (YouTube / stream)",
            icon = "link",
            onSelect = function()
                local input = lib.inputDialog(bar.label .. " - DJ", {
                    { type = 'input', label = 'URL', placeholder = 'https://www.youtube.com/watch?v=...' }
                })
                if not input or not input[1] or input[1] == '' then return end
                TriggerServerEvent('ox_bar:djPlayUrl', barKey, input[1])
            end
        },

        {
            title = "Pause / Reprendre",
            description = "Mettre en pause ou reprendre",
            icon = "pause",
            onSelect = function()
                TriggerServerEvent('ox_bar:djTogglePause', barKey)
            end
        },

        {
            title = "Stop",
            description = "Couper la musique",
            icon = "stop",
            onSelect = function()
                TriggerServerEvent('ox_bar:djStop', barKey)
            end
        },

        {
            title = ("Volume (%s%%)"):format(volumePct),
            description = "0 à 100",
            icon = "volume-high",
            onSelect = function()
                local input = lib.inputDialog(bar.label .. " - Volume", {
                    { type = 'number', label = 'Volume (0-100)', default = volumePct, min = 0, max = 100 }
                })
                if not input or input[1] == nil then return end
                local vol = (tonumber(input[1]) or volumePct) / 100.0
                TriggerServerEvent('ox_bar:djSetVolume', barKey, vol)
            end
        },
    }

    -- Playlists
    if bar.dj.playlists and #bar.dj.playlists > 0 then
        options[#options+1] = { title = "Playlists", icon = "list", menu = ('dj_playlists_%s'):format(barKey) }

        local plOptions = {}
        for i, pl in ipairs(bar.dj.playlists) do
            plOptions[#plOptions+1] = {
                title = pl.name,
                description = "Choisir un morceau",
                icon = "compact-disc",
                menu = ('dj_playlist_%s_%s'):format(barKey, i)
            }

            local trackOptions = {}
            for _, url in ipairs(pl.urls or {}) do
                trackOptions[#trackOptions+1] = {
                    title = "Jouer",
                    description = url,
                    icon = "play",
                    onSelect = function()
                        TriggerServerEvent('ox_bar:djPlayUrl', barKey, url)
                    end
                }
            end

            lib.registerContext({
                id = ('dj_playlist_%s_%s'):format(barKey, i),
                title = ("🎧 %s - %s"):format(bar.label, pl.name),
                menu = ('dj_playlists_%s'):format(barKey),
                options = trackOptions
            })
        end

        lib.registerContext({
            id = ('dj_playlists_%s'):format(barKey),
            title = ("🎛️ %s - Playlists"):format(bar.label),
            menu = ('dj_%s'):format(barKey),
            options = plOptions
        })
    end

    lib.registerContext({
        id = ('dj_%s'):format(barKey),
        title = ("🎛️ DJ - %s"):format(bar.label),
        options = options
    })

    lib.showContext(('dj_%s'):format(barKey))
end

-- ===== ox_target points =====
local function AddTargets()
    for barKey, bar in pairs(Config.Bars) do
        -- Duty
        for _, p in ipairs(bar.duty or {}) do
            exports.ox_target:addBoxZone({
                coords = p.coords,
                size = p.size or vec3(1,1,1),
                rotation = p.heading or 0.0,
                debug = false,
                options = {
                    {
                        name = ('bar_%s_duty'):format(barKey),
                        icon = 'fa-solid fa-user-clock',
                        label = ('%s - Prendre / Quitter service'):format(bar.label),
                        onSelect = function()
                            TriggerServerEvent('ox_bar:toggleDuty', barKey)
                        end,
                        canInteract = function()
                            local pdata = ESX.GetPlayerData()
                            return pdata and pdata.job and pdata.job.name == bar.job
                        end
                    }
                }
            })
        end

        -- Boss (✅ ouvre local esx_society)
        for _, p in ipairs(bar.boss or {}) do
            exports.ox_target:addBoxZone({
                coords = p.coords,
                size = p.size or vec3(1,1,1),
                rotation = p.heading or 0.0,
                debug = false,
                options = {
                    {
                        name = ('bar_%s_boss'):format(barKey),
                        icon = 'fa-solid fa-crown',
                        label = ('%s - Boss menu'):format(bar.label),
                        onSelect = function()
                            OpenBossMenu(barKey)
                        end,
                        canInteract = function()
                            local pdata = ESX.GetPlayerData()
                            return pdata and pdata.job
                                and pdata.job.name == bar.job
                                and pdata.job.grade_name == (Config.BossMenu.requiredGradeName or 'boss')
                        end
                    }
                }
            })
        end

        -- Stashes (job)
        for _, s in ipairs(bar.stashes or {}) do
            local stashName = ('bar_%s_%s'):format(barKey, s.id)
            exports.ox_target:addSphereZone({
                coords = s.coords,
                radius = 1.2,
                debug = false,
                options = {
                    {
                        name = stashName,
                        icon = 'fa-solid fa-box-open',
                        label = ('%s - %s'):format(bar.label, s.label),
                        onSelect = function()
                            exports.ox_inventory:openInventory('stash', stashName)
                        end,
                        canInteract = function()
                            local pdata = ESX.GetPlayerData()
                            return pdata and pdata.job and pdata.job.name == bar.job
                        end
                    }
                }
            })
        end

        -- Trays (public)
        for _, t in ipairs(bar.trays or {}) do
            local trayName = ('bar_%s_%s'):format(barKey, t.id)
            exports.ox_target:addSphereZone({
                coords = t.coords,
                radius = 1.2,
                debug = false,
                options = {
                    {
                        name = trayName,
                        icon = 'fa-solid fa-utensils',
                        label = ('%s - %s'):format(bar.label, t.label),
                        onSelect = function()
                            exports.ox_inventory:openInventory('stash', trayName)
                        end
                    }
                }
            })
        end

        -- DJ
        if Config.DJ.enabled and bar.dj then
            exports.ox_target:addSphereZone({
                coords = bar.dj.coords,
                radius = bar.dj.radius or 2.0,
                debug = false,
                options = {
                    {
                        name = ('bar_%s_dj'):format(barKey),
                        icon = 'fa-solid fa-headphones',
                        label = ('%s - DJ Booth'):format(bar.label),
                        onSelect = function()
                            OpenDJMenu(barKey)
                        end,
                        canInteract = function()
                            local pdata = ESX.GetPlayerData()
                            return pdata and pdata.job and pdata.job.name == bar.job
                        end
                    }
                }
            })
        end
    end
end

CreateThread(function()
    while not ESX.IsPlayerLoaded() do Wait(200) end
    AddTargets()
end)
