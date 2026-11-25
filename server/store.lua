-- The newsroom's memory: classified ads, the day's stop press and each
-- player's last ad time. Kept in newsroom.json inside this resource so the
-- paper needs no database.
Store = {}

local FILE = 'newsroom.json'
local RESOURCE = GetCurrentResourceName()

local function blank()
    return {
        version = 1, revision = 0, nextAdId = 1, ads = {}, press = nil, lastAd = {},
        nextLetterId = 1, letters = {}, lastLetter = {},
        nextWireId = 1, wire = {},
        circulation = { date = '', count = 0, readers = {} },
    }
end

local data = blank()
local dirty, saveQueued = false, false

-- Byte limits sit above what the server accepts (4 bytes a character), so they
-- only cut hand-edited files, and then never mid-character.
local function str(v, max)
    if type(v) ~= 'string' then return nil end
    if max and #v > max then
        v = v:sub(1, max)
        while #v > 0 and not utf8.len(v) do v = v:sub(1, -2) end
    end
    return v
end

local function int(v)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
    return math.floor(v)
end

-- rapidjson hands back tables with metatables; rebuild everything into plain,
-- validated tables so a hand-edited file cannot inject odd values.
local function cleanAd(raw)
    if type(raw) ~= 'table' then return nil end
    local ad = {
        id = int(raw.id),
        category = str(raw.category, 16),
        text = str(raw.text, 1024),
        at = int(raw.at),
        author = str(raw.author, 80) or '',
        authorName = str(raw.authorName, 256) or '',
    }
    if not ad.id or not ad.category or not ad.text or not ad.at then return nil end
    return ad
end

local function cleanPress(raw)
    if type(raw) ~= 'table' then return nil end
    local body = {}
    if type(raw.body) == 'table' then
        for i = 1, math.min(#raw.body, 8) do
            local p = str(raw.body[i], 6000)
            if p then body[#body + 1] = p end
        end
    end
    local press = {
        date = str(raw.date, 10),
        kicker = str(raw.kicker, 96) or '',
        headline = str(raw.headline, 360),
        deck = str(raw.deck, 720) or '',
        byline = str(raw.byline, 256) or '',
        body = body,
        at = int(raw.at) or 0,
        author = str(raw.author, 256) or '',
    }
    if not press.date or not press.headline or #body == 0 then return nil end
    return press
end

local function cleanLetter(raw)
    if type(raw) ~= 'table' then return nil end
    local letter = {
        id = int(raw.id),
        text = str(raw.text, 2048),
        signed = str(raw.signed, 256) or '',
        at = int(raw.at),
        author = str(raw.author, 80) or '',
        authorName = str(raw.authorName, 256) or '',
        printedAt = int(raw.printedAt),
    }
    if not letter.id or not letter.text or not letter.at then return nil end
    return letter
end

local PENDING_LIFE = 72 * 3600

local WIRE_KINDS ={ blotter = true, story = true, notice = true }

local function cleanWire(raw)
    if type(raw) ~= 'table' or not WIRE_KINDS[raw.kind] then return nil end
    local body = {}
    if type(raw.body) == 'table' then
        for i = 1, math.min(#raw.body, 8) do
            local p = str(raw.body[i], 6000)
            if p then body[#body + 1] = p end
        end
    end
    local item = {
        id = int(raw.id),
        kind = raw.kind,
        at = int(raw.at),
        expires = int(raw.expires),
        from = str(raw.from, 64) or '',
        zone = str(raw.zone, 160),
        text = str(raw.text, 1024),
        kicker = str(raw.kicker, 96),
        headline = str(raw.headline, 360),
        deck = str(raw.deck, 720),
        byline = str(raw.byline, 160),
        body = body,
        section = raw.section == 'business' and 'business' or 'city',
        notice = raw.notice == 'missing' and 'missing' or 'wanted',
        name = str(raw.name, 200),
        reward = str(raw.reward, 96),
    }
    if not item.id or not item.at or not item.expires then return nil end
    if item.kind == 'blotter' and not item.text then return nil end
    if item.kind == 'story' and (not item.headline or #body == 0) then return nil end
    if item.kind == 'notice' and not item.name then return nil end
    return item
end

local function cleanStamps(raw)
    local out = {}
    if type(raw) == 'table' then
        for k, v in pairs(raw) do
            if type(k) == 'string' and int(v) then out[k] = int(v) end
        end
    end
    return out
end

local function cleanList(raw, cleaner)
    local out = {}
    if type(raw) == 'table' then
        for _, entry in ipairs(raw) do
            local item = cleaner(entry)
            if item then out[#out + 1] = item end
        end
    end
    return out
end

local function nextId(stored, list)
    local id = int(stored) or 1
    for _, entry in ipairs(list) do if entry.id >= id then id = entry.id + 1 end end
    return id
end

local function cleanCirculation(raw)
    local out = { date = '', count = 0, readers = {} }
    if type(raw) ~= 'table' then return out end
    out.date = str(raw.date, 10) or ''
    out.count = math.max(0, int(raw.count) or 0)
    if type(raw.readers) == 'table' then
        for k, v in pairs(raw.readers) do
            if type(k) == 'string' and v == true then out.readers[k] = true end
        end
    end
    return out
end

function Store.load()
    local raw = LoadResourceFile(RESOURCE, FILE)
    if not raw or raw == '' then return end
    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then
        print(('[cortex-newspaper] %s is not valid JSON; starting with an empty newsroom.'):format(FILE))
        return
    end
    local ads = cleanList(decoded.ads, cleanAd)
    local letters = cleanList(decoded.letters, cleanLetter)
    local wire = cleanList(decoded.wire, cleanWire)
    data = {
        version = 1,
        revision = int(decoded.revision) or 0,
        nextAdId = nextId(decoded.nextAdId, ads),
        ads = ads,
        press = cleanPress(decoded.press),
        lastAd = cleanStamps(decoded.lastAd),
        nextLetterId = nextId(decoded.nextLetterId, letters),
        letters = letters,
        lastLetter = cleanStamps(decoded.lastLetter),
        nextWireId = nextId(decoded.nextWireId, wire),
        wire = wire,
        circulation = cleanCirculation(decoded.circulation),
    }
end

local function write()
    dirty = false
    local ok = SaveResourceFile(RESOURCE, FILE, json.encode(data), -1)
    if not ok then print(('[cortex-newspaper] could not write %s; check folder permissions.'):format(FILE)) end
end

-- Coalesce bursts of changes into one write a second later.
local function changed()
    data.revision = data.revision + 1
    dirty = true
    if saveQueued then return end
    saveQueued = true
    SetTimeout(1000, function()
        saveQueued = false
        if dirty then write() end
    end)
end

function Store.flush()
    if dirty then write() end
end

function Store.revision() return data.revision end

-- Drops expired ads and anything past the cap. Returns true when something went.
function Store.prune(now)
    local lifetime = (tonumber(Config.Classifieds.lifetimeHours) or 48) * 3600
    local cap = tonumber(Config.Classifieds.maxActive) or 24
    local kept = {}
    for _, ad in ipairs(data.ads) do
        if now - ad.at < lifetime then kept[#kept + 1] = ad end
    end
    table.sort(kept, function(a, b) return a.id > b.id end)
    while #kept > cap do table.remove(kept) end
    local removed = #kept ~= #data.ads
    data.ads = kept
    -- Forget cooldowns that ran out long ago so the file does not grow forever.
    local cooldown = (tonumber(Config.Classifieds.cooldownMinutes) or 30) * 60
    for who, at in pairs(data.lastAd) do
        if now - at > math.max(cooldown, lifetime) then data.lastAd[who] = nil; removed = true end
    end
    local letterLife = (tonumber(Config.Letters.lifetimeHours) or 48) * 3600
    local letterCooldown = (tonumber(Config.Letters.cooldownMinutes) or 60) * 60
    local letters = {}
    for _, letter in ipairs(data.letters) do
        local alive = letter.printedAt and now - letter.printedAt < letterLife or not letter.printedAt and now - letter.at < PENDING_LIFE
        if alive then
            letters[#letters + 1] = letter
        end
    end
    if #letters ~= #data.letters then data.letters = letters; removed = true end
    for who, at in pairs(data.lastLetter) do
        if now - at > letterCooldown then data.lastLetter[who] = nil; removed = true end
    end
    local wire = {}
    for _, item in ipairs(data.wire) do
        if item.expires > now then wire[#wire + 1] = item end
    end
    if #wire ~= #data.wire then data.wire = wire; removed = true end
    if removed then changed() end
    return removed
end

function Store.ads() return data.ads end

function Store.lastAdAt(author) return data.lastAd[author] end

function Store.addAd(category, text, author, authorName, now)
    local ad = { id = data.nextAdId, category = category, text = text, at = now, author = author, authorName = authorName }
    data.nextAdId = data.nextAdId + 1
    table.insert(data.ads, 1, ad)
    data.lastAd[author] = now
    changed()
    Store.prune(now)
    return ad
end

function Store.removeAd(id)
    for i, ad in ipairs(data.ads) do
        if ad.id == id then
            table.remove(data.ads, i)
            changed()
            return ad
        end
    end
    return nil
end

function Store.press(dateKey)
    local press = data.press
    if press and press.date == dateKey then return press end
    return nil
end

function Store.setPress(press)
    data.press = press
    changed()
end


function Store.letters() return data.letters end

function Store.lastLetterAt(author) return data.lastLetter[author] end

function Store.addLetter(text, signed, author, authorName, now)
    local letter = { id = data.nextLetterId, text = text, signed = signed, at = now, author = author, authorName = authorName }
    data.nextLetterId = data.nextLetterId + 1
    data.letters[#data.letters + 1] = letter
    data.lastLetter[author] = now
    changed()
    return letter
end

function Store.letter(id)
    for i, letter in ipairs(data.letters) do
        if letter.id == id then return letter, i end
    end
    return nil
end

function Store.printLetter(id, now)
    local letter = Store.letter(id)
    if not letter or letter.printedAt then return nil end
    letter.printedAt = now
    changed()
    return letter
end

function Store.removeLetter(id)
    local letter, index = Store.letter(id)
    if not letter then return nil end
    table.remove(data.letters, index)
    changed()
    return letter
end

function Store.wire() return data.wire end

function Store.addWire(item, cap)
    item.id = data.nextWireId
    data.nextWireId = data.nextWireId + 1
    data.wire[#data.wire + 1] = item
    while #data.wire > cap do table.remove(data.wire, 1) end
    changed()
    return item
end

function Store.removeWire(id)
    for i, item in ipairs(data.wire) do
        if item.id == id then
            table.remove(data.wire, i)
            changed()
            return item
        end
    end
    return nil
end

function Store.circulation(dateKey, reader)
    local c = data.circulation
    if c.date ~= dateKey then
        c.date, c.count, c.readers = dateKey, 0, {}
        changed()
    end
    if reader and not c.readers[reader] then
        c.readers[reader] = true
        c.count = c.count + 1
        changed()
    end
    return c.count
end
