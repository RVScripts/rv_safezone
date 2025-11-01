Config = Config or {}

-- helper alias if vec3 is missing
if type(vec3) ~= 'function' then
    function vec3(x, y, z) return vector3(x, y, z) end
end

-- === BEHAVIOR ===
-- Restrict everyone who is NOT a police job. If you want to restrict only specific jobs,
-- set this to false and list those jobs in Config.RestrictedJobs below.
Config.RestrictAllNonPolice = true

-- Only used when RestrictAllNonPolice = false
Config.RestrictedJobs = { 'unemployed' }

-- Jobs considered police (exempt from restrictions in the zone).
-- Make sure the names match your framework exactly.
Config.PoliceJobs = { 'police', 'sheriff', 'bcso', 'lspd', 'policija', 'pd' }

-- === UI (ox_lib) ===
Config.UseOxLib = true
Config.ShowTextUI = true                 -- show the banner while inside the zone
Config.ShowEnterLeaveNotify = true       -- show a small notify when leaving
Config.UIMarginTop = 14                  -- small top offset (px)
Config.UIName = 'SAFEZONE UI'            -- prefix title for the banner
Config.Text = {
    inZone    = 'YOU ARE IN A SAFE ZONE — CITY CAMERAS ARE WATCHING',
    leftZone  = 'You left the safe zone'
}

-- === ZONES ===
-- Client will receive zones from the server; this list is only a fallback/default.
Config.SafeZones = {
    { coords = vec3(-267.1, -960.7, 31.2), radius = 100.0 },
}

-- === TUNING ===
Config.CheckInterval   = 200             -- ms between zone checks
Config.GodmodeInZone   = true            -- optional: make player invincible in the zone
Config.BlockDriveBy    = true            -- block drive-by for restricted players
Config.HolsterEnforceMs = 2500           -- anti-flicker enforcement window after draw attempt

-- === DEBUG ===
Config.Debug = false                     -- enables /safezonedebug and some notifications

-- Command handled on the SERVER and persists to zones.json
Config.EnableCommand = true
Config.TempCommandName = 'setsafezone'
