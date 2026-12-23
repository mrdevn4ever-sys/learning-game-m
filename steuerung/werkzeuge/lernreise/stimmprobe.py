"""Einzelprobe mit synthetischem Sprachdienst. Kein AVFoundation-Nachweis."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[3]
QUELLE = ROOT / "produkt/App/Chnobel/Views/LeseprobeView.swift"
TEXT = QUELLE.read_text(encoding="utf-8")
anfang = "actor Lesestimme {"
if TEXT.count(anfang) != 1:
    raise ValueError("Sprachdienst fehlt oder ist nicht eindeutig")
actor = TEXT[TEXT.index(anfang):]

mock='''
import Foundation
final class AVSpeechSynthesisVoice {
    let identifier: String
    init?(identifier: String) {
        guard !identifier.isEmpty else { return nil }
        self.identifier = identifier
    }
}
let AVSpeechUtteranceDefaultSpeechRate = Float(0.5)
final class AVSpeechUtterance {
    var voice: AVSpeechSynthesisVoice?
    var rate: Float = 0
    let string: String
    init(string: String) { self.string = string }
}
final class AVSpeechSynthesizer {
    enum Grenze { case immediate }
    var usesApplicationAudioSession = true
    var isSpeaking = false
    var stopps = 0
    var texte: [String] = []
    var stimmen: [AVSpeechSynthesisVoice] = []
    func speak(_ satz: AVSpeechUtterance) {
        precondition(!isSpeaking && !usesApplicationAudioSession)
        stimmen.append(satz.voice!)
        texte.append(satz.string)
        isSpeaking = true
    }
    @discardableResult func stopSpeaking(at: Grenze) -> Bool {
        precondition(isSpeaking)
        stopps += 1
        isSpeaking = false
        return true
    }
}
'''
test='''
extension Lesestimme {
    func pruefen() {
        precondition(!sprich("nichts", stimmenID: ""))
        precondition(sprecher == nil)
        precondition(sprich("Tipp", stimmenID: "de-CH"))
        guard let a = sprecher else { fatalError() }
        precondition(a.stopps == 0 && a.isSpeaking)
        precondition(sprich("Tipp", stimmenID: "de-CH"))
        precondition(sprecher === a && a.stopps == 1 && a.stimmen[0] === a.stimmen[1])
        a.isSpeaking = false
        precondition(sprich("Frage", stimmenID: "de-DE"))
        precondition(a.stopps == 1 && a.stimmen[2].identifier == "de-DE")
        stoppe()
        stoppe()
        precondition(!a.isSpeaking && a.stopps == 2 && a.texte == ["Tipp", "Tipp", "Frage"])
        precondition(!sprich("ignorieren", stimmenID: ""))
        precondition(a.texte.count == 3 && letzteStimme == nil)
    }
    func abgebrochen() {
        withUnsafeCurrentTask { $0?.cancel() }
        precondition(sprich("alt", stimmenID: "de-CH"))
        precondition(sprecher?.texte.count == 3)
    }
}
@main struct Probe {
    static func main() async {
        let dienst = Lesestimme()
        await dienst.pruefen()
        await Task.detached { await dienst.abgebrochen() }.value
        print("Wiederholen, Abbrechen, Ende, Stimmenwechsel, fehlende Stimme und getrennte Sitzung bestanden")
    }
}
'''

if __name__ == "__main__":
    with TemporaryDirectory(prefix="sprachausgabe-") as d:
        datei = Path(d) / "Stimme.swift"
        tool = Path(d) / "probe"
        datei.write_text(mock + actor + test, encoding="utf-8")
        subprocess.run(["swiftc", "-swift-version", "6", "-parse-as-library",
                        "-strict-concurrency=complete", "-warnings-as-errors",
                        datei, "-o", tool], check=True)
        subprocess.run([tool], check=True)
