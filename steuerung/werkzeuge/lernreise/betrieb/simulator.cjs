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

// Isolierter UI-Test mit XCTMemoryMetric(application: app). Die Kennung
// ohne Bundle-Zusatz gehört dem Testprozess, nicht der Chnobel-App.
const appMetrik = 'com.apple.dt.XCTMetric_Memory-ch.chnobel.app.';
function passtZumFall(fall, wert) {
    if (typeof wert !== 'string') return false;
    const name = fall.replace(/\(\)$/, '');
    const id = wert.replace(/\(\)$/, '');
    return id === name || id === name.slice(name.indexOf('/') + 1) || id === name.replace('/', '.');
}

function inByte(kb) {
    if (typeof kb !== 'number' || !Number.isFinite(kb) || kb <= 0) throw new Error('Speicherwert');
    // XCTest gibt dezimale kB aus. Bruchteile von Bytes aufrunden.
    const bytes = Math.ceil(kb * 1000);
    if (!Number.isSafeInteger(bytes)) throw new Error('Speicherbereich');
    return bytes;
}

const simulatorID = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i;

function spitzen(daten, regel, ziel) {
    if (regel.einheit !== 'Byte' || regel.anzahl !== 5 || regel.maximum !== 268435456) {
        throw new Error('Speicherplan');
    }
    if (!Array.isArray(daten) || daten.length !== 1 || !passtZumFall(faelle[3], daten[0].testIdentifier) ||
        !Array.isArray(daten[0].testRuns) || daten[0].testRuns.length !== 1) throw new Error('Testzuordnung');
    const lauf = daten[0].testRuns[0];
    if (!simulatorID.test(ziel) || typeof lauf.device?.deviceId !== 'string' ||
        lauf.device.deviceId.toLowerCase() !== ziel.toLowerCase()) throw new Error('Falsches Zielgerät');
    const reihen = lauf.metrics;
    if (!Array.isArray(reihen)) throw new Error('Messung fehlt');
    const andere = [appMetrik + 'physical', appMetrik + 'physical_absolute'];
    const spitze = reihen.filter(r => !andere.includes(r.identifier));
    if (spitze.length !== 1 || new Set(reihen.map(r => r.identifier)).size !== reihen.length) {
        throw new Error('Metrik mehrdeutig');
    }
    const m = spitze[0];
    if (m.identifier !== appMetrik + 'physical_peak') throw new Error('Spitzenkennung');
    if (m.displayName !== 'Memory Peak Physical (Chnobel)') throw new Error('Spitzenname');
    if (m.unitOfMeasurement !== 'kB') throw new Error('Spitzeneinheit');
    if (m.polarity !== 'prefers smaller') throw new Error('Spitzenrichtung');
    if (!Array.isArray(m.measurements) || m.measurements.length !== regel.anzahl) {
        throw new Error('Spitzenanzahl');
    }
    const werte = Array.from(m.measurements, inByte);
    const maximum = Math.max(...werte);
    return { einheit: 'Byte', anzahl: werte.length, maximum, ausserhalb: maximum > regel.maximum,
        messwerte: werte, quelle: 'xcresult der Einzelprobe', bündelUnabhängigGeprüft: false };
}

function untersuchen(fall, code, status, baum, ziel) {
    return faelle.includes(fall) && einzeltest(fall, code, status, baum, ziel);
}

function ohneBefund(wert) {
    if (!wert || typeof wert !== 'object' || Array.isArray(wert)) return false;
    for (const feld of ['errors', 'failures', 'disabledTests', 'failedTests', 'skippedTests', 'expectedFailures']) {
        if (Object.hasOwn(wert, feld) && wert[feld] !== 0) return false;
    }
    for (const feld of ['warnings', 'runtimeWarnings', 'warningCount', 'runtimeWarningCount']) {
        if (!Object.hasOwn(wert, feld)) continue;
        const z = wert[feld];
        if (z !== 0 && !(Array.isArray(z) && z.length === 0)) return false;
    }
    return !Object.hasOwn(wert, 'testFailures') || (Array.isArray(wert.testFailures) && !wert.testFailures.length);
}

// Die ausgewählte Simulator-ID nie aus dem Bericht übernehmen oder ausgeben.
function gleichesZiel(status, ziel) {
    const geräte = status.devicesAndConfigurations;
    if (typeof ziel !== 'string' || !simulatorID.test(ziel) ||
        !Array.isArray(geräte) || geräte.length !== 1 || !ohneBefund(geräte[0])) return false;
    const id = geräte[0].device?.deviceId;
    return typeof id === 'string' && simulatorID.test(id) && id.toLowerCase() === ziel.toLowerCase();
}

function kennung(wert) {
    return typeof wert === 'string' ? wert.replace(/\(\)$/, '').replaceAll('/', '.') : '';
}

// Ein einzelner Test hat genau einen Pfad. Jedes angegebene Bündel und
// jede Suite müssen auch dann passen, wenn der Test voll qualifiziert ist.
function einzelbaum(fall, baum) {
    if (typeof fall !== 'string' ||
        !/^(ChnobelTests|ChnobelUITests)\/[A-Za-z_]\w*\/[A-Za-z_]\w*(?:\(\))?$/.test(fall)) return false;
    const voll = kennung(fall);
    const [modul, suite, methode] = voll.split('.');
    const klasse = modul + '.' + suite;
    const lokal = suite + '.' + methode;
    let bündel = false, gruppe = false;
    let ebene = baum?.testNodes;
    for (let tiefe = 0; tiefe <= 3; tiefe++) {
        if (!Array.isArray(ebene) || ebene.length !== 1) return false;
        const k = ebene[0];
        if (!ohneBefund(k) || k.result !== 'Passed') return false;
        const kinder = Object.hasOwn(k, 'children') ? k.children : [];
        if (!Array.isArray(kinder)) return false;
        const art = k.nodeType;
        if (art === 'Test Case') {
            if (kinder.length) return false;
            const id = kennung(k.nodeIdentifier);
            const name = Object.hasOwn(k, 'name') ? kennung(k.name) : id;
            if (!bündel && !gruppe && id !== voll && name !== voll) return false;
            if (id !== voll && id !== lokal) return false;
            return name === voll || name === lokal || (name === methode && (gruppe || id === voll));
        }
        if (art === 'Test Plan') {
            if (tiefe !== 0) return false;
        } else if (art === 'Test Bundle' || art === (modul === 'ChnobelUITests' ? 'UI test bundle' : 'Unit test bundle')) {
            const passt = z => z === modul || z === modul + '.xctest';
            if (bündel || gruppe || !passt(k.name) ||
                (Object.hasOwn(k, 'nodeIdentifier') && !passt(k.nodeIdentifier))) return false;
            bündel = true;
        } else if (art === 'Test Suite') {
            const name = kennung(k.name);
            const id = Object.hasOwn(k, 'nodeIdentifier') ? kennung(k.nodeIdentifier) : name;
            const passt = z => z === klasse || z === suite;
            if (gruppe || !passt(name) || !passt(id) || (!bündel && name !== klasse && id !== klasse)) return false;
            gruppe = true;
        } else return false;
        ebene = kinder;
    }
    return false;
}

function einzeltest(fall, code, status, baum, ziel) {
    if (code !== 0 || !ohneBefund(status) || status.result !== 'Passed' ||
        status.totalTestCount !== 1 || status.passedTests !== 1 ||
        status.failedTests !== 0 || status.skippedTests !== 0 || status.expectedFailures !== 0 ||
        !Array.isArray(status.testFailures) || status.testFailures.length !== 0) return false;
    return gleichesZiel(status, ziel) && einzelbaum(fall, baum);
}

// Nur feste Bezeichnungen und Zahlen, niemals Meldungen oder Gerätekennungen.
function fehlergrund(fehler) {
    const bekannt = [
        'Speicherplan', 'Testzuordnung', 'Falsches Zielgerät', 'Messung fehlt',
        'Metrik mehrdeutig', 'Spitzenwerte der App fehlen', 'Speicherwert', 'Speicherbereich',
        'Andere Testquelle', 'Ergebnisdatei', 'Startabschnitte', 'Wechselmarken',
        'Spitzenkennung', 'Spitzenname', 'Spitzeneinheit', 'Spitzenrichtung', 'Spitzenanzahl',
        'Zeitüberschreitung', 'Werkzeugfehler', 'Laufzeitwarnung', 'Test fehlgeschlagen',
        'Testbaum oder Zuordnung', 'Zusammenfassung', 'Bündel nicht lesbar'
    ];
    return bekannt.find(k => k === fehler?.message) || 'Unbekannter Fehler';
}

function marken(text, name) {
    return text.split(/\r?\n/).flatMap(zeile => {
        const i = zeile.indexOf(name);
        return i < 0 ? [] : [zeile.slice(i)];
    });
}

function startabschnitte(text) {
    const gesamt = marken(text, 'ChnobelBetrieb1');
    const teile = marken(text, 'ChnobelStart1');
    if (gesamt.length !== 5 || teile.length !== 5) throw new Error('Startabschnitte');
    return teile.map((zeile, i) => {
        const g = /^ChnobelBetrieb1\|simulator\|start\|([1-5])\|([1-9]\d{0,14})$/.exec(gesamt[i]);
        const t = /^ChnobelStart1\|simulator\|([1-5])\|([1-9]\d{0,14})\|([1-9]\d{0,14})\|([1-9]\d{0,14})$/.exec(zeile);
        if (!g || !t || g[1] !== String(i + 1) || t[1] !== g[1]) throw new Error('Startabschnitte');
        const [aufruf, bedienbarkeit, klassenwahl] = t.slice(2).map(Number);
        // Zwei separat aufgerundete Teilzeiten können zusammen um 1 µs grösser sein.
        const rest = aufruf + bedienbarkeit - Number(g[2]);
        if (rest !== 0 && rest !== 1) throw new Error('Startabschnitte');
        return { aufruf, bedienbarkeit, klassenwahl };
    });
}

function wechselmarken(text) {
    const w = marken(text, 'ChnobelWechsel1');
    if (w.length !== 2 || w[0] !== 'ChnobelWechsel1|bereit' || w[1] !== 'ChnobelWechsel1|beendet') {
        throw new Error('Wechselmarken');
    }
    return true;
}

function hinweis(baum) {
    const liste = Array.isArray(baum?.testNodes) ? [...baum.testNodes] : [];
    while (liste.length) {
        const e = liste.pop();
        if (e?.nodeType === 'Runtime Warning') return true;
        if (Array.isArray(e?.children)) liste.push(...e.children);
    }
    return false;
}

// Eine fehlende Marke liefert keine Ursache. Nur ein eindeutig zugeordneter
// XCTest-Fehler aus der bekannten Datei darf eine genauere Stelle nennen.
// Bei anderer Quelldatei bleiben die normalen Messungen weiterhin möglich.
const stellen = new Map([
    [596, 'Start aufrufen'], [598, 'Lernreise beim Start bedienen'],
    [601, 'Lernreise antippen'], [605, 'Klassenwahl öffnen'],
    [620, 'Start vor dem Wegwechsel'], [621, 'Lernreise vor dem Wegwechsel bedienen'],
    [624, 'Zug finden'], [625, 'Schiff finden'], [627, 'Eindeutigkeit der Wegtaste'],
    [628, 'Wegtaste aktiviert'], [629, 'Wegtaste erreichbar'],
    [631, 'Zug vor Messbeginn'], [632, 'Schiff vor Messbeginn'],
    [636, 'Messung starten'], [637, 'Zug antippen'], [638, 'Zug ausgewählt'],
    [639, 'Schiff antippen'], [640, 'Schiff ausgewählt'], [641, 'Zug abgewählt'],
    [643, 'Schiff am Ende ausgewählt']
]);
const testdatei = 'produkt/App/ChnobelUITests/ReiseheftUITests.swift';
function bekannteDatei(daten) {
    return require('node:crypto').createHash('sha256').update(daten).digest('hex') ===
        'e5aa895217d25a4396b873027bfee5a2656a02d7c756e8fd6002a98bb716fb60';
}

// Die beiden zusätzlichen Tests vor BetriebUITests verschieben alle
// 20 Messstellen gemeinsam. Ausschliesslich die bekannte vollständige
// Dateifassung darf diese Zuordnung verwenden.
const bildanleitung = Symbol('Bildanleitung');
const tonanzeige = Symbol('Tonanzeige');
const profilstart = Symbol('Profilstart');
// Die zusätzliche Ziffernprobe und der Tonstopp stehen vor BetriebUITests.
const schreibblatt = Symbol('Schreibblatt');
function bindung(daten) {
    if (bekannteDatei(daten)) return true;
    const hash = require('node:crypto').createHash('sha256').update(daten).digest('hex');
    if (hash === '4b834dbdbd0b5803343d0f6799a03a2873b334b4c11246d9601cabd3f19a51c4') return schreibblatt;
    if (hash === 'f8bb32fa8b69bfb33b52e1f72d271f6d634c9af41469090949354a42a8ffbeb4') return profilstart;
    if (hash === 'dad46130fcf6cd35cd13f6b37435504938428f6c0955ef772e2119f2ca467613') return tonanzeige;
    return hash === '26509604e408e4e4a174885c601340f9009a79bcee3ecc17eb9b9da3a8e9f370' ? bildanleitung : false;
}

const abstände = new Map([[true, 0], [bildanleitung, 61], [tonanzeige, 84], [profilstart, 88], [schreibblatt, 136]]);
function fehlerstelle(nr, lauf, gebunden) {
    if (!abstände.has(gebunden) || (nr !== 2 && nr !== 3)) return null;
    const versatz = abstände.get(gebunden);
    const stellenImLauf = new Set();
    const methode = faelle[nr].split('/').at(-1);
    for (const log of [lauf.stdout, lauf.stderr]) {
        if (typeof log !== 'string') continue;
        for (const zeile of log.split(/\r?\n/)) {
            const m = /(?:^|\/)produkt\/App\/ChnobelUITests\/ReiseheftUITests\.swift:(\d{3})(?::\d+)?: error: -\[ChnobelUITests\.BetriebUITests (\w+)\] :/.exec(zeile);
            if (!m) continue;
            const n = Number(m[1]) - versatz;
            if (m[2] !== methode || !stellen.has(n) || (n < 620) !== (nr === 2)) return null;
            stellenImLauf.add(n);
        }
    }
    if (stellenImLauf.size !== 1) return null;
    const [zeile] = stellenImLauf;
    return { zeile: zeile + versatz, prüfschritt: stellen.get(zeile) };
}

function messen(sha, temp, ziel, starten, gebunden = false) {
    if (!/^[a-f0-9]{40}$/.test(sha) || !simulatorID.test(ziel) ||
        !temp || !temp.startsWith('/')) throw new Error('Konfiguration');
    const zeilen = ['ChnobelBetrieb1|Anfang|' + sha + '|simulator'];
    const fehlgeschlagen = [];
    let arbeitsspeicher = null;
    const fehler = [];
    let startzeiten = null;
    let wechsel = false;
    let wechselBegonnen = false;
    let wechselBeendet = false;
    for (const [nr, test] of faelle.entries()) {
        const pfad = temp + '/betriebsprobe-' + nr + '.xcresult';
        let schritt = 'xcodebuild';
        let stelle = null;
        try {
            const lauf = starten('xcodebuild', ['-project', 'produkt/App/Chnobel.xcodeproj',
                '-scheme', 'Chnobel', '-destination', 'platform=iOS Simulator,id=' + ziel,
                '-derivedDataPath', temp + '/DerivedData', '-resultBundlePath', pfad,
                'CODE_SIGNING_ALLOWED=YES', 'CODE_SIGN_IDENTITY=-', '-parallel-testing-enabled', 'NO',
                '-only-testing:' + test, 'test-without-building']);
            if (nr === 3 && typeof lauf.stdout === 'string') {
                const w = marken(lauf.stdout, 'ChnobelWechsel1');
                wechselBegonnen = w.includes('ChnobelWechsel1|bereit');
                wechselBeendet = w.includes('ChnobelWechsel1|beendet');
            }
            if (lauf.error?.code === 'ETIMEDOUT') throw new Error('Zeitüberschreitung');
            if (lauf.error || lauf.signal || lauf.status == null) throw new Error('Werkzeugfehler');
            function lesen(art) {
                schritt = art;
                const r = starten('xcrun', ['xcresulttool', 'get', 'test-results', art, '--path', pfad]);
                if (r.error?.code === 'ETIMEDOUT') throw new Error('Zeitüberschreitung');
                if (r.status !== 0 || r.error || r.signal) throw new Error('Ergebnisdatei');
                try { return JSON.parse(r.stdout); } catch { throw new Error('Bündel nicht lesbar'); }
            }
            const status = lesen('summary');
            const baum = lesen('tests');
            schritt = 'abgleich';
            if (!untersuchen(test, lauf.status, status, baum, ziel)) {
                if (hinweis(baum)) throw new Error('Laufzeitwarnung');
                if (lauf.status !== 0 || status?.failedTests > 0) {
                    stelle = fehlerstelle(nr, lauf, gebunden);
                    throw new Error('Test fehlgeschlagen');
                }
                if (status?.result !== 'Passed' || status?.totalTestCount !== 1 ||
                    status?.passedTests !== 1) throw new Error('Zusammenfassung');
                throw new Error('Testbaum oder Zuordnung');
            }
            if (nr === 3) {
                const daten = lesen('metrics');
                schritt = 'spitzen';
                arbeitsspeicher = spitzen(daten, plan.arbeitsspeicher, ziel);
            }
            schritt = 'messzeilen';
            if ((nr !== 2 && lauf.stdout.includes('ChnobelStart1')) ||
                (nr !== 3 && lauf.stdout.includes('ChnobelWechsel1'))) throw new Error('Andere Testquelle');
            const art = [['sichern', 'lesen', 'datei'], ['stimme', 'wiederholen', 'musik'], ['start'], []][nr];
            for (const s of lauf.stdout.split(/\r?\n/)) {
                const pos = s.indexOf('ChnobelBetrieb1');
                if (pos < 0) continue;
                const zeile = s.slice(pos);
                if (!art.includes(zeile.split('|')[2])) throw new Error('Andere Testquelle');
                zeilen.push(zeile);
            }
            // Die Gesamtzeiten bleiben für die getrennte Prüfung erhalten.
            if (nr === 2) startzeiten = startabschnitte(lauf.stdout);
            if (nr === 3) wechsel = wechselmarken(lauf.stdout);
        } catch (err) {
            fehler.push({ fall: nr, schritt, grund: fehlergrund(err), ...(stelle ? { stelle } : {}) });
            if (!fehlgeschlagen.includes(test)) fehlgeschlagen.push(test);
        }
    }
    zeilen.push('ChnobelBetrieb1|Ende|' + sha + '|simulator');
    let messung = null;
    try {
        messung = auswerten(plan, sha, 'simulator', zeilen.join('\n'));
    } catch {
        if (!fehler.length) fehler.push({ fall: null, schritt: 'auswertung', grund: 'Zahlenreihen ungültig' });
    }
    return { fehlgeschlagen, messung, arbeitsspeicher, fehler, startzeiten,
        wechselBegonnen, wechselBeendet, wechsel,
        diagnoseOK: fehlgeschlagen.length === 0 && startzeiten !== null && wechsel &&
            messung !== null && !messung.auffällig &&
            arbeitsspeicher !== null && !arbeitsspeicher.ausserhalb,
        freigabe: false };
}

module.exports = { messen, untersuchen, einzeltest, faelle, spitzen, startabschnitte, wechselmarken, bekannteDatei, bindung, fehlerstelle };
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
        const fs = require('node:fs');
        for (const i of faelle.keys()) {
            if (fs.existsSync(process.env.RUNNER_TEMP + '/betriebsprobe-' + i + '.xcresult')) {
                throw new Error('Ergebnis bereits vorhanden');
            }
        }
        const ergebnis = messen(sha, process.env.RUNNER_TEMP, process.env.IPAD_ID, starten, bindung(fs.readFileSync(testdatei)));
        stand();
        console.log(JSON.stringify(ergebnis));
        if (!ergebnis.diagnoseOK) process.exitCode = 1;
    } catch {
        console.error('Betriebsprobe ohne verwertbare Quellenbindung.');
        process.exitCode = 2;
    }
}
