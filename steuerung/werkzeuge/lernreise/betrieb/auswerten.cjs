'use strict';

// Nur Messzeilen lesen. Keine Auszüge aus den Xcode-Protokollen übernehmen.
const kennung = 'ChnobelBetrieb1';
const reihen = Object.freeze({ start: 5, sichern: 224, lesen: 5, datei: 1,
    stimme: 5, wiederholen: 5, musik: 5 });
function fordere(ok, grund) {
    if (!ok) throw new Error(grund);
}

function auswerten(plan, sha, plattform, log) {
    fordere(/^[a-f0-9]{40}$/.test(sha) && sha.length === 40, 'Quellstand fehlt');
    fordere(plattform === 'simulator' || plattform === 'geraet', 'Plattform fehlt');
    fordere(plan.fassung === kennung && Object.keys(plan.reihen).length === 7, 'Messplan falsch');
    const werte = Object.fromEntries(Object.keys(reihen).map(k => [k, []]));
    let offen = false, fertig = false;
    for (const zeile of log.split(/\r?\n/)) {
        const pos = zeile.indexOf(kennung);
        if (pos === -1) continue;
        const t = zeile.slice(pos).split('|');
        if (t[1] === 'Anfang' || t[1] === 'Ende') {
            fordere(pos === 0 && t[0] === kennung && t.length === 4 && t[2] === sha && t[3] === plattform,
                'Laufgrenze ohne passenden Stand');
            if (t[1] === 'Anfang') {
                fordere(!offen && !fertig, 'Mehrere Anfänge');
                offen = true;
            } else {
                fordere(offen && !fertig, 'Laufende ohne Anfang');
                offen = false;
                fertig = true;
            }
            continue;
        }
        fordere(offen && !fertig, 'Messwert ausserhalb des Laufs');
        fordere(t.length === 5 && t[0] === kennung && t[1] === plattform, 'Plattform oder Zeile falsch');
        const [, , art, folge, wert] = t;
        fordere(Object.hasOwn(reihen, art), 'Unbekannte Reihe');
        const nr = werte[art].length + 1;
        fordere(nr <= reihen[art] && folge === String(nr), 'Reihenfolge oder Anzahl falsch');
        fordere(/^[1-9][0-9]{0,14}$/.test(wert) && Number.isSafeInteger(Number(wert)), 'Ungültiger Messwert');
        werte[art].push(Number(wert));
    }
    fordere(fertig && !offen, 'Unvollständiger Lauf');
    const einträge = {};
    let auffällig = false;
    for (const [art, n] of Object.entries(reihen)) {
        const regel = plan.reihen[art];
        fordere(regel && regel.anzahl === n && werte[art].length === n, 'Unvollständige Reihe ' + art);
        fordere(regel.einheit === (art === 'datei' ? 'Byte' : 'us'), 'Falsche Einheit');
        fordere(Number.isSafeInteger(regel.maximum) && regel.maximum > 0, 'Höchstwert fehlt');
        fordere(art === 'sichern' ? Number.isSafeInteger(regel.p95) && regel.p95 > 0 &&
            regel.p95 <= regel.maximum : regel.p95 === undefined, 'Perzentilvorgabe falsch');
        const zahlen = [...werte[art]].sort((a, b) => a - b);
        const höchster = zahlen[n - 1];
        const p95 = art === 'sichern' ? zahlen[Math.ceil(0.95 * n) - 1] : null;
        const ausserhalb = höchster > regel.maximum || (p95 !== null && p95 > regel.p95);
        if (ausserhalb) auffällig = true;
        einträge[art] = { einheit: regel.einheit, anzahl: n, maximum: höchster,
            p95, ausserhalb, messwerte: werte[art] };
    }
    return { fassung: kennung, stand: sha, plattform, einträge, auffällig,
        arbeitsspeicher: 'Separat im xcresult prüfen', bedienbarkeitUnabhängigGeprüft: false,
        gerätefreigabe: false, release: false };
}

module.exports = { auswerten };
if (require.main === module) {
    const fs = require('node:fs');
    const [sha, plattform, datei] = process.argv.slice(2);
    let ergebnis;
    try {
        const plan = require('./grenzen-v1.json');
        ergebnis = auswerten(plan, sha, plattform, fs.readFileSync(datei, 'utf8'));
    } catch (fehler) {
        // Keine Namen, Pfade oder Protokollzeilen in die Ausgabe übertragen.
        console.error('Betriebsprobe unvollständig oder ungültig.');
        process.exitCode = 2;
    }
    if (ergebnis) {
        console.log(JSON.stringify(ergebnis));
        if (ergebnis.auffällig) process.exitCode = 1;
    }
}
