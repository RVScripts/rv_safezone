local ZONES_FILE = 'zones.json'
local zones = {}

local function loadZones()
    local data = LoadResourceFile(GetCurrentResourceName(), ZONES_FILE)
    if data and #data > 0 then
        local ok, parsed = pcall(json.decode, data)
        if ok and type(parsed) == 'table' then
            zones = parsed
            print(('[rv_safezone] Loaded %d zones from %s'):format(#zones, ZONES_FILE))
            return
        end
    end
    zones = {}
    print('[rv_safezone] No zones file found; starting with empty list')
end

local function saveZones()
    local ok, data = pcall(json.encode, zones)
    if ok and data then
        SaveResourceFile(GetCurrentResourceName(), ZONES_FILE, data, -1)
        print(('[rv_safezone] Saved %d zones to %s'):format(#zones, ZONES_FILE))
    else
        print('[rv_safezone] ERROR: failed to encode zones JSON')
    end
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    loadZones()
end)

RegisterNetEvent('rv_safezone:requestZones', function()
    local src = source
    TriggerClientEvent('rv_safezone:updateZones', src, zones)
end)

-- Server-side /setsafezone <radius> (default 100)
RegisterCommand('setsafezone', function(src, args, raw)
    local radius = tonumber(args[1]) or 100.0
    if src == 0 then
        print('This command must be run by a player in-game.')
        return
    end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return end
    local x, y, z = table.unpack(GetEntityCoords(ped))
    zones[#zones+1] = { coords = { x = x, y = y, z = z }, radius = radius }
    saveZones()
    -- broadcast new list
    TriggerClientEvent('rv_safezone:updateZones', -1, zones)
    -- feedback to caller
    TriggerClientEvent('chat:addMessage', src, { args = { '^2SafeZone', ('Added zone @ (%.1f, %.1f, %.1f) radius %.1f'):format(x, y, z, radius) } })
end, false)
