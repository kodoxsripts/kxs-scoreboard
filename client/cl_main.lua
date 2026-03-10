local QBCore = nil
local ESX = nil
local isVisible = false
local lastData = nil
local lastPing = 0
local autoHideTimer = nil
local cachedPlayerId = nil

local FETCH_EVENT = 'kxs-scoreboard:server:requestData'
local PING_EVENT  = 'kxs-scoreboard:server:getPing'
local CB_NAME     = 'kxs-scoreboard:server:getData'

CreateThread(function()
    Wait(500)

    if Framework == 'qbcore' then
        QBCore = exports['qb-core']:GetCoreObject()
    elseif Framework == 'esx' then
        ESX = exports.es_extended:getSharedObject()
    end

    cachedPlayerId = GetPlayerServerId(PlayerId())

    SendNUIMessage({
        action = 'setConfig',
        config = {
            branding = Config.Branding,
            colors = Config.Colors,
            jobCategories = GetEnabledJobCategories(),
            performanceStats = Config.PerformanceStats,
            display = Config.Display,
            locale = Config.Locale,
        }
    })

    if Config.Display.alwaysVisible then
        Wait(1000)
        ShowScoreboard()
    end

    DebugPrint('Client initialized')
end)

local function FetchScoreboardData()
    if Framework == 'qbox' then
        if lib and lib.callback then
            lib.callback(CB_NAME, false, function(data)
                if data then lastData = data end
            end)
        else
            TriggerServerEvent(FETCH_EVENT)
        end
    elseif Framework == 'qbcore' then
        QBCore.Functions.TriggerCallback(CB_NAME, function(data)
            if data then lastData = data end
        end)
    elseif Framework == 'esx' then
        ESX.TriggerServerCallback(CB_NAME, function(data)
            if data then lastData = data end
        end)
    else
        TriggerServerEvent(FETCH_EVENT)
    end
end

RegisterNetEvent('kxs-scoreboard:client:receiveData', function(data)
    if data then lastData = data end
end)

RegisterNetEvent('kxs-scoreboard:client:receivePing', function(ping)
    lastPing = ping or 0
end)

local function GetFPS()
    local ft = GetFrameTime()
    return ft > 0 and math.floor(1 / ft) or 0
end

local function GetTime()
    if Config.PerformanceStats.useRealTime then
        local t = os.date('*t')
        return string.format('%02d:%02d', t.hour, t.min)
    end
    return string.format('%02d:%02d', GetClockHours(), GetClockMinutes())
end

local function BuildPerformanceData()
    local ps = Config.PerformanceStats
    return {
        fps      = ps.showFPS      and GetFPS()         or nil,
        ping     = ps.showPing     and lastPing          or nil,
        playerId = ps.showPlayerId and cachedPlayerId    or nil,
        time     = ps.showTime     and GetTime()         or nil,
    }
end

function ShowScoreboard()
    if isVisible then return end
    isVisible = true

    FetchScoreboardData()
    TriggerServerEvent(PING_EVENT)
    SendNUIMessage({ action = 'show' })

    local delay = Config.Display.autoHideDelay
    if delay > 0 and not Config.Display.alwaysVisible then
        if autoHideTimer then ClearTimeout(autoHideTimer) end
        autoHideTimer = SetTimeout(delay * 1000, function()
            HideScoreboard()
        end)
    end
end

function HideScoreboard()
    if Config.Display.alwaysVisible then return end
    isVisible = false
    SendNUIMessage({ action = 'hide' })

    if autoHideTimer then
        ClearTimeout(autoHideTimer)
        autoHideTimer = nil
    end
end

function ToggleScoreboard()
    if isVisible then
        HideScoreboard()
    else
        ShowScoreboard()
    end
end

local function SendUpdate()
    if not isVisible and not Config.Display.alwaysVisible then return end

    local jc = lastData and lastData.jobCounts or {}
    local si = lastData and lastData.serverInfo or { playerCount = 0, maxPlayers = 64 }

    SendNUIMessage({
        action = 'update',
        data = {
            jobCounts = jc,
            serverInfo = si,
            performance = BuildPerformanceData(),
        }
    })
end

if Config.ToggleKey then
    RegisterKeyMapping('kxs_scoreboard_toggle', 'Toggle Scoreboard', 'keyboard', Config.ToggleKey)
    RegisterCommand('kxs_scoreboard_toggle', function()
        ToggleScoreboard()
    end, false)
end

RegisterCommand('scoreboard', function()
    ToggleScoreboard()
end, false)

RegisterCommand('scoreboard_debug', function()
    print('^3[kxs-scoreboard]^7 isVisible=' .. tostring(isVisible)
        .. ' framework=' .. tostring(Framework)
        .. ' key=' .. tostring(Config.ToggleKey)
        .. ' alwaysVisible=' .. tostring(Config.Display.alwaysVisible)
        .. ' hasData=' .. tostring(lastData ~= nil)
        .. ' ping=' .. tostring(lastPing)
        .. ' id=' .. tostring(cachedPlayerId))
end, false)

CreateThread(function()
    local fetchInterval = Config.UpdateInterval
    local renderInterval = 500
    local nextFetch = 0
    local tick = 0

    while true do
        Wait(renderInterval)
        tick = tick + renderInterval

        if isVisible or Config.Display.alwaysVisible then
            if tick >= nextFetch then
                FetchScoreboardData()
                TriggerServerEvent(PING_EVENT)
                nextFetch = tick + fetchInterval
            end

            if lastData then
                SendUpdate()
            end
        end
    end
end)

RegisterNUICallback('close', function(_, cb)
    HideScoreboard()
    cb('ok')
end)

exports('Show', ShowScoreboard)
exports('Hide', HideScoreboard)
exports('Toggle', ToggleScoreboard)
exports('IsVisible', function() return isVisible end)
