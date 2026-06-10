fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'JX Store / Jorxye Scripts'
description 'jx-cargar - Sistema ligero de cargar jugadores sin interfaz'
version '1.0.0'

shared_scripts {
    'config.lua',
    'locales/*.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}
