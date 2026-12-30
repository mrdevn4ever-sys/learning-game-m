'use strict';
const { messen, untersuchen, einzeltest, faelle, spitzen } = require('./simulator.cjs');
const plan = require('./grenzen-v1.json');
const sha = '9'.repeat(40);
const ziel = '11111111-abcd-1234-5678-999999999999';
const status = { result: 'Passed', totalTestCount: 1, passedTests: 1,
    failedTests: 0, skippedTests: 0, expectedFailures: 0, testFailures: [],
    devicesAndConfigurations: [{ device: { deviceId: ziel.toUpperCase() } }] };
const baum = (test, kinder = []) => ({
    testNodes: [{ nodeType: 'Test Case', result: 'Passed', nodeIdentifier: test, children: kinder }]
});
function pfad(test) {
    const [modul, klasse, name] = test.replace(/\(\)$/, '').split('/');
    const art = modul === 'ChnobelUITests' ? 'UI test bundle' : 'Unit test bundle';
    const blatt = { nodeType: 'Test Case', result: 'Passed', name: name + '()',
        nodeIdentifier: klasse + '/' + name, children: [] };
    const suite = { nodeType: 'Test Suite', name: klasse, result: 'Passed', children: [blatt] };
    const bündel = { nodeType: art, name: modul + '.xctest', result: 'Passed', children: [suite] };
    const plan = { nodeType: 'Test Plan', name: 'Chnobel', result: 'Passed', children: [bündel] };
    return { plan, bündel, suite, blatt, baum: { testNodes: [plan] } };
}
let n = 0;
function check(wert) {
    if (!wert) throw new Error('Prüfung ' + (n + 1));
    n++;
}
for (const [i, id] of faelle.entries()) {
    check(untersuchen(id, 0, status, baum(id), ziel));
    check(untersuchen(id, 0, status, pfad(id).baum, ziel));
    check(!untersuchen(id, 1, status, baum(id), ziel));
    check(!untersuchen(id, 0, status, baum(faelle[(i + 1) % 4]), ziel));
    check(!untersuchen(id, 0, status, baum(id, [{ nodeType: 'Runtime Warning' }]), ziel));
    check(!untersuchen(id, 0, status, { testNodes: [] }, ziel));
    check(!untersuchen(id, 0, { ...status, totalTestCount: 2 }, baum(id), ziel));
    check(!untersuchen(id, 0, { ...status, result: 'Failed' }, baum(id), ziel));
}

for (const falsch of [{ failedTests: 1 }, { skippedTests: 1 }, { expectedFailures: 1 },
    { testFailures: ['Hinweis'] }, { testFailures: undefined }]) {
    check(!untersuchen(faelle[0], 0, { ...status, ...falsch }, baum(faelle[0]), ziel));
}

const id = 'com.apple.dt.XCTMetric_Memory-ch.chnobel.app.';
const normal = {
    displayName: 'Memory Peak Physical (Chnobel)', identifier: id + 'physical_peak',
    unitOfMeasurement: 'kB', polarity: 'prefers smaller', measurements: [1, 1.024, 3, 4, 268435.456]
};
const zuViel = { ...normal, measurements: [1, 268435.456001, 3, 4, 5] };
const delta = { ...normal, identifier: id + 'physical', displayName: 'Memory Physical (Chnobel)' };
const absolut = { ...normal, identifier: id + 'physical_absolute', displayName: 'Absolute Memory Physical (Chnobel)' };
const fallID = 'BetriebUITests/testBetriebsprobeSpeicherBeimWegwechsel()';
const daten = (metrics, testIdentifier = fallID) => [{ testIdentifier, testRuns: [{ device: { deviceId: ziel.toUpperCase() }, metrics }] }];
const ram = werte => spitzen(werte, plan.arbeitsspeicher, ziel);
const vergleich = ram(daten([delta, normal, absolut]));
check(vergleich.maximum === 268435456 && !vergleich.ausserhalb && vergleich.messwerte[1] === 1024);
check(vergleich.messwerte.length === 5 && !vergleich.bündelUnabhängigGeprüft);
check(ram(daten([zuViel])).ausserhalb && ram(daten([zuViel])).maximum === 268435457);
for (const name of ['ChnobelUITests.' + fallID, 'ChnobelUITests/' + fallID, faelle[3]]) {
    check(ram(daten([normal], name)).maximum === vergleich.maximum);
}
for (const andere of [null, {}, [], daten([]),
    [{ testIdentifier: fallID, testRuns: [{ metrics: [normal] }] }],
    [{ testIdentifier: fallID, testRuns: [{ device: { deviceId: ziel.replace('a', 'b') }, metrics: [normal] }] }], daten([normal, normal]), daten([delta, absolut]),
    daten([normal, delta, delta]), daten([normal], faelle[2]), daten([normal], 'Fremd.' + fallID),
    [...daten([normal]), ...daten([normal])], [{ testIdentifier: fallID, testRuns: [] }],
    [{ testIdentifier: fallID, testRuns: [{ metrics: [normal] }, { metrics: [normal] }] }],
    ...[{ identifier: 'com.apple.dt.XCTMetric_Memory.physical_peak' },
        { identifier: id.replace('app.', 'app.uitests.') + 'physical_peak' },
        { displayName: 'Memory Peak Physical' }, { unitOfMeasurement: 'KiB' },
        { polarity: 'prefers larger' }, { measurements: [1, 2, 3, 4, 5, 6] },
        { measurements: [1, 2, 3, 4] }, { measurements: null },
        ...[-2, 0, '', '4', null, NaN, Infinity, 1e16, undefined, true, {}]
            .map(z => ({ measurements: [1, 2, 3, 4, z] }))]
        .map(anders => daten([{ ...normal, ...anders }]))]) {
    let fehler = false;
    try { ram(andere); } catch { fehler = true; }
    check(fehler);
}

function fall(fehler, gebunden = false) {
    let aktuell, nummer, aufrufe = 0;
    const bericht = messen(sha, '/tmp/probe', ziel, (programm, args) => {
        if (programm === 'xcodebuild') {
            aktuell = args.find(a => a.startsWith('-only-testing:')).slice(14);
            nummer = faelle.indexOf(aktuell);
            aufrufe++;
            if (fehler === 'Timeout' && nummer === 3) throw new Error('Abbruch');
            const werte = [];
            for (const name of [['sichern', 'lesen', 'datei'], ['stimme', 'wiederholen', 'musik'], ['start'], []][nummer]) {
                const regel = plan.reihen[name];
                for (let k = 1; k <= regel.anzahl; k++) {
                    if (fehler === 'Fehlt' && name === 'start' && k === 5) continue;
                    if (fehler === 'Lücke' && name === 'stimme' && k === 5) continue;
                    const wert = fehler === 'Langsam' && name === 'lesen' ? regel.maximum + 1 : 10;
                    werte.push('ChnobelBetrieb1|simulator|' + name + '|' + k + '|' + wert);
                }
            }
            if (fehler === 'Falscher Wechsel' && nummer === 1) werte.push('ChnobelWechsel1|bereit');
            if (fehler === 'Falscher Start' && nummer === 0) werte.push('ChnobelStart1|simulator|1|7|3|19');
            if (fehler === 'Quelle' && nummer === 3) werte.push('ChnobelBetrieb1|simulator|start|1|2');
            if (nummer === 2) {
                for (let i = 1; i <= 5; i++) werte.push('ChnobelStart1|simulator|' + i + '|7|3|19');
                if (fehler === 'Startfolge') werte.pop();
            }
            if (nummer === 3) {
                werte.push('ChnobelWechsel1|bereit');
                if (fehler !== 'Wechselfolge') werte.push('ChnobelWechsel1|beendet');
                if (fehler === 'Zeitgrenze') return { status: null, error: { code: 'ETIMEDOUT' } };
                if (fehler === 'Privat') throw new Error('Privat-' + ziel);
            }
            if (fehler === 'Starttaste' && nummer === 2) {
                return { status: 65, stdout: werte.join('\n'), stderr: xcode(2, 598) };
            }
            if (fehler === 'Zugtaste' && nummer === 3) {
                return { status: 65, stdout: xcode(3, 629), stderr: '' };
            }
            return { stdout: werte.join('\n'), status: fehler === 'Exit' && nummer === 0 ? 1 : 0 };
        }
        if (args[3] === 'metrics') {
            if (nummer !== 3 || !args.at(-1).endsWith('/betriebsprobe-3.xcresult')) throw new Error('Falsches Bündel');
            const werte = fehler === 'OhneSpitzen' ? [] : fehler === 'Doppelt' ? [normal, normal]
                : [fehler === 'Speicher' ? zuViel : normal];
            if (fehler === 'Einheit') werte[0] = { ...normal, unitOfMeasurement: 'KiB' };
            if (fehler === 'Fremd') werte[0] = { ...normal, identifier: 'Privat-' + ziel };
            if (fehler === 'Zahl') werte[0] = { ...normal, measurements: [1, 2, 3] };
            if (fehler === 'Typ') werte[0] = { ...normal, measurements: [1, 2, 3, '4', 5] };
            if (fehler === 'Richtung') werte[0] = { ...normal, polarity: 'other' };
            if (fehler === 'Name') werte[0] = { ...normal, displayName: 'Privat-' + ziel };
            if (fehler === 'Unlesbar') return { stdout: 'Privat-' + ziel, status: 0 };
            if (fehler === 'Zuordnung') return { stdout: '[]', status: 0 };
            const quelle = daten(werte);
            if (fehler === 'Gerät') quelle[0].testRuns[0].device.deviceId = 'Privat-' + ziel;
            return { stdout: JSON.stringify(quelle), status: fehler === 'Export' ? 1 : 0 };
        }
        if (nummer === 1 && args[3] === 'summary' && fehler === 'Ziel') {
            return { stdout: JSON.stringify({ ...status, devicesAndConfigurations: [{ device: {
                deviceId: ziel.replace('a', 'e') } }] }), status: 0 };
        }
        const inhalt = args[3] === 'summary' ? status : baum(aktuell,
            fehler === 'Warnung' && nummer === 1 ? [{ nodeType: 'Runtime Warning' }] : []);
        return { stdout: JSON.stringify(inhalt), status: 0 };
    }, gebunden);
    check(aufrufe === 4 && !bericht.freigabe);
    return bericht;
}
const passt = fall('');
check(passt.diagnoseOK && passt.arbeitsspeicher.maximum === 268435456);
check(!JSON.stringify(passt).includes('Test Case'));
check(!JSON.stringify(passt).toLowerCase().includes(ziel));
const fehlend = fall('OhneSpitzen');
check(!fehlend.diagnoseOK && fehlend.messung !== null && fehlend.arbeitsspeicher === null);
check(!fall('Doppelt').diagnoseOK);
const spitze = fall('Speicher');
check(!spitze.diagnoseOK && spitze.arbeitsspeicher.ausserhalb && !spitze.messung.auffällig);
for (const fehler of ['Timeout', 'Fehlt', 'Langsam', 'Quelle', 'Exit', 'Warnung', 'Export']) check(!fall(fehler).diagnoseOK);
console.log(n + ' Gegenproben zur Simulatorzuordnung bestanden.');

const assert = require('node:assert/strict');
const { startabschnitte, wechselmarken } = require('./simulator.cjs');
const protokoll = Array.from({ length: 5 }, (_, i) => [
    'log ChnobelBetrieb1|simulator|start|' + (i+1) + '|1000',
    'log ChnobelStart1|simulator|' + (i+1) + '|700|301|20'
].join('\n')).join('\n');
assert.equal(startabschnitte(protokoll).length, 5);
assert.deepEqual(startabschnitte(protokoll)[4], { aufruf: 700, bedienbarkeit: 301, klassenwahl: 20 });
assert.equal(startabschnitte(protokoll.replaceAll('|301|', '|300|'))[0].bedienbarkeit, 300);
const fehlerwerte = ['|299|', '|302|', '|-1|', '|0|', '|3.1|', '|0301|', '|301|4|', '|NaN|'];
for (const w of fehlerwerte) assert.throws(() => startabschnitte(protokoll.replace('|301|', w)));
for (const falsch of [protokoll.replace('simulator', 'geraet'), protokoll.replace('start|1', 'start|2'),
    protokoll.replace('simulator|1|', 'simulator|3|'), protokoll.split('\n').slice(0, -1).join('\n'),
    protokoll + '\nChnobelStart1|simulator|5|700|300|20', protokoll.replace('|20\n', '|0\n')]) {
    assert.throws(() => startabschnitte(falsch));
}
const an = 'ChnobelWechsel1|bereit', aus = 'ChnobelWechsel1|beendet';
for (const falsch of [[], [an], [aus], [aus, an], [an, an, aus], [an, aus, aus], [an, aus + '|X']]) {
    assert.throws(() => wechselmarken(falsch.join('\n')));
}
assert.equal(passt.fehler.length, 0);
assert.equal(passt.startzeiten.length, 5);
assert.ok(passt.wechsel && passt.wechselBegonnen && passt.wechselBeendet);
const faelleMitFehler = [
    ['Falscher Wechsel', 1, 'messzeilen', 'Andere Testquelle'],
    ['Falscher Start', 0, 'messzeilen', 'Andere Testquelle'],
    ['Startfolge', 2, 'messzeilen', 'Startabschnitte'], ['Wechselfolge', 3, 'messzeilen', 'Wechselmarken'],
    ['Zeitgrenze', 3, 'xcodebuild', 'Zeitüberschreitung'], ['Privat', 3, 'xcodebuild', 'Unbekannter Fehler'],
    ['Einheit', 3, 'spitzen', 'Spitzeneinheit'], ['Fremd', 3, 'spitzen', 'Spitzenkennung'],
    ['Name', 3, 'spitzen', 'Spitzenname'], ['Richtung', 3, 'spitzen', 'Spitzenrichtung'],
    ['Zahl', 3, 'spitzen', 'Spitzenanzahl'], ['Typ', 3, 'spitzen', 'Speicherwert'],
    ['Unlesbar', 3, 'metrics', 'Bündel nicht lesbar'], ['Zuordnung', 3, 'spitzen', 'Testzuordnung'],
    ['Gerät', 3, 'spitzen', 'Falsches Zielgerät'], ['Export', 3, 'metrics', 'Ergebnisdatei'],
    ['Warnung', 1, 'abgleich', 'Laufzeitwarnung'], ['Exit', 0, 'abgleich', 'Test fehlgeschlagen'],
    ['Doppelt', 3, 'spitzen', 'Metrik mehrdeutig'], ['Quelle', 3, 'messzeilen', 'Andere Testquelle']
];
for (const [name, nr, schritt, grund] of faelleMitFehler) {
    const r = fall(name);
    assert.equal(r.diagnoseOK, false);
    assert.deepEqual(r.fehlgeschlagen, [faelle[nr]]);
    assert.deepEqual(r.fehler, [{ fall: nr, schritt, grund }]);
    assert.ok(!JSON.stringify(r).includes('Privat-') && !JSON.stringify(r).toLowerCase().includes(ziel));
}
const lücke = fall('Lücke');
assert.equal(lücke.messung, null);
assert.equal(lücke.diagnoseOK, false);
assert.deepEqual(lücke.fehler, [{ fall: null, schritt: 'auswertung', grund: 'Zahlenreihen ungültig' }]);
console.log('BETRIEBSWEGE-V1 5 14 7 ' + faelleMitFehler.length + ' 1');

const { fehlerstelle, bekannteDatei } = require('./simulator.cjs');
function xcode(nr, zeile) {
    const name = faelle[nr].split('/').at(-1);
    return '/Privat-' + ziel + '/produkt/App/ChnobelUITests/ReiseheftUITests.swift:' + zeile +
        ': error: -[ChnobelUITests.BetriebUITests ' + name + '] : Privat-' + ziel;
}
const alle = [[2, [596, 598, 601, 605]],
    [3, [620, 621, 624, 625, 627, 628, 629, 631, 632, 636, 637, 638, 639, 640, 641, 643]]];
const schritte = new Set();
for (const [nr, zeilen] of alle) {
    for (const zeile of zeilen) {
        const stdout = xcode(nr, zeile);
        const s = fehlerstelle(nr, { stdout, stderr: stdout }, true);
        assert.equal(s.zeile, zeile);
        schritte.add(s.prüfschritt);
        assert.equal(fehlerstelle(nr, { stdout }, false), null);
        assert.equal(fehlerstelle(nr === 2 ? 3 : 2, { stdout }, true), null);
        assert.equal(fehlerstelle(nr, { stdout: stdout.replace('ReiseheftUI', 'AndererUI') }, true), null);
        assert.equal(fehlerstelle(nr, { stdout: stdout.replace(': error:', ': warning:') }, true), null);
        assert.ok(!JSON.stringify(s).includes('Privat-'));
    }
}
assert.equal(schritte.size, 20);
assert.equal(fehlerstelle(2, { stdout: xcode(2, 598), stderr: xcode(2, 605) }, true), null);
assert.equal(fehlerstelle(2, { stdout: xcode(2, 621) }, true), null);
assert.equal(fehlerstelle(2, { stdout: xcode(2, 599) }, true), null);
assert.equal(fehlerstelle(3, { stdout: null }, true), null);
assert.equal(bekannteDatei(Buffer.from('anderer Stand')), false);
for (const [art, zeile] of [['Starttaste', 598], ['Zugtaste', 629]]) {
    const original = fall(art, true);
    assert.equal(original.fehler.length, 1);
    assert.equal(original.fehler[0].stelle.zeile, zeile);
    assert.equal(original.fehler[0].grund, 'Test fehlgeschlagen');
    assert.ok(!JSON.stringify(original).includes('Privat-') && !JSON.stringify(original).includes(ziel));
    assert.ok(!original.diagnoseOK && !original.freigabe);
    delete original.fehler[0].stelle;
    assert.deepEqual(original, fall(art, false));
}
console.log('BETRIEBSSTELLEN-V1 ' + schritte.size + ' 2');

// Die vier Simulatorfälle und die zusätzlichen Einzelproben verwenden
// dieselbe Grenze. Den Geräteschlüssel nur im Arbeitsspeicher vergleichen.
const zielabweichung = fall('Ziel');
assert.equal(zielabweichung.diagnoseOK, false);
assert.deepEqual(zielabweichung.fehlgeschlagen, [faelle[1]]);
assert.equal(zielabweichung.fehler[0].schritt, 'abgleich');
assert.ok(!JSON.stringify(zielabweichung).toLowerCase().includes(ziel.slice(0, 8)));

let gegenproben = 0;
const startfall = 'ChnobelUITests/LernmaterialUITests/testAntwortformInHausaufgabeOhneAbgabeUeben';
for (const test of [...faelle, startfall]) {
    const [modul, klasse] = test.split('/');
    const kurz = test.slice(test.indexOf('/') + 1);
    function prüfe(s, t, z, erwartet) {
        const vorher = JSON.stringify([s, t]);
        assert.equal(einzeltest(test, 0, s, t, z), erwartet);
        assert.equal(JSON.stringify([s, t]), vorher);
        if (!erwartet) gegenproben++;
    }
    for (const variante of [test, test.replace('/', '.'), test.replaceAll('/', '.')]) {
        prüfe(status, baum(variante), ziel, true);
    }
    const echt = pfad(test);
    echt.bündel.nodeIdentifier = modul;
    echt.suite.nodeIdentifier = modul + '/' + klasse;
    prüfe(status, echt.baum, ziel, true);
    prüfe(status, { testNodes: [echt.bündel] }, ziel, true);
    prüfe(status, { testNodes: [echt.suite] }, ziel, true);
    prüfe(status, baum(kurz), ziel, false);
    const ohneEltern = baum(kurz);
    ohneEltern.testNodes[0].name = test.replaceAll('/', '.');
    prüfe(status, ohneEltern, ziel, true);
    prüfe(status, baum(test, [{ nodeType: 'Test Case Run', result: 'Passed' }]), ziel, false);

    for (const falsch of [undefined, null, '', 10, [ziel], ziel.slice(1), ziel + ' ', ziel.replace('a', 'f')]) {
        prüfe(status, echt.baum, falsch, false);
        prüfe({ ...status, devicesAndConfigurations: [{ device: { deviceId: falsch } }] }, echt.baum, ziel, false);
    }
    for (const geräte of [null, undefined, [], [null], [{}], [{ device: {} }], {},
        [...status.devicesAndConfigurations, ...status.devicesAndConfigurations]]) {
        prüfe({ ...status, devicesAndConfigurations: geräte }, echt.baum, ziel, false);
    }
    for (const feld of ['warnings', 'warningCount', 'runtimeWarnings', 'runtimeWarningCount']) {
        for (const ok of [0, []]) prüfe({ ...status, [feld]: ok }, echt.baum, ziel, true);
        for (const falsch of [1, true, false, [1], '0', null]) {
            prüfe({ ...status, [feld]: falsch }, echt.baum, ziel, false);
        }
    }
    for (const feld of ['errors', 'failures', 'disabledTests']) {
        prüfe({ ...status, [feld]: 1 }, echt.baum, ziel, false);
    }
    for (const teil of ['plan', 'bündel', 'suite', 'blatt']) {
        for (const falsch of [{ result: 'Skipped' }, { result: 'Failed' }, { result: undefined },
            { testFailures: ['Fehler'] }, { errors: 1 }, { failures: 1 }, { expectedFailures: 1 },
            { disabledTests: 1 }, { failedTests: 1 }, { skippedTests: 1 }, { warnings: [1] },
            { nodeType: 'Runtime Warning' }, { children: null }]) {
            const pf = pfad(test);
            Object.assign(pf[teil], falsch);
            prüfe(status, pf.baum, ziel, false);
        }
    }
    for (const art of ['Test Bundle', modul === 'ChnobelUITests' ? 'UI test bundle' : 'Unit test bundle']) {
        const pf = pfad(test);
        pf.bündel.nodeType = art;
        prüfe(status, pf.baum, ziel, true);
    }
    for (const ändern of [
        p => { p.bündel.name = 'Fremd.xctest'; },
        p => { p.bündel.nodeIdentifier = 'Fremd'; },
        p => { p.bündel.nodeType = modul === 'ChnobelUITests' ? 'Unit test bundle' : 'UI test bundle'; },
        p => { p.suite.name = 'Fremd'; },
        p => { p.suite.nodeIdentifier = 'Fremd.' + klasse; },
        p => { p.suite.name = 'Fremd.' + klasse; },
        p => { p.blatt.name = 'testAndererFall()'; },
        p => { p.blatt.name = 'Fremd/' + kurz; },
        p => { p.blatt.nodeIdentifier = 'Fremd/' + kurz; },
        p => { p.blatt.nodeIdentifier = undefined; },
        p => { p.plan.children = [p.suite]; },
        p => { p.suite.children.push(p.blatt); },
        p => { p.bündel.children.push({ nodeType: 'Test Suite', name: klasse, result: 'Passed' }); },
        p => { p.baum.testNodes.push(p.plan); },
        p => { p.suite.children = [{ ...p.bündel, children: [p.blatt] }]; }
    ]) {
        // Auch eine vollständige Kennung darf widersprüchliche Eltern nicht überstimmen.
        const pf = pfad(test);
        pf.blatt.nodeIdentifier = test;
        ändern(pf);
        prüfe(status, pf.baum, ziel, false);
    }
}
console.log('ZIELBINDUNG-V1', faelle.length + 1, gegenproben);
