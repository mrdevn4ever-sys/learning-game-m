"""Ausgefuehrte Python-Quell-/Mutationsgates; keine Swift-Testresultate."""
import copy
import json
import unittest

from generate_project import project
from verify_static import AuditError
from verify_phase0_static import (FIXTURES, check_resources, check_test_inventory,
                                 check_wiring, declarations, sources)


class Phase0StaticTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.texts = sources()
        cls.manifest = json.loads((FIXTURES / "manifest.json").read_text(encoding="utf-8"))

    def mutated(self, path, before, after):
        result = dict(self.texts)
        self.assertIn(before, result[path])
        result[path] = result[path].replace(before, after)
        return result

    def test_complete_test_inventory(self):
        inventory = check_test_inventory(self.manifest, self.texts)
        self.assertEqual(len(inventory["cases"]), 110)
        self.assertEqual(len(inventory["deferred"]), 16)
        self.assertEqual(sum(len(ids) for lane, ids in inventory["required"].items() if lane.endswith(".swift")), 239)
        self.assertTrue(all(row["execution"] == "NOT_RUN" for row in inventory["definitions"]))

    def test_actual_wiring_is_present(self):
        self.assertEqual(check_wiring(self.texts), "PASS_SOURCE_ONLY")

    def test_independent_project_readback(self):
        check_resources(project())

    def test_missing_case_definition_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0ContractTests.swift", "func phase0_P0_C01()", "func notTheContractIdentity()")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_wrong_case_mapping_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0ContractTests.swift", 'base("P0-C01")', 'base("P0-C02")')
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_missing_technical_definition_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0TechnicalTests.swift", "func JCS_RFC_3_2()", "func missingJCS()")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_missing_deferred_definition_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0ContractTests.swift", "func P1_U07_APP()", "func missingAbstention()")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_missing_restore_definition_rejected(self):
        changed = self.mutated("produkt/App/ChnobelTests/Phase0StoreTests.swift", "func phase0_restore_P0_B17()", "func missingTransport()")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_missing_ui_selector_rejected(self):
        changed = self.mutated("produkt/App/ChnobelUITests/Phase0UITests.swift", "#selector(phase0Direct15)", "#selector(phase0Direct14)")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_duplicate_test_identity_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0ContractTests.swift", "func phase0_P0_C02()", "func phase0_P0_C01()")
        with self.assertRaises(AuditError):
            declarations(changed)

    def test_d08_historical_oracle_reinstatement_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0FixtureRunner.swift", 'if id == "P0-D08"', 'if id == "NOT_THE_POLICY_CASE"')
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_missing_prospective_policy_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/EvidenceKitTests/Phase0PolicyTests.swift", "func ADR0007RedundantCopyPreservesCompleteRoot()", "func notThePolicyGate()")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_root_not_connected_rejected(self):
        changed = self.mutated("produkt/App/Chnobel/ChnobelApp.swift", "Phase0RootView()", "LegacyNotebookRootView()")
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_legacy_test_name_loss_rejected(self):
        changed = self.mutated("produkt/Packages/Tests/CoreDomainTests/TruthTests.swift", "func unknownNeverProvesAbsence()", "func removedLegacyIdentity()")
        with self.assertRaises(AuditError):
            check_test_inventory(self.manifest, changed)

    def test_checkpoint_before_transaction_rejected(self):
        changed = self.mutated("produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift", "try context.save()", "try checkpoints.publish(Data()); try context.save()")
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_ui_before_transaction_rejected(self):
        changed = self.mutated("produkt/App/Chnobel/Phase0Session.swift", "let saved=try store.save", "snapshot=saved; let saved=try store.save")
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_oracle_lookup_in_product_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0Evaluator.swift", "import Foundation", 'import Foundation\nlet oracle = "cases.json"')
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_network_in_product_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0Evaluator.swift", "import Foundation", "import Foundation\nlet network = URLSession.shared")
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_case_id_branch_in_product_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0Evaluator.swift", "import Foundation", 'import Foundation\nlet id = "P0-C01"')
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_missing_candidate_event_binding_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0Contract.swift", 'for (i,event) in request["events"]', 'for (i,event) in request["ignored"]')
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_missing_transport_binding_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0Contract.swift", '"transport_binding"', '"ignored_transport"')
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_utf16_sorting_removed_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift", "utf16.lexicographicallyPrecedes", "utf8.lexicographicallyPrecedes")
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_release_true_rejected(self):
        changed = self.mutated("produkt/Packages/Sources/EvidenceKit/Phase0Evidence.swift", '"releaseAuthorized":.bool(false)', '"releaseAuthorized":.bool(true)')
        with self.assertRaises(AuditError):
            check_wiring(changed)

    def test_missing_test_resource_rejected(self):
        model = copy.deepcopy(project())
        objects = model["objects"]
        target = next(o for o in objects.values() if o.get("name") == "ChnobelTests" and o["isa"] == "PBXNativeTarget")
        phase = next(objects[key] for key in target["buildPhases"] if objects[key]["isa"] == "PBXResourcesBuildPhase")
        phase["files"].pop()
        with self.assertRaises(AuditError):
            check_resources(model)


if __name__ == "__main__":
    unittest.main()
