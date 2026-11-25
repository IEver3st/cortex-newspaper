-- Optional integrations. Nothing here is required: each one falls back to
-- plain FiveM when the resource it looks for is not running.
Integrations = {}

local function started(name) return GetResourceState(name) == 'started' end

local function fullName(first, last)
    if type(first) ~= 'string' or first == '' then return nil end
    if type(last) == 'string' and last ~= '' then return first .. ' ' .. last end
    return first
end

-- The name printed under your portrait on the People page.
function Integrations.playerName()
    if started('qbx_core') then
        local ok, data = pcall(function() return exports.qbx_core:GetPlayerData() end)
        local info = ok and type(data) == 'table' and data.charinfo
        local name = type(info) == 'table' and fullName(info.firstname, info.lastname)
        if name then return name end
    end
    if started('qb-core') then
        local ok, data = pcall(function() return exports['qb-core']:GetCoreObject().Functions.GetPlayerData() end)
        local info = ok and type(data) == 'table' and data.charinfo
        local name = type(info) == 'table' and fullName(info.firstname, info.lastname)
        if name then return name end
    end
    if started('es_extended') then
        local ok, data = pcall(function() return exports.es_extended:getSharedObject().GetPlayerData() end)
        local name = ok and type(data) == 'table' and fullName(data.firstName, data.lastName)
        if name then return name end
    end
    return GetPlayerName(PlayerId())
end

-- cortex-lib draws the prompts, notices and controls legend when it runs.
function Integrations.hasLib() return started('cortex-lib') end

-- Calls a cortex-lib export. Returns false when cortex-lib is not running or
-- the call failed, otherwise true and the export's first result.
function Integrations.lib(name, ...)
    if not started('cortex-lib') then return false end
    local args = table.pack(...)
    local ok, result = pcall(function()
        local api = exports['cortex-lib']
        return api[name](api, table.unpack(args, 1, args.n))
    end)
    if not ok then
        if Config.Debug then print(('[cortex-newspaper] cortex-lib %s: %s'):format(name, tostring(result))) end
        return false
    end
    return true, result
end

-- The player's shared Cortex accent while cortex-lib runs.
function Integrations.accent()
    local ok, data = Integrations.lib('getPresentation')
    local hex = ok and type(data) == 'table' and type(data.profile) == 'table' and data.profile.accent
    return type(hex) == 'string' and hex:match('^#%x%x%x%x%x%x$') and hex or nil
end

-- Hide a Cortex HUD while the paper covers the screen.
function Integrations.hideHud(hidden)
    if not started('cortex-hud') then return end
    pcall(function()
        if hidden then exports['cortex-hud']:hideHud('cortex-newspaper')
        else exports['cortex-hud']:showHud('cortex-newspaper') end
    end)
end

-- kind: 'info' or 'error'.
function Integrations.notify(message, kind, title)
    if Integrations.lib('notify', { type = kind or 'info', title = title, description = message }) then return end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(title and ('~h~%s~h~~n~%s'):format(title, message) or message)
    EndTextCommandThefeedPostTicker(false, false)
end
