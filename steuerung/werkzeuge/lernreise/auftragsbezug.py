"""Kontrolliert den Umfang des ursprünglichen Auftrags am angegebenen Git-Stand.

Aufruf mit dem Pfad zum Produkt-Checkout. Ausgabe ist ein JSON-Beleg.
Die Prüfung kann weder selbständiges Arbeiten noch fachliche Qualität bestätigen.
"""
import csv
import io
import json
import subprocess
import sys
from pathlib import Path

BASIS = 'docs/lehrplan/auftragsabgleich-b23fde2.json'
BASIS_BLOB = '1945211320340a419867711be905dce50716a6d5'
D = 'docs/lehrplan/'
A = 'produkt/inhalte/lernreise/jahresaufgaben-v1.json'
KANTONE = ('LU', 'BE')


def fordere(bedingung, bezug):
    if not bedingung:
        raise ValueError(bezug)


def index(zeilen, key, zahl):
    ergebnis = {z[key]: z for z in zeilen}
    fordere(len(ergebnis) == len(zeilen) == zahl, (key, zahl))
    return ergebnis


def pruefen(alt, roh, stand, quellen):
    def daten(p):
        return json.loads(roh[p])

    karten = index(daten(D+'ersatz-v2.json')['karten'], 'id', 25)
    fordere(len(alt['ersatz']) == 25 and set(alt['ersatz'].values()) == set(karten), 'Nachfolge')
    for karte in karten.values():
        fordere([v['teil'] for v in karte['varianten']] == ['mitmachen', 'selbst'], karte['id'])
        fordere(karte['teilhandlung'].strip() and karte['grenze'].strip(), karte['id'])
    kapitel = index(daten(D+'primarstufe/kapitel.json')['aufgaben'], 'id', 58)
    bne = index(daten(D+'bne-zusatz-lernziele.json')['anwendungen'], 'id', 6)
    aufgaben = index(daten(A), 'bezug', 64)
    fordere(set(aufgaben) == set(kapitel) | set(bne), 'Jahresaufträge')
    zeilen = []
    for kennung, aufgabe in aufgaben.items():
        for feld in ('titel', 'auftrag', 'tipp', 'schritt', 'kriterium', 'beispiel',
                     'frage', 'grund', 'wechsel', 'probe'):
            fordere(aufgabe[feld].strip(), (kennung, feld))
        antworten = [a.strip() for a in aufgabe['antworten']]
        richtig = aufgabe['richtig']
        fordere(len(set(antworten)) == len(antworten) >= 2 and all(antworten)
                and type(richtig) is int and 0 <= richtig < len(antworten), kennung)
        ziel = (kapitel if kennung in kapitel else bne)[kennung]
        art = ziel.get('art', 'Teilbezug')
        bezug = ziel['quellen'] if art == 'thematisch' else ziel
        zeilen.append(dict(bezug=kennung, titel=aufgabe['titel'], bezugsart=art,
                           LU=bezug['LU'], BE=bezug['BE']))
    fordere(zeilen == alt['jahresaufgaben'], 'Veränderte Kapitel, Titel oder Profile')
    bericht = dict(stand=stand, vorher=alt['stand'], quellen=quellen, art=alt['art'],
                   freigabe=False, ersatz=alt['ersatz'], jahresaufgaben=zeilen)
    for k in KANTONE:
        tabelle = csv.DictReader(io.StringIO(roh[D+'stufen-'+k+'.tsv']), delimiter='\t')
        stufen = index(list(tabelle), 'Stufencode', 1281)
        fordere(all(s['Kanton'] == k for s in stufen.values()), k)
        for ident, karte in karten.items():
            quelle = karte[k]
            zeile = stufen[quelle['stufenbezug']]
            fordere(ident in zeile['Grundregister'].split()
                    and str(quelle['pdfSeite']) in zeile['PDF-Blatt'].split(), (k, ident))
        felder, thema, ohne = set(), [], []
        klassen = [0] * 6
        for eintrag in zeilen:
            ident, code = eintrag['bezug'], eintrag[k]
            if code is None:
                ohne.append(ident)
                continue
            if eintrag['bezugsart'] == 'thematisch':
                fordere(code == [k+'-BNE'], ident)
                thema.append(ident)
            else:
                fordere(code in stufen, (k, ident, code))
                if ident in kapitel:
                    fordere(ident in stufen[code]['Kapitel'].split(), (k, ident, code))
            fach, klasse, _ = ident.split('-', 2)
            felder.add((fach, klasse))
            klassen[int(klasse)-1] += 1
        bericht[k] = dict(stufen=len(stufen), nachfolger=len(karten),
                          varianten=sum(len(x['varianten']) for x in karten.values()),
                          fachKlasse=len(felder), aufgaben=sum(klassen),
                          themenVerweisOhneStufencode=thema, ohneAngebot=ohne,
                          proKlasse=klassen, fehlendeStufenverweise=[])
        fordere(bericht[k] == alt[k], k)
    return bericht


def abgleich(wurzel):
    def git(*args):
        return subprocess.check_output(['git', '-C', str(wurzel), *args]).decode('utf-8')

    stand = git('rev-parse', 'HEAD').strip()

    def blob(p):
        return git('rev-parse', stand+':'+p).strip()

    fordere(blob(BASIS) == BASIS_BLOB, 'Vergleichsbasis')
    alt = json.loads(git('show', stand+':'+BASIS))
    quellen = {p: blob(p) for p in alt['quellen']}
    roh = {p: git('show', stand+':'+p) for p in quellen}
    return pruefen(alt, roh, stand, quellen)


if __name__ == '__main__':
    print(json.dumps(abgleich(Path(sys.argv[1])), ensure_ascii=False, separators=(',', ':')))
