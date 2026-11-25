Text = {}

function Text.clean(text, maxBytes)
    if type(text) ~= 'string' or #text > maxBytes or not utf8.len(text) then return nil end
    text = text:gsub('%c', ' '):gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')
    return text
end

function Text.length(text) return utf8.len(text) or #text end

function Text.blocked(text)
    local lower = text:lower()
    for _, word in ipairs(Config.Classifieds.blockedWords or {}) do
        if type(word) == 'string' and word ~= '' and lower:find(word:lower(), 1, true) then return true end
    end
    return false
end

function Text.paragraphs(text, maxBytes, maxCount)
    if type(text) == 'table' then
        local parts = {}
        for i = 1, math.min(#text, maxCount + 1) do
            if type(text[i]) ~= 'string' then return nil end
            parts[i] = text[i]
        end
        text = table.concat(parts, '\n')
    end
    if type(text) ~= 'string' or #text > maxBytes or not utf8.len(text) then return nil end
    local out = {}
    for line in (text .. '\n'):gmatch('(.-)\n') do
        local p = Text.clean(line, maxBytes)
        if p and p ~= '' then
            if #out == maxCount then return nil end
            out[#out + 1] = p
        end
    end
    return out
end

function Text.field(value, min, max)
    if value == nil then value = '' end
    if type(value) == 'number' then value = tostring(value) end
    local text = Text.clean(value, max * 4)
    if not text then return nil end
    local len = Text.length(text)
    if len < min or len > max then return nil end
    return text
end

function Text.story(p, limits)
    local body = Text.paragraphs(p.body, 6000, 6)
    if not body or #body == 0 then return nil, 'generic' end
    local total = 0
    for _, para in ipairs(body) do total = total + Text.length(para) end
    if total < 20 then return nil, 'too_short' end
    if total > (limits and limits.body or 1400) then return nil, 'too_long' end
    local story = {
        kicker = Text.field(p.kicker, 0, 24),
        headline = Text.field(p.headline, 4, 90),
        deck = Text.field(p.deck, 0, 180),
        byline = Text.field(p.byline, 0, 40),
        body = body,
    }
    if not story.kicker or not story.headline or not story.deck or not story.byline then return nil, 'generic' end
    return story
end
