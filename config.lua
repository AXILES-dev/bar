Config = {}

Config.Locale = 'fr'

-- Touche service si tu veux aussi une commande (optionnel)
Config.DutyCommand = 'duty'

-- Boss menu
Config.BossMenu = {
    enabled = true,
    -- utilise esx_society si dispo
    useEsxSociety = true,
    requiredGradeName = 'boss' -- grade_name ESX
}

-- DJ (xSound)
Config.DJ = {
    enabled = true,
    useXSound = true,
    distance = 25.0,
    defaultVolume = 0.25,
    maxVolume = 1.0,
    persist = true -- garde la musique après restart (via KVP)
}

-- Bars duplicables
Config.Bars = {
    pearl = {
        label = "Pearl",
        job = "pearl",

        -- Points / Zones
        duty = {
            { coords = vec3(-1844.6466, -1190.9033, 14.3286), size = vec3(0.8, 0.8, 1.0), heading = 0.0 },
        },

        boss = {
            { coords = vec3(-1835.0886, -1179.5171, 14.3286), size = vec3(0.8, 0.8, 1.0), heading = 0.0 },
        },

        -- Coffres (stash ox_inventory) -> multiples
        stashes = {
            {
                id = 'fridge', -- identifiant interne
                label = 'Réfrigérateur',
                coords = vec3(-1840.7078, -1182.7745, 14.3286),
                slots = 80,
                weight = 500000, -- 500kg
                groups = true, -- true = réservé au job
            },
            {
                id = 'storage',
                label = 'Stockage',
                coords = vec3(-1836.2545, -1187.3311, 14.3286),
                slots = 120,
                weight = 800000,
                groups = true,
            }
        },

        -- Plateaux (trays) -> multiples (stash accessibles à tous)
        trays = {
            {
                id = 'tray1',
                label = 'Plateau #1',
                coords = vec3(-1842.40, -1197.00, 5.31),
                slots = 15,
                weight = 25000, -- 25kg
            },
            {
                id = 'tray2',
                label = 'Plateau #2',
                coords = vec3(-1844.40, -1197.00, 5.31),
                slots = 15,
                weight = 25000,
            }
        },

        -- DJ Booth
        dj = {
            coords = vec3(206.7566, 1167.8708, 227.3888),
            radius = 2.5,
            -- position du son (souvent même coords)
            soundCoords = vec3(197.2311, 1165.3153, 227.3888),
            playlists = {
                { name = "House", urls = {
                    "https://www.youtube.com/watch?v=XXXXXXXXXXX",
                    "https://www.youtube.com/watch?v=YYYYYYYYYYY",
                }},
                { name = "Rap", urls = {
                    "https://www.youtube.com/watch?v=ZZZZZZZZZZZ",
                }},
            }
        }
    },
}
