'use strict';

const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { ausführen, proben, prüfen } = require('./bildproben.cjs');
const { untersuchen } = require('./simulator.cjs');
const sha = '6'.repeat(40), ziel = '33333333-4444-5555-6666-111111111111';
const status = { result: 'Passed', totalTestCount: 1, passedTests: 1, failedTests: 0, skippedTests: 0,
    expectedFailures: 0, testFailures: [] };
const baum = (id, children = []) => ({ testNodes: [
    { nodeType: 'Test Case', nodeIdentifier: id, result: 'Passed', children }
] });
assert.deepEqual(proben, [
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
    'LernmaterialUITests/testHausSkizzeNachSpeichernWiederOeffnen'
].map(id => 'ChnobelUITests/' + id));
assert.equal(new Set(proben).size, 21);
for (const i of [-1, 1.5, 21, '9', null]) assert.equal(prüfen(i, 0, status, baum(proben[0])), false);
for (const [i, id] of proben.entries()) {
    const t = baum(id);
    assert.equal(prüfen(i, 0, status, t), true);
    assert.equal(untersuchen(id, 0, status, t), false);
    for (const j of proben.keys()) {
        if (j !== i) assert.equal(prüfen(j, 0, status, t), false);
    }
    assert.equal(prüfen(i, 65, status, t), false);
    assert.equal(prüfen(i, 0, status, baum(id, [{ nodeType: 'Runtime Warning' }])), false);
    assert.equal(prüfen(i, 0, status, baum(id, [{ nodeType: 'Issue', result: 'Passed' }])), false);
    assert.equal(prüfen(i, 0, status, baum(id, null)), false);
    assert.equal(prüfen(i, 0, status, { testNodes: [] }), false);
    assert.equal(prüfen(i, 0, status, { testNodes: [...t.testNodes, ...t.testNodes] }), false);
    for (const z of [{ passedTests: 0 }, { totalTestCount: 0 }, { failedTests: 1 }, { expectedFailures: 1 },
        { skippedTests: 1 }, { testFailures: ['fehler'] }, { result: 'Skipped' }]) {
        assert.equal(prüfen(i, 0, { ...status, ...z }, t), false);
    }
}
const reise = readFileSync('produkt/App/ChnobelUITests/LernreiseUITests.swift', 'utf8').split(/\r?\n/);
const start = reise.findIndex(s => s.includes('func prüfeReiseheftStart()')) + 1;
const profil = reise.findIndex(s => s.includes('XCTFail("Startansicht ohne Profilknopf")')) + 1;
const laden = reise.findIndex(s => s.includes('XCTFail("Lokales Reiseheft meldet einen Ladefehler")')) + 1;
assert.ok(start > 0 && start < profil && profil < laden);

function fehlermeldung(nr, ort, datei, suite, name) {
    const [, klasse, test] = proben[nr].split('/');
    return '/Privat/produkt/App/ChnobelUITests/' + (datei ?? klasse) + '.swift:' + ort +
        ':17: error: -[ChnobelUITests.' + (suite ?? klasse) + ' ' + (name ?? test) +
        '] : PRIVAT ' + ziel + ' synthetischer Profiltext';
}

const verzögert = ['xcodebuild', 'summary', 'tests', 'xcodebuild', 'summary', 'tests'];
const vertauscht = [17, 18, 15, 16, 20, 19];
const zeitfehler = { status: 0, error: { code: 'ETIMEDOUT', message: 'PRIVAT ' + ziel } };
let läufe = 0;
function lauf(störung, fremdeProbe) {
    läufe++;
    const aufrufe = [];
    const grenzen = [];
    const bündel = [];
    let nummer = -1, stand = 0;
    const ergebnis = ausführen(sha, '/tmp/bildprobe-synthetisch', ziel, (cmd, args, grenze) => {
        grenzen.push([cmd, grenze]);
        if (cmd === 'git') {
            if (args[0] === 'status') return { status: 0, stdout: '' };
            stand++;
            return { status: 0, stdout: störung === 'Quelle' && stand > 1 ? 'anderer Stand' : sha };
        }
        if (cmd === 'xcodebuild') {
            nummer++;
            aufrufe.push(args.filter(a => a.startsWith('-only-testing:')));
            bündel.push(args[args.indexOf('-resultBundlePath') + 1]);
            assert.equal(args.at(-1), 'test-without-building');
            if (störung === 'Zeit' + nummer && verzögert[nummer - 15] === cmd) return zeitfehler;
            if (störung === 'Verwechselt' + nummer) {
                // Gleiche Suite und gleicher Lernweg, aber die jeweils andere Methode.
                const andere = vertauscht[nummer - 15];
                return { status: 0, stderr: fehlermeldung(andere, 67) };
            }
            if (störung === 'Einzelfall' + nummer) {
                const fehler = fehlermeldung(nummer, 67);
                return { status: 65, stdout: fehler, stderr: fehler + '\r\n' + fehlermeldung(nummer, 22) };
            }
            if (nummer === 9) {
                const reisedatei = 'LernreiseUITests';
                const ort = fehlermeldung(9, profil, reisedatei);
                if (störung === 'Start') return { status: 0, stderr: ort };
                if (störung === 'Beide') return {
                    status: 65, stdout: fehlermeldung(9, 111) + '\n' + fehlermeldung(9, laden, reisedatei),
                    stderr: ort + '\n' + ort
                };
                const unklar = {
                    AndereSuite: fehlermeldung(9, profil, reisedatei, reisedatei),
                    AndereMethode: fehlermeldung(9, profil, reisedatei, undefined, 'testPRIVAT'),
                    AndereDatei: fehlermeldung(9, profil, 'Privat'),
                    FalscheStelle: fehlermeldung(9, start, reisedatei),
                    Ausserhalb: fehlermeldung(9, reise.length + 1, reisedatei),
                    ZeileNull: fehlermeldung(9, 0),
                    Gemischt: ort + '\n' + fehlermeldung(9, 999999),
                    OhnePfad: ort.substring(ort.indexOf('error:'))
                };
                if (Object.hasOwn(unklar, störung)) return { status: 0, stdout: unklar[störung] };
            }
            if ([5, 6, 7, 8].includes(nummer) && störung === 'Rechnung' + nummer) {
                return { status: 65, stdout: '/Privat/produkt/App/ChnobelUITests/LernmaterialUITests.swift:5816: error: -[ChnobelUITests.LernmaterialUITests ' +
                    proben[nummer].split('/')[2] + '] : PRIVAT ' + ziel };
            }
            if (nummer === 4 && störung === 'Mond') {
                return { status: 65, stderr: '/Privat/produkt/App/ChnobelUITests/LernmaterialUITests.swift:1665: error: -[ChnobelUITests.LernmaterialUITests ' +
                    proben[4].split('/')[2] + '] : PRIVAT ' + ziel };
            }
            if (nummer === 1) {
                if (störung === 'Abbruch') return { status: null, signal: 'SIGTERM' };
                if (störung === 'Fehler' || störung === 'Widerspruch') {
                    return { status: störung === 'Fehler' ? 65 : 0,
                        stdout: '/Privat/produkt/App/ChnobelUITests/ReiseheftUITests.swift:601: error: -[ChnobelUITests.ReiseheftUITests ' +
                            proben[1].split('/')[2] + '] : PRIVAT ' + ziel };
                }
            }
            return { status: 0, stdout: 'PRIVAT ' + ziel };
        }
        assert.equal(cmd, 'xcrun');
        bündel.push(args.at(-1));
        const kinder = nummer === 7 && (störung === 'Laufzeitwarnung' || störung === 'Unterknoten im Testfall') ?
            [{ nodeType: störung === 'Laufzeitwarnung' ? 'Runtime Warning' : 'PRIVAT ' + ziel,
                result: 'Passed', name: 'PRIVAT ' + ziel }] : [];
        const probe = störung === 'Fremdbaum' + nummer ? fremdeProbe : nummer;
        const antwort = args[3] === 'summary' ? status : baum(proben[probe], kinder);
        if (störung === 'Zeit' + nummer && verzögert[nummer - 15] === args[3]) {
            return { ...zeitfehler, stdout: JSON.stringify(antwort) };
        }
        return { status: 0, stdout: nummer === 1 && störung === 'Daten' ? 'PRIVAT' : JSON.stringify(antwort) };
    });
    assert.deepEqual(aufrufe, proben.map(id => ['-only-testing:' + id]));
    if (!störung) {
        assert.deepEqual(bündel, proben.flatMap((_, i) => Array(3).fill('/tmp/bildprobe-synthetisch/bildprobe-' + i + '.xcresult')));
        const git = [['git', 40000], ['git', 40000]];
        assert.deepEqual(grenzen, [...git, ...proben.flatMap(() =>
            [['xcodebuild', 600000], ['xcrun', 40000], ['xcrun', 40000]]), ...git]);
        assert.equal(grenzen.reduce((summe, [, ms]) => summe + ms, 0), 240 * 60000 + 40000);
    }
    assert.equal(stand, 2);
    assert.equal(ergebnis.resultate.length, 21);
    assert.deepEqual(ergebnis.resultate.map(e => e.fall), proben);
    assert.doesNotMatch(JSON.stringify(ergebnis), /PRIVAT|Privat|33333333-|Profiltext|\.swift|\/tmp\/|\.xcresult/);
    assert.equal(ergebnis.freigabe, false);
    return ergebnis;
}
assert.equal(lauf('').bestanden, true);
for (const grund of ['Abbruch', 'Fehler', 'Widerspruch', 'Daten']) {
    const r = lauf(grund);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== 1));
    if (grund === 'Fehler') assert.deepEqual(r.resultate[1].zeilen, [601]);
}
assert.throws(() => lauf('Quelle'), /Quelle/);
const mond = lauf('Mond');
assert.equal(mond.bestanden, false);
assert.deepEqual(mond.resultate.map(e => e.bestanden), proben.map((_, i) => i !== 4));
assert.deepEqual(mond.resultate[4].zeilen, [1665]);
for (const nr of [5, 6, 7, 8]) {
    const rechnung = lauf('Rechnung' + nr);
    assert.equal(rechnung.bestanden, false);
    assert.deepEqual(rechnung.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
    assert.deepEqual(rechnung.resultate[nr].zeilen, [5816]);
}
for (const grund of ['Laufzeitwarnung', 'Unterknoten im Testfall']) {
    const r = lauf(grund);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== 7));
    assert.equal(r.resultate[7].baumhinweis, grund);
}
for (const nr of [3, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20]) {
    const r = lauf('Einzelfall' + nr);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
    assert.deepEqual(r.resultate[nr].zeilen, [22, 67]);
}
for (const nr of [15, 16, 17, 18, 19, 20]) {
    for (const grund of ['Zeit', 'Verwechselt']) {
        const r = lauf(grund + nr);
        assert.equal(r.bestanden, false);
        assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
        const e = r.resultate[nr];
        assert.deepEqual(e.zeilen, []);
        if (grund === 'Zeit') assert.equal(e.schritt, verzögert[nr - 15]);
        else assert.equal(e.zuordnungUnklar, true);
    }
}
// Die bisherige Entwurfsprobe und die zwei Hausblattproben dürfen
// einander selbst bei grüner Zusammenfassung nie ersetzen.
const skizzen = [3, 19, 20];
for (const nr of skizzen) {
    for (const fremd of skizzen) {
        if (nr === fremd) continue;
        const r = lauf('Fremdbaum' + nr, fremd);
        assert.equal(r.bestanden, false);
        assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
        assert.equal(r.resultate[nr].schritt, 'abgleich');
        assert.deepEqual(r.resultate[nr].zeilen, []);
    }
}
for (const grund of ['Start', 'Beide', 'AndereSuite', 'AndereMethode', 'AndereDatei', 'FalscheStelle',
    'Ausserhalb', 'ZeileNull', 'Gemischt', 'OhnePfad']) {
    const r = lauf(grund);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== 9));
    const e = r.resultate[9];
    assert.deepEqual(e.zeilen, grund === 'Beide' ? [111] : []);
    if (grund === 'Start' || grund === 'Beide') {
        assert.deepEqual(e.startzeilen, grund === 'Beide' ? [profil, laden] : [profil]);
        assert.equal(e.zuordnungUnklar, undefined);
    } else {
        assert.equal(e.zuordnungUnklar, true);
        assert.equal(e.startzeilen, undefined);
    }
}
assert.equal(läufe, 54);
console.log('BILDPROBEN-TEST-V8', proben.length, läufe);
