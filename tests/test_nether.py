"""Check Nether pass selection, material routing and atmosphere invariants."""

from pathlib import Path
import re
import unittest


SHADERS = Path(__file__).resolve().parents[1] / "shaders"


def source(path):
    text = (SHADERS / path).read_text(encoding="utf-8")
    return re.sub(r"//[^\n]*|/\*[\s\S]*?\*/", "", text)


class NetherTest(unittest.TestCase):
    def test_single_background_pass_even_without_fast_sky(self):
        directives = source("shaders.properties").splitlines()
        for name in ("prepare", "deferred", "deferred1", "shadow", "shadow_solid"):
            prefix = f"program.world-1/{name}.enabled="
            self.assertEqual([line for line in directives if line.startswith(prefix)],
                             [prefix + ("true" if name == "prepare" else "false")])
        for stage in ("vsh", "fsh"):
            wrapper = source(f"world-1/prepare.{stage}")
            self.assertIn("#define DIM_NETHER", wrapper)
            self.assertIn("#define HELIOS_SKY_FIRST", wrapper)
            self.assertIn(f'#include "/program/deferred.{stage}"', wrapper)
        self.assertIn("netherBackdrop(vNetherHaze, worldDir.y)", source("program/deferred.fsh"))
        self.assertIn("netherBackdrop(haze, pos.y * inv)", source("lib/nether.glsl"))

    def test_smoothed_weights_cover_hot_cold_and_neutral_biomes(self):
        props = source("shaders.properties")
        atmosphere = source("lib/nether.glsl")
        for suffix, biome in (("Crimson", "CRIMSON_FOREST"), ("Warped", "WARPED_FOREST"),
                              ("Soul", "SOUL_SAND_VALLEY"), ("Basalt", "BASALT_DELTAS")):
            with self.subTest(biome=biome):
                self.assertIn(f"uniform float helios{suffix};", atmosphere)
                self.assertIn(f"#if defined(BIOME_{biome})", props)
                self.assertRegex(props, rf"uniform\.float\.helios{suffix}\s*=\s*smooth\("
                                        rf"if\(biome == BIOME_{biome}, 1\.0, 0\.0\)")
        self.assertIn("nativeFog", atmosphere)
        self.assertIn("vec3 color = wastes", atmosphere)
        self.assertNotRegex(atmosphere, r"\b(?:texture\w*|texelFetch|imageLoad|imageStore)\(")

    def test_terrain_and_entities_interpolate_the_fog_before_emission(self):
        for name in ("gbuffers_terrain", "gbuffers_entities"):
            vertex = source(f"program/{name}.vsh")
            fragment = source(f"program/{name}.fsh")
            for declaration in ("vec4 vNetherFog;", "vec3 vNetherLight;"):
                self.assertIn("out " + declaration, vertex)
                self.assertIn("in " + declaration, fragment)
            self.assertIn("vNetherFog = netherMist(", vertex)
            self.assertIn("vNetherLight = netherIrradiance(", vertex)
            self.assertNotIn("netherMist(", fragment)
            self.assertIn("lit * vNetherFog.a + vNetherFog.rgb", fragment)
        terrain = source("program/gbuffers_terrain.fsh")
        self.assertLess(terrain.index("netherEmission("), terrain.index("lit * vNetherFog.a"))
        self.assertRegex(source("lib/lighting.glsl"),
                         r"#ifdef COLORED_LAMPS\s+if \(id == 10010\)")
        self.assertRegex(source("block.properties"), r"block\.10010=.*minecraft:lava\b")

    def test_fog_controls_do_not_turn_off_lava_or_status_effects(self):
        atmosphere = source("lib/nether.glsl")
        mist = atmosphere.split("vec4 netherMist(", 1)[1].split("return layer;", 1)[0]
        self.assertLess(mist.index("fluid == 2"), mist.index("#ifdef ATMOSPHERIC_FOG"))
        self.assertRegex(mist, r"#ifdef ATMOSPHERIC_FOG[^#]*FOG_DENSITY[^#]*#endif")
        self.assertRegex(mist, r"#ifdef BORDER_FOG[^#]*farPlane[^#]*#endif")
        self.assertGreater(mist.index("if (dark"), mist.rindex("#endif"))
        self.assertIn("isEyeInWater == 2 ? netherLavaFog", source("program/deferred.fsh"))
        self.assertIn("mist.a * (1.0 - mist.a)", atmosphere)


if __name__ == "__main__":
    unittest.main()
