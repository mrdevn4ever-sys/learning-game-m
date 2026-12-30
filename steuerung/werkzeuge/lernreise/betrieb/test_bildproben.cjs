'use strict';

const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { ausführen, proben, prüfen } = require('./bildproben.cjs');
const { untersuchen } = require('./simulator.cjs');
const sha = '6'.repeat(40), ziel = '33333333-4444-5555-6666-111111111111';
const status = { result: 'Passed', totalTestCount: 1, passedTests: 1, failedTests: 0, skippedTests: 0,
    expectedFailures: 0, testFailures: [], devicesAndConfigurations: [{ device: { deviceId: ziel } }] };
const baum = (id, children = []) => ({ testNodes: [
    { nodeType: 'Test Case', nodeIdentifier: id, result: 'Passed', children }
] });
const unterBundle = (t, name = 'ChnobelUITests.xctest') => ({ testNodes: [
    { nodeType: 'UI test bundle', name, result: 'Passed', children: t.testNodes }
] });
function abweichung(art, zusammenfassung, testbaum) {
    switch (art) {
        case 'Fremdgerät':
            return [{ ...zusammenfassung, devicesAndConfigurations: [{ device: { deviceId: ziel.replace('3', '4') } }] }, testbaum];
        case 'Doppelgerät':
            return [{ ...zusammenfassung, devicesAndConfigurations: status.devicesAndConfigurations.concat(status.devicesAndConfigurations) }, testbaum];
        case 'Warnung':
            return [{ ...zusammenfassung, runtimeWarningCount: 1 }, testbaum];
        case 'Fremdbündel':
            return [zusammenfassung, unterBundle(testbaum, 'PRIVAT.xctest')];
        case 'Fremdkürzel':
            return [zusammenfassung, unterBundle(baum(testbaum.testNodes[0].nodeIdentifier.split('/').slice(1).join('/')), 'PRIVAT.xctest')];
        default:
            return [zusammenfassung, testbaum];
    }
}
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
    'LernmaterialUITests/testHausSkizzeNachSpeichernWiederOeffnen',
    'LernmaterialUITests/testKontrastUrteilErstZumGeaendertenBild',
    'LernmaterialUITests/testSameEnvelopeWithAChangedPlan',
    'LernmaterialUITests/testSchweizerThemenfilternOhneSuchwortMitEigenerAufgabe',
    'LernmaterialUITests/testWeiterBildwahlNurImPassendenKantonNachNeustart'
].map(id => 'ChnobelUITests/' + id));
assert.equal(new Set(proben).size, 25);
for (const i of [-1, 1.5, 25, '9', null]) assert.equal(prüfen(i, 0, status, baum(proben[0]), ziel), false);
for (const [i, id] of proben.entries()) {
    const t = baum(id);
    assert.equal(prüfen(i, 0, status, t, ziel), true);
    assert.equal(untersuchen(id, 0, status, t, ziel), false);
    assert.equal(prüfen(i, 0, status, t), false);
    for (const variante of [id, id.slice(id.indexOf('/') + 1), id.replace('/', '.')]) {
        for (const form of [variante, variante + '()']) {
            const bericht = unterBundle(baum(form));
            const kurz = !form.startsWith('ChnobelUITests');
            assert.equal(prüfen(i, 0, status, baum(form), ziel), !kurz);
            for (const j of proben.keys()) assert.equal(prüfen(j, 0, status, bericht, ziel), j === i);
        }
    }
    assert.equal(prüfen(i, 65, status, t, ziel), false);
    assert.equal(prüfen(i, 0, status, baum(id, [{ nodeType: 'Runtime Warning' }]), ziel), false);
    assert.equal(prüfen(i, 0, status, baum(id, [{ nodeType: 'Issue', result: 'Passed' }]), ziel), false);
    assert.equal(prüfen(i, 0, status, baum(id, null), ziel), false);
    assert.equal(prüfen(i, 0, status, { testNodes: [] }, ziel), false);
    assert.equal(prüfen(i, 0, status, { testNodes: [...t.testNodes, ...t.testNodes] }, ziel), false);
    for (const z of [{ passedTests: 0 }, { totalTestCount: 0 }, { failedTests: 1 }, { expectedFailures: 1 },
        { skippedTests: 1 }, { testFailures: ['fehler'] }, { result: 'Skipped' }]) {
        assert.equal(prüfen(i, 0, { ...status, ...z }, t, ziel), false);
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

// Nummer, verzögerter Teilschritt und fremde Methode derselben Suite.
const störungen = new Map([
    [11, ['tests', 24]],
    [15, ['xcodebuild', 17]], [16, ['summary', 18]], [17, ['tests', 15]],
    [18, ['xcodebuild', 16]], [19, ['summary', 20]], [20, ['tests', 19]],
    [21, ['xcodebuild', 22]], [22, ['summary', 21]], [23, ['tests', 4]], [24, ['xcodebuild', 11]]
]);
const zeitfehler = { status: 0, error: { code: 'ETIMEDOUT', message: 'PRIVAT ' + ziel } };
let läufe = 0;
function lauf(störung, fremdeProbe, heftfehler) {
    läufe++;
    const meldungen = [];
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
            assert.equal(meldungen.length, 2 * nummer + 1);
            assert.deepEqual(meldungen.at(-1), { position: nummer + 1, schritt: 'start' });
            aufrufe.push(args.filter(a => a.startsWith('-only-testing:')));
            bündel.push(args[args.indexOf('-resultBundlePath') + 1]);
            assert.equal(args.at(-1), 'test-without-building');
            if (störung === 'Zeit' + nummer && störungen.get(nummer)[0] === cmd) return zeitfehler;
            if (störung === 'Heft' + nummer) return { status: 0, ...heftfehler };
            if (störung === 'Verwechselt' + nummer) {
                const andere = störungen.get(nummer)[1];
                return { status: 0, stderr: fehlermeldung(andere, 67) };
            }
            if (störung === 'Profil' + nummer) {
                const ort = fehlermeldung(nummer, profil, 'LernreiseUITests');
                return { status: 0, stdout: ort, stderr: ort };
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
        const art = nummer === fremdeProbe ? störung : '';
        const [kurz, lang] = abweichung(art, status, baum(proben[probe], kinder));
        const antwort = args[3] === 'summary' ? kurz : lang;
        if (störung === 'Zeit' + nummer && störungen.get(nummer)[0] === args[3]) {
            return { ...zeitfehler, stdout: JSON.stringify(antwort) };
        }
        return { status: 0, stdout: nummer === 1 && störung === 'Daten' ? 'PRIVAT' : JSON.stringify(antwort) };
    }, m => {
        meldungen.push(m);
        if (störung === 'Unterbrechung' && m.position === 24 && m.schritt === 'start') {
            assert.equal(aufrufe.length, 23);
            assert.equal(meldungen.length, 47);
            assert.doesNotMatch(JSON.stringify(meldungen), /bestanden|PRIVAT|Privat|freigabe|33333333-/);
            throw new Error('Kein Schlussbericht');
        }
    });
    assert.equal(meldungen.length, 50);
    for (const [i, eintrag] of ergebnis.resultate.entries()) {
        assert.ok(['xcodebuild', 'summary', 'tests', 'abgleich'].includes(eintrag.schritt));
        assert.deepEqual(meldungen[2 * i], { position: i + 1, schritt: 'start' });
        assert.deepEqual(meldungen[2 * i + 1], { position: i + 1, schritt: eintrag.schritt });
    }
    assert.deepEqual(aufrufe, proben.map(id => ['-only-testing:' + id]));
    if (!störung) {
        assert.deepEqual(bündel, proben.flatMap((_, i) => Array(3).fill('/tmp/bildprobe-synthetisch/bildprobe-' + i + '.xcresult')));
        const git = [['git', 40000], ['git', 40000]];
        assert.deepEqual(grenzen, [...git, ...proben.flatMap(() =>
            [['xcodebuild', 600000], ['xcrun', 40000], ['xcrun', 40000]]), ...git]);
        assert.equal(grenzen.reduce((summe, [, ms]) => summe + ms, 0), 286 * 60000);
    }
    assert.equal(stand, 2);
    assert.equal(ergebnis.resultate.length, 25);
    assert.deepEqual(ergebnis.resultate.map(e => e.fall), proben);
    assert.doesNotMatch(JSON.stringify(ergebnis), /PRIVAT|Privat|33333333-|43333333-|Profiltext|\.swift|\/tmp\/|\.xcresult/);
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
for (const nr of [3, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]) {
    const r = lauf('Einzelfall' + nr);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
    assert.deepEqual(r.resultate[nr].zeilen, [22, 67]);
}
for (const [nr, [schritt]] of störungen) {
    for (const grund of ['Zeit', 'Verwechselt']) {
        const r = lauf(grund + nr);
        assert.equal(r.bestanden, false);
        assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
        const e = r.resultate[nr];
        assert.deepEqual(e.zeilen, []);
        if (grund === 'Zeit') assert.equal(e.schritt, schritt);
        else assert.equal(e.zuordnungUnklar, true);
    }
}
for (const nr of [21, 22, 23, 24]) {
    const r = lauf('Profil' + nr);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
    assert.deepEqual(r.resultate[nr].zeilen, []);
    assert.deepEqual(r.resultate[nr].startzeilen, [profil]);
    assert.equal(r.resultate[nr].zuordnungUnklar, undefined);
}
// Weder Skizzen, Bildwahl, Nachschlagen noch Gestalten dürfen innerhalb
// ihrer Gruppe bei grüner Zusammenfassung mit einem anderen Fall bestehen.
for (const gruppe of [[3, 19, 20], [11, 24], [4, 23], [21, 22]]) {
    for (const nr of gruppe) for (const fremd of gruppe) {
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
assert.equal(läufe, 78);
assert.throws(() => lauf('Unterbrechung'), /Kein Schlussbericht/);
assert.equal(läufe, 79);
console.log('BILDPROBEN-TEST-V10', proben.length, läufe);

// Eigene Bindung für den Einstieg. Ein Fehler in einem Fall darf keinen
// anderen Fall grün machen und darf keine Rohmeldungen ausgeben.
const { einstieg, einstiegsprobe, spur } = require('./bildproben.cjs');
assert.deepEqual(einstieg, [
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
assert.equal(Object.isFrozen(einstieg), true);
const phasen = ['start','vordergrund','profil','station','treffer','bereit','tap','klasse','offen'];
const zeichen = phasen.map(t => 'ChnobelEinstieg1|' + t).join('\r\n');
assert.deepEqual(spur({ stdout: zeichen }), phasen);
assert.deepEqual(spur({ stdout: 'XYZChnobelEinstieg1|bereit\nChnobelEinstieg1|PRIVATE',
    stderr: 'ChnobelEinstieg1|profil|Name\nprivat' }), []);
assert.equal(spur({ stdout: (zeichen + '\n').repeat(500) }).length, 36);
let versuche = 0;
function einstiegSimulieren(fehler = '', nr = -1) {
    let index = -1, stand = 0;
    const signale = [], filter = [];
    versuche++;
    const ausgabe = einstiegsprobe(sha, '/tmp/einstieg-probe', ziel, (cmd, args, zeit) => {
        if (cmd === 'git') {
            if (args[0] === 'rev-parse') {
                stand++;
                return { status: 0, stdout: fehler === 'Quelle' && stand === 2 ? '9'.repeat(40) : sha };
            }
            return { status: 0, stdout: '' };
        }
        if (cmd === 'xcodebuild') {
            index++;
            filter.push(args.filter(a => a.startsWith('-only-testing:')));
            assert.equal(zeit, 600000);
            assert.equal(args[args.indexOf('-resultBundlePath') + 1], '/tmp/einstieg-probe/einstieg-' + index + '.xcresult');
            assert.equal(args.at(-1), 'test-without-building');
            if (nr === index && fehler === 'Zeit') return zeitfehler;
            const [, suite, name] = einstieg[index].split('/');
            const ort = '/PRIVAT/produkt/App/ChnobelUITests/LernreiseUITests.swift:' + profil +
                ': error: -[ChnobelUITests.' + suite + ' ' + name + '] : PRIVAT';
            return { status: nr === index && fehler === 'Code' ? 65 : 0,
                stdout: 'PRIVAT\n' + zeichen + '\n' + ziel, stderr: nr === index && fehler === 'Helfer' ? ort : '' };
        }
        assert.equal(cmd, 'xcrun');
        const art = args[3];
        const störung = index === nr ? fehler : '';
        const [kurz, lang] = abweichung(störung, { ...status, skippedTests: störung === 'Übersprungen' ? 1 : 0 },
            baum(einstieg[störung === 'Vertauscht' ? (index + 1) % 9 : index],
                störung === 'Unterknoten' ? [{ nodeType: 'Issue', result: 'Passed' }] : []));
        const aus = art === 'summary' ? kurz : lang;
        return { status: 0, stdout: störung === 'Daten' ? 'PRIVAT' : JSON.stringify(aus) };
    }, m => signale.push(m));
    assert.equal(stand, 2);
    assert.deepEqual(filter, einstieg.map(t => ['-only-testing:' + t]));
    assert.equal(signale.length, 18);
    assert.equal(ausgabe.freigabe, false);
    assert.equal(ausgabe.bestanden, nr === -1);
    assert.equal(ausgabe.produkt, sha);
    assert.deepEqual(ausgabe.resultate.map(t => t.fall), einstieg);
    assert.doesNotMatch(JSON.stringify([ausgabe, signale]), /PRIVAT|33333333|43333333|\/tmp\/|\.swift|\.xcresult/);
    for (const [i, ergebnis] of ausgabe.resultate.entries()) {
        assert.equal(ergebnis.bestanden, i !== nr);
        assert.deepEqual(ergebnis.spur, i === nr && fehler === 'Zeit' ? [] : phasen);
        if (i === nr && fehler === 'Helfer') assert.deepEqual(ergebnis.startzeilen, [profil]);
    }
}
einstiegSimulieren();
for (const nr of einstieg.keys()) {
    for (const fehler of ['Zeit','Code','Daten','Vertauscht','Übersprungen','Unterknoten']) {
        einstiegSimulieren(fehler, nr);
    }
}
for (let nr = 1; nr <= 6; nr++) einstiegSimulieren('Helfer', nr);
assert.throws(() => einstiegSimulieren('Quelle'), /Quelle/);
assert.equal(versuche, 62);
console.log('EINSTIEG-TEST-V1', einstieg.length, versuche);

// Regulärer Start und Bildhilfe. Die historischen Neustarts, die gesperrte
// Zeitpause und die eigenen Zeit- und Speichermessungen bleiben getrennt.
const heft = readFileSync('produkt/App/ChnobelUITests/ReiseheftUITests.swift', 'utf8');
const [fälle, betrieb] = heft.split('final class BetriebUITests: XCTestCase {');
const aufrufe = (text, zeile) => text.split(/\r?\n/).filter(s => s.trim() === zeile).length;
const regulär = aufrufe(fälle, 'let app = start()');
const bilder = aufrufe(fälle, 'let app = bildstart()');
const zweiteZiffer = 'func testZweitesFeldEntfernenUndErsteZifferBehalten() {';
const erweitert = fälle.includes(zweiteZiffer);
if (erweitert) {
    assert.equal(fälle.split(zweiteZiffer).length, 2);
    assert.ok(fälle.includes(zweiteZiffer + '\n        let app = start()'));
}
assert.equal(regulär, erweitert ? 14 : 13);
assert.equal(bilder, 2);
const startfolge = 'print("ChnobelEinstieg1|start")\napp.launch()\napp.prüfeReiseheftStart()';
const mitHelfer = fälle.split(/\s+@MainActor /).filter(m => m.includes('app.prüfeReiseheftStart()'));
assert.deepEqual(mitHelfer.map(m => /func (\w+)\(/.exec(m)[1]), [
    'start', 'bildstart'
]);
for (const m of mitHelfer) {
    assert.ok(m.split(/\r?\n/).map(z => z.trim()).join('\n').includes(startfolge));
    assert.equal(aufrufe(m, 'app.prüfeReiseheftStart()'), 1);
}
assert.ok(!betrieb.includes('app.prüfeReiseheftStart()'));

// Jede Zuordnung muss auch bei grünem Ergebnisbaum und Exitcode null
// einen Fehler melden. Falsche oder vermischte Quellen bleiben unklar.
const vorher = läufe + versuche;
einstiegSimulieren('Helfer', 0);
for (const nr of [0, 1]) {
    const datei = 'LernreiseUITests';
    const richtig = fehlermeldung(nr, profil, datei);
    const eigen = fehlermeldung(nr, 22);
    const prüfenHeft = fehler => {
        const r = lauf('Heft' + nr, undefined, fehler);
        assert.equal(r.bestanden, false);
        assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
        return r.resultate[nr];
    };
    const beide = prüfenHeft({ stdout: eigen + '\n' + fehlermeldung(nr, laden, datei),
        stderr: richtig + '\r\n' + richtig });
    assert.deepEqual(beide.zeilen, [22]);
    assert.deepEqual(beide.startzeilen, [profil, laden]);
    assert.equal(beide.zuordnungUnklar, undefined);
    for (const fremd of [
        fehlermeldung(1 - nr, profil, datei),
        fehlermeldung(nr, profil, datei, 'LernmaterialUITests'),
        fehlermeldung(nr, profil, 'LernmaterialUITests'),
        fehlermeldung(nr, start, datei),
        fehlermeldung(nr, reise.length + 1, datei)
    ]) {
        const e = prüfenHeft({ stdout: richtig + '\n' + eigen, stderr: fremd });
        assert.equal(e.zuordnungUnklar, true);
        assert.deepEqual(e.zeilen, []);
        assert.equal(e.startzeilen, undefined);
    }
}
const zusatz = läufe + versuche - vorher;
assert.equal(zusatz, 13);
console.log('HEFTHELFER-TEST-V1', regulär, bilder, mitHelfer.length, zusatz);

// Die echte Modulschnittstelle im eigenen Node-Prozess prüfen. Der simulierte
// Abbruch in xcresulttool lässt keinen Schlussbericht und kein finally mehr zu.
function spurprozess(sha, ziel, profil, modus) {
    const { einstiegsprobe, einstieg, ausführen } = require(process.argv[1]);
    const { writeSync } = require('node:fs');
    let position = 0, stand = 0;
    function starten(cmd, args) {
        if (cmd === 'git') {
            if (args[0] !== 'rev-parse') return { status: 0, stdout: '' };
            stand++;
            return { status: 0, stdout: modus === 'Quelle' && stand === 2 ? '7'.repeat(40) : sha };
        }
        if (cmd === 'xcodebuild') {
            position++;
            const [, suite, name] = einstieg[0].split('/');
            const ort = (datei, nr) => '/PRIVAT/produkt/App/ChnobelUITests/' + datei + '.swift:' + nr +
                ': error: -[ChnobelUITests.' + suite + ' ' + name + '] : PRIVAT';
            const roh = 'ChnobelEinstieg1|';
            if (position === 1) return { status: 0, error: { code: 'ETIMEDOUT', message: 'PRIVAT' },
                stdout: roh + 'start\r\n' + ort(suite, 22) + '\n' + roh + 'vor',
                stderr: ort('LernreiseUITests', profil) + '\n' + roh + 'profil\n' + ziel };
            if (position === 2) return { status: null, signal: 'SIGTERM',
                stdout: 'PRIVAT' + roh + 'start\n' + roh + 'station|PRIVAT\n' + roh + 'offen PRIVAT',
                stderr: ort(suite, 22) };
            if (position === 3) return { status: 65, stdout: (roh + 'tap\n').repeat(50) };
            return { status: 0, stdout: 'PRIVAT', stderr: Buffer.from(roh + 'start') };
        }
        if (cmd !== 'xcrun' || args[0] !== 'xcresulttool') process.exit(7);
        writeSync(1, 'lesen ' + position + '\n');
        if (modus === 'Abbruch') process.exit(8);
        return { status: 1, stderr: 'PRIVAT' };
    }
    const probe = modus === 'Bilder' ? ausführen : einstiegsprobe;
    try {
        const r = probe(sha, '/tmp/spurprobe', ziel, starten);
        if (r.bestanden || r.freigabe || r.resultate.length !== position) process.exit(9);
    } catch (fehler) {
        if (fehler.message === 'Quelle') process.exit(10);
        process.exit(11);
    }
}
function spurprobe(modus, code) {
    const args = JSON.stringify([sha, ziel, profil, modus]);
    const r = require('node:child_process').spawnSync(process.execPath,
        ['-e', '(' + spurprozess.toString() + ')(...' + args + ')', require.resolve('./bildproben.cjs')],
        { encoding: 'utf8', env: { RUNNER_TEMP: '/tmp/spurprobe', IPAD_ID: modus === 'Fremd' ? '' : ziel } });
    assert.equal(r.status, code);
    assert.equal(r.stderr, '');
    assert.doesNotMatch(r.stdout, /PRIVAT|33333333|43333333|\.swift|\/tmp\/|\.xcresult|bestanden|freigabe|Fehler|ETIMEDOUT/);
    return r.stdout.trim().split('\n').map(s => s.startsWith('EINSTIEG-SPUR-V1 ') ?
        JSON.parse(s.slice('EINSTIEG-SPUR-V1 '.length)) : s);
}
const teilspur = [
    { position: 1, spur: ['start', 'profil'], zeilen: [22], startzeilen: [profil] },
    { position: 2, spur: [], zeilen: [], zuordnungUnklar: true },
    { position: 3, spur: Array(36).fill('tap'), zeilen: [] }, 'lesen 3'
];
const ganzespur = teilspur.concat([4, 5, 6, 7, 8, 9].flatMap(position =>
    [{ position, spur: [], zeilen: [] }, 'lesen ' + position]));
const gemessen = spurprobe('Alle', 0);
assert.deepEqual(gemessen, ganzespur);
assert.deepEqual(spurprobe('Abbruch', 8), teilspur);
assert.deepEqual(spurprobe('Quelle', 10), ganzespur);
assert.deepEqual(spurprobe('Fremd', 0), ganzespur.filter(s => typeof s === 'string'));
assert.deepEqual(spurprobe('Bilder', 0), proben.slice(2).map((_, i) => 'lesen ' + (i + 3)));
console.log('EINSTIEG-SPUR-TEST-V1', gemessen.filter(s => typeof s === 'object').length, teilspur.length - 1);

// Eine einzelne falsche Zuordnung sperrt den gesamten Durchlauf. Die bisher
// geprüften Positionen und die folgenden Fälle bleiben einzeln auswertbar.
const davor = [läufe, versuche];
for (const art of ['Fremdgerät', 'Doppelgerät', 'Warnung', 'Fremdbündel', 'Fremdkürzel']) {
    for (const nr of proben.keys()) {
        const r = lauf(art, nr);
        assert.equal(r.bestanden, false);
        assert.deepEqual(r.resultate.map(e => e.bestanden), proben.map((_, i) => i !== nr));
        assert.equal(r.resultate[nr].schritt, 'abgleich');
    }
    for (const nr of einstieg.keys()) einstiegSimulieren(art, nr);
}
assert.deepEqual([läufe - davor[0], versuche - davor[1]], [125, 45]);
console.log('ZIELBINDUNG-TEST-V1', läufe - davor[0], versuche - davor[1]);
