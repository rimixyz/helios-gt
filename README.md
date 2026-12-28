# Helios GT 1.2.0

A Minecraft Java shader pack for Iris and Sodium. Built around the GeForce GT 710, Helios GT brings warm torchlight, detailed nearby shadows and sky reflections to the water.

[Português (Brasil)](README.pt-BR.md) · [Releases](https://github.com/rimixyz/helios-gt/releases) · [MIT license](LICENSE)

## Getting started

1. With Iris installed, place **`Helios.GT.v1.2.0.zip`** in your instance’s `shaderpacks` folder. Leave the archive intact.
2. In **Options → Video Settings → Shader Packs**, select Helios GT and click **Apply**.
3. Open the shader pack settings to choose a profile. **Medium** is the default for the GT 710.

The pack uses GLSL 3.30. The reference setup runs Minecraft Java 26.4.1 with Iris 1.12.5 and Sodium 0.9.4.

## Quality profiles

Each level builds on the previous one. Switching profiles preserves your exposure, temperature, color, torch warmth and reflection strength settings.

| Profile | Shadows | What changes |
| --- | --- | --- |
| **Low** | No projected shadows | Keeps ambient light, torches, clouds, waves and sky reflections. Scene reflections and bloom are off. |
| **Medium** · default | 512 px · 32 blocks | Adds terrain and player shadows. Recommended for the GT 710. |
| **High** | 512 px · 32 blocks | Adds bloom, sun rays, leaf lighting, wet ground and detailed shading. |
| **Very High** | 512 px · 32 blocks | Adds reflections of objects visible on screen and light patterns on the riverbed. |
| **Ultra** | 1024 px · 96 blocks | Adds shadows for other entities and low plants, wind, refraction and finer filtering. |

## Tuning the picture

| Section | Starting point |
| --- | --- |
| **Color and image** | Start with **Natural GT**, **Neutral** temperature and **112%** exposure. Temperature changes the whole image. Vibrance mainly affects muted colors. |
| **Lighting** | If only torchlight looks too orange, reduce **Torch warmth**. Raise **Cave light** to see underground without brightening daylight. |
| **Shadows** | At the Medium setting of 32 blocks, projected shadows blend into skylight between 14 and 28 blocks. Try a distance of 28 in dense forests before dropping a profile. |
| **Sky and clouds** | Select **Helios** to adjust cloud cover. The sun path changes the direction and length of shadows. |
| **Fog and sun rays** | Keep the horizon fade on at short render distances. Ray strength controls brightness, while sample count controls smoothness. |
| **Water and reflections** | **Reflection strength** affects the surface. **Scene reflections** adds visible blocks and costs more near rivers and lakes. |
| **Terrain and foliage** | Wet ground and leaf lighting require detailed shading. Disable both to use **Fast terrain**. |

## The Nether in 1.2.0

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

## Overworld shadows in 1.2.0

At certain sun angles, dark squares and fine stripes appeared on grass and other flat surfaces in the open. The terrain now uses the same projection as the shadow map at each vertex. The offset that prevents a face from shadowing itself adjusts to the light angle, map resolution and filter.

The fix applies from **Medium** through **Ultra**, including **Shadows → Pixel edges**. Medium keeps the player's shadow, the 512 × 512 map, the 32-block range and one map lookup per shaded point. No settings changes are needed.

## The End in 1.2.0

All five profiles feature a permanent eclipse, a band of violet dust and stars below the horizon. To find the eclipse, face north, turn slightly west and look about 27° up. Water reflects the same sky.

- **Flashes.** A flash used to wash the entire sky in lilac. Light now gathers in the direction reported by Iris. Fog and stone catch a faint glow. If the direction is unavailable, only the indirect glow remains.
- **Visibility.** Light falls on bridges from above. A hint of violet on the sides of islands and the edges of creatures helps their silhouettes stand out in the dark. Crystals keep their own glow.
- **Sky and clouds → Starlight** now controls the End as well. At **0%**, the eclipse and nebula remain visible with the stars hidden. Profile settings are unchanged.

### Performance in the End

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

## Water in 1.1.3

Water follows the local block tint from above. Underwater, the color shifts gradually between murky green swamps and mangroves, turquoise warm oceans and cooler blue water. Rain and thunderstorms soften the light. The pack uses the amount of skylight reaching the camera to estimate depth, so overhangs and flooded caves darken the water too.

- **Clarity** controls how far you can see both above and below the surface. Night vision extends that range.
- **Waves** animates the surface and the sunlight on the bottom when you dive. **Caustics** controls the extra projection seen from above.
- Looking up reveals a brighter window toward the surface. Low and Medium reuse the existing terrain and water passes for this effect. The light patterns can look softer on large faces.

## Lighting in 1.1.3

Torches and lanterns now have an amber core and cast warmer light. The default **Torch warmth** setting approximates a 2,000 K flame. To soften it without changing daylight, try **75%** under **Lighting**.

- **Lamp colors** distinguishes soul fire, copper, redstone, sea lanterns, glowstone, amethyst and froglights. When both hands carry light sources, the brighter one sets the handheld color.
- **Nearby color** tints light already reaching nearby Overworld terrain and water. It uses the existing shadow pass and a 16 KiB grid on Iris with custom images. Close lights can share a tint, including across a thin wall. With shadows or custom images unavailable, placed lights keep their own colors and surrounding block light uses the warm palette.
- **Low and Medium** calculate local lighting at terrain and water vertices, then interpolate it across the surface. This saves work with a light in hand. The falloff can look softer on large faces. Shadows, render resolution and profile settings are unchanged.

## Performance in 1.1.2

- **Low and Medium** start the cloud texture reads before shading the sun or moon. Ordinary blocks in daylight skip the night tint, emission and handheld lighting work when none of it contributes.
- **Fog and water** take a shorter path in clear air. Nearby water skips fog calculations only where both atmospheric and border fog have zero weight. Underwater views and status effects retain their own paths.
- The five presets keep their existing settings, including shadow distance, cloud detail and the rain and thunderstorm lighting introduced in 1.1.1.

## What’s new in 1.1.1

- **True overcast and rainy skies.** Rain and cloudy weather now form a dense storm-cloud deck with darker heavy undersides and silver-slate breaks, hiding the sun and moon discs behind full cloud cover.
- **Dedicated thunderstorm mood.** Uses Iris `thunderStrength` to deepen cloud bases, diffuse ambient light and storm mist during thunderstorms.
- **Diffused lighting, rain mist and stormy water.** Harsh sunlit shadows soften into cool overcast lighting, rain haze rolls in closer outdoors without thickening cave fog, sky-exposed surfaces darken when wet even on Medium, rain streaks catch torchlight more clearly, and water becomes choppier and darker with overcast cloud reflections.
- **Clear weather preserved, rain even faster.** In synthetic GT 710 checks, rain and thunderstorm scenes ran ~2–3% faster than 1.1.0 by skipping solar disc and halo shading under solid overcast skies.

## From 1.0 to 1.1.0

**Medium** is the new GT 710 default. It keeps native resolution, terrain and player shadows, waves and sky reflections. To bring back the effects from **GT 710 Optimized**, select **Very High** and set shadow distance to **48 blocks**. This enables bloom, sun shafts, wet surfaces, detailed leaf lighting, screen-space reflections and water caustics.

### GPU time on the GeForce GT 710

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

### In the world

- **Shadows.** The local player casts sun and moon shadows independently of other entities. Medium keeps a 512 × 512 map with extra detail nearby. Projected shadows gradually blend into skylight shading between 14 and 28 blocks to reduce visible transitions while walking.
- **Forests and terrain.** Vertex lighting, overlapping texture and shadow reads, and simpler canopy fog reduce work on dense foliage. Grass darkens at the roots. Leaves keep their texture cutouts and shadows retain native-resolution filtering.
- **Color and torches.** Natural GT preserves detail in bright surfaces and dark clothing. In 1.1.0, flames had a pale core and amber falloff. A mask keeps torch handles and lantern frames dark. Daylight reduces outdoor torch intensity. Iris computes the flicker once per frame.
- **Caves.** The sky through a cave opening follows the time of day. Ambient light is more neutral, held items receive fill light and sun shafts fade near walls. Version 1.1.0 calculated handheld lighting per pixel.
- **Sky and water.** Fast Sky skips stars in daylight and sunlight at night. Water reflects broad cloud shapes and reads riverbed depth while computing waves and shadows.
- **Effects and controls.** Bloom and sun shafts share a pass at one quarter of each screen dimension. The menu grows from 3 to 5 profiles and from 44 to 48 options with English and Brazilian Portuguese tooltips, including color temperature and reflection strength.

## Technical notes

- Helios GT takes its name from the Greek sun god, the lightness of helium and the graphics card used during development.
- A radial projection concentrates shadow detail near the camera. Opaque terrain and cutout foliage have separate rendering paths.
- The sky features twinkling stars, moving clouds and a gradient at the horizon. The Nether and End have dedicated programs.
- Waves reduce fine detail at a distance. Scene reflections and refraction read a copy of the scene at half width and height. Bloom and sun rays use one quarter of each dimension.
- To check the menu from a source checkout, run `python -B tests/test_settings.py` with Python 3.9 or newer.

## License

Created by **rimixyz** and distributed under the [MIT license](LICENSE).
