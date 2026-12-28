'use strict';
const { auswerten } = require('./auswerten.cjs');
const plan = require('./grenzen-v1.json');
const sha = '8'.repeat(40);
const präfix = 'ChnobelBetrieb1|';
const art = 'simulator';
const zeile = (k, i, wert) => präfix + [art, k, i, wert].join('|');
const kopf = präfix + 'Anfang|' + sha + '|' + art;
const ende = präfix + 'Ende|' + sha + '|' + art;
let anzahl = 0;
function prüfen(ok) {
    if (!ok) throw new Error('Gegenprobe ' + (anzahl + 1) + ' abweichend');
    anzahl++;
}
function ablehnen(text, vorgabe = plan, ziel = art, quelle = sha) {
    let fehler = false;
    try { auswerten(vorgabe, quelle, ziel, text); } catch { fehler = true; }
    prüfen(fehler);
}
function reihe(hoch) {
    const teile = [kopf, 'Keine Eingabe oder Kennung in den Messbericht übernehmen'];
    for (const [k, r] of Object.entries(plan.reihen)) {
        for (let i = 1; i <= r.anzahl; i++) {
            const x = k === 'sichern' && i > hoch ? 250000 : r.maximum;
            teile.push('Testausgabe ' + zeile(k, i, x));
        }
    }
    return [...teile, ende].join('\n');
}
const gut = reihe(11);
function bewerten(log) { return auswerten(plan, sha, art, log); }
const wert = bewerten(gut);
prüfen(!wert.auffällig && !wert.gerätefreigabe && !wert.release);
prüfen(!JSON.stringify(wert).includes('Keine Eingabe'));
prüfen(wert.einträge.sichern.p95 === 250000 && wert.einträge.sichern.maximum === 800000);
prüfen(bewerten(reihe(12)).einträge.sichern.ausserhalb);
prüfen(bewerten(reihe(12)).einträge.sichern.p95 === 800000);
prüfen(!bewerten(gut.replaceAll('\n', '\r\n')).auffällig);
const gerät = auswerten(plan, sha, 'geraet', gut.replaceAll(art, 'geraet'));
prüfen(!gerät.gerätefreigabe && !gerät.release);
for (const [k, r] of Object.entries(plan.reihen)) {
    const alt = zeile(k, 1, r.maximum);
    ablehnen(gut.replace(alt, ''));
    ablehnen(gut.replace(alt, alt + '\n' + alt));
    ablehnen(gut.replace(alt, zeile(k, 2, r.maximum)));
    ablehnen(gut.replace(alt, zeile(k, 1, 0)));
    ablehnen(gut.replace(alt, zeile(k, 1, '0' + r.maximum)));
    prüfen(bewerten(gut.replace(alt, zeile(k, 1, r.maximum + 1))).einträge[k].ausserhalb);
}
const start = zeile('start', 1, 8000000);
for (const falsch of ['-1', '1.5', '4e8', '1 ', '1|Zusatz', 'NaN', '9007199254740993']) {
    ablehnen(gut.replace(start, zeile('start', 1, falsch)));
}
for (const ersatz of ['constructor', '__proto__', 'unbekannt']) ablehnen(gut.replace('start', ersatz));
ablehnen('');
ablehnen(gut + '\n' + gut);
ablehnen(gut.replace(kopf, ''));
ablehnen(gut.replace(kopf, kopf.replace('1|', '1XYZ|')));
ablehnen(gut.replace(ende, ende.replace('1|', '1XYZ|')));
ablehnen(gut.replace(ende, ''));
ablehnen(gut.replace(start, start.replace(art, 'geraet')));
ablehnen(gut.replace(sha, 'e'.repeat(40)));
ablehnen(gut, plan, 'geraet');
ablehnen(gut, plan, art, 'a'.repeat(39));
ablehnen(gut + '\n' + start);
ablehnen(gut.replace('sichern|1|800000', 'sichern|1|800000|1'));
ablehnen(gut, { ...plan, fassung: 'FremdeFassung' });
for (const änderung of [{ anzahl: 212 }, { p95: null }, { einheit: 'ms' }, { maximum: 0 }]) {
    const kopie = JSON.parse(JSON.stringify(plan));
    Object.assign(kopie.reihen.sichern, änderung);
    ablehnen(gut, kopie);
}
console.log(anzahl + ' Gegenproben zur Betriebsprüfung bestanden.');
