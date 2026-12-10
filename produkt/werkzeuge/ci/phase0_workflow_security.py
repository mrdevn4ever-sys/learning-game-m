"""Exakter prospektiver Workflowvertrag; kein Ersatz des historischen Guards.

Der Rohhash bindet ALLE Befehle, ihre Reihenfolge und die erhaltenen Recovery-
Sicherheitsproben. Eine Aenderung verlangt eine neue explizite Vertragsbindung,
nicht die Erweiterung einer allgemeinen Shell-Allowlist. Kein Freigabebeleg.
"""
from __future__ import annotations
import hashlib
import json
from pathlib import Path
import re
import sys
import os
import yaml

ROOT = Path(__file__).resolve().parents[3]
WORKFLOW_SHA256 = "0da3566f6e88f707f37f6b877c0fd998c288204db47b7e63cf3e640e46049b97"
CHECKOUT = "actions/checkout@11d5960a326750d5838078e36cf38b85af677262"
PYTHON = "actions/setup-python@ece7cb06caefa5fff74198d8649806c4678c61a1"
SOURCE = "${{ github.event.pull_request.head.sha || github.sha }}"
CLEANUP = "${{ always() && steps.recovery-runtime.outputs.owner != '' }}"
RUNNERS = {"preflight": "ubuntu-24.04", "product-check": "xcode-27",
           "recovery-drill": "windows-latest", "integration-review-block": "ubuntu-24.04"}


class UniqueLoader(yaml.BaseLoader):
    pass


def unique_mapping(loader, node):
    result = {}
    for key_node, value_node in node.value:
        key = loader.construct_object(key_node, deep=True)
        if not isinstance(key, str) or key in result:
            raise ValueError("Doppelter/ungueltiger YAML-Schluessel")
        result[key] = loader.construct_object(value_node, deep=True)
    return result


UniqueLoader.add_constructor(yaml.resolver.BaseResolver.DEFAULT_MAPPING_TAG, unique_mapping)


def validate_workflow(text: str | bytes) -> dict:
    raw = text.encode("utf-8") if isinstance(text, str) else text
    try:
        text = raw.decode("utf-8")
        workflow = yaml.load(text, Loader=UniqueLoader)
        if not isinstance(workflow, dict) or set(workflow) != {"name", "on", "permissions", "env", "concurrency", "jobs"}:
            raise ValueError("Unerwartete Workflowfelder")
        if workflow["on"] != {"pull_request": "", "merge_group": "", "push": {"branches": ["main"]}}:
            raise ValueError("Unerwartete Workflow-Ausloeser")
        if workflow["permissions"] != {"contents": "read"}:
            raise ValueError("Unzulaessige Workflowrechte")
        if workflow["env"] != {"PYTHONDONTWRITEBYTECODE": "1", "PYTHONUTF8": "1", "EXPECTED_SOURCE_SHA": SOURCE}:
            raise ValueError("Unerwartete Workflowumgebung")
        if workflow["concurrency"] != {"group": "chnobel-development-${{ github.event.pull_request.number || github.ref }}", "cancel-in-progress": "false"}:
            raise ValueError("Historische Laeufe duerfen nicht abgebrochen werden")
        if re.search(r"secrets\s*[.\[]|upload-artifact|pull_request_target|workflow_run|id-token|self-hosted", text, re.I):
            raise ValueError("Privilegierter Zugriff oder Artefaktpfad")
        if set(workflow["jobs"]) != set(RUNNERS):
            raise ValueError("Pflichtjob fehlt oder unerwarteter Job")
        for name, job in workflow["jobs"].items():
            keys = {"name", "runs-on", "timeout-minutes", "steps"}
            if name == "recovery-drill":
                keys |= {"defaults", "env"}
                if (job["defaults"] != {"run": {"shell": "powershell"}}
                        or job["env"] != {"PYTHONIOENCODING": "utf-8", "PIP_DISABLE_PIP_VERSION_CHECK": "1"}):
                    raise ValueError("Recovery-Umgebungsvertrag verletzt")
            if (set(job) != keys or job["runs-on"] != RUNNERS[name]
                    or job["timeout-minutes"] != ("40" if name == "product-check" else "15")
                    or not isinstance(job["steps"], list) or not job["steps"]):
                raise ValueError("Jobbedingungen/Rechte/Runner/Schritte abweichend")
            actions = []
            for step in job["steps"]:
                allowed = {"name", "uses", "with", "run"}
                if name == "recovery-drill" and step.get("id") == "recovery-runtime":
                    allowed.add("id")
                if name == "recovery-drill" and step is job["steps"][-1] and step.get("if") == CLEANUP:
                    allowed |= {"if", "env"}
                if set(step) - allowed or ("uses" in step) == ("run" in step):
                    raise ValueError("Skip/Soft-Fail/Umgebungsinjektion/mehrdeutiger Schritt")
                if "uses" in step:
                    action = step["uses"]
                    actions.append(action)
                    expected = ({"persist-credentials": "false", "fetch-depth": "0", "ref": SOURCE}
                                if action == CHECKOUT else {"python-version": "3.14"} if action == PYTHON else None)
                    if expected is None or step.get("with") != expected:
                        raise ValueError("Unbekannte Action oder falscher Checkout")
                elif not isinstance(step["run"], str) or not step["run"].strip():
                    raise ValueError("Leerer Pflichtbefehl")
            if actions != [CHECKOUT, PYTHON]:
                raise ValueError("Actions fehlen/doppelt")
        if hashlib.sha256(raw).hexdigest() != WORKFLOW_SHA256:
            raise ValueError("Gesamter Workflow-Rohhash abweichend")
    except (yaml.YAMLError, UnicodeError, TypeError, KeyError, AttributeError) as error:
        raise ValueError("Ungueltige Workflowstruktur") from error
    return {"jobs": sorted(RUNNERS), "workflowSha256": WORKFLOW_SHA256,
            "permissions": "contents:read", "artifactUploads": 0, "privilegedTriggers": 0,
            "nativeIndependent": True, "integrationBlocked": True, "releaseAuthorized": False}


def check_workflows(root: Path = ROOT) -> dict:
    directory = root / ".github/workflows"
    paths = sorted([*directory.glob("*.yml"), *directory.glob("*.yaml")])
    if [p.name for p in paths] != ["development.yml"] or any(p.is_symlink() for p in paths):
        raise ValueError("Fehlende/umgeleitete/zusaetzliche Workflowdatei")
    return validate_workflow(paths[0].read_bytes())


if __name__ == "__main__":
    sys.path.insert(0, str(ROOT))
    from produkt.werkzeuge.ci.phase0_preflight import bind_source
    bind_source(ROOT, os.environ.get("EXPECTED_SOURCE_SHA", ""))
    print(json.dumps(check_workflows(), sort_keys=True))
