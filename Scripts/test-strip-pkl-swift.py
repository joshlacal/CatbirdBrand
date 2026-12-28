#!/usr/bin/env python3
"""Repeatable standalone generation and post-processor parity tests.

Runs on a standalone checkout of CatbirdBrand without requiring the Pkl CLI or
the sibling `../docs/brand/tokens` workspace directory. Verifies:
1. Golden `pkl-swift@0.8.2` fixture stripping (single- and multi-struct modules,
   doc comments, nested structs, and protocol conformance edge cases).
2. Live round-trip parity across all 7 checked-in generated Swift files:
   re-injecting `pkl-swift@0.8.2` bindings and running `Scripts/strip-pkl-swift.py`
   reproduces the checked-in files byte-for-byte.
3. Idempotency when running `Scripts/strip-pkl-swift.py` on already-stripped files.
4. End-to-end `Scripts/generate.sh` execution with a stubbed `pkl` binary on PATH,
   asserting checksum-pinned generator invocation, byte-for-byte parity with all
   checked-in generated Swift files and `tokens.json`, and fail-closed atomic
   staging when an unstripped `PklSwift` reference slips through.
5. Negative failure-mode checks for every forbidden identifier and invalid inputs.
"""

from __future__ import annotations

import importlib.util
import json
import os
import pathlib
import re
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
SCRIPTS_DIR = REPO_ROOT / "Scripts"
STRIP_SCRIPT = SCRIPTS_DIR / "strip-pkl-swift.py"
GENERATED_DIR = REPO_ROOT / "Sources" / "CatbirdBrand" / "Generated"
TOKENS_JSON = REPO_ROOT / "Sources" / "CatbirdBrand" / "Resources" / "tokens.json"
LOCKFILE = SCRIPTS_DIR / "PklProject.deps.json"

EXPECTED_MODULES = (
    "Color",
    "Control",
    "Material",
    "Motion",
    "Radius",
    "Space",
    "Type",
)


def load_strip_module():
    prev = sys.dont_write_bytecode
    sys.dont_write_bytecode = True
    try:
        spec = importlib.util.spec_from_file_location("strip_pkl_swift", STRIP_SCRIPT)
        assert spec is not None and spec.loader is not None
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module
    finally:
        sys.dont_write_bytecode = prev


STRIP_MOD = load_strip_module()


def reinject_pkl_swift_bindings(module_name: str, stripped_text: str) -> str:
    """Re-inject exact `pkl-swift@0.8.2` runtime bindings into a stripped file."""
    enum_name = f"catbird_{module_name}"
    pkl_module = f"catbird.{module_name}"

    header = f"// Code generated from Pkl module `{pkl_module}`. DO NOT EDIT.\n"
    if not stripped_text.startswith(header):
        raise ValueError(f"Unexpected header in {enum_name}: {stripped_text.splitlines()[0]!r}")

    text = stripped_text.replace(header, f"{header}import PklSwift\n", 1)

    def add_registered_type(match: re.Match[str]) -> str:
        indent = match.group("indent")
        struct_name = match.group("name")
        conformances = match.group("conformances")
        reg_id = pkl_module if struct_name == "Module" else f"{pkl_module}#{struct_name}"
        return (
            f"{indent}public struct {struct_name}: PklRegisteredType, {conformances} {{\n"
            f'{indent}    public static let registeredIdentifier: String = "{reg_id}"\n'
            f"\n"
        )

    struct_re = re.compile(
        r"^(?P<indent>[ \t]*)public struct (?P<name>[A-Za-z0-9_]+): (?P<conformances>[^\n{]+) \{\n",
        re.MULTILINE,
    )
    text, count = struct_re.subn(add_registered_type, text)
    if count == 0:
        raise ValueError(f"No structs found in {enum_name}")

    load_from_block = (
        "\n"
        f"    /// Load the Pkl module at the given source and evaluate it into `{enum_name}.Module`.\n"
        "    ///\n"
        "    /// - Parameter source: The source of the Pkl module.\n"
        f"    public static func loadFrom(source: ModuleSource) async throws -> {enum_name}.Module {{\n"
        "        try await PklSwift.withEvaluator { evaluator in\n"
        "            try await loadFrom(evaluator: evaluator, source: source)\n"
        "        }\n"
        "    }\n"
        "\n"
        "    /// Load the Pkl module at the given source and evaluate it with the given evaluator into\n"
        f"    /// `{enum_name}.Module`.\n"
        "    ///\n"
        "    /// - Parameter evaluator: The evaluator to use for evaluation.\n"
        "    /// - Parameter source: The module to evaluate.\n"
        "    public static func loadFrom(\n"
        "        evaluator: PklSwift.Evaluator,\n"
        "        source: PklSwift.ModuleSource\n"
        f"    ) async throws -> {enum_name}.Module {{\n"
        "        try await evaluator.evaluateModule(source: source, as: Module.self)\n"
        "    }\n"
    )

    if not text.endswith("}\n") and not text.endswith("}"):
        raise ValueError(f"Unexpected trailing content in {enum_name}")

    trailing_newline = "\n" if text.endswith("\n") else ""
    body = text[:-2] if trailing_newline else text[:-1]
    return f"{body}{load_from_block}}}{trailing_newline}"


GOLDEN_SINGLE_RAW = """\
// Code generated from Pkl module `catbird.Sample`. DO NOT EDIT.
import PklSwift

public enum catbird_Sample {}

extension catbird_Sample {
    /// Sample module doc comment.
    public struct Module: PklRegisteredType, Decodable, Hashable, Sendable {
        public static let registeredIdentifier: String = "catbird.Sample"

        /// Sample token value.
        public var md: Int

        public init(md: Int) {
            self.md = md
        }
    }

    /// Load the Pkl module at the given source and evaluate it into `catbird_Sample.Module`.
    ///
    /// - Parameter source: The source of the Pkl module.
    public static func loadFrom(source: ModuleSource) async throws -> catbird_Sample.Module {
        try await PklSwift.withEvaluator { evaluator in
            try await loadFrom(evaluator: evaluator, source: source)
        }
    }

    /// Load the Pkl module at the given source and evaluate it with the given evaluator into
    /// `catbird_Sample.Module`.
    ///
    /// - Parameter evaluator: The evaluator to use for evaluation.
    /// - Parameter source: The module to evaluate.
    public static func loadFrom(
        evaluator: PklSwift.Evaluator,
        source: PklSwift.ModuleSource
    ) async throws -> catbird_Sample.Module {
        try await evaluator.evaluateModule(source: source, as: Module.self)
    }
}
"""

GOLDEN_SINGLE_EXPECTED = """\
// Code generated from Pkl module `catbird.Sample`. DO NOT EDIT.

public enum catbird_Sample {}

extension catbird_Sample {
    /// Sample module doc comment.
    public struct Module: Decodable, Hashable, Sendable {
        /// Sample token value.
        public var md: Int

        public init(md: Int) {
            self.md = md
        }
    }
}
"""


class StripPklSwiftParityTests(unittest.TestCase):
    def test_golden_single_struct_fixture(self) -> None:
        result = STRIP_MOD.strip_file_content(GOLDEN_SINGLE_RAW)
        self.assertEqual(result, GOLDEN_SINGLE_EXPECTED)
        self.assertEqual(STRIP_MOD.verify_clean(pathlib.Path("sample.swift"), result), [])

    def test_pkl_registered_type_conformance_positions(self) -> None:
        cases = [
            (
                "public struct A: PklRegisteredType, Decodable, Sendable {\n}\n",
                "public struct A: Decodable, Sendable {\n}\n",
            ),
            (
                "public struct B: Decodable, PklRegisteredType {\n}\n",
                "public struct B: Decodable {\n}\n",
            ),
            (
                "public struct C: PklRegisteredType {\n}\n",
                "public struct C {\n}\n",
            ),
        ]
        for raw, expected in cases:
            with self.subTest(raw=raw):
                stripped = STRIP_MOD.strip_file_content(raw)
                self.assertEqual(stripped, expected)
                self.assertEqual(STRIP_MOD.verify_clean(pathlib.Path("edge.swift"), stripped), [])

    def test_round_trip_parity_all_checked_in_modules(self) -> None:
        checked_in_files = sorted(GENERATED_DIR.glob("*.swift"))
        self.assertEqual(
            [p.name for p in checked_in_files],
            [f"catbird_{m}.pkl.swift" for m in EXPECTED_MODULES],
        )

        with tempfile.TemporaryDirectory(prefix="catbird-parity-roundtrip.") as tmp:
            tmp_dir = pathlib.Path(tmp)
            for module in EXPECTED_MODULES:
                checked_in = GENERATED_DIR / f"catbird_{module}.pkl.swift"
                stripped_expected = checked_in.read_text(encoding="utf-8")
                raw = reinject_pkl_swift_bindings(module, stripped_expected)
                self.assertIn("import PklSwift", raw)
                self.assertIn("PklRegisteredType", raw)
                self.assertIn("registeredIdentifier", raw)
                self.assertIn("loadFrom", raw)
                (tmp_dir / checked_in.name).write_text(raw, encoding="utf-8")

            proc = subprocess.run(
                [sys.executable, str(STRIP_SCRIPT), str(tmp_dir)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(proc.returncode, 0, msg=f"stderr:\n{proc.stderr}")

            for module in EXPECTED_MODULES:
                name = f"catbird_{module}.pkl.swift"
                actual = (tmp_dir / name).read_text(encoding="utf-8")
                expected = (GENERATED_DIR / name).read_text(encoding="utf-8")
                self.assertEqual(actual, expected, msg=f"Round-trip parity mismatch in {name}")

    def test_idempotent_on_checked_in_generated_files(self) -> None:
        with tempfile.TemporaryDirectory(prefix="catbird-parity-idempotent.") as tmp:
            tmp_gen = pathlib.Path(tmp) / "Generated"
            shutil.copytree(GENERATED_DIR, tmp_gen)

            proc = subprocess.run(
                [sys.executable, str(STRIP_SCRIPT), str(tmp_gen)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(proc.returncode, 0, msg=f"stderr:\n{proc.stderr}")

            for module in EXPECTED_MODULES:
                name = f"catbird_{module}.pkl.swift"
                self.assertEqual(
                    (tmp_gen / name).read_text(encoding="utf-8"),
                    (GENERATED_DIR / name).read_text(encoding="utf-8"),
                )

    def test_rejects_forbidden_references(self) -> None:
        snippets = {
            "PklSwift": "public let x: PklSwift.Duration = .zero\n",
            "ModuleSource": "public func helper(source: ModuleSource) {}\n",
            "PklRegisteredType": "public typealias Alias = PklRegisteredType\n",
            "registeredIdentifier": "public let id = registeredIdentifier\n",
            "loadFrom": "public func custom() { _ = loadFrom }\n",
        }
        for label, snippet in snippets.items():
            with self.subTest(label=label):
                with tempfile.TemporaryDirectory(prefix="catbird-parity-neg.") as tmp:
                    tmp_dir = pathlib.Path(tmp)
                    (tmp_dir / "bad.swift").write_text(snippet, encoding="utf-8")
                    proc = subprocess.run(
                        [sys.executable, str(STRIP_SCRIPT), str(tmp_dir)],
                        capture_output=True,
                        text=True,
                        check=False,
                    )
                    self.assertNotEqual(proc.returncode, 0)
                    self.assertIn(label, proc.stderr)

    def test_rejects_missing_or_empty_dir(self) -> None:
        with tempfile.TemporaryDirectory(prefix="catbird-parity-empty.") as tmp:
            empty_dir = pathlib.Path(tmp) / "empty"
            empty_dir.mkdir()
            proc_empty = subprocess.run(
                [sys.executable, str(STRIP_SCRIPT), str(empty_dir)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertNotEqual(proc_empty.returncode, 0)

            missing_dir = pathlib.Path(tmp) / "does-not-exist"
            proc_missing = subprocess.run(
                [sys.executable, str(STRIP_SCRIPT), str(missing_dir)],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertNotEqual(proc_missing.returncode, 0)

    def _prepare_isolated_generate_env(
        self, tmp_path: pathlib.Path, *, inject_bad_ref: bool = False
    ) -> tuple[pathlib.Path, pathlib.Path, dict[str, str]]:
        pkg_root = tmp_path / "CatbirdBrand"
        shutil.copytree(SCRIPTS_DIR, pkg_root / "Scripts")
        shutil.copytree(GENERATED_DIR, pkg_root / "Sources" / "CatbirdBrand" / "Generated")
        res_dir = pkg_root / "Sources" / "CatbirdBrand" / "Resources"
        res_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(TOKENS_JSON, res_dir / "tokens.json")

        tokens_dir = tmp_path / "tokens"
        tokens_dir.mkdir()
        (tokens_dir / "Catbird.pkl").write_text("// stub\n", encoding="utf-8")
        for module in EXPECTED_MODULES:
            (tokens_dir / f"{module}.pkl").write_text("// stub\n", encoding="utf-8")

        fixtures_dir = tmp_path / "raw_fixtures"
        fixtures_dir.mkdir()
        for module in EXPECTED_MODULES:
            checked_in = GENERATED_DIR / f"catbird_{module}.pkl.swift"
            raw = reinject_pkl_swift_bindings(module, checked_in.read_text(encoding="utf-8"))
            if inject_bad_ref and module == "Radius":
                raw += "\n// leaked runtime type\npublic let leaked: ModuleSource? = nil\n"
            (fixtures_dir / checked_in.name).write_text(raw, encoding="utf-8")

        lock_data = json.loads(LOCKFILE.read_text(encoding="utf-8"))
        dep = lock_data["resolvedDependencies"][
            "package://pkg.pkl-lang.org/pkl-swift/pkl.swift@0"
        ]
        expected_sha = dep["checksums"]["sha256"]
        base_uri = dep["uri"].removeprefix("project")
        expected_gen_uri = f"{base_uri}::sha256:{expected_sha}#/gen.pkl"

        bin_dir = tmp_path / "bin"
        bin_dir.mkdir()
        stub_pkl = bin_dir / "pkl"
        stub_pkl.write_text(
            f"""#!/usr/bin/env bash
set -euo pipefail
subcmd="$1"
shift
if [[ "$subcmd" == "run" ]]; then
  gen_uri="$1"
  shift
  if [[ "$gen_uri" != "{expected_gen_uri}" ]]; then
    echo "unexpected generator URI: $gen_uri" >&2
    exit 99
  fi
  out_dir=""
  while [[ $# -gt 0 ]]; do
    if [[ "$1" == "-o" ]]; then
      out_dir="$2"
      shift 2
    else
      shift
    fi
  done
  cp "{fixtures_dir}"/*.swift "$out_dir"
elif [[ "$subcmd" == "eval" ]]; then
  cat "{TOKENS_JSON}"
else
  echo "unexpected pkl subcommand: $subcmd" >&2
  exit 98
fi
""",
            encoding="utf-8",
        )
        stub_pkl.chmod(stub_pkl.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)

        env = os.environ.copy()
        env["PATH"] = f"{bin_dir}:{env.get('PATH', '')}"
        env["CATBIRD_BRAND_TOKENS_DIR"] = str(tokens_dir)
        return pkg_root, fixtures_dir, env

    def test_generate_sh_end_to_end_with_stub_pkl(self) -> None:
        with tempfile.TemporaryDirectory(prefix="catbird-parity-e2e.") as tmp:
            pkg_root, _, env = self._prepare_isolated_generate_env(pathlib.Path(tmp))

            proc = subprocess.run(
                ["bash", str(pkg_root / "Scripts" / "generate.sh")],
                env=env,
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(proc.returncode, 0, msg=f"stdout:\n{proc.stdout}\nstderr:\n{proc.stderr}")

            out_gen = pkg_root / "Sources" / "CatbirdBrand" / "Generated"
            for module in EXPECTED_MODULES:
                name = f"catbird_{module}.pkl.swift"
                self.assertEqual(
                    (out_gen / name).read_text(encoding="utf-8"),
                    (GENERATED_DIR / name).read_text(encoding="utf-8"),
                    msg=f"generate.sh output mismatch for {name}",
                )

            out_res = pkg_root / "Sources" / "CatbirdBrand" / "Resources" / "tokens.json"
            self.assertEqual(
                out_res.read_text(encoding="utf-8"),
                TOKENS_JSON.read_text(encoding="utf-8"),
                msg="generate.sh tokens.json mismatch",
            )

    def test_generate_sh_fails_closed_on_unstripped_reference(self) -> None:
        with tempfile.TemporaryDirectory(prefix="catbird-parity-failclosed.") as tmp:
            pkg_root, _, env = self._prepare_isolated_generate_env(
                pathlib.Path(tmp), inject_bad_ref=True
            )
            sentinel = pkg_root / "Sources" / "CatbirdBrand" / "Generated" / "catbird_Radius.pkl.swift"
            before = sentinel.read_text(encoding="utf-8")

            proc = subprocess.run(
                ["bash", str(pkg_root / "Scripts" / "generate.sh")],
                env=env,
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertNotEqual(proc.returncode, 0)
            self.assertIn("ModuleSource", proc.stderr)
            self.assertEqual(sentinel.read_text(encoding="utf-8"), before)


if __name__ == "__main__":
    unittest.main(verbosity=2)
