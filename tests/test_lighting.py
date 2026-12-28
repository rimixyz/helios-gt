"""Check material IDs shared by Iris block, item and light-grid lookups."""

from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1] / "shaders"


def materials(kind):
    table = {}
    for line in (ROOT / (kind + ".properties")).read_text(encoding="utf-8").splitlines():
        if not line.startswith(kind + "."):
            continue
        key, values = line.split("=", 1)
        for value in values.split():
            if value in table:
                raise ValueError(f"Duplicate {kind} mapping for {value}")
            table[value] = int(key.split(".")[1])
    return table


class LightTest(unittest.TestCase):
    def test_items_match_placed_colors(self):
        blocks, items = materials("block"), materials("item")
        for item, color in items.items():
            placed = item if item in blocks else item + ":lit=true"
            self.assertEqual(color, blocks[placed], item)
        torch = ["torch", "soul_torch", "copper_torch", "redstone_torch"]
        self.assertEqual(len({items["minecraft:" + name] for name in torch}), 4)
        for name in torch:
            wall = "minecraft:" + name.replace("torch", "wall_torch")
            if name == "redstone_torch":
                wall += ":lit=true"
            self.assertEqual(blocks[wall], items["minecraft:" + name])

    def test_unlit_blocks_do_not_emit(self):
        blocks = materials("block")
        for name in ("furnace", "blast_furnace", "smoker", "campfire", "soul_campfire",
                     "redstone_torch", "redstone_lamp", "copper_bulb", "candle"):
            key = "minecraft:" + name
            self.assertIn(key + ":lit=true", blocks)
            self.assertNotIn(key, blocks)
            self.assertNotIn(key + ":lit=false", blocks)
        self.assertNotEqual(blocks["minecraft:redstone_torch:lit=true"],
                            blocks["minecraft:redstone_ore:lit=true"])

    def test_grid_codes_have_space_for_empty_cells(self):
        palette = (ROOT / "lib/lamps.glsl").read_text(encoding="utf-8")
        colors = {int(x) for x in re.findall(r"if \(id == (\d+)\)", palette)}
        # The low four bits are the source code. Zero is reserved for empty cells.
        self.assertTrue(colors)
        self.assertTrue(colors.issubset(set(materials("block").values())))
        for color in colors:
            self.assertTrue(0 < color - 10009 < 16)
        self.assertTrue({10012, 10013, 10021}.isdisjoint(colors))

    def test_grid_stays_in_bounds(self):
        # Each source writes one 2x2x2 neighborhood. Each coordinate has six bits.
        for block in range(4, 60):
            center = block + 0.5
            for node in (block // 4, block // 4 + 1):
                self.assertIn(node, range(16))
                max_squared_distance = 3 * (center - 4 * node) ** 2
                self.assertGreater(192 - int(4 * max_squared_distance), 0)


if __name__ == "__main__":
    unittest.main()
