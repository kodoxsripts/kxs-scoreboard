(function () {
    'use strict';

    var rootStyle = document.documentElement.style;
    rootStyle.background = 'transparent';
    rootStyle.backgroundColor = 'transparent';
    document.body.style.background = 'transparent';
    document.body.style.backgroundColor = 'transparent';
    try { if (window.frameElement) window.frameElement.style.background = 'transparent'; } catch (_) {}

    var DOM = {};
    var IDS = [
        'scoreboard', 'sb-logo', 'sb-logo-img', 'sb-server-name', 'sb-count-num',
        'sb-player-count', 'sb-jobs', 'sb-credit', 'sb-credit-text', 'sb-credit-ping-val',
        'sb-ping-dot', 'sb-stats', 'val-time', 'val-fps', 'val-ping'
    ];
    for (var i = 0; i < IDS.length; i++) {
        var key = IDS[i].replace(/-([a-z])/g, function (_, c) { return c.toUpperCase(); });
        DOM[key] = document.getElementById(IDS[i]);
    }

    var config = null;
    var isVisible = false;
    var prevCounts = {};
    var hideTimeout = null;
    var PING_CLASSES = ['ping-good', 'ping-med', 'ping-bad'];

    window.addEventListener('message', function (event) {
        var d = event.data;
        switch (d.action) {
            case 'setConfig': applyConfig(d.config); break;
            case 'show':      showScoreboard(); break;
            case 'hide':      hideScoreboard(); break;
            case 'update':    updateScoreboard(d.data); break;
        }
    });

    function applyConfig(cfg) {
        config = cfg;

        if (cfg.display) {
            DOM.scoreboard.style.top = cfg.display.topOffset || '1vh';
        }

        if (cfg.branding) {
            DOM.sbServerName.textContent = cfg.branding.serverName || '';

            if (cfg.branding.showLogo && cfg.branding.logo) {
                DOM.sbLogoImg.src = cfg.branding.logo;
                DOM.sbLogo.classList.remove('hidden');
            } else {
                DOM.sbLogo.classList.add('hidden');
            }

            if (cfg.branding.showCredit && cfg.branding.creditText) {
                DOM.sbCreditText.textContent = cfg.branding.creditText;
                DOM.sbCredit.classList.remove('hidden');
            } else {
                DOM.sbCredit.classList.add('hidden');
            }
        }

        if (cfg.colors) {
            var bg = cfg.colors.background || '#0a0e17';
            var border = cfg.colors.border || '#1a2744';
            var muted = cfg.colors.textSecondary || '#4a5568';

            rootStyle.setProperty('--bg', bg);
            rootStyle.setProperty('--border', border);
            rootStyle.setProperty('--primary', cfg.colors.primary || '#3b82f6');
            rootStyle.setProperty('--text-primary', cfg.colors.textPrimary || '#e8edf5');
            rootStyle.setProperty('--text-muted', muted);
            rootStyle.setProperty('--text-dim', lighten(muted, -15));
            rootStyle.setProperty('--surface', lighten(bg, 3));
            rootStyle.setProperty('--surface-border', lighten(border, -10));
            rootStyle.setProperty('--surface-alt', lighten(bg, 5));
            rootStyle.setProperty('--surface-alt-border', lighten(border, 5));
            rootStyle.setProperty('--accent-bg', lighten(bg, 10));
            rootStyle.setProperty('--accent-border', lighten(border, 20));
            rootStyle.setProperty('--ping-good', cfg.colors.pingGood || '#4ade80');
            rootStyle.setProperty('--ping-med', cfg.colors.pingMedium || '#fbbf24');
            rootStyle.setProperty('--ping-bad', cfg.colors.pingBad || '#ef4444');
        }

        if (cfg.jobCategories) buildJobs(cfg.jobCategories);
        if (cfg.performanceStats) configStats(cfg.performanceStats);
    }

    function buildJobs(categories) {
        var frag = document.createDocumentFragment();
        for (var i = 0; i < categories.length; i++) {
            var cat = categories[i];
            var job = document.createElement('div');
            job.className = 'sb-job';
            job.id = 'job-' + cat.id;

            var iconBg = hexToRgba(cat.color, 0.15);
            var iconBorder = hexToRgba(cat.color, 0.35);

            job.innerHTML =
                '<div class="sb-job-icon" style="background:' + iconBg + ';border-color:' + iconBorder + ';color:' + cat.color + ';">' +
                    '<i class="fa-solid ' + cat.icon + '"></i>' +
                '</div>' +
                '<div class="sb-job-text">' +
                    '<span class="sb-job-count" id="cnt-' + cat.id + '">0</span>' +
                    '<span class="sb-job-label">' + cat.label + '</span>' +
                '</div>';

            frag.appendChild(job);
        }
        DOM.sbJobs.innerHTML = '';
        DOM.sbJobs.appendChild(frag);
    }

    function configStats(s) {
        var map = { 'stat-time': s.showTime, 'stat-fps': s.showFPS, 'stat-ping': s.showPing };
        var keys = Object.keys(map);
        for (var i = 0; i < keys.length; i++) {
            var el = document.getElementById(keys[i]);
            if (el) el.style.display = map[keys[i]] ? 'flex' : 'none';
        }

        var dots = DOM.sbStats.querySelectorAll('.sb-stat-dot');
        var visible = DOM.sbStats.querySelectorAll('.sb-stat:not([style*="display: none"])');
        for (var j = 0; j < dots.length; j++) {
            dots[j].style.display = j < visible.length - 1 ? 'block' : 'none';
        }
    }

    function showScoreboard() {
        if (isVisible) return;
        isVisible = true;

        if (hideTimeout) { clearTimeout(hideTimeout); hideTimeout = null; }

        DOM.scoreboard.classList.remove('hidden', 'animate-out');
        if (config && config.display && config.display.animate) {
            DOM.scoreboard.classList.add('animate-in');
        }
    }

    function hideScoreboard() {
        if (!isVisible) return;
        isVisible = false;

        if (config && config.display && config.display.animate) {
            DOM.scoreboard.classList.remove('animate-in');
            DOM.scoreboard.classList.add('animate-out');
            hideTimeout = setTimeout(function () {
                DOM.scoreboard.classList.add('hidden');
                DOM.scoreboard.classList.remove('animate-out');
                hideTimeout = null;
            }, 250);
        } else {
            DOM.scoreboard.classList.add('hidden');
        }
    }

    function updateScoreboard(data) {
        if (!data) return;

        if (data.serverInfo) {
            var p = data.serverInfo.playerCount || 0;
            var m = data.serverInfo.maxPlayers || 64;
            var locale = (config && config.locale && config.locale.players) ? config.locale.players : 'players';
            if (DOM.sbCountNum) DOM.sbCountNum.textContent = p + ' / ' + m;
            if (DOM.sbPlayerCount) {
                var textNode = DOM.sbPlayerCount.lastChild;
                if (textNode && textNode.nodeType === 3) {
                    textNode.textContent = ' ' + locale;
                }
            }
        }

        if (data.jobCounts && config && config.jobCategories) {
            var cats = config.jobCategories;
            for (var i = 0; i < cats.length; i++) {
                var cat = cats[i];
                var el = document.getElementById('cnt-' + cat.id);
                if (!el) continue;

                var newVal = data.jobCounts[cat.id] || 0;
                var oldVal = prevCounts[cat.id] || 0;
                el.textContent = newVal;

                if (newVal !== oldVal) {
                    var card = document.getElementById('job-' + cat.id);
                    if (card) {
                        el.classList.remove('pop');
                        card.classList.remove('glow');
                        void el.offsetWidth;
                        el.classList.add('pop');
                        card.classList.add('glow');
                    }
                }
            }
            prevCounts = {};
            for (var key in data.jobCounts) {
                if (data.jobCounts.hasOwnProperty(key)) {
                    prevCounts[key] = data.jobCounts[key];
                }
            }
        }

        if (data.performance) {
            if (data.performance.time !== undefined && DOM.valTime) {
                DOM.valTime.textContent = data.performance.time;
            }
            if (data.performance.fps !== undefined && DOM.valFps) {
                DOM.valFps.textContent = data.performance.fps;
            }
            if (data.performance.ping !== undefined) {
                var ping = data.performance.ping;
                var cls = pingClass(ping);

                if (DOM.valPing) {
                    DOM.valPing.textContent = ping + 'ms';
                    DOM.valPing.className = 'sb-stat-val ' + cls;
                }
                if (DOM.sbCreditPingVal) {
                    DOM.sbCreditPingVal.textContent = ping + 'ms';
                }
                if (DOM.sbPingDot) {
                    for (var j = 0; j < PING_CLASSES.length; j++) {
                        DOM.sbPingDot.classList.remove(PING_CLASSES[j]);
                    }
                    DOM.sbPingDot.classList.add(cls);
                }
            }
        }
    }

    function pingClass(p) {
        if (p < 50) return 'ping-good';
        if (p < 100) return 'ping-med';
        return 'ping-bad';
    }

    function hexToRgba(hex, alpha) {
        if (!hex || hex.charAt(0) !== '#') return 'rgba(59,130,246,' + alpha + ')';
        var r = parseInt(hex.slice(1, 3), 16);
        var g = parseInt(hex.slice(3, 5), 16);
        var b = parseInt(hex.slice(5, 7), 16);
        return 'rgba(' + r + ',' + g + ',' + b + ',' + alpha + ')';
    }

    function lighten(hex, amount) {
        if (!hex || hex.charAt(0) !== '#') return hex;
        var r = Math.min(255, Math.max(0, parseInt(hex.slice(1, 3), 16) + amount));
        var g = Math.min(255, Math.max(0, parseInt(hex.slice(3, 5), 16) + amount));
        var b = Math.min(255, Math.max(0, parseInt(hex.slice(5, 7), 16) + amount));
        return '#' + ((1 << 24) + (r << 16) + (g << 8) + b).toString(16).slice(1);
    }

    function post(event, data) {
        var resource = window.GetParentResourceName ? window.GetParentResourceName() : 'kxs-scoreboard';
        fetch('https://' + resource + '/' + event, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data || {})
        });
    }

    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && isVisible) post('close');
    });
})();
