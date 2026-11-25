-- Server requests and the NUI bridge.

Rpc = {}

local pending, nextId = {}, 0

-- Sends a request and waits for its one reply. Must run inside a thread.
-- A missing reply resolves as { ok = false, error = 'timeout' }.
function Rpc.call(action, payload, timeout)
    nextId = nextId % 0x7FFFFFFF + 1
    local id = nextId
    local p = promise.new()
    pending[id] = p
    TriggerServerEvent('cortex-newspaper:' .. action, id, payload or {})
    SetTimeout(timeout or 6000, function()
        if pending[id] then
            pending[id] = nil
            p:resolve({ ok = false, error = 'timeout' })
        end
    end)
    return Citizen.Await(p)
end

RegisterNetEvent('cortex-newspaper:reply', function(id, result)
    local p = pending[id]
    if not p then return end
    pending[id] = nil
    p:resolve(type(result) == 'table' and result or { ok = false, error = 'generic' })
end)

Nui = { ready = false }

function Nui.send(kind, payload)
    payload = payload or {}
    payload.type = kind
    SendNUIMessage(payload)
end

-- Every callback answers exactly once, including when the handler throws.
function Nui.on(name, handler)
    RegisterNUICallback(name, function(data, cb)
        local ok, result = pcall(handler, type(data) == 'table' and data or {})
        if not ok then
            print(('[cortex-newspaper] NUI %s failed: %s'):format(name, tostring(result)))
            result = { ok = false, error = 'generic' }
        end
        cb(type(result) == 'table' and result or { ok = true })
    end)
end

Nui.on('ready', function()
    Nui.ready = true
    return { ok = true }
end)
