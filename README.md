# Helios GT 1.2.0

![Helios GT at sunset over a mountain lake](docs/assets/helios-gt.jpg)

<p align="center">
  A <b>Minecraft Java</b> shader pack built on a <b>GeForce GT 710</b>.<br>
  Shadows at your feet, warm torchlight underground, and the sky reflected in every lake.
</p>

<p align="center">
  <a href="https://github.com/rimixyz/helios-gt/releases/download/v1.2.0/Helios.GT.v1.2.0.zip"><img src="docs/assets/download-en.svg" width="290" alt="Download Helios GT 1.2.0 ZIP"></a>
  <a href="https://github.com/sponsors/rimixyz"><img src="docs/assets/sponsor-en.svg" width="191" alt="Sponsor rimixyz on GitHub Sponsors"></a>
</p>

<p align="center">
  <a href="README.pt-BR.md">Português</a> · <a href="#installation">Install</a> · <a href="#quality-profiles">Profiles</a> · <a href="#gt-710-performance">Performance</a> · <a href="#changelog">Changelog</a>
</p>

## Installation

1. Launch **Minecraft Java** with [Iris](https://modrinth.com/mod/iris) and [Sodium](https://modrinth.com/mod/sodium).
2. Download [`Helios.GT.v1.2.0.zip`](https://github.com/rimixyz/helios-gt/releases/download/v1.2.0/Helios.GT.v1.2.0.zip) and put it in that instance’s `shaderpacks` folder. **Keep it zipped.**
3. Go to **Options → Video Settings → Shader Packs**, select **Helios GT** and click **Apply**.

**Reference setup** · Minecraft Java 26.4.1 · Iris 1.12.5 · Sodium 0.9.4 · GLSL 3.30

## Quality profiles

**Start with Medium.** It’s the default for the GT 710 and keeps native resolution, terrain and player shadows, and sky reflections. To compare profiles, stand on a riverbank and switch between them in the shader pack settings.

| Profile | Shadows | What each level adds |
| :--- | :--- | :--- |
| Low | No cast shadows | Keeps torchlight, clouds, waves and sky reflections. |
| **Medium** | **512 × 512 · 32 blocks** | Terrain and players cast shadows in sunlight and moonlight. |
| High | 512 × 512 · 32 blocks | Light filters through leaves. Sun rays, bloom and a wet sheen on the ground appear. |
| Very High | 512 × 512 · 32 blocks | Water reflects blocks visible on screen. From the bank, you can see light ripple across the riverbed. |
| Ultra | 1024 × 1024 · 96 blocks | Extends shadows to other entities and small plants. Adds wind, refraction and smoother filtering. |

Switching profiles preserves your exposure, temperature, color, torch warmth and reflection strength settings.

## Three dimensions

![Pixel art of a riverside cabin, lava falls in the Nether and the eclipse in the End](docs/assets/dimensions.jpg)

<sub>Concept art of the three dimensions. In-game visuals vary by profile and scene.</sub>

- **Overworld** · Dive into a swamp, then a warm ocean. Murky green gives way to turquoise. Swim under a ledge and the water darkens as the rock cuts off the skylight.
- **Nether** · Cross from a Crimson Forest into a Warped Forest. The fog shifts gradually from deep red to teal. Down by the lava, ash drifts across the surface.
- **End** · To find the eclipse, face north, turn slightly west and look up about **27°**. Even with Starlight at zero, the eclipse and nebula remain visible.

## GT 710 performance

In the second run, **1.2.0** used less median GPU time than **1.1.2** in **29 of 30 scenes**. The largest percentage drop came at the lava lake, from **2.83 to 1.63 ms**. On flat ground in sunlight, median GPU time rose by about **0.03 ms**.

![Change in median GPU time. Overworld −21.4% to +1.4%, Nether −42.3% to −33.5%, End −40.2% to −5.9%.](docs/assets/gt710-en.svg)

Each bar represents one scene in the order listed below. **Farther below zero means less GPU time.** This synthetic OpenGL test isolates shader cost. It cannot predict your Minecraft FPS.

**Medium** · 1360 × 697 · 151 samples per scene and version · [Download both runs as CSV](https://github.com/rimixyz/helios-gt/releases/download/v1.2.0/helios-gt-v1.2.0-gt710-benchmarks.csv)

<details>
<summary><b>View all 30 scenes, medians, P95, P99 and test method</b></summary>

### Consolidated comparison across all three dimensions (GeForce GT 710)

GPU time in milliseconds on **Medium**, 1360 × 697, NVIDIA driver 456.71, moving camera, five warm-up frames and interleaved runs comparing **1.1.2 public** (`a80b0c82cf14`) and **1.2.0** (`ffffdfc30cb5`). The table shows Round 2 with **151 samples** per version and scene in reversed order (lower is better).

| Dimension & scene | 1.1.2 median | 1.2.0 median | Change | 1.1.2 P95 | 1.2.0 P95 | 1.1.2 P99 | 1.2.0 P99 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Overworld** · Day | 2.77 | 2.75 | −0.6% | 2.92 | 2.93 | 3.05 | 3.04 |
| **Overworld** · Night | 3.13 | 2.88 | −8.0% | 3.53 | 3.20 | 3.62 | 3.33 |
| **Overworld** · Flat ground in sun | 2.40 | 2.43 | +1.4% | 2.96 | 2.86 | 3.19 | 3.32 |
| **Overworld** · Player shadow at feet | 2.15 | 2.15 | −0.2% | 2.52 | 2.33 | 2.71 | 2.55 |
| **Overworld** · Dense forest | 4.11 | 4.04 | −1.8% | 4.45 | 4.36 | 4.51 | 4.49 |
| **Overworld** · Canopy in rain | 5.71 | 5.19 | −9.1% | 6.04 | 5.55 | 6.14 | 5.62 |
| **Overworld** · Thunderstorm | 3.75 | 3.72 | −0.9% | 4.05 | 4.00 | 4.18 | 4.08 |
| **Overworld** · Held torch at night | 3.59 | 2.96 | −17.4% | 3.93 | 3.31 | 3.97 | 3.34 |
| **Overworld** · River | 5.45 | 5.24 | −3.7% | 6.14 | 5.91 | 6.33 | 6.25 |
| **Overworld** · Swamp surface | 7.36 | 6.97 | −5.2% | 8.15 | 7.88 | 8.46 | 8.06 |
| **Overworld** · Underwater (day) | 5.60 | 4.50 | −19.7% | 6.23 | 4.95 | 6.35 | 5.03 |
| **Overworld** · Underwater (night) | 5.73 | 4.51 | −21.4% | 6.23 | 4.91 | 6.37 | 5.06 |
| **Overworld** · Underwater (swamp) | 5.61 | 4.49 | −19.9% | 6.25 | 4.96 | 6.34 | 5.06 |
| **Overworld** · Underwater (storm) | 6.27 | 5.08 | −19.0% | 7.20 | 5.64 | 7.49 | 6.18 |
| **Nether** · Nether Wastes | 5.19 | 3.18 | −38.8% | 5.41 | 3.43 | 5.60 | 3.64 |
| **Nether** · Crimson Forest | 6.29 | 3.75 | −40.3% | 6.82 | 4.06 | 7.23 | 4.38 |
| **Nether** · Warped Forest | 6.26 | 3.73 | −40.5% | 7.31 | 4.12 | 7.49 | 4.70 |
| **Nether** · Soul Sand Valley | 5.21 | 3.19 | −38.6% | 5.47 | 3.46 | 5.53 | 3.53 |
| **Nether** · Basalt Deltas | 5.09 | 3.10 | −39.0% | 5.80 | 3.42 | 5.92 | 4.15 |
| **Nether** · Lava lake | 2.83 | 1.63 | −42.3% | 3.09 | 1.82 | 3.62 | 1.88 |
| **Nether** · Lava fall | 3.00 | 1.76 | −41.3% | 3.32 | 1.99 | 3.38 | 2.06 |
| **Nether** · Nether creatures | 3.87 | 2.57 | −33.5% | 4.88 | 2.93 | 5.14 | 4.37 |
| **End** · Arena | 4.14 | 3.43 | −17.1% | 4.82 | 4.13 | 5.22 | 4.46 |
| **End** · Arena during a flash | 4.11 | 3.47 | −15.7% | 5.07 | 4.28 | 5.24 | 4.73 |
| **End** · Outer islands | 3.50 | 2.98 | −14.9% | 3.78 | 3.41 | 3.92 | 3.96 |
| **End** · Bridge | 3.51 | 2.90 | −17.3% | 3.78 | 3.17 | 4.66 | 4.11 |
| **End** · Horizon | 2.71 | 2.24 | −17.3% | 3.13 | 3.05 | 3.70 | 3.28 |
| **End** · Void | 2.65 | 1.58 | −40.2% | 2.85 | 1.66 | 3.53 | 1.73 |
| **End** · Water reflection | 6.57 | 5.74 | −12.7% | 6.89 | 5.98 | 7.37 | 6.17 |
| **End** · Nearby entities | 3.21 | 3.02 | −5.9% | 3.44 | 3.23 | 4.14 | 4.08 |

Round 1 (101 samples, forward order) followed the same range: **−34.0% to −40.9%** in the Nether, **−4.9% to −40.3%** in the End and **−22.7% to +1.1%** in the Overworld. In **Flat ground in sun**, median GPU time rose by about 0.03 ms (+1.1% in Round 1 and +1.4% in Round 2; P95 dropped in Round 2 while P99 rose in both) with the flat-terrain self-shadowing fix. In **Outer islands**, P99 ticked up by 0.03 ms (+0.8%) in Round 2 after falling 17.5% in Round 1.

**Caveats.** These numbers come from synthetic OpenGL scenes and isolate shader GPU time; they do not predict in-game Minecraft FPS. A spot F3 reading in the Nether (Minecraft Java 26.4.1, Fabric, Iris 1.12.5, Sodium 0.9.4, ImmediatelyFast 1.18.0, GeForce GT 710, default **Medium** with no user overrides, 1360 × 697, 8-chunk view distance) showed **62 FPS**. An isolated F3 snapshot is only a point-in-time reference and does not replace controlled in-game frame-pacing measurements.

</details>

## Quick adjustments

| If you want to… | Try this |
| :--- | :--- |
| Smooth out dense forests | On Medium, lower **Shadows → Distance** from 32 to **28 blocks** before switching to Low. |
| Brighten caves alone | Raise **Lighting → Cave light**. Exposure would brighten daylight too. |
| Soften orange torchlight | Try **75%** under **Lighting → Torch warmth**. |
| See farther underwater | Raise **Water and reflections → Clarity**. For surface reflections, adjust **Reflection strength** instead. |

<details>
<summary><b>Guide to all seven Iris settings panels</b></summary>

| Section | Starting point |
| --- | --- |
| **Color and image** | Start with **Natural GT**, **Neutral** temperature and **112%** exposure. Temperature changes the whole image. Vibrance mainly affects muted colors. |
| **Lighting** | If only torchlight looks too orange, reduce **Torch warmth**. Raise **Cave light** to see underground without brightening daylight. |
| **Shadows** | At the Medium setting of 32 blocks, projected shadows blend into skylight between 14 and 28 blocks. Try a distance of 28 in dense forests before dropping a profile. |
| **Sky and clouds** | Select **Helios** to adjust cloud cover. The sun path changes the direction and length of shadows. |
| **Fog and sun rays** | Keep the horizon fade on at short render distances. Ray strength controls brightness, while sample count controls smoothness. |
| **Water and reflections** | **Reflection strength** affects the surface. **Scene reflections** adds visible blocks and costs more near rivers and lakes. |
| **Terrain and foliage** | Wet ground and leaf lighting require detailed shading. Disable both to use **Fast terrain**. |

</details>

## Changelog

**1.2.0** · Fog now follows all five Nether biomes, a permanent eclipse hangs over the End, and shadows on flat terrain no longer show stripes. This release also includes biome-specific water and colored lighting from the local 1.1.3 build.

<details>
<summary><b>1.2.0 · Nether, shadows and the End</b></summary>

### 1.2.0 summary vs 1.1.2

Version 1.2.0 is the first public release after 1.1.2 and brings together five milestones: the Nether overhaul, the Overworld flat-terrain shadow fix, the new End sky and lighting, plus the biome-adaptive water and colored lighting work started in local 1.1.3. All five profiles retain their resolution, shadow distance and compatibility settings.

### The Nether in 1.2.0

The five biomes have distinct colors. Fog shifts gradually between the amber of the wastes, the deep red of the Crimson Forest, the teal of the Warped Forest, the blue of the Soul Sand Valley and the violet gray of the deltas. Light is strongest at the horizon and fades toward the ceiling.

- **Lava and fire.** The animated texture reveals hotter streaks between darker patches. Minecraft’s block light controls the warm bounce beneath overhangs. This approximation also responds to other light sources.
- **Fog and sun rays → Distance fog** includes drifting ash near lava level. Adjust **Fog density** to control visibility. **Horizon fade** remains independent. Lava immersion and darkness effects retain their own visibility limits.
- **Performance.** Drawing the background before terrain saves a full-screen copy. Terrain and creatures compute fog and ambient light at vertices. Medium interpolates local light. High and above still calculate local light per pixel. All presets retain their resolution and range.

Median GPU time in ms in synthetic OpenGL scenes on a GeForce GT 710, **Medium**, 1360 × 697. Each scene used 101 samples per version after warm-up, the same moving camera and interleaved runs. Lower is better.

| Scene | 1.1.2 public | 1.2.0 before the Nether update | 1.2.0 current |
| --- | ---: | ---: | ---: |
| Nether Wastes | 5.20 | 4.91 | 3.17 |
| Crimson Forest | 6.27 | 5.86 | 3.73 |
| Warped Forest | 6.19 | 5.78 | 3.74 |
| Soul Sand Valley | 5.23 | 4.91 | 3.19 |
| Basalt Deltas | 5.05 | 4.81 | 3.10 |
| Lava lake | 2.80 | 3.06 | 1.63 |

Median GPU time, P95 and P99 fell in all 12 simulated scenes against both references in this run. Minecraft FPS and frame pacing still need in-game measurements.

### Overworld shadows in 1.2.0

At certain sun angles, dark squares and fine stripes appeared on grass and other flat surfaces in the open. The terrain now uses the same projection as the shadow map at each vertex. The offset that prevents a face from shadowing itself adjusts to the light angle, map resolution and filter.

The fix applies from **Medium** through **Ultra**, including **Shadows → Pixel edges**. Medium keeps the player's shadow, the 512 × 512 map, the 32-block range and one map lookup per shaded point. No settings changes are needed.

### The End in 1.2.0

All five profiles feature a permanent eclipse, a band of violet dust and stars below the horizon. To find the eclipse, face north, turn slightly west and look about 27° up. Water reflects the same sky.

- **Flashes.** A flash used to wash the entire sky in lilac. Light now gathers in the direction reported by Iris. Fog and stone catch a faint glow. If the direction is unavailable, only the indirect glow remains.
- **Visibility.** Light falls on bridges from above. A hint of violet on the sides of islands and the edges of creatures helps their silhouettes stand out in the dark. Crystals keep their own glow.
- **Sky and clouds → Starlight** now controls the End as well. At **0%**, the eclipse and nebula remain visible with the stars hidden. Profile settings are unchanged.

#### Performance in the End

The nebula uses three samples of the existing Iris noise texture only within its band. Terrain and creatures receive sky lighting at the vertices. Resolution, view distance and render passes are unchanged.

Median GPU time in milliseconds on a GeForce GT 710 at **Medium**, 1360 × 697. The synthetic OpenGL test used the same moving camera, interleaved runs and 101 samples per version and scene after warm-up. Lower is better.

| Scene | 1.1.2 public | 1.1.3 local | 1.2.0 |
| --- | ---: | ---: | ---: |
| Arena | 4.16 | 4.08 | 3.43 |
| Arena during a flash | 4.10 | 4.05 | 3.47 |
| Outer islands | 3.52 | 3.50 | 3.00 |
| Bridge | 3.52 | 3.49 | 2.92 |
| Horizon | 2.71 | 2.71 | 2.24 |
| Void | 2.66 | 2.66 | 1.59 |
| Water reflection | 6.62 | 6.48 | 5.79 |
| Nearby entities | 3.24 | 3.21 | 3.05 |
| Emissive entities | 2.95 | 2.94 | 2.76 |

Median GPU time fell in all 21 scenes against both references. Slow frames varied between runs. In the first run the P95 for close and emissive entities rose by 0.36 and 0.27 ms versus 1.1.3. Both were lower in a 301-sample repeat, while the wall view showed a 0.40 ms increase in P95. Minecraft FPS and frame pacing still need in-game measurements.

The 1.2.0 build also includes the water and lighting changes developed in 1.1.3.

</details>

<details>
<summary><b>1.1.3 · Water and lighting (shipped in 1.2.0)</b></summary>

### Water in 1.1.3

Water follows the local block tint from above. Underwater, the color shifts gradually between murky green swamps and mangroves, turquoise warm oceans and cooler blue water. Rain and thunderstorms soften the light. The pack uses the amount of skylight reaching the camera to estimate depth, so overhangs and flooded caves darken the water too.

- **Clarity** controls how far you can see both above and below the surface. Night vision extends that range.
- **Waves** animates the surface and the sunlight on the bottom when you dive. **Caustics** controls the extra projection seen from above.
- Looking up reveals a brighter window toward the surface. Low and Medium reuse the existing terrain and water passes for this effect. The light patterns can look softer on large faces.

### Lighting in 1.1.3

Torches and lanterns now have an amber core and cast warmer light. The default **Torch warmth** setting approximates a 2,000 K flame. To soften it without changing daylight, try **75%** under **Lighting**.

- **Lamp colors** distinguishes soul fire, copper, redstone, sea lanterns, glowstone, amethyst and froglights. When both hands carry light sources, the brighter one sets the handheld color.
- **Nearby color** tints light already reaching nearby Overworld terrain and water. It uses the existing shadow pass and a 16 KiB grid on Iris with custom images. Close lights can share a tint, including across a thin wall. With shadows or custom images unavailable, placed lights keep their own colors and surrounding block light uses the warm palette.
- **Low and Medium** calculate local lighting at terrain and water vertices, then interpolate it across the surface. This saves work with a light in hand. The falloff can look softer on large faces. Shadows, render resolution and profile settings are unchanged.

</details>

<details>
<summary><b>1.1.2 and 1.1.1 · Optimizations and storms</b></summary>

### Performance in 1.1.2

- **Low and Medium** start the cloud texture reads before shading the sun or moon. Ordinary blocks in daylight skip the night tint, emission and handheld lighting work when none of it contributes.
- **Fog and water** take a shorter path in clear air. Nearby water skips fog calculations only where both atmospheric and border fog have zero weight. Underwater views and status effects retain their own paths.
- The five presets keep their existing settings, including shadow distance, cloud detail and the rain and thunderstorm lighting introduced in 1.1.1.

### What’s new in 1.1.1

- **True overcast and rainy skies.** Rain and cloudy weather now form a dense storm-cloud deck with darker heavy undersides and silver-slate breaks, hiding the sun and moon discs behind full cloud cover.
- **Dedicated thunderstorm mood.** Uses Iris `thunderStrength` to deepen cloud bases, diffuse ambient light and storm mist during thunderstorms.
- **Diffused lighting, rain mist and stormy water.** Harsh sunlit shadows soften into cool overcast lighting, rain haze rolls in closer outdoors without thickening cave fog, sky-exposed surfaces darken when wet even on Medium, rain streaks catch torchlight more clearly, and water becomes choppier and darker with overcast cloud reflections.
- **Clear weather preserved, rain even faster.** In synthetic GT 710 checks, rain and thunderstorm scenes ran ~2–3% faster than 1.1.0 by skipping solar disc and halo shading under solid overcast skies.

</details>

<details>
<summary><b>1.0 → 1.1.0 · Profile migration and benchmarks</b></summary>

### From 1.0 to 1.1.0

**Medium** is the new GT 710 default. It keeps native resolution, terrain and player shadows, waves and sky reflections. To bring back the effects from **GT 710 Optimized**, select **Very High** and set shadow distance to **48 blocks**. This enables bloom, sun shafts, wet surfaces, detailed leaf lighting, screen-space reflections and water caustics.

#### GPU time on the GeForce GT 710

Median milliseconds per frame. Lower is better. Both reductions are relative to the 1.0 default.

| Scene | 1.0 default | Medium | Reduction | Very High at 48 blocks | Reduction |
| --- | ---: | ---: | ---: | ---: | ---: |
| Dense forest | 12.562 | 6.456 | 48.6% | 12.476 | 0.7% |
| Trees and grass | 12.397 | 6.082 | 50.9% | 11.817 | 4.7% |
| Plains | 8.877 | 3.918 | 55.9% | 8.091 | 8.9% |
| Grove | 9.107 | 2.721 | 70.1% | 6.851 | 24.8% |
| River | 14.370 | 4.335 | 69.8% | 10.861 | 24.4% |
| Night | 7.163 | 3.076 | 57.1% | 6.593 | 8.0% |
| Cave | 4.981 | 2.423 | 51.4% | 4.275 | 14.2% |
| Held torch | 5.240 | 2.678 | 48.9% | 4.474 | 14.6% |

The test recorded 101 samples per scene and configuration after warm-up, in randomized order, at about 0.95 megapixels per frame. It ran the actual shader programs on synthetic OpenGL geometry. It excludes Minecraft frame pacing, chunk generation and mod overhead. These percentages measure GPU time saved and cannot predict in-game FPS.

Medium shortens the shadow range from 48 to 32 blocks and reserves several costly effects for higher profiles. This accounts for much of the gain. The last column approximates the old feature set and range with the new colors and fixes. The 0.7% difference in dense forest at that setting is too small to claim a consistent advantage.

#### In the world

- **Shadows.** The local player casts sun and moon shadows independently of other entities. Medium keeps a 512 × 512 map with extra detail nearby. Projected shadows gradually blend into skylight shading between 14 and 28 blocks to reduce visible transitions while walking.
- **Forests and terrain.** Vertex lighting, overlapping texture and shadow reads, and simpler canopy fog reduce work on dense foliage. Grass darkens at the roots. Leaves keep their texture cutouts and shadows retain native-resolution filtering.
- **Color and torches.** Natural GT preserves detail in bright surfaces and dark clothing. In 1.1.0, flames had a pale core and amber falloff. A mask keeps torch handles and lantern frames dark. Daylight reduces outdoor torch intensity. Iris computes the flicker once per frame.
- **Caves.** The sky through a cave opening follows the time of day. Ambient light is more neutral, held items receive fill light and sun shafts fade near walls. Version 1.1.0 calculated handheld lighting per pixel.
- **Sky and water.** Fast Sky skips stars in daylight and sunlight at night. Water reflects broad cloud shapes and reads riverbed depth while computing waves and shadows.
- **Effects and controls.** Bloom and sun shafts share a pass at one quarter of each screen dimension. The menu grows from 3 to 5 profiles and from 44 to 48 options with English and Brazilian Portuguese tooltips, including color temperature and reflection strength.

</details>

<details>
<summary><b>Technical notes and local tests</b></summary>

- Helios GT takes its name from the Greek sun god, the lightness of helium and the graphics card used during development.
- A radial projection concentrates shadow detail near the camera. Opaque terrain and cutout foliage have separate rendering paths.
- The sky features twinkling stars, moving clouds and a gradient at the horizon. The Nether and End have dedicated programs.
- Waves reduce fine detail at a distance. Scene reflections and refraction read a copy of the scene at half width and height. Bloom and sun rays use one quarter of each dimension.
- To check the menu from a source checkout, run `python -B tests/test_settings.py` with Python 3.9 or newer.

To run the full test suite from the repository root, use `python -B -m unittest discover -s tests`.

</details>

## Found a problem?

[Open an issue](https://github.com/rimixyz/helios-gt/issues/new) with your Helios GT, Minecraft, Iris and Sodium versions, GPU, profile and steps to reproduce the scene. If you include a screenshot, hide chat, coordinates and server details.

---

Created by **[rimixyz](https://github.com/rimixyz)** · [MIT license](LICENSE) · [All releases](https://github.com/rimixyz/helios-gt/releases) · [Back to top](#helios-gt-120)
