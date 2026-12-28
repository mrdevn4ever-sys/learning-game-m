'use strict';
const { messen, untersuchen, faelle, spitzen } = require('./simulator.cjs');
const plan = require('./grenzen-v1.json');
const sha = '9'.repeat(40);
const ziel = '11111111-abcd-1234-5678-999999999999';
const status = { result: 'Passed', totalTestCount: 1, passedTests: 1,
    failedTests: 0, skippedTests: 0, expectedFailures: 0, testFailures: [] };
const baum = (test, kinder = []) => ({
    testNodes: [{ children: [{ nodeType: 'Test Case', result: 'Passed', nodeIdentifier: test, children: kinder }] }]
});
let n = 0;
function check(wert) {
    if (!wert) throw new Error('Prüfung ' + (n + 1));
    n++;
}
for (const [i, id] of faelle.entries()) {
    check(untersuchen(id, 0, status, baum(id)));
    check(untersuchen(id, 0, status, baum(id.split('/').slice(1).join('/').replace('()', ''))));
    check(!untersuchen(id, 1, status, baum(id)));
    check(!untersuchen(id, 0, status, baum(faelle[(i + 1) % 4])));
    check(!untersuchen(id, 0, status, baum(id, [{ nodeType: 'Runtime Warning' }])));
    check(!untersuchen(id, 0, status, { testNodes: [] }));
    check(!untersuchen(id, 0, { ...status, totalTestCount: 2 }, baum(id)));
    check(!untersuchen(id, 0, { ...status, result: 'Failed' }, baum(id)));
}

for (const falsch of [{ failedTests: 1 }, { skippedTests: 1 }, { expectedFailures: 1 },
    { testFailures: ['Hinweis'] }, { testFailures: undefined }]) {
    check(!untersuchen(faelle[0], 0, { ...status, ...falsch }, baum(faelle[0])));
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

function fall(fehler) {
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
                    const wert = fehler === 'Langsam' && name === 'lesen' ? regel.maximum + 1 : 10;
                    werte.push('ChnobelBetrieb1|simulator|' + name + '|' + k + '|' + wert);
                }
            }
            if (fehler === 'Quelle' && nummer === 3) werte.push('ChnobelBetrieb1|simulator|start|1|2');
            return { stdout: werte.join('\n'), status: fehler === 'Exit' && nummer === 0 ? 1 : 0 };
        }
        if (args[3] === 'metrics') {
            if (nummer !== 3 || !args.at(-1).endsWith('/betriebsprobe-3.xcresult')) throw new Error('Falsches Bündel');
            const werte = fehler === 'OhneSpitzen' ? [] : fehler === 'Doppelt' ? [normal, normal]
                : [fehler === 'Speicher' ? zuViel : normal];
            return { stdout: JSON.stringify(daten(werte)), status: fehler === 'Export' ? 1 : 0 };
        }
        const inhalt = args[3] === 'summary' ? status : baum(aktuell,
            fehler === 'Warnung' && nummer === 1 ? [{ nodeType: 'Runtime Warning' }] : []);
        return { stdout: JSON.stringify(inhalt), status: 0 };
    });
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
