"""Portable checks for the End pipeline. The rendered image still needs a GPU test."""

from pathlib import Path
import re
import unittest


SHADERS = Path(__file__).resolve().parents[1] / "shaders"


def source(path):
    text = (SHADERS / path).read_text(encoding="utf-8")
    return re.sub(r"//[^\n]*|/\*[\s\S]*?\*/", "", text)


class EndTest(unittest.TestCase):
    def test_sky_and_reflection_share_a_world_space_flash(self):
        for program in ("deferred", "gbuffers_water"):
            with self.subTest(program=program):
                for ext in ("vsh", "fsh"):
                    wrapper = source(f"world1/{program}.{ext}")
                    self.assertIn("#define DIM_END", wrapper)
                    self.assertIn(f'#include "/program/{program}.{ext}"', wrapper)
                vertex = source(f"program/{program}.vsh")
                fragment = source(f"program/{program}.fsh")
                self.assertRegex(vertex, r"mat3\(gbufferModelViewInverse\)\s*\*\s*endFlashPosition")
                self.assertIn("flat out vec3 vEndFlashDir;", vertex)
                self.assertIn("flat in vec3 vEndFlashDir;", fragment)
                self.assertRegex(fragment, r'#ifdef DIM_END\s+#include "/lib/end_sky.glsl"')
                self.assertRegex(fragment, r"computeEndSky\([^;]*endFlashIntensity,\s*vEndFlashDir\)")
        sky = source("lib/end_sky.glsl")
        self.assertIn("dot(dir, flashDir)", sky)
        self.assertIn("saturate(endFlash)", sky)

    def test_deferred_can_skip_the_empty_sky_read(self):
        # A custom sky writing color without depth would invalidate this shortcut.
        self.assertRegex(source("program/gbuffers_skybasic.fsh"), r"void main\(\)\s*\{\s*discard;")
        self.assertRegex(source("program/gbuffers_skytextured.fsh"), r"#ifdef DIM_END\s+discard;")
        deferred = source("program/deferred.fsh")
        self.assertLess(deferred.index("texelFetch(depthtex0"), deferred.index("computeEndSky("))
        self.assertRegex(deferred, r"#ifndef DIM_END\s+vec3 existing\s*=")

    def test_emissive_entities_skip_rim_light(self):
        ids = source("entity.properties")
        emissive = re.search(r"^entity\.(\d+)=(.*\bminecraft:end_crystal\b.*)$", ids, re.M)
        self.assertIsNotNone(emissive)
        shader = source("program/gbuffers_entities.fsh")
        self.assertIn(f"entityId == {emissive[1]}", shader)
        self.assertRegex(shader, r"if \(!isEmissiveEnt\)\s*\{[^}]*vEndLight\.a")
        self.assertIn("out vec4 vEndLight;", source("program/gbuffers_entities.vsh"))

    def test_sky_sampling_budget(self):
        sky = source("lib/end_sky.glsl")
        # One existing RGB noise texture. No ray march or extra buffer on the GT 710.
        self.assertNotRegex(sky, r"\b(sampler\w*|for|while)\b")
        reads = re.findall(r"\b(?:texture\w*|texelFetch)\s*\(\s*(\w+)", sky)
        self.assertLessEqual(len(reads), 4)  # Three dust samples and one shared star lookup.
        self.assertEqual(set(reads), {"noisetex"})
        self.assertIn("STARS_STRENGTH", sky)
        self.assertIn("END_ORB", sky)
        self.assertIn("END_ORB", source("lib/lighting.glsl"))
