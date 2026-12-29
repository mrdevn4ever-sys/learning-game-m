'use strict';
// Prüft beide öffentlichen Quelldateien, ohne Protokolle des Geräts zu lesen.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const { bindung, faelle, fehlerstelle } = require('./simulator.cjs');
const datei = 'produkt/App/ChnobelUITests/ReiseheftUITests.swift';
const option = process.argv.slice(4);
assert.ok(option.length === 0 || (option.length === 1 && option[0] === '--tonanzeige'));
const text = process.argv.slice(2, 4).map(p => fs.readFileSync(p, 'utf8'));
assert.equal(text.length, 2);
const [alt, neu] = text;
const einstieg = 'final class BetriebUITests: XCTestCase {';
for (const t of text) assert.equal(t.split(einstieg).length, 2);
assert.equal(alt.split(einstieg)[1], neu.split(einstieg)[1]);
const abstand = neu.split(einstieg)[0].split('\n').length - alt.split(einstieg)[0].split('\n').length;
assert.equal(abstand, option.length === 1 ? 84 : 61);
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
        for (const falsch of [true, false, 61, 84, 'Bildanleitung', Symbol('Bildanleitung'), 'Tonanzeige', Symbol('Tonanzeige')]) {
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
