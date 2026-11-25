-- The paper in your hand. One state at a time:
--   idle -> taking -> holding <-> reading
--                     holding -> throwing -> idle
--                     holding -> pocketed (put away) -> holding (/newspaper)

Paper = {}

local UNARMED = joaat('WEAPON_UNARMED')

local state = 'idle'
local held, readProp = nil, nil
-- The paper as GTA's throwable (Config.Props.weapon): its hash, resolved on
-- first use (false when the build lacks it), and { ped, own, model, at } while
-- it is in hand.
local weaponHash, armed = nil, nil
local edition, fetching, fetchGen = nil, false, 0
local spot = nil
local headshot = nil
local pocketHintShown = false

local function log(...)
    if Config.Debug then print('[cortex-newspaper]', ...) end
end

function Paper.state() return state end

local function setState(next)
    log(state, '->', next)
    state = next
end

local function steady(ped)
    return not IsEntityDead(ped) and not IsPedRagdoll(ped) and not IsPedFalling(ped)
        and not IsPedSwimming(ped) and not IsPedClimbing(ped)
end

local function onFootAndSteady(ped)
    return IsPedOnFoot(ped) and not IsPedInAnyVehicle(ped, false) and steady(ped)
end

-- Edition ---------------------------------------------------------------------

-- Each copy keeps the edition it was taken with, like a real paper.
local function fetchEdition(fresh)
    fetchGen = fetchGen + 1
    local gen = fetchGen
    fetching = true
    CreateThread(function()
        local result = Rpc.call('edition', { fresh = fresh == true }, 6000)
        if gen ~= fetchGen then return end
        fetching = false
        if result.ok and type(result.data) == 'table' then edition = result.data end
    end)
end

local function dropEdition()
    fetchGen = fetchGen + 1
    fetching, edition, spot = false, nil, nil
end

local function captureSpot(coords)
    local streetHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local zone = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
    return {
        street = GetStreetNameFromHashKey(streetHash) or '',
        zone = zone ~= 'NULL' and zone or '',
        time = ('%02d:%02d'):format(GetClockHours(), GetClockMinutes()),
    }
end

-- Keys and hints ---------------------------------------------------------------

local COMMANDS = { use = 'newspaper_use', throw = 'newspaper_throw', stow = 'newspaper_stow' }

local function boundKey(command, fallback)
    local label = GetControlInstructionalButton(0, joaat(command) | 0x80000000, true)
    if type(label) == 'string' and label:sub(1, 2) == 't_' then return label:sub(3) end
    return fallback
end

function Paper.keyToken(command)
    return ('~INPUT_%08X~'):format((joaat(command) | 0x80000000) & 0xFFFFFFFF)
end

local function keys()
    return {
        use = boundKey(COMMANDS.use, Config.Keys.use),
        throw = boundKey(COMMANDS.throw, Config.Keys.throw),
        stow = boundKey(COMMANDS.stow, Config.Keys.stow),
    }
end

function Paper.useKey() return boundKey(COMMANDS.use, Config.Keys.use) end

local HINT_MS = 6000
local legendShown, legendGen = false, 0

-- The controls legend is cortex-lib's while it runs; it only ever hides its own.
local function hideHoldHints()
    legendGen = legendGen + 1
    if not legendShown then return end
    legendShown = false
    Integrations.lib('hideHelp')
end

local function showHoldHints()
    local k = keys()
    local list = { { key = k.use, label = 'hint_read' } }
    if Config.Throw.enabled then list[#list + 1] = { key = k.throw, label = 'hint_throw' } end
    list[#list + 1] = { key = k.stow, label = 'hint_stow' }
    local strings = LTable('ui')

    if Integrations.hasLib() then
        local items = {}
        for i, hint in ipairs(list) do items[i] = { label = strings[hint.label] or hint.label, value = hint.key } end
        local ok, shown = Integrations.lib('showHelp', items)
        if ok and shown then
            legendGen = legendGen + 1
            legendShown = true
            local gen = legendGen
            SetTimeout(HINT_MS, function()
                if gen == legendGen then hideHoldHints() end
            end)
            return
        end
        -- Another resource has the legend up; don't stack a second one next to it.
        if ok then return end
    end
    Nui.send('hints', { keys = list, strings = strings, ttl = HINT_MS })
end

-- Holding ---------------------------------------------------------------------

local drop -- knocked over or killed; defined with throwing below

-- Fire, aim, melee, quick throw and their vehicle versions. A native throw
-- would leave a projectile nobody can pick up, so these stay off while the
-- paper is a weapon and left click throws our own paper instead.
local NO_FIRE = { 24, 47, 58, 68, 69, 70, 91, 92, 140, 141, 142, 257, 263, 264 }
-- How long after drawing the paper a different selected weapon is put back
-- instead of pocketing the paper (the draw can take a few frames).
local GRACE_MS = 1500

local function sameHash(a, b) return (a & 0xFFFFFFFF) == (b & 0xFFFFFFFF) end

local function paperWeapon()
    if weaponHash == nil then
        local name = Config.Props.weapon
        local hash = type(name) == 'string' and joaat(name) or 0
        weaponHash = hash ~= 0 and IsWeaponValid(hash) and hash or false
        log('weapon', tostring(name), weaponHash and 'in hand' or 'missing, using the prop')
    end
    return weaponHash
end

local function inHand()
    return armed ~= nil or (held ~= nil and DoesEntityExist(held))
end

local function guard()
    local mine = armed
    CreateThread(function()
        local player = PlayerId()
        while armed == mine do
            DisablePlayerFiring(player, true)
            for i = 1, #NO_FIRE do DisableControlAction(0, NO_FIRE[i], true) end
            if state == 'holding' or state == 'throwing' then
                local ped = PlayerPedId()
                -- Every frame, so the paper leaves the hand before GTA drops the weapon.
                if IsEntityDead(ped) or IsPedRagdoll(ped) then
                    drop()
                elseif state == 'holding' and IsDisabledControlJustPressed(0, 24) and IsPedOnFoot(ped) then
                    CreateThread(Paper.throw)
                end
            end
            Wait(0)
        end
    end)
end

local function arm(ped, hash)
    -- The loose copy that lands when it's thrown or dropped, loaded ahead so a
    -- drop never waits for it.
    local _, model = Props.pick(Config.Props.held)
    if model and not Props.loadModel(model, 1000) then model = nil end
    -- A copy the player already carried is drawn and left with them afterwards.
    local own = not HasPedGotWeapon(ped, hash, false)
    DisablePlayerFiring(PlayerId(), true)
    if own then GiveWeaponToPed(ped, hash, 1, false, true) end
    SetCurrentPedWeapon(ped, hash, true)
    armed = { ped = ped, own = own, model = model, at = GetGameTimer() }
    guard()
end

local function disarm()
    local a = armed
    armed = nil
    if not a then return end
    if a.model then SetModelAsNoLongerNeeded(a.model) end
    if not DoesEntityExist(a.ped) then return end
    if a.own then
        RemoveWeaponFromPed(a.ped, weaponHash)
    elseif sameHash(GetSelectedPedWeapon(a.ped), weaponHash) then
        SetCurrentPedWeapon(a.ped, UNARMED, true)
    end
end

local function holdPose(ped)
    if armed or IsPedInAnyVehicle(ped, false) then return end
    Props.play(ped, Config.Anims.hold, 49)
end

local function startHolding(hints)
    local ped = PlayerPedId()
    local hash = paperWeapon()
    if hash then
        arm(ped, hash)
    else
        held = Props.attach(ped, Config.Props.held, true)
        if not held then
            setState('idle')
            dropEdition()
            return false
        end
        holdPose(ped)
    end
    setState('holding')
    if hints then showHoldHints() end
    return true
end

local function releaseHeld()
    Props.stop(PlayerPedId(), Config.Anims.hold)
    Props.delete(held)
    held = nil
    disarm()
end

-- Takes a paper from a stand entity (or out of thin air when stand is nil).
function Paper.take(stand)
    if state ~= 'idle' and state ~= 'pocketed' then return end
    local ped = PlayerPedId()
    if not onFootAndSteady(ped) then return end
    setState('taking')
    SetCurrentPedWeapon(ped, UNARMED, true)

    local anchor = (stand and stand ~= 0 and DoesEntityExist(stand)) and stand or ped
    spot = captureSpot(GetEntityCoords(anchor))
    fetchEdition(anchor ~= ped)

    if anchor ~= ped then
        TaskTurnPedToFaceEntity(ped, anchor, 600)
        Wait(450)
    end
    local anim = IsPedMale(ped) and Config.Anims.grab or Config.Anims.grabHeeled
    local played = Props.play(ped, anim, 0)
    if played then Props.waitPhase(ped, anim, anim.attachAt, 2500) end
    if state ~= 'taking' then return end
    if not startHolding(true) then return end
    if played then
        Props.waitPhase(ped, anim, 0.9, 1500)
        if state == 'holding' then holdPose(ped) end
    end
end

-- Picks a thrown paper up off the ground. The server decides who gets it,
-- while the bend-down plays so the answer usually lands before the hand does.
function Paper.pickup(obj)
    if (state ~= 'idle' and state ~= 'pocketed') or not DoesEntityExist(obj) or not NetworkGetEntityIsNetworked(obj) then return end
    local ped = PlayerPedId()
    if not onFootAndSteady(ped) then return end
    setState('taking')
    local coords = GetEntityCoords(obj)
    local result
    local netId = NetworkGetNetworkIdFromEntity(obj)
    CreateThread(function() result = Rpc.call('pickup', { netId = netId }, 4000) end)

    TaskTurnPedToFaceEntity(ped, obj, 400)
    Wait(300)
    local anim = Config.Anims.pickup
    local played = Props.play(ped, anim, 0)
    if played then Props.waitPhase(ped, anim, anim.attachAt, 2000) end
    local deadline = GetGameTimer() + 4000
    while result == nil and GetGameTimer() < deadline do Wait(0) end
    if state ~= 'taking' then return end
    if not result or not result.ok then
        Props.stop(ped, anim)
        setState('idle')
        if result and result.error == 'missing' then Integrations.notify(L('error_gone'), 'error') end
        return
    end
    spot = captureSpot(coords)
    fetchEdition()
    if not startHolding(true) then return end
    if played then
        Props.waitPhase(ped, anim, 0.9, 1500)
        if state == 'holding' then holdPose(ped) end
    end
end

-- Pocket ------------------------------------------------------------------------

function Paper.stow()
    if state == 'reading' then Paper.closeReading('stow') end
    if state ~= 'holding' then return end
    releaseHeld()
    hideHoldHints()
    setState('pocketed')
    if not pocketHintShown then
        pocketHintShown = true
        Integrations.notify(L('pocket_hint'))
    end
end

function Paper.unpocket()
    if state ~= 'pocketed' then return end
    local ped = PlayerPedId()
    if not onFootAndSteady(ped) then return end
    SetCurrentPedWeapon(ped, UNARMED, true)
    if not edition and not fetching then fetchEdition() end
    startHolding(false)
end

-- Throwing --------------------------------------------------------------------

local function direction(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local c = math.abs(math.cos(x))
    return vector3(-math.sin(z) * c, math.cos(z) * c, math.sin(x))
end

local GRAVITY = 9.81

local function crosshairTarget(ped, range)
    local cam = GetGameplayCamCoord()
    local far = cam + direction(GetGameplayCamRot(2)) * (range + 8.0)
    local probe = StartExpensiveSynchronousShapeTestLosProbe(cam.x, cam.y, cam.z, far.x, far.y, far.z, 1 | 2 | 8, ped, 7)
    local _, hit, point = GetShapeTestResult(probe)
    if hit == 1 or hit == true then return point end
    return far
end

local function throwVelocity(ped, from)
    local speed, lift = tonumber(Config.Throw.speed) or 11.0, tonumber(Config.Throw.lift) or 3.0
    local range = tonumber(Config.Throw.range) or 35.0
    local dir = direction(GetGameplayCamRot(2))
    local fallback = vector3(dir.x * speed, dir.y * speed, dir.z * speed + lift)
    local delta = crosshairTarget(ped, range) - from
    local flat = math.sqrt(delta.x * delta.x + delta.y * delta.y)
    if flat < 1.5 or flat > range then return fallback end
    local t = flat / speed
    return vector3(delta.x / t, delta.y / t, delta.z / t + 0.5 * GRAVITY * t)
end

-- Lets go of the paper with a velocity. The server tracks loose papers so
-- anyone can pick them up; if it refuses, the thrower cleans up locally.
local function release(obj, velocity)
    local ped = PlayerPedId()
    DetachEntity(obj, true, true)
    SetEntityCollision(obj, true, true)
    SetEntityNoCollisionEntity(obj, ped, true)
    ActivatePhysics(obj)
    SetEntityVelocity(obj, velocity.x + 0.0, velocity.y + 0.0, velocity.z + 0.0)
    ApplyForceToEntity(obj, 1, 0.0, 0.0, 0.35, 0.0, 0.18, 0.0, 0, true, true, true, false, true)

    local networked = NetworkGetEntityIsNetworked(obj)
    CreateThread(function()
        local tracked = false
        if networked then
            -- Keep ownership until the server tracks the paper, so an
            -- untracked one is still ours to clean up.
            local netId = ObjToNet(obj)
            SetNetworkIdCanMigrate(netId, false)
            Wait(250)
            tracked = Rpc.call('thrown', { netId = netId }, 4000).ok
            if tracked then SetNetworkIdCanMigrate(netId, true) end
        end
        if not tracked then
            Wait(math.floor((tonumber(Config.Throw.lifetime) or 300) * 1000))
            Props.delete(obj)
        end
    end)
end

-- A networked copy of the paper exactly where the weapon in hand is, to throw
-- or drop. Without `canWait` it never yields, so the weapon can leave the hand
-- in the same frame.
local function spawnLoose(ped, canWait)
    local spec, hash = Props.pick(Config.Props.held)
    if not spec then return nil end
    if not HasModelLoaded(hash) and not (canWait and Props.loadModel(hash, 1000)) then return nil end
    local from = GetCurrentPedWeaponEntityIndex(ped, 0)
    local pos, rot
    if from ~= 0 and DoesEntityExist(from) then
        pos, rot = GetEntityCoords(from), GetEntityRotation(from, 2)
    else
        pos, rot = GetPedBoneCoords(ped, 57005, 0.0, 0.0, 0.0), GetEntityRotation(ped, 2)
    end
    local obj = CreateObject(hash, pos.x + 0.0, pos.y + 0.0, pos.z + 0.0, true, true, false)
    if obj == 0 then return nil end
    SetEntityRotation(obj, rot.x + 0.0, rot.y + 0.0, rot.z + 0.0, 2, true)
    return obj
end

function Paper.throw()
    if state ~= 'holding' or not Config.Throw.enabled then return end
    local ped = PlayerPedId()
    if not onFootAndSteady(ped) or not inHand() then return end
    setState('throwing')
    hideHoldHints()
    local anim = Config.Anims.throw

    if not IsPlayerFreeAiming(PlayerId()) then SetEntityHeading(ped, GetGameplayCamRot(2).z + 0.0) end
    Props.stop(ped, Config.Anims.hold)
    if Props.play(ped, anim, 48) then Props.waitPhase(ped, anim, anim.releaseAt, 1200) end
    if state ~= 'throwing' then return end

    local obj = held
    held = nil
    if armed then
        obj = spawnLoose(ped, true)
        if state ~= 'throwing' then return Props.delete(obj) end
        -- No loose copy (entity limit): the paper stays in hand.
        if not obj then return setState('holding') end
        disarm()
    end
    if obj and DoesEntityExist(obj) then release(obj, throwVelocity(ped, GetEntityCoords(obj))) end
    dropEdition()
    setState('idle')
end

-- Knocked over or killed: the paper falls where you are.
drop = function()
    hideHoldHints()
    local obj = held
    held = nil
    if armed then
        obj = Config.Throw.enabled and spawnLoose(PlayerPedId(), false) or nil
        disarm()
    end
    dropEdition()
    setState('idle')
    if obj and DoesEntityExist(obj) then
        if Config.Throw.enabled then release(obj, vector3(0.0, 0.0, 0.5)) else Props.delete(obj) end
    end
end

-- Reading ---------------------------------------------------------------------

local WEATHER = {
    'EXTRASUNNY', 'CLEAR', 'CLOUDS', 'OVERCAST', 'RAIN', 'THUNDER', 'CLEARING', 'SMOG',
    'FOGGY', 'XMAS', 'SNOW', 'SNOWLIGHT', 'BLIZZARD', 'HALLOWEEN', 'NEUTRAL',
}
local weatherByHash = {}
for _, name in ipairs(WEATHER) do weatherByHash[joaat(name) & 0xFFFFFFFF] = name end

local function currentWeather()
    return weatherByHash[GetPrevWeatherTypeHashName() & 0xFFFFFFFF] or 'CLEAR'
end

local function releaseHeadshot()
    if headshot then
        UnregisterPedheadshot(headshot)
        headshot = nil
    end
end

local function requestHeadshot()
    if not Config.Reading.headshot then return end
    releaseHeadshot()
    local handle = RegisterPedheadshotTransparent(PlayerPedId())
    headshot = handle
    CreateThread(function()
        local deadline = GetGameTimer() + 4000
        while headshot == handle and GetGameTimer() < deadline do
            if IsPedheadshotReady(handle) and IsPedheadshotValid(handle) then
                local txd = GetPedheadshotTxdString(handle)
                Nui.send('portrait', { url = ('https://nui-img/%s/%s'):format(txd, txd) })
                return
            end
            Wait(100)
        end
    end)
end

local function readingLoop()
    CreateThread(function()
        while state == 'reading' do
            DisableAllControlActions(0)
            if Config.Reading.hideHud then HideHudAndRadarThisFrame() end
            local ped = PlayerPedId()
            if not onFootAndSteady(ped) then
                Paper.closeReading('lost')
                break
            end
            Wait(0)
        end
    end)
end

function Paper.read()
    if state ~= 'holding' then return end
    local ped = PlayerPedId()
    if not onFootAndSteady(ped) then return end
    if not Nui.ready then
        Integrations.notify(L('error_presses'), 'error')
        return
    end
    setState('reading')
    hideHoldHints()

    -- The edition normally arrived while the paper was being taken.
    local deadline = GetGameTimer() + 4000
    while not edition and state == 'reading' and GetGameTimer() < deadline do
        if not fetching then fetchEdition() end
        Wait(50)
    end
    if state ~= 'reading' then return end
    if not edition then
        Integrations.notify(L('error_presses'), 'error')
        setState('holding')
        return
    end

    releaseHeld()
    readProp = Props.attach(ped, Config.Props.reading, true)
    Props.play(ped, Config.Anims.read, 1)

    Nui.send('open', {
        edition = edition,
        reader = {
            name = Integrations.playerName(),
            spot = spot,
            weather = currentWeather(),
            hour = GetClockHours(),
            minute = GetClockMinutes(),
            accent = Integrations.accent(),
            sound = Config.Reading.sound == false and 0 or 1,
        },
        strings = LTable('ui'),
    })
    SetNuiFocus(true, true)
    if Config.Reading.blur then TriggerScreenblurFadeIn(300.0) end
    Integrations.hideHud(true)
    requestHeadshot()
    readingLoop()
end

-- reason: 'nui' (closed from the paper), 'stow', 'lost' (knocked out of it),
-- 'stop' (resource stopping).
function Paper.closeReading(reason)
    if state ~= 'reading' then return end
    SetNuiFocus(false, false)
    if reason ~= 'nui' then Nui.send('close') end
    if reason == 'nui' then
        -- Esc closes the paper on key-up; keep the pause menu from catching the tail of it.
        CreateThread(function()
            local stopAt = GetGameTimer() + 500
            while GetGameTimer() < stopAt do
                DisableControlAction(0, 199, true)
                DisableControlAction(0, 200, true)
                Wait(0)
            end
        end)
    end
    if Config.Reading.blur then TriggerScreenblurFadeOut(250.0) end
    Integrations.hideHud(false)
    releaseHeadshot()

    local ped = PlayerPedId()
    Props.stop(ped, Config.Anims.read)
    Props.delete(readProp)
    readProp = nil

    if reason == 'stop' then
        setState('idle')
    elseif reason == 'lost' and not steady(ped) then
        setState('idle')
        dropEdition()
    else
        startHolding(false)
    end
end

-- NUI actions -------------------------------------------------------------------

Nui.on('close', function()
    Paper.closeReading('nui')
    return { ok = true }
end)

local SOUNDS = { flip = 'Paper_Shuffle', unfold = 'Map_Roll_Down' }
local SOUND_SET = 'DLC_HEIST_PLANNING_BOARD_SOUNDS'

Nui.on('sound', function(data)
    local name = SOUNDS[data.name]
    if not name or state ~= 'reading' or Config.Reading.sound == false then return { ok = false, error = 'generic' } end
    PlaySoundFrontend(-1, name, SOUND_SET, true)
    return { ok = true }
end)

local function forward(action, payload, after)
    if state ~= 'reading' then return { ok = false, error = 'generic' } end
    local result = Rpc.call(action, payload, 6000)
    if result.ok and after and edition then after(result.data or {}) end
    return result
end

Nui.on('placeAd', function(data)
    return forward('placeAd', { category = data.category, text = data.text }, function(res)
        if type(res.ad) == 'table' and type(edition.classifieds) == 'table' then
            table.insert(edition.classifieds, 1, res.ad)
        end
    end)
end)

Nui.on('pullAd', function(data)
    return forward('pullAd', { id = math.tointeger(tonumber(data.id)) }, function()
        for i, ad in ipairs(edition.classifieds or {}) do
            if ad.id == data.id then table.remove(edition.classifieds, i) break end
        end
    end)
end)

Nui.on('printFront', function(data)
    return forward('printFront', {
        kicker = data.kicker, headline = data.headline, deck = data.deck, byline = data.byline, body = data.body,
    }, function(res) edition.stopPress = res.stopPress end)
end)

Nui.on('clearPress', function()
    return forward('clearPress', {}, function() edition.stopPress = nil end)
end)

Nui.on('sendLetter', function(data)
    return forward('sendLetter', { text = data.text, signed = data.signed })
end)

Nui.on('reviewLetter', function(data)
    local id = math.tointeger(tonumber(data.id))
    return forward('reviewLetter', { id = id, verdict = data.verdict }, function(res)
        local pending = edition.pendingLetters or {}
        for i, letter in ipairs(pending) do
            if letter.id == id then table.remove(pending, i) break end
        end
        if type(res.letter) == 'table' and type(edition.letters) == 'table' then
            table.insert(edition.letters, 1, res.letter)
            while #edition.letters > 2 do table.remove(edition.letters) end
        end
    end)
end)

RegisterNetEvent('cortex-newspaper:newsflash', function(headline)
    if type(headline) ~= 'string' or headline == '' then return end
    Integrations.notify(L('newsflash_body', headline), 'info', L('newsflash_title'))
end)

-- Controls ----------------------------------------------------------------------

RegisterCommand(COMMANDS.use, function()
    if state == 'holding' then
        CreateThread(Paper.read)
    elseif state == 'idle' or state == 'pocketed' then
        local target = Stands and Stands.target()
        if target then
            Stands.release()
            CreateThread(function() target.act(target.entity) end)
        end
    end
end, false)

RegisterCommand(COMMANDS.throw, function()
    if state == 'holding' then CreateThread(Paper.throw) end
end, false)

RegisterCommand(COMMANDS.stow, function()
    if state == 'holding' then Paper.stow() end
end, false)

RegisterCommand('newspaper', function()
    if state == 'pocketed' then
        CreateThread(Paper.unpocket)
    elseif state == 'idle' then
        Integrations.notify(L('no_paper', Config.Paper.name))
    end
end, false)

RegisterKeyMapping(COMMANDS.use, L('key_use'), 'keyboard', Config.Keys.use)
RegisterKeyMapping(COMMANDS.throw, L('key_throw'), 'keyboard', Config.Keys.throw)
RegisterKeyMapping(COMMANDS.stow, L('key_stow'), 'keyboard', Config.Keys.stow)

-- While a paper is in hand: drop it when knocked down, put it away when a
-- weapon comes out, and pause the grip pose in vehicles.
local function watchWeapon(ped, inVehicle)
    if IsEntityDead(ped) or IsPedRagdoll(ped) then
        drop()
    elseif ped ~= armed.ped or not HasPedGotWeapon(ped, weaponHash, false) then
        -- Taken by a respawn or another script: it goes back in the pocket.
        log('paper weapon left the hand')
        Paper.stow()
    elseif IsPedSwimming(ped) then
        Paper.stow()
    elseif not inVehicle then
        local selected = GetSelectedPedWeapon(ped)
        if sameHash(selected, weaponHash) then
            armed.seated = nil
        elseif GetGameTimer() - armed.at < GRACE_MS or armed.seated and sameHash(selected, UNARMED) then
            -- Mid-draw, or GTA put it away for a seat: take it back out.
            SetCurrentPedWeapon(ped, weaponHash, true)
            if armed.seated then armed.seated, armed.at = nil, GetGameTimer() end
        else
            Paper.stow()
        end
    end
end

CreateThread(function()
    local inVehicle = false
    while true do
        if state == 'holding' then
            local ped = PlayerPedId()
            if armed then
                local nowInVehicle = IsPedInAnyVehicle(ped, false)
                if nowInVehicle and not inVehicle then armed.seated = true end
                inVehicle = nowInVehicle
                watchWeapon(ped, nowInVehicle)
            elseif not held or not DoesEntityExist(held) then
                held = nil
                dropEdition()
                setState('idle')
            elseif IsEntityDead(ped) or IsPedRagdoll(ped) then
                drop()
            elseif IsPedSwimming(ped) or GetSelectedPedWeapon(ped) ~= UNARMED then
                Paper.stow()
            else
                local nowInVehicle = IsPedInAnyVehicle(ped, false)
                if nowInVehicle ~= inVehicle then
                    inVehicle = nowInVehicle
                    if nowInVehicle then Props.stop(ped, Config.Anims.hold) else holdPose(ped) end
                end
            end
            Wait(200)
        else
            inVehicle = false
            Wait(500)
        end
    end
end)

-- Calibration -------------------------------------------------------------------

if Config.Debug then
    -- /newspaper_offset held|reading x y z rx ry rz
    RegisterCommand('newspaper_offset', function(_, args)
        local which = args[1] == 'reading' and 'reading' or 'held'
        local obj = which == 'reading' and readProp or held
        local spec = Props.pick(Config.Props[which])
        local n = {}
        for i = 2, 7 do n[#n + 1] = tonumber(args[i]) or 0.0 end
        if which == 'held' and armed then
            return print('[cortex-newspaper] the paper is held as a weapon; set Config.Props.weapon = false to line up the prop')
        end
        if not obj or not spec then return print('[cortex-newspaper] hold or read a paper first') end
        spec.offset = vector3(n[1], n[2], n[3])
        spec.rotation = vector3(n[4], n[5], n[6])
        DetachEntity(obj, false, false)
        Props.attachTo(obj, PlayerPedId(), spec)
        print(('[cortex-newspaper] { model = \'%s\', bone = %d, offset = vec3(%.3f, %.3f, %.3f), rotation = vec3(%.3f, %.3f, %.3f) },')
            :format(spec.model, spec.bone, n[1], n[2], n[3], n[4], n[5], n[6]))
    end, false)
end

-- Cleanup runs synchronously so a stop never leaves focus, blur or props behind.
AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    SetNuiFocus(false, false)
    hideHoldHints()
    if state == 'reading' then
        TriggerScreenblurFadeOut(0.0)
        Integrations.hideHud(false)
    end
    releaseHeadshot()
    local ped = PlayerPedId()
    Props.stop(ped, Config.Anims.read)
    Props.stop(ped, Config.Anims.hold)
    Props.delete(readProp)
    Props.delete(held)
    disarm()
end)
