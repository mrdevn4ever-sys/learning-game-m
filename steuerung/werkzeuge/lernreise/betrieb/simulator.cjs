'use strict';

// Eigene gezielte Diagnose am bereits gebauten Simulator-Projekt. Nur Zahlen
// und feste Testbezeichner ausgeben, niemals das rohe Xcode-Protokoll.
const { auswerten } = require('./auswerten.cjs');
const plan = require('./grenzen-v1.json');
const faelle = [
    'ChnobelTests/AblagemessungTests/betriebsprobeReiseheft()',
    'ChnobelTests/TonpfadTests/betriebsprobeLesetippUndMusik()',
    'ChnobelUITests/BetriebUITests/testBetriebsprobeStartBisLernreise',
    'ChnobelUITests/BetriebUITests/testBetriebsprobeSpeicherBeimWegwechsel'
];

function untersuchen(fall, code, status, baum) {
    if (!faelle.includes(fall) || code !== 0 || status.result !== 'Passed' ||
        status.totalTestCount !== 1 || status.passedTests !== 1 ||
        !Array.isArray(baum.testNodes)) return false;
    const liste = [];
    function knoten(e) {
        liste.push(e);
        if (e.children) e.children.forEach(knoten);
    }
    baum.testNodes.forEach(knoten);
    const tests = liste.filter(e => e.nodeType === 'Test Case');
    if (tests.length !== 1 || tests[0].result !== 'Passed' ||
        liste.some(e => e.nodeType === 'Runtime Warning')) return false;
    const name = fall.replace(/\(\)$/, '');
    const id = String(tests[0].nodeIdentifier).replace(/\(\)$/, '');
    return id === name || id === name.slice(name.indexOf('/') + 1);
}

function messen(sha, temp, ziel, starten) {
    if (!/^[a-f0-9]{40}$/.test(sha) || !/^[0-9A-Fa-f-]{36}$/.test(ziel) ||
        !temp || !temp.startsWith('/')) throw new Error('Konfiguration');
    const zeilen = ['ChnobelBetrieb1|Anfang|' + sha + '|simulator'];
    const fehlgeschlagen = [];
    for (const [nr, test] of faelle.entries()) {
        const pfad = temp + '/betriebsprobe-' + nr + '.xcresult';
        try {
            const lauf = starten('xcodebuild', ['-project', 'produkt/App/Chnobel.xcodeproj',
                '-scheme', 'Chnobel', '-destination', 'platform=iOS Simulator,id=' + ziel,
                '-derivedDataPath', temp + '/DerivedData', '-resultBundlePath', pfad,
                'CODE_SIGNING_ALLOWED=YES', 'CODE_SIGN_IDENTITY=-', '-parallel-testing-enabled', 'NO',
                '-only-testing:' + test, 'test-without-building']);
            function lesen(art) {
                const r = starten('xcrun', ['xcresulttool', 'get', 'test-results', art, '--path', pfad]);
                if (r.status !== 0) throw new Error('Ergebnisdatei');
                return JSON.parse(r.stdout);
            }
            if (!untersuchen(test, lauf.status, lesen('summary'), lesen('tests'))) fehlgeschlagen.push(test);
            const art = [['sichern', 'lesen', 'datei'], ['stimme', 'wiederholen', 'musik'], ['start'], []][nr];
            for (const s of lauf.stdout.split(/\r?\n/)) {
                const pos = s.indexOf('ChnobelBetrieb1|');
                if (pos < 0) continue;
                const zeile = s.slice(pos);
                if (!art.includes(zeile.split('|')[2])) throw new Error('Andere Testquelle');
                zeilen.push(zeile);
            }
        } catch {
            if (!fehlgeschlagen.includes(test)) fehlgeschlagen.push(test);
        }
    }
    zeilen.push('ChnobelBetrieb1|Ende|' + sha + '|simulator');
    let messung = null;
    try { messung = auswerten(plan, sha, 'simulator', zeilen.join('\n')); } catch { /* bleibt offen */ }
    return { fehlgeschlagen, messung, diagnoseOK: fehlgeschlagen.length === 0 && messung !== null && !messung.auffällig,
        freigabe: false };
}

module.exports = { messen, untersuchen, faelle };
if (require.main === module) {
    const { spawnSync } = require('node:child_process');
    const sha = process.argv[2];
    function starten(cmd, args) {
        return spawnSync(cmd, args, { encoding: 'utf8', timeout: cmd === 'xcodebuild' ? 600000 : 30000,
            maxBuffer: 64 * 1024 * 1024 });
    }
    function stand() {
        const r = starten('git', ['rev-parse', 'HEAD']);
        const s = starten('git', ['status', '--porcelain', '--untracked-files=no']);
        if (r.status !== 0 || r.stdout.trim() !== sha || s.status !== 0 || s.stdout.trim()) {
            throw new Error('Geänderte Quelle');
        }
    }
    try {
        stand();
        const ergebnis = messen(sha, process.env.RUNNER_TEMP, process.env.IPAD_ID, starten);
        stand();
        console.log(JSON.stringify(ergebnis));
        if (!ergebnis.diagnoseOK) process.exitCode = 1;
    } catch {
        console.error('Betriebsprobe ohne verwertbare Quellenbindung.');
        process.exitCode = 2;
    }
}
