'use strict';
// Prüft beide öffentlichen Quelldateien, ohne Protokolle des Geräts zu lesen.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const { bindung, faelle, fehlerstelle } = require('./simulator.cjs');
const datei = 'produkt/App/ChnobelUITests/ReiseheftUITests.swift';
const option = process.argv.slice(4);
const schreibblatt = option[0] === '--schreibblatt';
assert.ok(option.length === 0 || (option.length === 1 && ['--tonanzeige', '--profilstart', '--schreibblatt'].includes(option[0])));
const text = process.argv.slice(2, 4).map(p => fs.readFileSync(p, 'utf8'));
assert.equal(text.length, 2);
const [alt, neu] = text;
const einstieg = 'final class BetriebUITests: XCTestCase {';
for (const t of text) assert.equal(t.split(einstieg).length, 2);
assert.equal(alt.split(einstieg)[1], neu.split(einstieg)[1]);
const abstand = neu.split(einstieg)[0].split('\n').length - alt.split(einstieg)[0].split('\n').length;
assert.equal(abstand, schreibblatt ? 136 : option[0] === '--profilstart' ? 88 : option.length === 1 ? 84 : 61);
const vorher = bindung(alt), nachher = bindung(neu);
assert.equal(vorher, true);
assert.ok(nachher && nachher !== vorher);
for (const t of text) {
    assert.equal(bindung(t + '\n'), false);
    assert.equal(bindung(t.replace('BetriebUITests', 'AndereTests')), false);
}
function log(nr, stelle) {
    const name = faelle[nr].split('/').at(-1);
    return '/UNBEKANNT/' + datei + ':' + stelle + ':14: error: -[ChnobelUITests.BetriebUITests ' + name + '] : PRIVAT';
}
let anzahl = 0;
for (const [nr, zeilen] of [[2, [596, 598, 601, 605]],
    [3, [620, 621, 624, 625, 627, 628, 629, 631, 632, 636, 637, 638, 639, 640, 641, 643]]]) {
    for (const z of zeilen) {
        const jetzt = z + abstand;
        assert.equal(alt.split('\n')[z-1], neu.split('\n')[jetzt-1]);
        const a = log(nr, z), b = log(nr, jetzt);
        const basis = fehlerstelle(nr, { stdout: a }, vorher);
        const wert = fehlerstelle(nr, { stdout: b, stderr: b }, nachher);
        assert.deepEqual(wert, { zeile: jetzt, prüfschritt: basis.prüfschritt });
        assert.doesNotMatch(JSON.stringify(wert), /PRIVAT|UNBEKANNT/);
        for (const falsch of [true, false, 61, 84, 88, 92, 136, 'Schreibblatt', Symbol('Schreibblatt'), 'Profilstart', Symbol('Profilstart'), 'Bildanleitung', Symbol('Bildanleitung'), 'Tonanzeige', Symbol('Tonanzeige')]) {
            assert.equal(fehlerstelle(nr, { stdout: b }, falsch), null);
        }
        assert.equal(fehlerstelle(nr, { stdout: a }, nachher), null);
        assert.equal(fehlerstelle(nr, { stdout: b, stderr: a }, nachher), null);
        assert.equal(fehlerstelle(nr, { stdout: b.replace(': error:', ': warning:') }, nachher), null);
        assert.equal(fehlerstelle(5-nr, { stdout: b }, nachher), null);
        anzahl++;
    }
}
assert.equal(anzahl, 20);
console.log('BILDSTELLEN-V1', anzahl, abstand);

if (option[0] === '--profilstart' || schreibblatt) {
    const { join, dirname } = require('node:path');
    const ordner = dirname(process.argv[3]);
    const hash = s => require('node:crypto').createHash('sha256').update(s).digest('hex');
    const start = /^( *)print\("ChnobelEinstieg1\|start"\)\n\1app\.launch\(\)\n\1app\.prüfeReiseheftStart\(\)$/gmu;
    const weiter = /^( *)print\("ChnobelEinstieg1\|start"\)\n\1app\.launch\(\)\n\1app\.prüfeReiseheftStart\(\)(?=\n\1(?:tap|tippe)\("weiterlernen", app\))/gmu;
    const prüfungen = [
        [neu, start, 2, schreibblatt
            ? '7e3502e964c07b2acdbe61c0219a1ce0c9b4cb324d6200c0e6ab80d9abbbad3b'
            : 'dad46130fcf6cd35cd13f6b37435504938428f6c0955ef772e2119f2ca467613'],
        [fs.readFileSync(join(ordner, 'LernreiseUITests.swift'), 'utf8'), weiter, 3,
            '21506636ee5b4eeb283d25a61dcd84bd87646969205826cc6b4e98c778ac4a42'],
        [fs.readFileSync(join(ordner, 'LernmaterialUITests.swift'), 'utf8'), weiter, 4,
            schreibblatt
                ? 'be8d10ac93554eb94ca7772121c56b02a998146f22be8b46bd5d1be3a0c09ce8'
                : 'd9dfffa8917706dc51136c628962780f70897eb146826c404275e39f4e044a54']
    ];
    let gegenproben = 0;
    for (const [quelle, muster, soll, vorherHash] of prüfungen) {
        // Nur die zusätzlichen Startprüfungen entfernen. Der gesamte bisherige
        // Test einschliesslich Sonderstarts und aller Erwartungen muss bleiben.
        const passt = s => [...s.matchAll(muster)].length === soll
            && hash(s.replace(muster, '$1app.launch()')) === vorherHash;
        assert.ok(passt(quelle));
        assert.ok(!passt(quelle.replace('XCTAssert', 'AnderePrüfung')));
        for (const m of quelle.matchAll(muster)) {
            const ohne = quelle.slice(0, m.index) + m[1] + 'app.launch()' + quelle.slice(m.index + m[0].length);
            assert.ok(!passt(ohne));
            gegenproben++;
        }
    }
    assert.equal(gegenproben, 9);
    console.log('HEFTEINSTIEG-V1', ...prüfungen.map(p => p[2]), gegenproben);
}
