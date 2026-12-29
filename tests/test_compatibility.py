"""The published table must match this checkout, without sibling checkouts in CI."""
from pathlib import Path
import json
import subprocess
import sys
import unittest

from tools import compatibility as matrix


class CompatibilityTests(unittest.TestCase):
    def test_release_matrix_is_current(self):
        subprocess.run([sys.executable, 'tools/compatibility.py', '--check'],
                       cwd=Path(__file__).resolve().parents[1], check=True)

    def test_partial_or_stale_client_data_blocks_generation(self):
        packages = json.loads((matrix.ROOT / 'tools/packages.json').read_text())
        clients = json.loads((matrix.ROOT / 'tools/client-versions.json').read_text())['flavors']
        with self.assertRaisesRegex(ValueError, 'groups'):
            matrix.render({**packages, 'extra': {}}, clients)
        packages['questie']['flavors']['Classic']['interface'] += 1
        with self.assertRaisesRegex(ValueError, 'stale Classic'):
            matrix.render(packages, clients)
