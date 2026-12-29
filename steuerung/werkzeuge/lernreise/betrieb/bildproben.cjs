'use strict';

// Neun einzeln ausgeführte Testfälle am selben Build wie die Betriebsprobe.
// Ausgabe ohne Gerätemerkmale, Textinhalte, Pfade oder Xcode-Rohprotokoll.
const { einzeltest } = require('./simulator.cjs');
const { existsSync, readFileSync } = require('node:fs');
const { spawnSync } = require('node:child_process');
const { join } = require('node:path');

const proben = [
    'ReiseheftUITests/testBildhilfeStartOhneTonUndWiederkehr',
    'ReiseheftUITests/testBildhilfeRechnenOhneHinweisOderEingabe',
    'LernmaterialUITests/testAntwortformInHausaufgabeOhneAbgabeUeben',
    'LernmaterialUITests/testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung',
    'LernmaterialUITests/testWissensbeispielMitTippUndKorrekturFuehrtZurEigenenProbe',
    'LernmaterialUITests/testRechenstartWechseltAufLeeresBlattUndHaeltProfil',
    'LernmaterialUITests/testRechenstartNimmtOffenesBildWiederAuf',
    'LernmaterialUITests/testRechenwaageImHausblattMitGegenprobe',
    'LernmaterialUITests/testFragehilfeWaageUndNeuerVersuch'
].map(t => 'ChnobelUITests/' + t);

// Gleiche Grenze wie im vollständigen iPad-Abgleich. Kinder eines
// Testfalls sind kein bestandener Blattknoten. Nur die Kategorie
// ausgeben, niemals Testtexte oder Pfade aus dem Apple-Bericht.
function baumhinweis(baum) {
    if (!Array.isArray(baum?.testNodes)) return 'Struktur';
    const stapel = [...baum.testNodes];
    let grund = null;
    while (stapel.length) {
        const knoten = stapel.pop();
        if (!knoten || typeof knoten !== 'object' || Array.isArray(knoten)) return 'Struktur';
        if (knoten.nodeType === 'Runtime Warning') return 'Laufzeitwarnung';
        if (!Object.hasOwn(knoten, 'children')) continue;
        if (!Array.isArray(knoten.children)) return 'Struktur';
        if (knoten.nodeType === 'Test Case' && knoten.children.length > 0) grund = 'Unterknoten im Testfall';
        for (const kind of knoten.children) stapel.push(kind);
    }
    return grund;
}

function prüfen(nr, code, status, baum) {
    if (!Number.isInteger(nr) || nr < 0 || nr >= proben.length) return false;
    try {
        return baumhinweis(baum) === null && einzeltest(proben[nr], code, status, baum);
    } catch {
        return false;
    }
}

function zeilen(fall, lauf, datei) {
    const [, suite, name] = fall.split('/');
    const stellen = new Set();
    for (const strom of [lauf.stdout, lauf.stderr]) {
        if (typeof strom !== 'string') continue;
        for (const s of strom.split(/\r?\n/)) {
            const m = /(?:^|\/)produkt\/App\/ChnobelUITests\/(\w+)\.swift:(\d{1,5})(?::\d+)?: error: -\[ChnobelUITests\.(\w+) (\w+)\] :/.exec(s);
            if (!m) continue;
            const nr = Number(m[2]);
            if (m[1] !== suite || m[3] !== suite || m[4] !== name || nr < 1 || nr > datei.length) return [];
            stellen.add(nr);
        }
    }
    return [...stellen].sort((a, b) => a - b);
}

function befehl(programm, args) {
    return spawnSync(programm, args, { encoding: 'utf8', timeout: programm === 'xcodebuild' ? 600000 : 40000,
        maxBuffer: 64 * 1024 * 1024 });
}

function ausführen(sha, temp, ziel, start) {
    function git(...args) {
        const r = start('git', args);
        if (r.status !== 0 || r.error || r.signal) throw new Error('Git');
        return r.stdout.trim();
    }
    function quelle() {
        if (git('rev-parse', 'HEAD') !== sha || git('status', '--porcelain')) throw new Error('Quelle');
    }
    if (!/^[0-9a-f]{40}$/.test(sha) || !temp?.startsWith('/') ||
        !/^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i.test(ziel)) throw new Error('Konfiguration');
    quelle();
    const resultate = [];
    for (const [nr, fall] of proben.entries()) {
        const quelleTest = 'produkt/App/ChnobelUITests/' + fall.split('/')[1] + '.swift';
        const inhalt = readFileSync(quelleTest, 'utf8').split('\n');
        if (inhalt.filter(s => s.includes('func ' + fall.split('/')[2] + '(')).length !== 1) {
            throw new Error('Test fehlt');
        }
        const pfad = join(temp, 'bildprobe-' + nr + '.xcresult');
        if (existsSync(pfad)) throw new Error('Bündel schon vorhanden');
        const eintrag = { fall, bestanden: false, schritt: 'xcodebuild', zeilen: [] };
        resultate.push(eintrag);
        try {
            const antwort = start('xcodebuild', ['-project', 'produkt/App/Chnobel.xcodeproj', '-scheme', 'Chnobel',
                '-destination', 'platform=iOS Simulator,id=' + ziel, '-derivedDataPath', join(temp, 'DerivedData'),
                '-resultBundlePath', pfad, 'CODE_SIGNING_ALLOWED=YES', 'CODE_SIGN_IDENTITY=-',
                '-parallel-testing-enabled', 'NO', '-only-testing:' + fall, 'test-without-building']);
            eintrag.zeilen = zeilen(fall, antwort, inhalt);
            if (antwort.error || antwort.signal || antwort.status == null) continue;
            function lesen(art) {
                eintrag.schritt = art;
                const r = start('xcrun', ['xcresulttool', 'get', 'test-results', art, '--path', pfad]);
                if (r.error || r.signal || r.status !== 0) throw new Error('Auswertung');
                return JSON.parse(r.stdout);
            }
            const status = lesen('summary'), baum = lesen('tests');
            eintrag.schritt = 'abgleich';
            const grund = baumhinweis(baum);
            if (grund) eintrag.baumhinweis = grund;
            eintrag.bestanden = eintrag.zeilen.length === 0 && prüfen(nr, antwort.status, status, baum);
        } catch {
            // Nur der feste Schrittname gelangt in den Bericht. Alle neun
            // Fälle laufen getrennt, auch wenn ein früherer Fall rot ist.
        }
    }
    quelle();
    return { produkt: sha, resultate, bestanden: resultate.length === 9 && resultate.every(e => e.bestanden),
        freigabe: false };
}

module.exports = { proben, prüfen, zeilen, ausführen };
if (require.main === module) {
    try {
        const r = ausführen(process.argv[2], process.env.RUNNER_TEMP, process.env.IPAD_ID, befehl);
        console.log('BILDPROBEN-V1', JSON.stringify(r));
        if (!r.bestanden) process.exitCode = 1;
    } catch {
        console.error('Bildprobe ohne vollständige Quellenbindung.');
        process.exitCode = 2;
    }
}
