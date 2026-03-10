local QBCore = nil
local ESX = nil

CreateThread(function()
    Wait(500)

    if Framework == 'qbcore' then
        QBCore = exports['qb-core']:GetCoreObject()
    elseif Framework == 'esx' then
        ESX = exports.es_extended:getSharedObject()
    end

    DebugPrint('Server initialized - framework: ' .. tostring(Framework))
end)

local jobLookup = {}

local function BuildJobLookup()
    local lookup = {}
    for _, category in ipairs(GetEnabledJobCategories()) do
        for _, job in ipairs(category.jobs) do
            lookup[job] = category.id
        end
    end
    return lookup
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        jobLookup = BuildJobLookup()
    end
end)

jobLookup = BuildJobLookup()

local function GetPlayerJob(player, src)
    if Framework == 'qbox' or Framework == 'qbcore' then
        local pd = player and player.PlayerData
        if pd and pd.job then
            DebugPrint(('%s Player %s: job=%s onduty=%s'):format(
                Framework, tostring(src), tostring(pd.job.name), tostring(pd.job.onduty)))
            return pd.job.name, pd.job.onduty
        end
    elseif Framework == 'esx' then
        local job = player.getJob()
        if job then
            DebugPrint('ESX Player: job=' .. tostring(job.name))
            return job.name, true
        end
    end
    return nil, false
end

local function CountJob(counts, jobName, onDuty)
    if not jobName then return end
    local categoryId = jobLookup[jobName]
    if categoryId and (onDuty == true or onDuty == nil) then
        counts[categoryId] = (counts[categoryId] or 0) + 1
    end
end

local function GetJobCounts()
    local counts = {}
    for _, category in ipairs(GetEnabledJobCategories()) do
        counts[category.id] = 0
    end

    if Framework == 'qbox' then
        for _, src in ipairs(GetPlayers()) do
            local srcNum = tonumber(src)
            if srcNum then
                local ok, player = pcall(exports.qbx_core.GetPlayer, exports.qbx_core, srcNum)
                if ok and player then
                    CountJob(counts, GetPlayerJob(player, srcNum))
                end
            end
        end
    elseif Framework == 'qbcore' and QBCore then
        for src, player in pairs(QBCore.Functions.GetQBPlayers()) do
            CountJob(counts, GetPlayerJob(player, src))
        end
    elseif Framework == 'esx' and ESX then
        for _, player in pairs(ESX.GetExtendedPlayers()) do
            CountJob(counts, GetPlayerJob(player))
        end
    end

    DebugPrint('Job counts: ' .. json.encode(counts))
    return counts
end

local function GetServerInfo()
    return {
        playerCount = GetNumPlayerIndices(),
        maxPlayers = GetConvarInt('sv_maxclients', 64),
    }
end

local function BuildResponse()
    return {
        jobCounts = GetJobCounts(),
        serverInfo = GetServerInfo(),
    }
end

CreateThread(function()
    Wait(1000)

    if Framework == 'qbox' then
        if lib and lib.callback then
            lib.callback.register('kxs-scoreboard:server:getData', function(_)
                return BuildResponse()
            end)
            DebugPrint('QBox callback registered')
        end
    elseif Framework == 'qbcore' and QBCore then
        QBCore.Functions.CreateCallback('kxs-scoreboard:server:getData', function(_, cb)
            cb(BuildResponse())
        end)
        DebugPrint('QBCore callback registered')
    elseif Framework == 'esx' and ESX then
        ESX.RegisterServerCallback('kxs-scoreboard:server:getData', function(_, cb)
            cb(BuildResponse())
        end)
        DebugPrint('ESX callback registered')
    end
end)

RegisterNetEvent('kxs-scoreboard:server:requestData', function()
    local src = source
    if not src or src <= 0 then return end
    TriggerClientEvent('kxs-scoreboard:client:receiveData', src, BuildResponse())
end)

RegisterNetEvent('kxs-scoreboard:server:getPing', function()
    local src = source
    if not src or src <= 0 then return end
    TriggerClientEvent('kxs-scoreboard:client:receivePing', src, GetPlayerPing(src))
end)

exports('GetJobCounts', GetJobCounts)
exports('GetServerInfo', GetServerInfo)
