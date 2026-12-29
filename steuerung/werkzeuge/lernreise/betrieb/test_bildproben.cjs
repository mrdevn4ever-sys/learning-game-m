'use strict';

const assert = require('node:assert/strict');
const { ausführen, proben, prüfen } = require('./bildproben.cjs');
const { untersuchen } = require('./simulator.cjs');
const sha = '6'.repeat(40), ziel = '33333333-4444-5555-6666-111111111111';
const status = { result: 'Passed', totalTestCount: 1, passedTests: 1, failedTests: 0, skippedTests: 0,
    expectedFailures: 0, testFailures: [] };
const baum = (id, children = []) => ({ testNodes: [
    { nodeType: 'Test Case', nodeIdentifier: id, result: 'Passed', children }
] });
assert.equal(new Set(proben).size, 9);
for (const [i, id] of proben.entries()) {
    const t = baum(id);
    assert.equal(prüfen(i, 0, status, t), true);
    assert.equal(untersuchen(id, 0, status, t), false);
    assert.equal(prüfen((i + 1) % 9, 0, status, t), false);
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
function lauf(störung) {
    const aufrufe = [];
    let nummer = -1, stand = 0;
    const ergebnis = ausführen(sha, '/tmp/bildprobe-synthetisch', ziel, (cmd, args) => {
        if (cmd === 'git') {
            if (args[0] === 'status') return { status: 0, stdout: '' };
            stand++;
            return { status: 0, stdout: störung === 'Quelle' && stand > 1 ? 'anderer Stand' : sha };
        }
        if (cmd === 'xcodebuild') {
            nummer++;
            aufrufe.push(args.filter(a => a.startsWith('-only-testing:')));
            assert.equal(args.at(-1), 'test-without-building');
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
        const kinder = nummer === 7 && (störung === 'Laufzeitwarnung' || störung === 'Unterknoten im Testfall') ?
            [{ nodeType: störung === 'Laufzeitwarnung' ? 'Runtime Warning' : 'PRIVAT ' + ziel,
                result: 'Passed', name: 'PRIVAT ' + ziel }] : [];
        const antwort = args[3] === 'summary' ? status : baum(proben[nummer], kinder);
        return { status: 0, stdout: nummer === 1 && störung === 'Daten' ? 'PRIVAT' : JSON.stringify(antwort) };
    });
    assert.deepEqual(aufrufe, proben.map(id => ['-only-testing:' + id]));
    assert.equal(stand, 2);
    assert.doesNotMatch(JSON.stringify(ergebnis), /PRIVAT|Privat|33333333-/);
    assert.equal(ergebnis.freigabe, false);
    return ergebnis;
}
assert.equal(lauf('').bestanden, true);
for (const grund of ['Abbruch', 'Fehler', 'Widerspruch', 'Daten']) {
    const r = lauf(grund);
    assert.equal(r.bestanden, false);
    assert.deepEqual(r.resultate.map(e => e.bestanden), [true, false, true, true, true, true, true, true, true]);
    if (grund === 'Fehler') assert.deepEqual(r.resultate[1].zeilen, [601]);
}
assert.throws(() => lauf('Quelle'), /Quelle/);
const mond = lauf('Mond');
assert.equal(mond.bestanden, false);
assert.deepEqual(mond.resultate.map(e => e.bestanden), [true, true, true, true, false, true, true, true, true]);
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
console.log('BILDPROBEN-TEST-V5 9 13');
