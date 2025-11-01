fx_version 'cerulean'
game 'gta5'

name 'rv_safezone'
author 'RV SCRIPTS'
description 'SafeZone for RP: non‑police restrictions, ox_lib TextUI (with UI name), anti‑flicker, ox_inventory hook, dynamic job updates (ESX/QBCore), persistent /setsafezone, and chat suggestion.'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

lua54 'yes'
