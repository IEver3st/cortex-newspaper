-- Locale lookup. Each language is a file in locales/; English is the fallback
-- for any missing string. Config.Locale = 'auto' follows the ox:locale convar.
Locales = {}

local active
local function language()
    if active then return active end
    local wanted = Config.Locale or 'en'
    if wanted == 'auto' then wanted = GetConvar('ox:locale', 'en') end
    active = Locales[wanted] and wanted or 'en'
    return active
end

function L(key, ...)
    local text = (Locales[language()] or {})[key] or (Locales.en or {})[key] or key
    if select('#', ...) > 0 then return text:format(...) end
    return text
end

-- A whole table from the active language, filled in from English where the
-- translation is missing a key. Used for the strings the NUI needs.
function LTable(key)
    local base = (Locales.en or {})[key] or {}
    local lang = (Locales[language()] or {})[key] or {}
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    for k, v in pairs(lang) do out[k] = v end
    return out
end
