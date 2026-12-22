"""Run only on a signed-out development emulator with the local demo backend."""
import json
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

root = Path(__file__).resolve().parents[1]
with TemporaryDirectory() as tmp:
    defines = Path(tmp) / "test.json"
    ticket = subprocess.check_output(
        ["php", "artisan", "demo:ticket"], cwd=root.parent / "lomba-lomba-backend", text=True
    ).strip()
    defines.write_text(json.dumps({"TEST_TICKET": ticket}))
    subprocess.run([
        "flutter", "test", "--no-pub", "-d", sys.argv[1], "--dart-define-from-file=" + str(defines),
        "-r", "expanded", "integration_test/android_login_test.dart"
    ], cwd=root, check=True)
