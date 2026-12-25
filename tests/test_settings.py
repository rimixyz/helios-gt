"""Check the Iris menu, profile switching and translations with the standard library."""

from pathlib import Path
import re
import unittest


SHADERS = Path(__file__).resolve().parents[1] / "shaders"
LEVELS = ["LOW", "MEDIUM", "HIGH", "VERY_HIGH", "ULTRA"]


def read_entries(path):
    entries = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        key, sep, value = line.partition("=")
        if not sep or line.startswith("#"):
            continue
        key = key.strip()
        # Rendering directives such as clouds may have different values
        # on opposite sides of a preprocessor condition.
        if path.suffix == ".properties" and not (
            key.startswith(("profile.", "screen.")) or key in ("screen", "sliders", "shadowPlayer")
        ):
            continue
        if key in entries:
            raise ValueError(f"Duplicate key {key} in {path.name}")
        entries[key] = value.strip()
    return entries


def options():
    """Only public switches and values with an Iris choice list belong in the menu."""
    source = (SHADERS / "lib/settings.glsl").read_text(encoding="utf-8")
    code = "\n".join(
        path.read_text(encoding="utf-8")
        for folder in ("program", "lib")
        for path in (SHADERS / folder).glob("*")
        if path.suffix in (".glsl", ".fsh", ".vsh")
    )
    defaults = {}
    choices = {}
    for line in source.splitlines():
        switch = re.fullmatch(r"(// )?#define (\w+)", line)
        if switch and switch[2] != "HELIOS_SETTINGS_GLSL":
            name = switch[2]
            if not re.search(r"#ifn?def\s+" + name + r"\b", code):
                raise ValueError(f"{name} needs a boolean preprocessor check")
            defaults[name] = not switch[1]
        number = re.fullmatch(
            r"(?:#define |const \w+\s+)(\w+)\s+(?:=\s*)?([-\d.]+);?\s*// \[([^]]+)\]", line
        )
        if number:
            name, default, values = number.groups()
            defaults[name] = default
            choices[name] = values.split()
    return defaults, choices


class MenuTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.props = read_entries(SHADERS / "shaders.properties")
        cls.defaults, cls.choices = options()
        cls.groups = re.findall(r"\[(\w+)\]", cls.props["screen"])

    def test_navigation(self):
        self.assertEqual(self.props["screen"].split().count("<profile>"), 1)
        self.assertEqual(set(self.groups), {
            key[7:] for key in self.props if re.fullmatch(r"screen\.\w+", key) and key != "screen.columns"
        })
        controls = []
        for group in self.groups:
            key = "screen." + group
            row = self.props[key].split()
            self.assertEqual(len(row) % int(self.props[key + ".columns"]), 0, group)
            controls.extend(row)
        self.assertCountEqual(controls, self.defaults.keys())
        sliders = self.props["sliders"].split()
        self.assertEqual(len(sliders), len(set(sliders)))
        self.assertLessEqual(set(sliders), self.choices.keys())
        for key, values in self.choices.items():
            self.assertIn(self.defaults[key], values, key)
            self.assertEqual(len(values), len(set(values)), key)

    def test_switching(self):
        profiles = {}
        for prop, spec in self.props.items():
            if not prop.startswith("profile."):
                continue
            config = {}
            for token in spec.split():
                name, sep, value = token.lstrip("!").partition("=")
                self.assertIn(name, self.defaults)
                self.assertNotIn(name, config)
                if sep:
                    self.assertIn(value, self.choices[name], name)
                    config[name] = value
                else:
                    self.assertNotIn(name, self.choices)
                    config[name] = not token.startswith("!")
            profiles[prop[8:]] = config
        self.assertEqual(list(profiles), LEVELS)
        medium = profiles["MEDIUM"]
        for level, config in profiles.items():
            self.assertEqual(config.keys(), medium.keys(), level)
            self.assertEqual(self.defaults | config == self.defaults, level == "MEDIUM")
        self.assertEqual(profiles["LOW"], medium | {"ENABLE_SHADOWS": False})
        self.assertFalse(medium["WATER_SSR"] or medium["BLOOM_GLOW"])
        self.assertTrue(medium["ENABLE_SHADOWS"])
        self.assertEqual(medium["shadowDistance"], "32.0")
        self.assertEqual(medium["shadowMapResolution"], "512")
        self.assertEqual(self.props["shadowPlayer"], "true")
        self.assertTrue(profiles["HIGH"]["GODRAYS"])
        self.assertTrue(profiles["VERY_HIGH"]["WATER_SSR"])
        self.assertTrue(profiles["ULTRA"]["WATER_REFRACTION"])
        self.assertTrue(medium.keys().isdisjoint({
            "EXPOSURE", "COLOR_TEMPERATURE", "WATER_REFLECTION", "TONEMAP_MODE", "TORCH_WARMTH"
        }))

    def test_localization(self):
        required = {"profile.comment"} | {"profile." + name for name in LEVELS}
        required.update("screen." + name for name in self.groups)
        for name in self.defaults:
            required.update((f"option.{name}", f"option.{name}.comment"))
        for name, values in self.choices.items():
            if name not in ("GODRAYS_SAMPLES", "SSR_STEPS"):
                required.update(f"value.{name}.{value}" for value in values)
        for lang in ("pt_BR", "en_US"):
            entries = read_entries(SHADERS / "lang" / (lang + ".lang"))
            self.assertEqual(set(entries), required, lang)
            self.assertTrue(all(entries.values()), lang)
            self.assertEqual(len({entries["profile." + name] for name in LEVELS}), len(LEVELS))


if __name__ == "__main__":
    unittest.main()
