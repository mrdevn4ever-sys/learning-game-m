'use strict';
const { messen, untersuchen, faelle } = require('./simulator.cjs');
const plan = require('./grenzen-v1.json');
const sha = '9'.repeat(40);
const ziel = '1'.repeat(36);
const status = { result: 'Passed', totalTestCount: 1, passedTests: 1 };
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
        const daten = args[3] === 'summary' ? status : baum(aktuell,
            fehler === 'Warnung' && nummer === 1 ? [{ nodeType: 'Runtime Warning' }] : []);
        return { stdout: JSON.stringify(daten), status: 0 };
    });
    check(aufrufe === 4 && !bericht.freigabe);
    return bericht;
}
check(fall('').diagnoseOK);
for (const fehler of ['Timeout', 'Fehlt', 'Langsam', 'Quelle', 'Exit', 'Warnung']) check(!fall(fehler).diagnoseOK);
console.log(n + ' Gegenproben zur Simulatorzuordnung bestanden.');
