fx_version 'cerulean'
game 'gta5'

name 'cortex-newspaper'
author 'GSDMODS/CORTEX'
description 'Take, read, throw and share the Los Santos Meteor'
version '1.0.0'

shared_scripts {
    'config.lua',
    'shared/locales.lua',
    'locales/*.lua',
}

client_scripts {
    'client/integrations.lua',
    'client/props.lua',
    'client/nui.lua',
    'client/main.lua',
    'client/stands.lua',
}

server_scripts {
    'server/stories.lua',
    'server/edition.lua',
    'server/store.lua',
    'server/text.lua',
    'server/main.lua',
}

ui_page 'web/dist/index.html'

files {
    'web/dist/index.html',
    'web/dist/assets/*',
}

escrow_ignore {
    'config.lua',
    'locales/*.lua',
    'server/stories.lua',
}
