fx_version 'cerulean'
game 'gta5'

name 'neonpulse-hud'
description 'NeonPulse HUD - Cyberpunk Neon Style HUD for QB-Core'
author 'NeonPulse'
version '1.0.0'

ui_page 'html/index.html'

shared_scripts {
    '@qb-core/shared/locale.lua',
    'config.lua',
}

client_scripts {
    'client/client.lua',
}

server_scripts {
    'server/server.lua',
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}
