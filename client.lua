Config = Config or {}

if type(vec3) ~= 'function' then
    function vec3(x, y, z) return vector3(x, y, z) end
end

local ESX, QBCore = nil, nil

CreateThread(function()
    pcall(function() ESX = exports['es_extended']:getSharedObject() end)
    if not ESX then pcall(function() ESX = exports.es_extended:getSharedObject() end) end
    pcall(function() QBCore = exports['qb-core']:GetCoreObject() end)
end)

local inZone = false
local currentZoneIndex = nil
local cachedJob = nil
local uiVisible = false

-- anti-flicker window (ms) during which we keep UNARMED + hide model
local forceUnarmedUntil = 0
local function now() return GetGameTimer() end

-- === CHAT SUGGESTION ===
CreateThread(function()
    -- remove confusing suggestion from other resources if present
    TriggerEvent('chat:removeSuggestion', '/setjob')
    -- add our suggestion: /setsafezone [radius]
    TriggerEvent('chat:addSuggestion',
        '/setsafezone',
        'Create a persistent Safe Zone at your current position',
        {
            { name = 'radius', help = 'Radius in meters (default 100)' }
        }
    )
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        TriggerEvent('chat:removeSuggestion', '/setsafezone')
    end
end)

-- ===== RECEIVE ZONES FROM SERVER =====
RegisterNetEvent('rv_safezone:updateZones', function(zones)
    if type(zones) == 'table' then
        local fixed = {}
        for _, z in ipairs(zones) do
            local c = z.coords
            local v = c
            if type(c) == 'table' and c.x and c.y and c.z then
                v = vec3(c.x, c.y, c.z)
            elseif type(c) == 'table' and #c == 3 then
                v = vec3(c[1], c[2], c[3])
            end
            table.insert(fixed, { coords = v, radius = z.radius or 100.0 })
        end
        Config.SafeZones = fixed
    end
end)

-- ask server for current zones on start & after 2s (fallback)
CreateThread(function()
    TriggerServerEvent('rv_safezone:requestZones')
    Wait(2000)
    TriggerServerEvent('rv_safezone:requestZones')
end)

-- ===== JOB HELPERS =====
local function getJobName()
    if cachedJob then return cachedJob end
    if ESX and ESX.PlayerData and ESX.PlayerData.job and ESX.PlayerData.job.name then
        return string.lower(ESX.PlayerData.job.name)
    end
    if QBCore and QBCore.Functions and QBCore.Functions.GetPlayerData then
        local pd = QBCore.Functions.GetPlayerData()
        if pd and pd.job and pd.job.name then
            return string.lower(pd.job.name)
        end
    end
    return nil
end

local function IsPolice(jobName)
    local j = jobName or getJobName()
    if not j then return false end
    for _, v in ipairs(Config.PoliceJobs or {}) do
        if j == string.lower(v) then return true end
    end
    return false
end

local function IsRestrictedCivilByList(jobName)
    local j = jobName or getJobName()
    if not j then return false end
    for _, v in ipairs(Config.RestrictedJobs or {}) do
        if j == string.lower(v) then return true end
    end
    return false
end

local function IsRestricted(jobName)
    if IsPolice(jobName) then return false end
    if Config.RestrictAllNonPolice ~= false then
        return true
    end
    return IsRestrictedCivilByList(jobName)
end

-- ===== UI =====
local function showZoneUI()
    if not Config.ShowTextUI then return end
    if Config.UseOxLib and lib and lib.showTextUI then
        local header = (Config.UIName and (Config.UIName .. ' — ') or '') .. ((Config.Text and Config.Text.inZone) or 'SAFE ZONE')
        lib.showTextUI(header, {
            position = 'top-center',
            icon = 'shield',
            style = { borderRadius = 12, padding = '8px 14px', fontSize = 16, marginTop = (Config.UIMarginTop or 12) }
        })
        uiVisible = true
    end
end

local function hideZoneUI()
    if not Config.ShowTextUI then return end
    if uiVisible and Config.UseOxLib and lib and lib.hideTextUI then
        lib.hideTextUI()
        uiVisible = false
    end
end

CreateThread(function()
    while true do
        if not inZone and uiVisible then hideZoneUI() end
        Wait(500)
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() then
        hideZoneUI()
    end
end)

-- ===== ZONE DETECTION =====
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local found, zoneIndex = false, nil

        for i, z in ipairs(Config.SafeZones or {}) do
            if #(coords - z.coords) <= (z.radius or 100.0) then
                found = true
                zoneIndex = i
                break
            end
        end

        if found and not inZone then
            inZone = true
            currentZoneIndex = zoneIndex
            showZoneUI()
        elseif not found and inZone then
            inZone = false
            currentZoneIndex = nil
            hideZoneUI()
            if Config.ShowEnterLeaveNotify and lib and lib.notify then
                lib.notify({ title = 'SafeZone', description = (Config.Text and Config.Text.leftZone) or 'You left the safe zone', type = 'inform' })
            end
        end

        Wait(Config.CheckInterval or 200)
    end
end)

-- ===== RESTRICTIONS + ANTI-FLICKER =====
CreateThread(function()
    local UNARMED = joaat('WEAPON_UNARMED')
    while true do
        local sleep = 400
        if inZone then
            local ped = PlayerPedId()
            local player = PlayerId()
            local restricted = IsRestricted()

            if restricted then
                sleep = 0
                if IsDisabledControlJustPressed(0, 37) or IsDisabledControlJustPressed(0, 16) or IsDisabledControlJustPressed(0, 17) then
                    forceUnarmedUntil = now() + (Config.HolsterEnforceMs or 2500)
                end
                SetPedCanSwitchWeapon(ped, false)
                if SetWeaponsNoAutoswap then SetWeaponsNoAutoswap(true) end
                if GetSelectedPedWeapon(ped) ~= UNARMED or now() < forceUnarmedUntil then
                    SetCurrentPedWeapon(ped, UNARMED, true)
                    SetPedCurrentWeaponVisible(ped, false, true, true, true)
                end
                DisableControlAction(0, 37, true)
                DisableControlAction(0, 16, true)
                DisableControlAction(0, 17, true)
                DisableControlAction(0, 14, true)
                DisableControlAction(0, 15, true)
                DisableControlAction(0, 261, true)
                DisableControlAction(0, 262, true)
                for k=157,165 do DisableControlAction(0, k, true) end
                DisableControlAction(0, 24, true)
                DisableControlAction(0, 25, true)
                DisableControlAction(0, 142, true)
                DisableControlAction(0, 257, true)
                DisableControlAction(0, 263, true)
                DisableControlAction(0, 264, true)
                DisableControlAction(0, 140, true)
                DisableControlAction(0, 141, true)
                DisableControlAction(0, 143, true)
                DisableControlAction(0, 45, true)
                DisableControlAction(0, 80, true)
                DisableControlAction(0, 81, true)
                DisableControlAction(0, 82, true)
                if Config.BlockDriveBy then SetPlayerCanDoDriveBy(player, false) end
                DisablePlayerFiring(player, true)
                SetPedCanBeTargetted(ped, false)
                SetPedDropsWeaponsWhenDead(ped, false)
                if Config.GodmodeInZone then SetEntityInvincible(ped, true) ClearPedBloodDamage(ped) end
            else
                SetPedCanSwitchWeapon(ped, true)
                if SetWeaponsNoAutoswap then SetWeaponsNoAutoswap(false) end
                SetPedCurrentWeaponVisible(ped, true, true, true, true)
                SetPlayerCanDoDriveBy(player, true)
                SetPedCanBeTargetted(ped, true)
                SetEntityInvincible(ped, false)
            end
        else
            sleep = 600
        end
        Wait(sleep)
    end
end)

-- ox_inventory weapon hook
RegisterNetEvent('ox_inventory:currentWeapon', function(data)
    if not data or not data.name then return end
    if not inZone then return end
    if not IsRestricted() then return end
    local ped = PlayerPedId()
    local UNARMED = joaat('WEAPON_UNARMED')
    forceUnarmedUntil = now() + (Config.HolsterEnforceMs or 2500)
    SetCurrentPedWeapon(ped, UNARMED, true)
    SetPedCurrentWeaponVisible(ped, false, true, true, true)
end)

-- job change handlers
RegisterNetEvent('esx:setJob', function(job) if job and job.name then cachedJob = string.lower(job.name) end end)
RegisterNetEvent('esx:playerLoaded', function(xPlayer) if xPlayer and xPlayer.job and xPlayer.job.name then cachedJob = string.lower(xPlayer.job.name) end end)
RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job) if job and job.name then cachedJob = string.lower(job.name) end end)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    if QBCore and QBCore.Functions then
        local pd = QBCore.Functions.GetPlayerData()
        if pd and pd.job and pd.job.name then cachedJob = string.lower(pd.job.name) end
    end
end)
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function() cachedJob = nil end)
