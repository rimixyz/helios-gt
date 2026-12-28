"""Release audit regression tests. Build small archives entirely in memory."""

from io import BytesIO
from pathlib import Path
import stat
import sys
import unittest
import warnings
from zipfile import BadZipFile, ZipFile, ZipInfo

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from tools.check_release import AuditError, check_archive, check_sources


class ReleaseTest(unittest.TestCase):
    def setUp(self):
        self.filename = "Helios.GT.v1.2.3.zip"
        self.files = {
            "LICENSE": b"MIT License",
            "README.md": b"# Helios GT 1.2.3\nHelios.GT.v1.2.3.zip",
            "README.pt-BR.md": b"# Helios GT 1.2.3\nHelios.GT.v1.2.3.zip",
            "shaders/shaders.properties": b"# Helios GT 1.2.3 | Iris shader pack",
            "shaders/lang/pt_BR.lang": b"# Helios GT 1.2.3 | PT",
            "shaders/lang/en_US.lang": b"# Helios GT 1.2.3 | EN",
            "shaders/prepare.vsh": b"void main() {}",
            "shaders/prepare.fsh": b'#include "/lib/common.glsl"',
            "shaders/lib/common.glsl": b"// shared",
        }

    @staticmethod
    def pack(entries):
        data = BytesIO()
        with ZipFile(data, "w") as archive:
            for name, content in entries:
                archive.writestr(name, content)
        return data.getvalue()

    def verify(self, entries):
        with ZipFile(BytesIO(self.pack(entries))) as archive:
            check_archive(archive, self.files)

    def test_matching_sources_and_archive(self):
        self.assertEqual(check_sources(self.files, self.filename, "v1.2.3"), "1.2.3")
        self.verify(self.files.items())

    def test_version_mismatch(self):
        for name, data in self.files.items():
            if b"1.2.3" in data:
                changed = {**self.files, name: data.replace(b"1.2.3", b"1.2.4")}
                with self.subTest(name=name), self.assertRaises(AuditError):
                    check_sources(changed, self.filename, None)
        with self.assertRaises(AuditError):
            check_sources(self.files, self.filename, "v1.2.4")
        with self.assertRaises(AuditError):
            check_sources(self.files, "Helios.GT.v1.2.4.zip", None)
        self.files["README.md"] = b"# Helios GT 1.2.3\nHelios.GT.v1.2.2.zip"
        with self.assertRaises(AuditError):
            check_sources(self.files, self.filename, None)

    def test_missing_shader_stage_or_include(self):
        for name in ("shaders/prepare.vsh", "shaders/lib/common.glsl"):
            with self.subTest(name=name), self.assertRaises(AuditError):
                check_sources({k: v for k, v in self.files.items() if k != name}, self.filename, None)

    def test_diagnostics_do_not_echo_sensitive_values(self):
        for value in (b"user" + b"@example.invalid", b"token" + b"=sample", b"file:" + b"//example"):
            self.files["shaders/lib/common.glsl"] = value
            with self.assertRaisesRegex(AuditError, "privados") as result:
                check_sources(self.files, self.filename, None)
            self.assertNotIn(value.decode(), str(result.exception))

    def test_extra_missing_and_duplicate_entries(self):
        pairs = list(self.files.items())
        with self.assertRaises(AuditError):
            self.verify(pairs + [("AGENTS.md", b"")])
        with self.assertRaises(AuditError):
            self.verify(pairs[:-1])
        with self.assertRaises(AuditError):
            self.verify(pairs[:-1] + [("shaders/.env", b"")])
        with warnings.catch_warnings(), self.assertRaises(AuditError):
            warnings.filterwarnings("ignore", "Duplicate name")
            self.verify(pairs[:-1] + [pairs[0]])

    def test_links_and_metadata(self):
        for kind in ("link", "comment", "extra"):
            info = ZipInfo("LICENSE")
            if kind == "link":
                info.external_attr = (stat.S_IFLNK | 0o777) << 16
            elif kind == "comment":
                info.comment = b"metadata"
            else:
                info.extra = b"\xff\xff\x08\x00metadata"
            with self.subTest(kind=kind), self.assertRaises(AuditError):
                self.verify([(info, self.files["LICENSE"]), *list(self.files.items())[1:]])

    def test_changed_content_and_bad_crc(self):
        changed = {**self.files, "LICENSE": b"XXX License"}
        with self.assertRaises(AuditError):
            self.verify(changed.items())
        corrupt = self.pack(self.files.items()).replace(b"MIT License", b"XXX License")
        with ZipFile(BytesIO(corrupt)) as archive, self.assertRaises(BadZipFile):
            check_archive(archive, self.files)


if __name__ == "__main__":
    unittest.main()
