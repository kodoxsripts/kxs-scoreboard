fx_version 'cerulean'
game 'gta5'

name 'kxs-scoreboard'
description 'Dark navy themed multi-framework scoreboard with job counters and server branding'
author 'KodoXScripts'
version '1.0.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/sh_config.lua',
    'shared/sh_framework.lua',
}

client_scripts {
    'client/cl_main.lua',
}

server_scripts {
    'server/sv_main.lua',
}

files {
    'html/index.html',
    'html/css/style.css',
    'html/js/script.js',
    'html/img/*.png',
    'html/img/*.jpg',
    'html/img/*.webp',
}

ui_page 'html/index.html'
