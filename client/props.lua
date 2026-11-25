-- Prop and animation helpers. Native parameters are coerced at the call
-- site: floats for positions, rotations and blend speeds, ints for flags.
Props = {}

local function wait(check, timeout)
    local deadline = GetGameTimer() + timeout
    while not check() do
        if GetGameTimer() > deadline then return false end
        Wait(0)
    end
    return true
end

function Props.loadModel(hash, timeout)
    if not IsModelInCdimage(hash) then return false end
    RequestModel(hash)
    return wait(function() return HasModelLoaded(hash) end, timeout or 4000)
end

function Props.loadDict(dict, timeout)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    return wait(function() return HasAnimDictLoaded(dict) end, timeout or 4000)
end

-- First entry whose model exists in this game build.
function Props.pick(list)
    for _, spec in ipairs(list or {}) do
        local hash = joaat(spec.model)
        if IsModelInCdimage(hash) then return spec, hash end
    end
    return nil
end

function Props.attachTo(obj, ped, spec)
    local o, r = spec.offset, spec.rotation
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, math.floor(spec.bone)),
        o.x + 0.0, o.y + 0.0, o.z + 0.0, r.x + 0.0, r.y + 0.0, r.z + 0.0,
        true, true, false, true, 1, true)
end

-- Creates the first available prop from `list` and attaches it to the ped.
-- Networked props are seen by everyone nearby.
function Props.attach(ped, list, networked)
    local spec, hash = Props.pick(list)
    if not spec or not Props.loadModel(hash) then return nil end
    local at = GetEntityCoords(ped)
    local obj = CreateObject(hash, at.x + 0.0, at.y + 0.0, at.z - 1.0, networked == true, true, false)
    SetModelAsNoLongerNeeded(hash)
    if obj == 0 then return nil end
    if networked and NetworkGetEntityIsNetworked(obj) then
        SetNetworkIdCanMigrate(ObjToNet(obj), false)
    end
    SetEntityCollision(obj, false, false)
    Props.attachTo(obj, ped, spec)
    return obj, spec
end

-- DeleteEntity silently fails on attached objects, so detach first.
function Props.delete(obj)
    if not obj or obj == 0 or not DoesEntityExist(obj) then return end
    if IsEntityAttached(obj) then DetachEntity(obj, false, false) end
    SetEntityAsMissionEntity(obj, true, true)
    DeleteEntity(obj)
    if DoesEntityExist(obj) then DeleteObject(obj) end
end

function Props.play(ped, anim, flag, duration)
    if not anim or not Props.loadDict(anim.dict) then return false end
    local blend = anim.blend or 4.0
    TaskPlayAnim(ped, anim.dict, anim.clip, blend, -4.0, math.floor(duration or -1), math.floor(flag), anim.from or 0.0, false, false, false)
    return true
end

function Props.stop(ped, anim)
    if anim and IsEntityPlayingAnim(ped, anim.dict, anim.clip, 3) then
        StopAnimTask(ped, anim.dict, anim.clip, 2.0)
    end
end

-- Waits until the clip reaches `phase` (0 to 1). False on timeout or when the
-- clip stops playing after it started.
function Props.waitPhase(ped, anim, phase, timeout)
    local started = false
    local deadline = GetGameTimer() + timeout
    while GetGameTimer() < deadline do
        if IsEntityPlayingAnim(ped, anim.dict, anim.clip, 3) then
            if not started and anim.speed then SetEntityAnimSpeed(ped, anim.dict, anim.clip, anim.speed + 0.0) end
            started = true
            if GetEntityAnimCurrentTime(ped, anim.dict, anim.clip) >= phase then return true end
        elseif started then
            return false
        end
        Wait(0)
    end
    return false
end
