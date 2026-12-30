'use strict';

// 25 einzeln ausgeführte Testfälle am selben Build wie die Betriebsprobe.
// Ausgabe ohne Gerätemerkmale, Textinhalte, Pfade oder Xcode-Rohprotokoll.
const { einzeltest } = require('./simulator.cjs');
const { existsSync, readFileSync, writeSync } = require('node:fs');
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
    'LernmaterialUITests/testFragehilfeWaageUndNeuerVersuch',
    'LernmaterialUITests/testSchreibstartWaehltZahlUndWechseltZuTasten',
    'LernmaterialUITests/testSchreibstartVerwirftProbeUndSchuetztEntwurf',
    'LernmaterialUITests/testBildspracheWechseltZwischenLuzernUndBern',
    'LernreiseUITests/testBeideWegeNachLuzernUndErsteFahrtNachNeustartImBuch',
    'LernmaterialUITests/testZaehlbilderVergleichenUndErneutProbieren',
    'LernmaterialUITests/testFreiePlaetzeBleibenNachDerWahlPruefbar',
    'LernmaterialUITests/testHausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen',
    'LernmaterialUITests/testTageszielEigeneAntwortUndFreiwilligeWiederholung',
    'LernmaterialUITests/testHausKurzaufgabeMitFachwechselUndFrischemBlatt',
    'LernmaterialUITests/testTageszielLeereFachwahlUndZurueckZumThema',
    'LernmaterialUITests/testHausSkizzeStricheUndTextGetrenntBerichtigen',
    'LernmaterialUITests/testHausSkizzeNachSpeichernWiederOeffnen',
    'LernmaterialUITests/testKontrastUrteilErstZumGeaendertenBild',
    'LernmaterialUITests/testSameEnvelopeWithAChangedPlan',
    'LernmaterialUITests/testSchweizerThemenfilternOhneSuchwortMitEigenerAufgabe',
    'LernmaterialUITests/testWeiterBildwahlNurImPassendenKantonNachNeustart'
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

function prüfen(nr, code, status, baum, ziel) {
    if (!Number.isInteger(nr) || nr < 0 || nr >= proben.length) return false;
    try {
        return baumhinweis(baum) === null && einzeltest(proben[nr], code, status, baum, ziel);
    } catch {
        return false;
    }
}

// Diese Einzelproben sind eine zusätzliche Spur am gebundenen Build.
// Weder die 25 Bildproben noch die vollständigen Gruppen werden verkürzt.
const einstieg = Object.freeze([
    'ReiseheftUITests/testLuzernRouteBelongsToProfileAfterRestart',
    'LernmaterialUITests/testSelbstSchreibenBleibtVonDerKurzantwortGetrennt',
    'LernmaterialUITests/testAntwortformInHausaufgabeOhneAbgabeUeben',
    'LernmaterialUITests/testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung',
    'LernmaterialUITests/testSchreibprobeNachFehlversuchBerichtigen',
    'LernmaterialUITests/testSchreibprobeSchutzUndWechselOhneUebernahme',
    'LernmaterialUITests/testVomKurzterminZurAnderenAufgabeOhneVorweggenommeneAntwort',
    'LernreiseUITests/testStartMitFehlenderStoreIDBleibtGesperrt',
    'LernreiseUITests/testDoppelteTestkennungOeffnetKeinProfil'
].map(t => 'ChnobelUITests/' + t));

function spur(antwort) {
    // Ausschliesslich die festen Markierungen lesen. Kein Auszug, kein freier Text.
    const werte = [];
    for (const strom of [antwort.stdout, antwort.stderr]) {
        if (typeof strom !== 'string') continue;
        for (const zeile of strom.split(/\r?\n/)) {
            const m = /^ChnobelEinstieg1\|(start|vordergrund|profil|station|treffer|bereit|tap|klasse|offen)$/.exec(zeile.trim());
            if (m && werte.length < 36) werte.push(m[1]);
        }
    }
    return werte;
}

// Ein Fehler im gemeinsamen Starthelfer nennt die Datei des Helfers,
// aber die Suite und Methode des Aufrufers. Nur die eigenen Prüfstellen
// aus der gebundenen Quelle zulassen, unabhängig von Zeilenverschiebungen.
function startstellen(datei) {
    const beginn = datei.findIndex(s => s.trim() === '@MainActor func prüfeReiseheftStart() {');
    if (beginn < 0) return new Set();
    const stellen = new Set();
    for (let i = beginn + 1; i < datei.length; i++) {
        if (datei[i] === '    }') return stellen;
        if (/^\s*(?:return )?XCT(?:Fail|AssertTrue)\(/.test(datei[i])) stellen.add(i + 1);
    }
    return new Set();
}

function fehlerorte(fall, lauf, datei, start) {
    const [, suite, name] = fall.split('/');
    const stellen = new Set();
    const helfer = new Set();
    let unklar = false;
    for (const strom of [lauf.stdout, lauf.stderr]) {
        if (typeof strom !== 'string') continue;
        for (const s of strom.split(/\r?\n/)) {
            if (!s.includes('error: -[ChnobelUITests.')) continue;
            const m = /(?:^|\/)produkt\/App\/ChnobelUITests\/(\w+)\.swift:(\d{1,5})(?::\d+)?: error: -\[ChnobelUITests\.(\w+) (\w+)\] :/.exec(s);
            if (!m || m[3] !== suite || m[4] !== name) {
                unklar = true;
                continue;
            }
            const nr = Number(m[2]);
            if (m[1] === suite && nr > 0 && nr <= datei.length) stellen.add(nr);
            else if ((suite === 'LernmaterialUITests' || suite === 'ReiseheftUITests') &&
                m[1] === 'LernreiseUITests' && start.has(nr)) helfer.add(nr);
            else unklar = true;
        }
    }
    // Unklare Zuordnung sperrt auch bei widersprüchlichem Exitcode null.
    if (unklar) return { zeilen: [], zuordnungUnklar: true };
    const ort = { zeilen: [...stellen].sort((a, b) => a - b) };
    if (helfer.size) ort.startzeilen = [...helfer].sort((a, b) => a - b);
    return ort;
}

function zeilen(fall, lauf, datei) {
    return fehlerorte(fall, lauf, datei, new Set()).zeilen;
}

function befehl(programm, args, timeout) {
    return spawnSync(programm, args, { encoding: 'utf8', timeout, maxBuffer: 64 * 1024 * 1024 });
}

function ausführen(sha, temp, ziel, aufruf, melden = () => {}) {
    return durchlauf(proben, 25, 'bildprobe', sha, temp, ziel, aufruf, melden);
}

function einstiegsprobe(sha, temp, ziel, aufruf, melden = () => {}) {
    return durchlauf(einstieg, 9, 'einstieg', sha, temp, ziel, aufruf, melden);
}

function durchlauf(liste, soll, präfix, sha, temp, ziel, aufruf, melden) {
    if (liste.length !== soll || new Set(liste).size !== soll) throw new Error('Unvollständige Auswahl');
    // Je Einzelprobe zweimal auswerten. Vier Git-Aufrufe vor und nach allen Fällen.
    function start(programm, args) {
        return aufruf(programm, args, programm === 'xcodebuild' ? 600000 : 40000);
    }
    function git(...args) {
        const r = start('git', args);
        if (r.status !== 0 || r.error || r.signal) throw new Error('Git');
        return r.stdout.trim();
    }
    function quelle() {
        if (git('rev-parse', 'HEAD') !== sha || git('status', '--porcelain')) throw new Error('Quelle');
    }
    if (!/^[0-9a-f]{40}$/.test(sha) || !temp?.startsWith('/') ||
        typeof ziel !== 'string' || !/^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i.test(ziel)) throw new Error('Konfiguration');
    quelle();
    // Erst bei vollständiger Zuordnung aller Methoden den Simulator starten.
    const dateien = new Map();
    for (const fall of liste) {
        const [, suite, name] = fall.split('/');
        if (!dateien.has(suite)) {
            const quelleTest = 'produkt/App/ChnobelUITests/' + suite + '.swift';
            dateien.set(suite, readFileSync(quelleTest, 'utf8').split(/\r?\n/));
        }
        const treffer = dateien.get(suite).filter(s => s.includes('func ' + name + '('));
        if (treffer.length !== 1 || !treffer[0].trim().replace(/^@MainActor\s+/, '').startsWith('func ' + name + '()')) {
            throw new Error('Test fehlt');
        }
    }
    const helfer = startstellen(dateien.get('LernreiseUITests'));
    // Die Einzelprobe und ihr Zeitmesser übergeben das aktuelle Runner-Ziel.
    // Synthetische Durchläufe dürfen keine Betriebsmarken erzeugen.
    const zwischenstand = liste === einstieg && temp === process.env.RUNNER_TEMP && ziel === process.env.IPAD_ID;
    const resultate = [];
    for (const [nr, fall] of liste.entries()) {
        const inhalt = dateien.get(fall.split('/')[1]);
        const pfad = join(temp, präfix + '-' + nr + '.xcresult');
        if (existsSync(pfad)) throw new Error('Bündel schon vorhanden');
        const eintrag = { fall, bestanden: false, schritt: 'xcodebuild', zeilen: [] };
        resultate.push(eintrag);
        // Vor dem Schlussabgleich sind alle Zwischenmeldungen ohne Urteil.
        melden({ position: nr + 1, schritt: 'start' });
        try {
            const antwort = start('xcodebuild', ['-project', 'produkt/App/Chnobel.xcodeproj', '-scheme', 'Chnobel',
                '-destination', 'platform=iOS Simulator,id=' + ziel, '-derivedDataPath', join(temp, 'DerivedData'),
                '-resultBundlePath', pfad, 'CODE_SIGNING_ALLOWED=YES', 'CODE_SIGN_IDENTITY=-',
                '-parallel-testing-enabled', 'NO', '-only-testing:' + fall, 'test-without-building']);
            if (liste === einstieg) eintrag.spur = spur(antwort);
            Object.assign(eintrag, fehlerorte(fall, antwort, inhalt, helfer));
            if (zwischenstand) {
                // Auch bei Zeitüberschreitung vor xcresulttool sichern. Nur
                // bereits gefilterte Werte, nie die Prozessantwort ausgeben.
                const { spur: phasen, zeilen, startzeilen, zuordnungUnklar } = eintrag;
                writeSync(1, 'EINSTIEG-SPUR-V1 ' + JSON.stringify({
                    position: nr + 1, spur: phasen, zeilen, startzeilen, zuordnungUnklar
                }) + '\n');
            }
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
            eintrag.bestanden = !eintrag.zuordnungUnklar && !eintrag.startzeilen &&
                eintrag.zeilen.length === 0 && (liste === proben
                    ? prüfen(nr, antwort.status, status, baum, ziel)
                    : !grund && einzeltest(fall, antwort.status, status, baum, ziel));
        } catch {
            // Nur der feste Schrittname gelangt in den Bericht. Alle
            // Fälle laufen getrennt, auch wenn ein früherer Fall rot ist.
        } finally {
            melden({ position: nr + 1, schritt: eintrag.schritt });
        }
    }
    quelle();
    return { produkt: sha, resultate, bestanden: resultate.length === soll && resultate.every(e => e.bestanden),
        freigabe: false };
}

module.exports = { proben, prüfen, zeilen, ausführen, einstieg, einstiegsprobe, spur };
if (require.main === module) {
    try {
        if (process.argv.length > 3 && (process.argv.length !== 4 || process.argv[3] !== '--einstieg')) {
            throw new Error('Unbekannte Auswahl');
        }
        const kurz = process.argv[3] === '--einstieg';
        const start = kurz ? einstiegsprobe : ausführen;
        const marke = kurz ? 'EINSTIEG-STAND-V1 ' : 'BILDWEG-STAND-V1 ';
        const r = start(process.argv[2], process.env.RUNNER_TEMP, process.env.IPAD_ID, befehl,
            m => writeSync(1, marke + JSON.stringify(m) + '\n'));
        console.log(kurz ? 'EINSTIEG-V1' : 'BILDPROBEN-V1', JSON.stringify(r));
        if (!r.bestanden) process.exitCode = 1;
    } catch {
        console.error('Bildprobe ohne vollständige Quellenbindung.');
        process.exitCode = 2;
    }
}
