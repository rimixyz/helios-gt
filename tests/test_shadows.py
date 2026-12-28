"""Terrain shadow invariants. The image and timing checks still need OpenGL."""

from pathlib import Path
import re
import unittest


SHADERS = Path(__file__).resolve().parents[1] / "shaders"


def shader(path):
    text = (SHADERS / path).read_text(encoding="utf-8")
    return re.sub(r"//[^\n]*|/\*[\s\S]*?\*/", "", text)


class TerrainShadowsTest(unittest.TestCase):
    def test_terrain_warps_at_the_same_stage_as_the_casters(self):
        vertex = shader("program/gbuffers_terrain.vsh")
        fragment = shader("program/gbuffers_terrain.fsh")
        for name in ("shadow", "shadow_solid"):
            self.assertIn("distortShadowClip(", shader(f"program/{name}.vsh"))
        self.assertIn("distortShadowClip(", vertex)
        self.assertIn("out vec3 vShadowCoord;", vertex)
        self.assertIn("in vec3 vShadowCoord;", fragment)
        self.assertRegex(vertex, r"vShadowCoord\s*=\s*terrainShadowCoord\(pPos, worldNormal\)")
        self.assertNotRegex(fragment, r"\b(?:distortShadowClip|sampleShadowMap|filterShadowMap)\(")
        self.assertIn("filterProjectedShadow(shadowtex0, coord,", fragment)
        for fade in ("shadowFadeSquared(distSq)", "shadowFade(dist)"):
            self.assertIn(f"terrainShadow(lookup, {fade})", fragment)

    def test_bias_tracks_the_map_and_filter_without_more_medium_samples(self):
        vertex = shader("program/gbuffers_terrain.vsh")
        self.assertIn("2.0 * shadowDistance / float(shadowMapResolution)", vertex)
        warp = shader("lib/space.glsl")
        for term in ("shadowWarpBase", "shadowWarpSlope"):
            self.assertIn(term, warp)
            self.assertIn(term, vertex)
        radii = [float(r) for r in re.findall(r"const float radius = ([0-9.]+);", vertex)]
        self.assertEqual(len(radii), 3)
        self.assertLess(radii[0], radii[1])
        self.assertLess(radii[1], radii[2])
        light = shader("lib/lighting.glsl").split("float filterProjectedShadow(", 1)[1]
        medium = light.split("#if SHADOW_QUALITY == 0", 1)[1].split("#else", 1)[0]
        self.assertEqual(medium.count("texture(shadowSampler,"), 1)

    def test_pixel_grid_is_optional_and_derivatives_precede_discard(self):
        vertex = shader("program/gbuffers_terrain.vsh")
        fragment = shader("program/gbuffers_terrain.fsh")
        for direction, text in (("out", vertex), ("in", fragment)):
            self.assertRegex(text, rf"#ifdef PIXELATED_SHADOWS\s+{direction} vec2 vShadowGrid;")
        self.assertRegex(vertex, r"\(pPos \+ fract\(cameraPosition\)\) \* 16\.0")
        self.assertRegex(fragment, r"abs\(det\)\s*>\s*[\d.e-]+\s*\?\s*1\.0 / det\s*:\s*0\.0")
        main = fragment.split("void main()", 1)[1]
        self.assertLess(main.index("pixelShadowCoord()"), main.index("discard;"))


if __name__ == "__main__":
    unittest.main()
