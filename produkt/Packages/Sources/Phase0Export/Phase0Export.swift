import Foundation
import EvidenceKit

@main
struct Phase0Export {
    static func main() {
        let args=Array(CommandLine.arguments.dropFirst())
        func argument(_ name: String) -> String? {
            guard let i=args.firstIndex(of:name), args.indices.contains(i+1) else { return nil }
            return args[i+1]
        }
        let mode=argument("--mode") ?? "evaluate"
        let gate=mode == "evidence"
        do {
            guard let path=argument("--input") else { throw Phase0Failure(2,"input_unavailable") }
            let data: Data
            do { data=try Data(contentsOf:URL(fileURLWithPath:path)) }
            catch { throw Phase0Failure(2,"input_unavailable") }
            let bindingData: Data?
            if let path=argument("--binding") {
                do { bindingData=try Data(contentsOf:URL(fileURLWithPath:path)) }
                // Fehlende externe Quelle bleibt fehlend. Die API prueft erst
                // alle vorhandenen Rohbytes (Stufe 1), dann binding_missing.
                catch { bindingData=nil }
            } else { bindingData=nil }
            let result:Phase0JSON
            switch mode {
            case "evaluate": result=try Phase0Evaluator.evaluate(data:data,binding:.init(data:bindingData)).value
            case "restore":
                let restored=try Phase0Store.restore(data:data,binding:.init(data:bindingData))
                result = .obj(["snapshot":restored.value,"report":restored.report.value])
            case "evidence": result=try Phase0Evidence.validate(record:data,expected:.init(data:bindingData))
            case "jcs":
                let value=try Phase0JCS.parse(data)
                let bytes=try Phase0JCS.canonical(value)
                result = .obj(["canonicalHex":.string(bytes.map { String(format:"%02x",$0) }.joined()),"sha256":.string(try Phase0JCS.hash(value))])
            default: throw Phase0Failure(2,"unsupported_mode")
            }
            FileHandle.standardOutput.write(try Phase0JCS.canonical(result) + Data([10]))
        } catch let error as Phase0Failure {
            if let data=try? Phase0JCS.canonical(error.envelope(gate:gate)) { FileHandle.standardError.write(data + Data([10])) }
            exit(2)
        } catch {
            let error=Phase0Failure(2,"adapter_failure")
            if let data=try? Phase0JCS.canonical(error.envelope(gate:gate)) { FileHandle.standardError.write(data + Data([10])) }
            exit(2)
        }
    }
}
