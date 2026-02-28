fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'StralisRP'
description 'Duplicable Bar Job (ESX + ox_target + ox_inventory + DJ xSound)'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}

dependencies {
    'ox_lib',
    'ox_target',
    'ox_inventory',
    'es_extended',
    'esx_society', 
    'xsound'
}
