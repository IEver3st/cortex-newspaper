local ONESYNC = GetConvar('onesync', 'off') ~= 'off'
local CATEGORIES = { forsale = true, wanted = true, services = true, personal = true, lost = true }
local CITY_STORIES, BLOTTER_LINES, BRIEFS, LETTERS, NOTICES = 3, 5, 3, 2, 2

local function hash32(value) return (tonumber(value) or 0) & 0xFFFFFFFF end

local paperModels = {}
for _, prop in ipairs(Config.Props.held) do paperModels[hash32(joaat(prop.model))] = true end

local function log(message, ...)
    print(('[cortex-newspaper] ' .. message):format(...))
end

-- Identity --------------------------------------------------------------------

local function identifierOf(src)
    for _, kind in ipairs({ 'license2', 'license', 'fivem', 'discord' }) do
        local id = GetPlayerIdentifierByType(src, kind)
        if id and id ~= '' then return id end
    end
    return nil
end

local function isEditor(src)
    if not Config.Newsroom.enabled then return false end
    if src == 0 then return true end
    return IsPlayerAceAllowed(src, Config.Newsroom.ace)
end

local function nameOf(src)
    if src == 0 then return 'console' end
    return GetPlayerName(src) or tostring(src)
end

-- Requests ------------------------------------------------------------------

local lastCall = {}

local function allow(src, action, ms)
    local now = GetGameTimer()
    local slot = lastCall[src]
    if not slot then slot = {}; lastCall[src] = slot end
    if slot[action] and now - slot[action] < ms then return false end
    slot[action] = now
    return true
end

local function fail(code, value) return { ok = false, error = code, value = value } end

local function handle(name, interval, fn)
    RegisterNetEvent('cortex-newspaper:' .. name, function(id, payload)
        local src = source
        if math.type(id) ~= 'integer' or id < 1 or id > 0x7FFFFFFF then return end
        local result
        if not allow(src, name, interval) then
            result = fail('rate')
        else
            local ok, value = pcall(fn, src, type(payload) == 'table' and payload or {})
            if ok and type(value) == 'table' then
                result = value
            else
                log('%s from %s failed: %s', name, src, tostring(value))
                result = fail('generic')
            end
        end
        TriggerClientEvent('cortex-newspaper:reply', src, id, result)
    end)
end

-- Editions --------------------------------------------------------------------

local function publicAd(ad, viewer)
    return { id = ad.id, category = ad.category, text = ad.text, at = ad.at, mine = viewer ~= nil and ad.author == viewer }
end

local function publicPress(press)
    if not press then return nil end
    return { kicker = press.kicker, headline = press.headline, deck = press.deck, body = press.body, byline = press.byline, at = press.at }
end

local function publicLetter(letter, viewer)
    return { id = letter.id, text = letter.text, signed = letter.signed, at = letter.at, mine = viewer ~= nil and letter.author == viewer }
end

local function clock(at) return os.date('%H:%M', at) end

local function newestFirst(list)
    local out = {}
    for i = #list, 1, -1 do out[#out + 1] = list[i] end
    return out
end

local function wireStory(item)
    return {
        id = 'wire-' .. item.id, kicker = item.kicker, headline = item.headline, deck = item.deck,
        body = item.body, byline = item.byline ~= '' and item.byline or nil, wire = true,
    }
end

local function fill(primary, fallback, count)
    local out = {}
    for _, entry in ipairs(primary) do
        if #out == count then return out end
        out[#out + 1] = entry
    end
    for _, entry in ipairs(fallback or {}) do
        if #out == count then return out end
        out[#out + 1] = entry
    end
    return out
end

local function wireSections(base)
    local city, blotter, briefs, notices = {}, {}, {}, {}
    if Config.Wire.enabled then
        for _, item in ipairs(newestFirst(Store.wire())) do
            if item.kind == 'story' and item.section == 'business' then
                briefs[#briefs + 1] = { headline = item.headline, text = item.body[1], wire = true }
            elseif item.kind == 'story' then
                city[#city + 1] = wireStory(item)
            elseif item.kind == 'blotter' then
                blotter[#blotter + 1] = { zone = item.zone or '', text = item.text, time = clock(item.at), wire = true }
            elseif item.kind == 'notice' then
                notices[#notices + 1] = { kind = item.notice, name = item.name, text = item.text or '', reward = item.reward or '', at = item.at }
            end
        end
    end
    local lines = fill(blotter, base.blotter, BLOTTER_LINES)
    table.sort(lines, function(a, b) return a.time < b.time end)
    return {
        city = fill(city, base.city, CITY_STORIES),
        blotter = lines,
        briefs = fill(briefs, base.briefs, BRIEFS),
        notices = fill(notices, nil, NOTICES),
    }
end

local function letterSections(base, viewer, editor)
    local printed, pending = {}, {}
    if Config.Letters.enabled then
        for _, letter in ipairs(newestFirst(Store.letters())) do
            if letter.printedAt then
                printed[#printed + 1] = publicLetter(letter, viewer)
            elseif editor then
                pending[#pending + 1] = publicLetter(letter, viewer)
            end
        end
    end
    table.sort(printed, function(a, b) return a.id > b.id end)
    return fill(printed, base.letters, LETTERS), pending
end

local function editionFor(src, fresh)
    local now = os.time()
    Store.prune(now)
    local base, date = Edition.current(now)
    local viewer = identifierOf(src)
    local editor = isEditor(src)
    local copy = {}
    for k, v in pairs(base) do copy[k] = v end
    local ads = {}
    for i, ad in ipairs(Store.ads()) do ads[i] = publicAd(ad, viewer) end
    copy.classifieds = ads
    copy.stopPress = publicPress(Store.press(date.key))
    for k, v in pairs(wireSections(base)) do copy[k] = v end
    copy.letters, copy.pendingLetters = letterSections(base, viewer, editor)
    if Config.Paper.circulation ~= false then
        copy.circulation = Store.circulation(date.key, fresh and viewer or nil)
    end
    copy.revision = Store.revision()
    copy.printedAt = os.date('%H:%M', now)
    copy.perms = {
        edit = editor,
        ads = Config.Classifieds.enabled == true,
        letters = Config.Letters.enabled == true,
    }
    copy.limits = {
        adLength = tonumber(Config.Classifieds.maxLength) or 140,
        adHours = tonumber(Config.Classifieds.lifetimeHours) or 48,
        letterLength = tonumber(Config.Letters.maxLength) or 280,
    }
    return copy
end

-- Players holding a paper the server handed them (from a stand or off the
-- ground). Only they can register a throw.
local inHand = {}

handle('edition', 1000, function(src, p)
    inHand[src] = true
    return { ok = true, data = editionFor(src, p.fresh == true) }
end)

-- Classifieds ---------------------------------------------------------------

handle('placeAd', 2000, function(src, p)
    if not Config.Classifieds.enabled then return fail('disabled') end
    if not CATEGORIES[p.category] then return fail('generic') end
    local text = Text.clean(p.text, 1024)
    if not text then return fail('too_long') end
    local len = Text.length(text)
    if len < 8 then return fail('too_short') end
    if len > (tonumber(Config.Classifieds.maxLength) or 140) then return fail('too_long') end
    if Text.blocked(text) then return fail('blocked') end

    local author = identifierOf(src)
    if not author then return fail('generic') end
    local now = os.time()
    local cooldown = (tonumber(Config.Classifieds.cooldownMinutes) or 30) * 60
    local last = Store.lastAdAt(author)
    if last and now - last < cooldown and not isEditor(src) then
        return fail('cooldown', math.ceil((cooldown - (now - last)) / 60))
    end

    local ad = Store.addAd(p.category, text, author, GetPlayerName(src) or '', now)
    log('ad #%d by %s (%s): %s', ad.id, GetPlayerName(src) or '?', author, text)
    return { ok = true, data = { ad = publicAd(ad, author) } }
end)

handle('pullAd', 1000, function(src, p)
    if not isEditor(src) then return fail('denied') end
    if math.type(p.id) ~= 'integer' then return fail('generic') end
    local ad = Store.removeAd(p.id)
    if not ad then return fail('missing') end
    log('ad #%d pulled by %s', ad.id, nameOf(src))
    return { ok = true }
end)

local function pendingCount()
    local n = 0
    for _, letter in ipairs(Store.letters()) do
        if not letter.printedAt then n = n + 1 end
    end
    return n
end

handle('sendLetter', 2000, function(src, p)
    if not Config.Letters.enabled then return fail('disabled') end
    local text = Text.clean(p.text, 2048)
    if not text then return fail('too_long') end
    local len = Text.length(text)
    if len < 12 then return fail('too_short') end
    if len > (tonumber(Config.Letters.maxLength) or 280) then return fail('too_long') end
    local signed = Text.field(p.signed, 2, 48)
    if not signed then return fail('unsigned') end
    if Text.blocked(text) or Text.blocked(signed) then return fail('blocked') end

    local author = identifierOf(src)
    if not author then return fail('generic') end
    local now = os.time()
    local editor = isEditor(src)
    local cooldown = (tonumber(Config.Letters.cooldownMinutes) or 60) * 60
    local last = Store.lastLetterAt(author)
    if last and now - last < cooldown and not editor then
        return fail('cooldown', math.ceil((cooldown - (now - last)) / 60))
    end
    if pendingCount() >= (tonumber(Config.Letters.maxPending) or 30) and not editor then return fail('full') end

    local letter = Store.addLetter(text, signed, author, GetPlayerName(src) or '', now)
    log('letter #%d from %s (%s), signed %s: %s', letter.id, GetPlayerName(src) or '?', author, signed, text)
    return { ok = true, data = { letter = publicLetter(letter, author) } }
end)

local function reviewLetter(src, id, verdict)
    if verdict == 'print' then
        local letter = Store.printLetter(id, os.time())
        if not letter then return fail('missing') end
        log('letter #%d printed by %s', id, nameOf(src))
        return { ok = true, data = { letter = publicLetter(letter, nil) } }
    end
    local letter = Store.removeLetter(id)
    if not letter then return fail('missing') end
    log('letter #%d spiked by %s', id, nameOf(src))
    return { ok = true }
end

handle('reviewLetter', 500, function(src, p)
    if not isEditor(src) then return fail('denied') end
    if math.type(p.id) ~= 'integer' or (p.verdict ~= 'print' and p.verdict ~= 'spike') then return fail('generic') end
    return reviewLetter(src, p.id, p.verdict)
end)

-- Stop press ------------------------------------------------------------------

local function printFront(src, p)
    local story, err = Text.story(p)
    if not story then return fail(err) end
    local _, date = Edition.current()
    local name = src == 0 and 'Newsroom' or (GetPlayerName(src) or 'Newsroom')
    local press = {
        date = date.key, kicker = story.kicker, headline = story.headline, deck = story.deck,
        byline = story.byline ~= '' and story.byline or name, body = story.body, at = os.time(), author = name,
    }
    Store.setPress(press)
    log('stop press by %s: %s', name, press.headline)
    if Config.Newsroom.newsflash ~= false then
        TriggerClientEvent('cortex-newspaper:newsflash', -1, press.headline)
    end
    return { ok = true, data = { stopPress = publicPress(press) } }
end

handle('printFront', 3000, function(src, p)
    if not isEditor(src) then return fail('denied') end
    return printFront(src, p)
end)

handle('clearPress', 2000, function(src)
    if not isEditor(src) then return fail('denied') end
    Store.setPress(nil)
    log('stop press cleared by %s', nameOf(src))
    return { ok = true }
end)

local function hoursFor(value, default)
    local hours = tonumber(value) or default
    return math.max(1, math.min(168, hours))
end

local function fileItem(kind, p, from)
    if not Config.Wire.enabled then return nil, 'disabled' end
    if type(p) ~= 'table' then return nil, 'generic' end
    local now = os.time()
    local item = { kind = kind, at = now, from = type(from) == 'string' and from or '' }
    if kind == 'blotter' then
        item.zone = Text.field(p.zone, 0, 32)
        item.text = Text.field(p.text, 8, 200)
        if not item.zone or not item.text then return nil, 'generic' end
        item.expires = now + hoursFor(p.hours, tonumber(Config.Wire.hours) or 24) * 3600
    elseif kind == 'story' then
        local story, err = Text.story(p, { body = 1400 })
        if not story then return nil, err end
        for k, v in pairs(story) do item[k] = v end
        item.section = p.section == 'business' and 'business' or 'city'
        item.expires = now + hoursFor(p.hours, tonumber(Config.Wire.hours) or 24) * 3600
    elseif kind == 'notice' then
        if p.kind ~= nil and p.kind ~= 'wanted' and p.kind ~= 'missing' then return nil, 'generic' end
        item.notice = p.kind == 'missing' and 'missing' or 'wanted'
        item.name = Text.field(p.name, 2, 40)
        item.text = Text.field(p.text, 0, 200)
        item.reward = Text.field(p.reward, 0, 24)
        if not item.name or not item.text or not item.reward then return nil, 'generic' end
        item.expires = now + hoursFor(p.hours, tonumber(Config.Wire.noticeHours) or 48) * 3600
    else
        return nil, 'generic'
    end
    if Text.blocked(table.concat({ item.text or '', item.headline or '', item.name or '' }, ' ')) then return nil, 'blocked' end
    Store.addWire(item, tonumber(Config.Wire.maxItems) or 60)
    log('wire #%d (%s) from %s: %s', item.id, kind, item.from ~= '' and item.from or 'console', item.headline or item.name or item.text)
    return item.id
end

local function invoker() return GetInvokingResource and GetInvokingResource() or nil end

exports('fileBlotter', function(p) return fileItem('blotter', p, invoker()) end)
exports('fileStory', function(p) return fileItem('story', p, invoker()) end)
exports('fileNotice', function(p) return fileItem('notice', p, invoker()) end)
exports('unfile', function(id)
    id = math.tointeger(tonumber(id))
    return id ~= nil and Store.removeWire(id) ~= nil
end)

AddEventHandler('cortex-newspaper:file', function(kind, p)
    if kind ~= 'blotter' and kind ~= 'story' and kind ~= 'notice' then return end
    fileItem(kind, p, invoker())
end)

-- Thrown papers ---------------------------------------------------------------
-- The thrower's client owns the physics. The server only tracks which
-- entities are loose papers, caps them, and hands each one to one picker.

local thrown = {} -- [netId] = { owner, at }

local function forget(netId, delete)
    if not netId then return end
    local entry = thrown[netId]
    thrown[netId] = nil
    if not entry or not delete then return end
    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity ~= 0 and DoesEntityExist(entity) and paperModels[hash32(GetEntityModel(entity))] then
        DeleteEntity(entity)
    end
end

local function oldest(owner)
    local pick, pickAt
    for netId, entry in pairs(thrown) do
        if (owner == nil or entry.owner == owner) and (not pickAt or entry.at < pickAt) then
            pick, pickAt = netId, entry.at
        end
    end
    return pick
end

local function count(owner)
    local n = 0
    for _, entry in pairs(thrown) do
        if owner == nil or entry.owner == owner then n = n + 1 end
    end
    return n
end

local function paperEntity(netId)
    if math.type(netId) ~= 'integer' or netId <= 0 or netId > 65535 then return nil end
    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 3 then return nil end
    if not paperModels[hash32(GetEntityModel(entity))] then return nil end
    return entity
end

handle('thrown', 800, function(src, p)
    if not Config.Throw.enabled or not ONESYNC then return fail('disabled') end
    local entity = paperEntity(p.netId)
    if not inHand[src] or not entity or thrown[p.netId] then return fail('generic') end
    if NetworkGetEntityOwner(entity) ~= src or GetEntityAttachedTo(entity) ~= 0 then return fail('generic') end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(entity)) > 40.0 then return fail('generic') end

    if count(src) >= (tonumber(Config.Throw.perPlayer) or 3) then forget(oldest(src), true) end
    if count() >= (tonumber(Config.Throw.worldLimit) or 40) then forget(oldest(), true) end
    inHand[src] = nil
    thrown[p.netId] = { owner = src, at = os.time() }
    Entity(entity).state:set('cxnpThrown', true, true)
    return { ok = true }
end)

handle('pickup', 800, function(src, p)
    local entity = paperEntity(p.netId)
    if not entity or not thrown[p.netId] then
        if thrown[p.netId] then thrown[p.netId] = nil end
        return fail('missing')
    end
    local reach = (tonumber(Config.Throw.pickupDistance) or 1.6) + 2.0
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(entity)) > reach then return fail('missing') end
    forget(p.netId, true)
    inHand[src] = true
    return { ok = true }
end)

CreateThread(function()
    while true do
        Wait(15000)
        local now, lifetime = os.time(), tonumber(Config.Throw.lifetime) or 300
        for netId, entry in pairs(thrown) do
            if now - entry.at >= lifetime then
                forget(netId, true)
            elseif NetworkGetEntityFromNetworkId(netId) == 0 then
                thrown[netId] = nil
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    lastCall[src] = nil
    inHand[src] = nil
    -- Server IDs get reused; papers left behind stay in the world but stop
    -- counting against whoever gets this ID next.
    for _, entry in pairs(thrown) do
        if entry.owner == src then entry.owner = false end
    end
end)

-- Staff console -------------------------------------------------------------

local function say(src, message)
    if src == 0 then print(message) return end
    TriggerClientEvent('chat:addMessage', src, { args = { Config.Paper.name, message } })
end

local function pipes(raw, command)
    local text = raw:match('^%S+%s+' .. command .. '%s+(.+)$') or ''
    local parts = {}
    for part in (text .. '|'):gmatch('(.-)|') do parts[#parts + 1] = part:match('^%s*(.-)%s*$') end
    return parts
end

local USAGE = {
    'newsroom ads | pull <number>',
    'newsroom letters | print <number> | spike <number>',
    'newsroom press Headline | Deck | Story  |  press clear',
    'newsroom blotter Zone | What happened',
    'newsroom notice wanted|missing Name | Details | Reward',
    'newsroom wire | unfile <number>',
}

local subcommands = {}

function subcommands.ads(src)
    local ads = Store.ads()
    if #ads == 0 then return say(src, 'No classified ads are running.') end
    for _, ad in ipairs(ads) do
        say(src, ('#%d [%s] %s (%s, %s)'):format(ad.id, ad.category, ad.text, ad.authorName, ad.author))
    end
end

function subcommands.pull(src, args)
    local id = math.tointeger(tonumber(args[2]))
    local ad = id and Store.removeAd(id)
    say(src, ad and ('Pulled ad #%d.'):format(id) or 'No ad with that number.')
end

function subcommands.letters(src)
    local any = false
    for _, letter in ipairs(Store.letters()) do
        if not letter.printedAt then
            any = true
            say(src, ('#%d %s, signed %s (%s)'):format(letter.id, letter.text, letter.signed, letter.authorName))
        end
    end
    if not any then say(src, 'No letters are waiting.') end
end

local function verdict(kind)
    return function(src, args)
        local id = math.tointeger(tonumber(args[2]))
        local result = id and reviewLetter(src, id, kind)
        if not result or not result.ok then return say(src, 'No waiting letter with that number.') end
        say(src, kind == 'print' and ('Letter #%d is in print.'):format(id) or ('Letter #%d spiked.'):format(id))
    end
end
subcommands.print = verdict('print')
subcommands.spike = verdict('spike')

function subcommands.press(src, args, raw)
    if args[2] == 'clear' then
        Store.setPress(nil)
        return say(src, 'Stop press cleared.')
    end
    local parts = pipes(raw, 'press')
    local result = printFront(src, { headline = parts[1], deck = parts[2] or '', body = parts[3] or '' })
    say(src, result.ok and 'Stop press printed.' or ('Not printed (%s). Use: newsroom press Headline | Deck | Story'):format(result.error))
end

function subcommands.blotter(src, _, raw)
    local parts = pipes(raw, 'blotter')
    local id, err = fileItem('blotter', { zone = parts[1], text = parts[2] }, nameOf(src))
    say(src, id and ('Blotter line #%d filed.'):format(id) or ('Not filed (%s). Use: newsroom blotter Zone | What happened'):format(err))
end

function subcommands.notice(src, args, raw)
    local kind = args[2]
    if kind ~= 'wanted' and kind ~= 'missing' then return say(src, 'Use: newsroom notice wanted|missing Name | Details | Reward') end
    local parts = pipes(raw, 'notice%s+' .. kind)
    local id, err = fileItem('notice', { kind = kind, name = parts[1], text = parts[2] or '', reward = parts[3] or '' }, nameOf(src))
    say(src, id and ('Notice #%d filed.'):format(id) or ('Not filed (%s). Use: newsroom notice %s Name | Details | Reward'):format(err, kind))
end

function subcommands.wire(src)
    local items = Store.wire()
    if #items == 0 then return say(src, 'Nothing on the wire.') end
    for _, item in ipairs(items) do
        local label = item.headline or (item.kind == 'notice' and (item.notice .. ': ' .. item.name)) or item.text
        local left = math.max(0, (item.expires - os.time()) // 3600)
        say(src, ('#%d [%s] %s (from %s, %dh left)'):format(item.id, item.kind, label, item.from ~= '' and item.from or 'console', left))
    end
end

function subcommands.unfile(src, args)
    local id = math.tointeger(tonumber(args[2]))
    local item = id and Store.removeWire(id)
    say(src, item and ('Wire item #%d removed.'):format(id) or 'No wire item with that number.')
end

RegisterCommand('newsroom', function(src, args, raw)
    if not isEditor(src) then return say(src, 'Newsroom staff only.') end
    local fn = subcommands[args[1] or '']
    if fn then return fn(src, args, raw) end
    for _, line in ipairs(USAGE) do say(src, line) end
end, false)

-- Lifecycle -----------------------------------------------------------------

AddEventHandler('onResourceStart', function(name)
    if name ~= GetCurrentResourceName() then return end
    Store.load()
    Store.prune(os.time())
    if Config.Throw.enabled and not ONESYNC then
        log('OneSync is off: thrown papers cannot be picked up by other players.')
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    for netId in pairs(thrown) do forget(netId, true) end
    Store.flush()
end)
