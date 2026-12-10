"""Synthetic parser mutations only; no native test execution is simulated."""
import copy
from pathlib import Path
import tempfile
import unittest
import xml.etree.ElementTree as ET
from produkt.werkzeuge.ci import phase0_evidence as evidence
from produkt.werkzeuge.ci.phase0_snapshot import contract


def xml_document(rows):
    attrs = {"tests": str(len(rows)), "errors": "0", "failures": "0", "skipped": "0"}
    root = ET.Element("testsuites", attrs)
    suite = ET.SubElement(root, "testsuite", attrs)
    for row in rows:
        ET.SubElement(suite, "testcase", name=row["name"] + "()",
                      classname=row["id"].rsplit(".", 1)[0])
    return root


def ipad_documents(groups):
    rows = [r for lane in ("swiftdata", "ui") for r in groups[lane]["definitions"]]
    summary = {"totalTestCount": len(rows), "passedTests": len(rows), "failedTests": 0,
               "skippedTests": 0, "expectedFailures": 0, "result": "Passed", "testFailures": []}
    plan = {"nodeType": "Test Plan", "result": "Passed", "children": []}
    for lane in ("swiftdata", "ui"):
        population = groups[lane]["definitions"]
        bundle = {"nodeType": "Test Bundle", "name": population[0]["module"],
                  "result": "Passed", "children": []}
        suites = {}
        for row in population:
            parent = bundle
            if row["suite"]:
                if row["suite"] not in suites:
                    suites[row["suite"]] = {"nodeType": "Test Suite", "name": row["suite"],
                                           "result": "Passed", "children": []}
                    bundle["children"].append(suites[row["suite"]])
                parent = suites[row["suite"]]
            parent["children"].append({"nodeType": "Test Case", "name": row["name"] + "()",
                                       "nodeIdentifier": row["testId"].replace(".", "/") + "()",
                                       "result": "Passed"})
        plan["children"].append(bundle)
    return summary, {"testNodes": [plan]}


def leaves(node):
    if node.get("nodeType") == "Test Case":
        return [node]
    return [r for c in node.get("children", []) for r in leaves(c)]


class Phase0EvidenceTests(unittest.TestCase):
    def setUp(self):
        self.groups = contract()["tests"]
        self.group = self.groups["packages"]
        self.xctest = xml_document([])
        self.swift = xml_document(self.group["definitions"])
        self.summary, self.tree = ipad_documents(self.groups)

    def validate_xml(self):
        with tempfile.TemporaryDirectory(prefix="phase0-reporter-") as tmp:
            paths = [Path(tmp) / name for name in ("xctest.xml", "swift-testing.xml")]
            for path, tree in zip(paths, (self.xctest, self.swift)):
                ET.ElementTree(tree).write(path, encoding="utf-8", xml_declaration=True)
            return evidence.validate_swiftpm(*paths, self.group)

    def validate_ipad(self):
        return evidence.validate_ipad(self.summary, self.tree, self.groups)

    def test_full_435_package_multiset(self):
        result = self.validate_xml()
        self.assertEqual(result["executed"], 435)
        self.assertEqual(result["frameworks"], {"xctest": 0, "swift-testing": 435})
        self.assertEqual(result["executedTestIds"], sorted(r["id"] for r in self.group["definitions"]))

    def test_full_32_swiftdata_21_ui_multisets(self):
        result = self.validate_ipad()
        for lane, count in (("swiftdata", 32), ("ui", 21)):
            self.assertEqual(result[lane]["executed"], count)
            self.assertEqual(result[lane]["executedTestIds"], sorted(r["id"] for r in self.groups[lane]["definitions"]))

    def test_fully_qualified_names_without_context(self):
        for case, row in zip(self.swift[0], self.group["definitions"]):
            case.attrib = {"name": row["id"] + "()"}
        self.assertEqual(self.validate_xml()["executed"], 435)
        self.tree["testNodes"][0]["children"] = [
            {"nodeType": "Test Case", "name": r["id"].replace(".", "/") + "()", "result": "Passed"}
            for lane in ("swiftdata", "ui") for r in self.groups[lane]["definitions"]]
        self.assertEqual(self.validate_ipad()["ui"]["executed"], 21)

    def test_same_method_in_different_modules_and_suites(self):
        rows = [dict(id=m+"."+s+".same", module=m, suite=s, name="same", testId=s+".same",
                     framework="swift-testing") for m,s in (("One", "A"), ("Two", "A"), ("One", "B"))]
        self.group = {"expected": len(rows), "definitions": rows}
        self.swift = xml_document(rows)
        self.assertEqual(self.validate_xml()["executedTestIds"], sorted(r["id"] for r in rows))
        self.swift[0][1].set("classname", "One.A")
        with self.assertRaises(ValueError):
            self.validate_xml()

    def test_missing_reporter_is_not_an_empty_success(self):
        with tempfile.TemporaryDirectory(prefix="phase0-missing-") as tmp:
            path = Path(tmp) / "missing.xml"
            with self.assertRaises(OSError):
                evidence.validate_swiftpm(path, path, self.group)

    def test_xml_case_order_is_irrelevant(self):
        self.swift[0][:] = list(reversed(self.swift[0]))
        self.assertEqual(self.validate_xml()["executed"], 435)

    def test_missing_xcresult_tree(self):
        self.tree = {}
        with self.assertRaises(ValueError): self.validate_ipad()


def xml_negative(name, mutate):
    def test(self):
        mutate(self)
        with self.assertRaises(ValueError): self.validate_xml()
    setattr(Phase0EvidenceTests, "test_xml_" + name, test)


def ipad_negative(name, mutate):
    def test(self):
        mutate(self)
        with self.assertRaises(ValueError): self.validate_ipad()
    setattr(Phase0EvidenceTests, "test_ipad_" + name, test)


def change_population(self, kind):
    suite = self.swift[0]
    if kind == "empty": suite[:] = []
    elif kind == "missing": suite.remove(suite[0])
    elif kind == "duplicate": suite[0] = copy.deepcopy(suite[1])
    elif kind == "additional": suite.append(ET.Element("testcase", name="Foreign.extra"))
    elif kind == "foreign_module": suite[0].set("classname", "Foreign")
    elif kind == "foreign_method": suite[0].set("name", "foreign()")
    elif kind == "bare_leaf": suite[0].attrib.pop("classname")
    elif kind == "local_id_only":
        suite[0].attrib = {"name": self.group["definitions"][0]["testId"]}
    elif kind == "contradictory_context":
        suite[0].set("name", self.group["definitions"][0]["id"])
        suite[0].set("classname", "Foreign")
    elif kind == "suffix": suite[0].set("name", suite[0].get("name") + "suffix")
    for element in (self.swift, suite): element.set("tests", str(len(suite)))


for kind in ("empty", "missing", "duplicate", "additional", "foreign_module", "foreign_method",
             "bare_leaf", "local_id_only", "contradictory_context", "suffix"):
    xml_negative(kind, lambda self, kind=kind: change_population(self, kind))
for reporter in ("swift", "xctest"):
    for depth in (0, 1):
        for field in ("tests", "errors", "failures", "skipped"):
            def missing(self, reporter=reporter, depth=depth, field=field):
                root = getattr(self, reporter)
                (root if depth == 0 else root[0]).attrib.pop(field)
            xml_negative(f"{reporter}_{depth}_missing_{field}", missing)
    for field in ("errors", "failures", "skipped", "disabled"):
        def nonzero(self, reporter=reporter, field=field):
            getattr(self, reporter)[0].set(field, "1")
        xml_negative(f"{reporter}_suite_{field}", nonzero)
for tag in ("error", "failure", "skipped"):
    xml_negative("suite_element_" + tag, lambda self, tag=tag: ET.SubElement(self.swift[0], tag))
    xml_negative("case_element_" + tag, lambda self, tag=tag: ET.SubElement(self.swift[0][0], tag))
for status in ("notrun", "skipped", "disabled", "failed", ""):
    xml_negative("case_status_" + (status or "empty"), lambda self, status=status: self.swift[0][0].set("status", status))
for field in ("errors", "failures", "skipped", "disabled"):
    xml_negative("case_counter_" + field, lambda self, field=field: self.swift[0][0].set(field, "1"))
xml_negative("contradictory_case_result", lambda self: self.swift[0][0].set("result", "failed"))
xml_negative("suite_status", lambda self: self.swift[0].set("status", "notrun"))
xml_negative("nested_case", lambda self: ET.SubElement(self.swift[0][0], "testcase", name="Foreign.case"))
xml_negative("wrong_framework", lambda self: setattr(self, "xctest", copy.deepcopy(self.swift)))
xml_negative("wrong_count", lambda self: self.swift.set("tests", "999"))
xml_negative("unknown_framework", lambda self: self.group["definitions"][0].update(framework="other"))
xml_negative("inconsistent_expected_id", lambda self: self.group["definitions"][0].update(id="Foreign.id"))
xml_negative("duplicate_expected_id", lambda self: self.group["definitions"].__setitem__(0, copy.deepcopy(self.group["definitions"][1])))
for value in (0, True, 434, "435"):
    xml_negative("invalid_expected_" + str(value), lambda self, value=value: self.group.update(expected=value))

for field in ("totalTestCount", "passedTests", "failedTests", "skippedTests", "expectedFailures", "result", "testFailures"):
    ipad_negative("missing_" + field, lambda self, field=field: self.summary.pop(field))
for field in ("failedTests", "skippedTests", "expectedFailures"):
    ipad_negative("summary_" + field, lambda self, field=field: self.summary.update({field: 1}))
for field in ("errors", "failures", "disabledTests"):
    ipad_negative("summary_optional_" + field, lambda self, field=field: self.summary.update({field: 1}))
ipad_negative("contradictory_bundle_identifier", lambda self: self.tree["testNodes"][0]["children"][0].update(nodeIdentifier="Foreign"))
ipad_negative("summary_bool", lambda self: self.summary.update(expectedFailures=False))
ipad_negative("summary_failure", lambda self: self.summary.update(result="Failed"))
ipad_negative("summary_failure_details", lambda self: self.summary.update(testFailures=[{"message": "setup"}]))
ipad_negative("suite_error", lambda self: self.tree["testNodes"][0].update(errors=1))
ipad_negative("suite_failure", lambda self: self.tree["testNodes"][0].update(result="Failed"))
ipad_negative("suite_failure_details", lambda self: self.tree["testNodes"][0].update(testFailures=["setup"]))
ipad_negative("foreign_bundle", lambda self: self.tree["testNodes"][0]["children"][0].update(name="Foreign"))
ipad_negative("foreign_suite", lambda self: self.tree["testNodes"][0]["children"][0]["children"][0].update(name="Foreign"))
for status in ("Skipped", "Failed", "Not Run", "Expected Failure", ""):
    ipad_negative("case_status_" + (status.replace(" ", "_") or "empty"),
                  lambda self, status=status: leaves(self.tree["testNodes"][0])[0].update(result=status))
ipad_negative("missing_case_status", lambda self: leaves(self.tree["testNodes"][0])[0].pop("result"))
ipad_negative("contradictory_identifier", lambda self: leaves(self.tree["testNodes"][0])[0].update(nodeIdentifier="Foreign.same()"))
ipad_negative("contradictory_display", lambda self: leaves(self.tree["testNodes"][0])[0].update(name="Foreign.same()"))
ipad_negative("empty_identifier", lambda self: leaves(self.tree["testNodes"][0])[0].update(nodeIdentifier=""))
ipad_negative("nested_case", lambda self: leaves(self.tree["testNodes"][0])[0].update(children=[{"nodeType": "Test Case"}]))
ipad_negative("empty_tree", lambda self: self.tree.update(testNodes=[]))
ipad_negative("empty_suite", lambda self: self.tree["testNodes"][0]["children"].append({"nodeType": "Test Suite", "name": "Empty", "result": "Passed"}))
ipad_negative("unknown_node", lambda self: self.tree["testNodes"][0].update(nodeType="Unknown"))


def ipad_population(self, kind):
    cases = leaves(self.tree["testNodes"][0])
    # Flatten with explicit full identities so the population is the only fault.
    rows = [r for lane in ("swiftdata", "ui") for r in self.groups[lane]["definitions"]]
    for case, row in zip(cases, rows):
        case.update(name=row["id"], nodeIdentifier=row["id"])
    if kind == "missing": cases.pop(0)
    elif kind == "duplicate": cases[0] = copy.deepcopy(cases[-1])
    elif kind == "additional": cases.append(copy.deepcopy(cases[0]))
    elif kind == "empty": cases = []
    elif kind == "foreign": cases[0].update(name="Foreign.case", nodeIdentifier="Foreign.case")
    elif kind == "bare_leaf": cases[0].update(name=rows[0]["name"], nodeIdentifier=rows[0]["name"])
    self.tree["testNodes"][0]["children"] = cases
    self.summary.update(totalTestCount=len(cases), passedTests=len(cases))

for kind in ("missing", "duplicate", "additional", "empty", "foreign", "bare_leaf"):
    ipad_negative(kind, lambda self, kind=kind: ipad_population(self, kind))
