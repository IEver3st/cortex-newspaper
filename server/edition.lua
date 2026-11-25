-- Builds the day's edition from server/stories.lua. The same date always
-- produces the same paper, so every player reads identical copies and a
-- restart reprints the same edition.
Edition = {}

local MASK = 0xFFFFFFFF

local function hash(text)
    local h = 2166136261
    for i = 1, #text do
        h = ((h ~ text:byte(i)) * 16777619) & MASK
    end
    return h
end
Edition.hash = hash

-- xorshift32, seeded from a string.
local function rng(seed)
    local state = hash(seed)
    if state == 0 then state = 0x9E3779B9 end
    local r = {}
    function r.next()
        state = state ~ ((state << 13) & MASK)
        state = state ~ (state >> 17)
        state = state ~ ((state << 5) & MASK)
        return state / 4294967296.0
    end
    function r.int(a, b) return a + math.floor(r.next() * (b - a + 1)) end
    function r.pick(list) return list[r.int(1, #list)] end
    function r.shuffle(list)
        local t = {}
        for i = 1, #list do t[i] = list[i] end
        for i = #t, 2, -1 do
            local j = r.int(1, i)
            t[i], t[j] = t[j], t[i]
        end
        return t
    end
    return r
end
Edition.rng = rng

local function take(list, count, r)
    local shuffled = r.shuffle(list)
    local out = {}
    for i = 1, math.min(count, #shuffled) do out[i] = shuffled[i] end
    return out
end

local function roman(n)
    local map = { { 1000, 'M' }, { 900, 'CM' }, { 500, 'D' }, { 400, 'CD' }, { 100, 'C' }, { 90, 'XC' },
        { 50, 'L' }, { 40, 'XL' }, { 10, 'X' }, { 9, 'IX' }, { 5, 'V' }, { 4, 'IV' }, { 1, 'I' } }
    local out = ''
    for _, pair in ipairs(map) do
        while n >= pair[1] do out = out .. pair[2]; n = n - pair[1] end
    end
    return out
end

local function dayNumber(year, month, day)
    return math.floor(os.time({ year = year, month = month, day = day, hour = 12 }) / 86400)
end

-- The edition on the stands right now: the calendar day shifted back by the
-- press hour, so the 2 a.m. crowd still reads yesterday's paper.
function Edition.today(now)
    local shifted = (now or os.time()) - (tonumber(Config.Paper.pressHour) or 0) * 3600
    local d = os.date('*t', shifted)
    return {
        key = ('%04d-%02d-%02d'):format(d.year, d.month, d.day),
        year = d.year, month = d.month, day = d.day, wday = d.wday,
        serial = dayNumber(d.year, d.month, d.day),
    }
end

local function dateLabel(date)
    local days, months = L('days'), L('months')
    local dayName = type(days) == 'table' and days[date.wday] or ''
    local monthName = type(months) == 'table' and months[date.month] or tostring(date.month)
    return ('%s, %s %d, %d'):format(dayName, monthName, date.day, date.year)
end

local function story(src, r, prefix, index)
    return {
        id = ('%s-%d'):format(prefix, index),
        kicker = src.kicker,
        headline = src.headline,
        deck = src.deck,
        body = src.body,
        byline = src.byline or r.pick(Stories.reporters),
        image = src.image,
        caption = src.caption,
    }
end

-- Deterministic BAWSAQ price for a company on a given day.
local function price(company, serial)
    local phase = (hash(company.symbol) % 1000) / 159.0
    local noise = rng(company.symbol .. ':' .. serial).next()
    local wave = 0.16 * math.sin(serial / 23.0 + phase) + 0.06 * math.sin(serial / 6.7 + phase * 2.0)
    return company.base * (1.0 + wave + (noise - 0.5) * 0.05)
end

local function round2(x) return math.floor(x * 100 + 0.5) / 100 end

local function market(serial, r)
    local rows = {}
    for i, company in ipairs(Stories.companies) do
        local now, before = price(company, serial), price(company, serial - 1)
        rows[i] = {
            symbol = company.symbol,
            name = company.name,
            last = round2(now),
            change = round2((now - before) / before * 100),
        }
    end
    local featured = r.pick(Stories.companies)
    local series = {}
    for i = 1, 20 do series[i] = round2(price(featured, serial - 20 + i)) end
    return { rows = rows, feature = { symbol = featured.symbol, name = featured.name, series = series } }
end

local function forecastKind(serial)
    local r = rng('weather:' .. serial)
    local total = 0
    for _, odd in ipairs(Stories.forecastOdds) do total = total + odd.weight end
    local roll = r.next() * total
    for _, odd in ipairs(Stories.forecastOdds) do
        roll = roll - odd.weight
        if roll < 0 then return odd.kind end
    end
    return 'CLEAR'
end

local function toUnit(f)
    if Config.Paper.temperature == 'celsius' then return math.floor((f - 32) * 5 / 9 + 0.5) end
    return math.floor(f + 0.5)
end

local function forecast(serial, wday)
    local days = L('days')
    local out = {}
    for offset = 0, 3 do
        local s = serial + offset
        local kind = forecastKind(s)
        local band = Stories.climate[kind] or { 75, 60 }
        local jitter = rng('temp:' .. s).int(-3, 3)
        local dayIndex = ((wday - 1 + offset) % 7) + 1
        out[#out + 1] = {
            day = type(days) == 'table' and days[dayIndex] or '',
            kind = kind,
            high = toUnit(band[1] + jitter),
            low = toUnit(band[2] + jitter),
        }
    end
    return out
end

local function climate()
    local out = {}
    for kind, band in pairs(Stories.climate) do out[kind] = { toUnit(band[1]), toUnit(band[2]) } end
    return out
end

-- The part of the paper that only depends on the date.
function Edition.build(date)
    local seed = 'meteor:' .. date.key
    local founded = Config.Paper.founded or { year = 2013, month = 9, day = 17 }
    local number = math.max(1, date.serial - dayNumber(founded.year, founded.month, founded.day) + 1)
    local volume = math.max(1, date.year - founded.year + 1)

    local lead = rng(seed .. ':lead').pick(Stories.lead)
    local r = rng(seed .. ':bylines')

    local front = {}
    for i, s in ipairs(take(Stories.front, 2, rng(seed .. ':front'))) do front[i] = story(s, r, 'front', i) end
    local city = {}
    for i, s in ipairs(take(Stories.city, 3, rng(seed .. ':city'))) do city[i] = story(s, r, 'city', i) end

    local blotterRng = rng(seed .. ':blotter')
    local blotter = {}
    for i, item in ipairs(take(Stories.blotter, 5, blotterRng)) do
        blotter[i] = { zone = item.zone, text = item.text, minute = blotterRng.int(0, 1439) }
    end
    table.sort(blotter, function(a, b) return a.minute < b.minute end)
    for _, item in ipairs(blotter) do
        item.time = ('%02d:%02d'):format(item.minute // 60, item.minute % 60)
        item.minute = nil
    end

    local signs = {}
    local lines = rng(seed .. ':stars').shuffle(Stories.horoscopes)
    for i, sign in ipairs(Stories.signs) do signs[i] = { sign = sign, text = lines[((i - 1) % #lines) + 1] } end

    return {
        id = date.key,
        number = number,
        volume = roman(volume),
        date = dateLabel(date),
        paper = {
            name = Config.Paper.name,
            motto = Config.Paper.motto,
            price = Config.Paper.price,
            city = Config.Paper.city,
            unit = Config.Paper.temperature == 'celsius' and 'C' or 'F',
        },
        lead = story(lead, r, 'lead', 1),
        front = front,
        city = city,
        blotter = blotter,
        letters = take(Stories.letters, 2, rng(seed .. ':letters')),
        corrections = take(Stories.corrections, 2, rng(seed .. ':corrections')),
        spotted = rng(seed .. ':spotted').pick(Stories.spotted),
        business = story(rng(seed .. ':business').pick(Stories.business), r, 'business', 1),
        briefs = take(Stories.briefs or {}, 3, rng(seed .. ':briefs')),
        market = market(date.serial, rng(seed .. ':market')),
        horoscopes = signs,
        forecast = forecast(date.serial, date.wday),
        climate = climate(),
        quips = Stories.quips,
        houseAds = take(Stories.houseAds, #Stories.houseAds, rng(seed .. ':ads')),
        display = take(Stories.display, 3, rng(seed .. ':display')),
    }
end

local cached
function Edition.current(now)
    local date = Edition.today(now)
    if not cached or cached.id ~= date.key then cached = Edition.build(date) end
    return cached, date
end
