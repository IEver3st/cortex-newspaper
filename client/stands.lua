-- Finds newspaper stands and loose papers near the player.
-- Idle cost: one scan every 500 ms on foot (one native per stand model).
-- With cortex-lib running, the nearest stand or paper gets its 3D prompt, with
-- a marker dot on the way in. Without it, the native help text draws every
-- frame while something is in reach.
Stands = {}

local PROMPT = 'use'
-- How far out a stand or paper is registered with cortex-lib, so its marker
-- shows before the prompt does. The prompt itself appears within reach.
local ATTRACT = 6.0

local standModels = {}
local paperModels = {}
local tops = {} -- [model] = prompt height above a stand's origin
local nearest = nil -- { entity, kind, act, reach, dist, text }
local libMode = false
local drawing = false
local promptFor, promptLabel, promptKey, promptRank = nil, nil, nil, nil
-- Priority in reach, and further out, where the entry only shows its marker
-- and must not take the key from another resource's prompt.
local NEAR_RANK, FAR_RANK = 30, -50

local function useToken() return Paper.keyToken('newspaper_use') end

local function resolveModels()
    for _, name in ipairs(Config.Stands.models or {}) do
        local hash = joaat(name)
        if IsModelInCdimage(hash) then standModels[#standModels + 1] = hash end
    end
    for _, prop in ipairs(Config.Props.held) do
        local hash = joaat(prop.model)
        if IsModelInCdimage(hash) then paperModels[#paperModels + 1] = hash end
    end
end

local function closestOf(models, coords, radius, accept)
    local best, bestDist
    for _, hash in ipairs(models) do
        local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, radius + 0.0, hash, false, false, false)
        if obj ~= 0 and (not accept or accept(obj)) then
            local dist = #(GetEntityCoords(obj) - coords)
            if dist <= radius and (not bestDist or dist < bestDist) then best, bestDist = obj, dist end
        end
    end
    return best, bestDist
end

local function isLoose(obj)
    return not IsEntityAttached(obj) and NetworkGetEntityIsNetworked(obj) and Entity(obj).state.cxnpThrown == true
end

local usePrompt = Config.Stands.enabled and Config.Stands.interaction == 'prompt'

local function free()
    local state = Paper.state()
    return state == 'idle' or state == 'pocketed'
end

local function scan()
    local ped = PlayerPedId()
    if not free() or not IsPedOnFoot(ped) or IsEntityDead(ped) then return nil end
    local coords = GetEntityCoords(ped)
    local paperReach = tonumber(Config.Throw.pickupDistance) or 1.6
    local standReach = tonumber(Config.Stands.distance) or 1.4

    local paper, paperDist, stand, standDist
    if Config.Throw.enabled then
        paper, paperDist = closestOf(paperModels, coords, libMode and ATTRACT or paperReach, isLoose)
    end
    if usePrompt then
        stand, standDist = closestOf(standModels, coords, libMode and ATTRACT or standReach)
    end

    -- A paper in reach comes first, then whichever is nearer.
    if paper and (paperDist <= paperReach or not stand or paperDist <= standDist) then
        local text = L('help_pickup'):gsub('~INPUT_CONTEXT~', useToken())
        return { entity = paper, kind = 'paper', act = Paper.pickup, reach = paperReach, dist = paperDist, text = text }
    end
    if stand then
        local text = L('help_take', Config.Paper.name):gsub('~INPUT_CONTEXT~', useToken())
        return { entity = stand, kind = 'stand', act = Paper.take, reach = standReach, dist = standDist, text = text }
    end
    return nil
end

-- cortex-lib prompt -------------------------------------------------------------

local function promptHeight(t)
    if t.kind == 'paper' then return 0.1 end
    local model = GetEntityModel(t.entity)
    local top = tops[model]
    if not top then
        local _, max = GetModelDimensions(model)
        top = math.min(3.0, math.max(0.4, max and max.z or 1.0)) + 0.15
        tops[model] = top
    end
    return top
end

local function showPrompt(t)
    local label = t.kind == 'paper' and L('prompt_pickup') or L('prompt_take')
    local key = Paper.useKey()
    local rank = t.dist <= t.reach + 0.5 and NEAR_RANK or FAR_RANK
    if promptFor == t.entity and promptLabel == label and promptKey == key and promptRank == rank then return end
    local ok, registered = Integrations.lib('showInteraction', {
        id = PROMPT,
        label = label,
        key = key,
        priority = rank,
        anchor = {
            type = 'entity',
            entity = t.entity,
            model = GetEntityModel(t.entity),
            offset = { z = promptHeight(t) + 0.0 },
            maxDistance = t.reach + 0.5,
            markerDistance = ATTRACT,
        },
    })
    if ok and registered then
        promptFor, promptLabel, promptKey, promptRank = t.entity, label, key, rank
    else
        -- Don't leave an earlier stand's prompt behind when the update is refused.
        if promptFor then Integrations.lib('hideInteraction', PROMPT) end
        promptFor = nil
    end
end

local function hidePrompt()
    if not promptFor then return end
    -- Keep the record while cortex-lib runs and the hide failed, so the next scan retries.
    if not Integrations.lib('hideInteraction', PROMPT) and Integrations.hasLib() then return end
    promptFor, promptLabel, promptKey, promptRank = nil, nil, nil, nil
end

-- cortex-lib draws this target's prompt (registration can fail, for example
-- when its prompt slots are full; the native help text covers that).
local function libDraws(t)
    return libMode and t ~= nil and promptFor == t.entity
end

-- Native help text ------------------------------------------------------------

local function drawHelp()
    if drawing then return end
    drawing = true
    CreateThread(function()
        while nearest and nearest.dist <= nearest.reach and not libDraws(nearest) do
            BeginTextCommandDisplayHelp('STRING')
            AddTextComponentSubstringPlayerName(nearest.text)
            EndTextCommandDisplayHelp(0, false, false, -1)
            Wait(0)
        end
        drawing = false
    end)
end

-- What the use key would act on right now. With cortex-lib, only the prompt
-- the player can see and that holds the key.
function Stands.target()
    local t = nearest
    if not t or not DoesEntityExist(t.entity) or not free() then return nil end
    if #(GetEntityCoords(PlayerPedId()) - GetEntityCoords(t.entity)) > t.reach + 0.5 then return nil end
    if libDraws(t) then
        local _, active = Integrations.lib('isInteractionActive', PROMPT)
        local _, visible = Integrations.lib('isInteractionVisible', PROMPT)
        if not active or not visible then return nil end
    end
    return t
end

-- Drops the prompt as soon as the player acts on it.
function Stands.release()
    nearest = nil
    hidePrompt()
end

CreateThread(function()
    resolveModels()
    while true do
        libMode = Integrations.hasLib()
        local found = scan()
        nearest = found
        if found and libMode then showPrompt(found) else hidePrompt() end
        if found and found.dist <= found.reach and not libDraws(found) then drawHelp() end
        Wait(found and 250 or 500)
    end
end)

-- A restarted cortex-lib starts with no prompts; register again on the next scan.
AddEventHandler('onClientResourceStart', function(name)
    if name == 'cortex-lib' then promptFor = nil end
end)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'cortex-lib' then promptFor = nil end
end)

-- Target resources ------------------------------------------------------------

local TARGET_NAME = 'cortex-newspaper:take'

local function canTake() return free() end
local function takeEntity(entity) CreateThread(function() Paper.take(entity) end) end

CreateThread(function()
    if not Config.Stands.enabled then return end
    local mode = Config.Stands.interaction
    if mode ~= 'ox_target' and mode ~= 'qb-target' then return end
    while #standModels == 0 do Wait(100) end
    local distance = (tonumber(Config.Stands.distance) or 1.4) + 0.6
    if mode == 'ox_target' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:addModel(standModels, {
            {
                name = TARGET_NAME,
                label = L('target_take'),
                icon = 'fa-solid fa-newspaper',
                distance = distance,
                canInteract = canTake,
                onSelect = function(data) takeEntity(data.entity) end,
            },
        })
    elseif mode == 'qb-target' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddTargetModel(standModels, {
            options = {
                {
                    icon = 'fas fa-newspaper',
                    label = L('target_take'),
                    canInteract = canTake,
                    action = takeEntity,
                },
            },
            distance = distance,
        })
    else
        print(('[cortex-newspaper] Config.Stands.interaction is %s but that resource is not started.'):format(mode))
    end
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    nearest = nil
    hidePrompt()
    local mode = Config.Stands.interaction
    if mode == 'ox_target' and GetResourceState('ox_target') == 'started' then
        pcall(function() exports.ox_target:removeModel(standModels, TARGET_NAME) end)
    elseif mode == 'qb-target' and GetResourceState('qb-target') == 'started' then
        pcall(function() exports['qb-target']:RemoveTargetModel(standModels, L('target_take')) end)
    end
end)
