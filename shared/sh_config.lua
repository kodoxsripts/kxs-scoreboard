Config = {}

Config.Debug = false
Config.Framework = 'auto'
Config.ToggleKey = 'HOME'
Config.UpdateInterval = 5000

Config.Branding = {
    serverName  = 'KodoXScripts',
    logo        = 'img/logo.png',
    showLogo    = true,
    creditText  = 'KXS',
    showCredit  = true,
}

Config.Colors = {
    primary        = '#ffffff',
    background     = '#111111',
    border         = '#1a1a1a',
    textPrimary    = '#ffffff',
    textSecondary  = '#555555',
    pingGood       = '#4ade80',
    pingMedium     = '#fbbf24',
    pingBad        = '#ef4444',
}

Config.JobCategories = {
    {
        id      = 'police',
        label   = 'Police',
        enabled = true,
        icon    = 'fa-shield-halved',
        color   = '#3b82f6',
        jobs    = { 'police', 'sheriff', 'sasp', 'bcso', 'lspd', 'highway' },
    },
    {
        id      = 'military',
        label   = 'Military',
        enabled = false,
        icon    = 'fa-star',
        color   = '#22c55e',
        jobs    = { 'military', 'national_guard', 'army', 'marines' },
    },
    {
        id      = 'ems',
        label   = 'Ambulance',
        enabled = true,
        icon    = 'fa-heart-pulse',
        color   = '#f97316',
        jobs    = { 'ambulance', 'ems', 'doctor', 'paramedic', 'fire', 'firefighter' },
    },
    {
        id      = 'mechanic',
        label   = 'Mechanic',
        enabled = true,
        icon    = 'fa-wrench',
        color   = '#6000fa',
        jobs    = { 'mechanic', 'bennys', 'tuner', 'lscustoms', 'hayes', 'ottos', 'harmony' },
    },
    {
        id      = 'taxi',
        label   = 'Taxi',
        enabled = true,
        icon    = 'fa-taxi',
        color   = '#eab308',
        jobs    = { 'taxi' },
    },
}

Config.PerformanceStats = {
    showFPS      = true,
    showPing     = true,
    showPlayerId = true,
    showTime     = true,
    useRealTime  = false,
}

Config.Display = {
    topOffset    = '1vh',
    borderRadius = '2px',
    animate      = true,
    alwaysVisible = false,
    autoHideDelay = 0,
}

Config.Locale = {
    players = 'players',
    fps     = 'FPS',
    ping    = 'PING',
    id      = 'ID',
}
