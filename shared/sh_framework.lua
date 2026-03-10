Framework = nil

local TAG       = '^2[kxs-scoreboard]^7 '
local TAG_WARN  = '^1[kxs-scoreboard]^7 '
local TAG_DEBUG = '^3[kxs-scoreboard]^7 '

local FRAMEWORKS = {
    { resource = 'qbx_core',    name = 'qbox'   },
    { resource = 'qb-core',     name = 'qbcore' },
    { resource = 'es_extended', name = 'esx'    },
}

function DebugPrint(...)
    if Config.Debug then
        print(TAG_DEBUG, ...)
    end
end

CreateThread(function()
    if Config.Framework ~= 'auto' then
        Framework = Config.Framework
        print(TAG .. 'Framework set to: ' .. tostring(Framework))
        return
    end

    for _, fw in ipairs(FRAMEWORKS) do
        if GetResourceState(fw.resource) == 'started' then
            Framework = fw.name
            print(TAG .. 'Detected framework: ' .. fw.name)
            return
        end
    end

    print(TAG_WARN .. 'No supported framework detected!')
end)

function GetEnabledJobCategories()
    local enabled = {}
    for _, category in ipairs(Config.JobCategories) do
        if category.enabled ~= false then
            enabled[#enabled + 1] = category
        end
    end
    return enabled
end
