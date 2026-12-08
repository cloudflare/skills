"""Offline regression tests for validate.sh (no Cloudflare credentials)."""

import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "validate.sh"


class ValidateTests(unittest.TestCase):
    def test_exported_widget_secret_is_not_inherited_by_children(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            bin_dir = root / "bin"
            bin_dir.mkdir()
            observations = root / "children.jsonl"
            # Record the environment at each executable boundary. Stub network
            # and jq responses; run the actual Python encoding commands.
            child = f"#!{sys.executable}\n" + r'''
import json
import os
from pathlib import Path
import sys

name = Path(sys.argv[0]).name
with open(os.environ["CHILD_OBSERVATIONS"], "a") as log:
    log.write(json.dumps({
        "command": name,
        "has_widget_secret": "WIDGET_SECRET" in os.environ,
    }) + "\n")

if name == "python3":
    os.execv(sys.executable, [sys.executable, *sys.argv[1:]])
elif name == "curl":
    sys.stdin.read()
    if "https://challenges.cloudflare.com/turnstile/v0/siteverify" in sys.argv:
        print(json.dumps({"success": False, "error-codes": ["invalid-input-response"]}))
    else:
        print(json.dumps({"success": True, "result": {
            "sitekey": "test-sitekey", "clearance_level": "no_clearance",
            "domains": ["example.com"], "secret": "stdin-secret",
        }}))
elif name == "jq":
    value = json.load(sys.stdin)
    if "-er" in sys.argv:
        print(value["result"]["secret"])
    else:
        print("true")
'''
            for name in ("curl", "jq", "python3"):
                executable = bin_dir / name
                executable.write_text(child)
                executable.chmod(0o755)

            env = {
                **os.environ,
                "PATH": str(bin_dir) + os.pathsep + os.environ["PATH"],
                "CLOUDFLARE_API_TOKEN": "test-api-token",
                "WIDGET_SECRET": "inherited-secret",
                "CHILD_OBSERVATIONS": str(observations),
            }
            # Supplying a subprocess environment models an exported parent
            # variable. The different stdin secret must be used for validation.
            result = subprocess.run(
                ["bash", str(SCRIPT), "--sitekey", "test-sitekey",
                 "--account-id", "test-account", "--expected-domains",
                 '["example.com"]'],
                input="stdin-secret",
                env=env,
                capture_output=True,
                text=True,
                timeout=10,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(json.loads(result.stdout), {
                "status": "ok", "metadata_check": "ran",
                "dummy_siteverify": "ran",
            })
            children = [json.loads(line) for line in observations.read_text().splitlines()]
            self.assertEqual(
                [child["command"] for child in children].count("curl"), 2,
            )
            self.assertEqual({child["command"] for child in children},
                             {"curl", "jq", "python3"})
            self.assertFalse(any(child["has_widget_secret"] for child in children),
                             children)


if __name__ == "__main__":
    unittest.main()
