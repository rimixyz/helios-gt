# Helios GT 1.7

A Minecraft Java shader pack for Iris and Sodium. Built around the GeForce GT 710, Helios GT brings warm torchlight, detailed nearby shadows and sky reflections to the water.

[Português (Brasil)](README.pt-BR.md) · [Releases](https://github.com/rimixyz/helios-gt/releases) · [MIT license](LICENSE)

## Getting started

1. With Iris installed, place **`Helios GT v1.7.zip`** in your instance’s `shaderpacks` folder. Leave the archive intact.
2. In **Options → Video Settings → Shader Packs**, select Helios GT and click **Apply**.
3. Open the shader pack settings to choose a profile. **Medium** is the default and keeps the effects of the former **GT 710 Smooth** profile.

The pack uses GLSL 3.30. The reference setup runs Minecraft Java 26.4.1 with Iris 1.12.5 and Sodium 0.9.4.

## Quality profiles

Each level builds on the previous one. Switching profiles preserves your exposure, temperature, color, torch warmth and reflection strength settings.

| Profile | Shadows | What changes |
| --- | --- | --- |
| **Low** | No projected shadows | Keeps ambient light, torches, clouds, waves and sky reflections. Scene reflections and bloom are off. |
| **Medium** · default | 512 px · 32 blocks | Adds terrain and player shadows. Recommended for the GT 710. |
| **High** | 512 px · 32 blocks | Adds bloom, sun rays, leaf lighting, wet ground and detailed shading. Previously Turbo. |
| **Very High** | 512 px · 32 blocks | Adds reflections of objects visible on screen and light patterns on the riverbed. Previously Optimized. |
| **Ultra** | 1024 px · 96 blocks | Adds shadows for other entities and low plants, wind, refraction and finer filtering. Previously Cinema. |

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

## Changes in 1.7

Medium now overlaps leaf texture reads with shadow lookups. On Low and Medium, only the parts of each leaf that pass the alpha test receive night tint, handheld lighting and fog. Canopies crossing the 16-block fog boundary also use a simpler fog calculation.

All five presets, shadow distances and leaf transparency thresholds are unchanged. On a GT 710, Medium matched 1.6 pixel for pixel in 80 synthetic RGBA8 test frames, including dense forests, distant trees, rain and night scenes.

## Changes in 1.6

Medium keeps native resolution, player shadows and the same color, lighting and water settings as 1.5. All five profiles retain their effects.

- The sky skips solar disc calculations outside the disc. Once sunlight drops to zero at night, the shader evaluates the stars, moon and clouds directly.
- Terrain texture and shadow reads can overlap. Water starts the depth read before computing waves and shadows.

On a GT 710, all 48 Medium test frames matched 1.5 pixel for pixel in the RGBA8 output. The comparison used synthetic scenes including twilight, rain and underwater views.

## Changes in 1.5

Five profiles now follow a consistent quality scale. All 48 settings have tooltips in English and Brazilian Portuguese. The new temperature and reflection controls preserve the previous look at their defaults.

The renderer reuses clear-weather sky colors, skips the solar halo on rays facing away from the sun and moves some water, fog and shadow calculations to vertices. Medium keeps the native scene resolution and shadow filter from 1.4.

To compare frame pacing, walk the same route twice at the same time of day and render distance. Let chunks load before checking frame times and FPS.

## Technical notes

- Helios GT takes its name from the Greek sun god, the lightness of helium and the graphics card used during development.
- A radial projection concentrates shadow detail near the camera. Opaque terrain and cutout foliage have separate rendering paths.
- The sky features twinkling stars, moving clouds and a gradient at the horizon. The Nether and End have dedicated programs.
- Waves reduce fine detail at a distance. Scene reflections and refraction read a copy of the scene at half width and height. Bloom and sun rays use one quarter of each dimension.
- To check the menu from a source checkout, run `python -B tests/test_settings.py` with Python 3.9 or newer.

<details>
<summary>Earlier releases and historical measurements</summary>

### Changes in v1.4

- **GT 710 Smooth** keeps full projected shadows through 14 blocks. Between 14 and 28 blocks, they gradually blend into shading from Minecraft's skylight. Roofs and foliage can still cast shade at a distance. The exact outline of a long shadow fades out.
- The 32-block projection keeps the 512 × 512 map, close-up detail, native-resolution filtering and the player's shadow. If dense forests slow down, try **28** under **Shadows → Shadow Distance**.
- The shader interpolates fog across leaves and grass, keeps per-pixel fog on solid ground and skips unused night calculations in the daytime sky. Iris computes the torch flicker once per frame. The color settings and water effects stay the same.

### Changes in v1.3

- **Natural GT** is the default tone curve. It keeps bright surfaces from washing out and lifts detail in dark clothing. The camera menu still includes both AgX variants and ACES.
- Torchlight has a pale core and warm falloff. Daylight reduces its contribution outdoors. A brightness mask keeps dark torch handles and lantern frames from glowing.
- **GT 710 Smooth** projects the shadow coordinates at terrain vertices and filters the shadow map at native resolution. Block lights use vertex lighting while both hands are unlit. A held light still uses per-pixel distance and facing.
- Water reflects the main cloud shapes at grazing angles. Fine cloud detail stays in the sky. In v1.3 the default used a 512 × 512 shadow map with a 24 m range and included the local player. Enable other entity shadows separately to include nearby players and mobs.

### Changes in v1.2

The **GT 710 Smooth** default softens daylight, deepens the blue sky and reduces yellow tones in foliage. Plant roots darken gradually. Terrain and player shadows remain enabled.

Terrain vertices carry diffuse lighting. Shadow tests, handheld lights and emissive ores still run at native resolution. The sky draws before geometry. Disable **Fast Sky** and **Fast Terrain Lighting** to use the previous rendering paths.

Choose **GT 710 Optimized (Reflections)** to restore reflections of trees and buildings in water.

### Changes in v1.1

- Sky visible through cave entrances follows the time of day. Local skylight still affects underground fog and water.
- GT 710 profiles include the player's sun and moon shadow. The other entity shadows option controls mobs and other players.
- Bloom filtering and sun shafts run at one quarter of the screen width and height. The main image stays at native resolution.
- Caves have a more neutral ambient light. Held items have a minimum fill light, and sun shafts fade near foreground walls.

### In-game observations from v1.0

Historical results on a GeForce GT 710 with 1 GB DDR3, near 720p and an eight-chunk render distance. These figures came from the `GT710_OTIMIZADO` profile in Minecraft Java 26.4.1 singleplayer with Fabric, Sodium 0.9.4 and Iris 1.12.5. Equivalent in-game measurements for 1.7 are still pending.

| Scene | Recorded FPS in v1.0 |
| --- | ---: |
| Torchlit cave | 60 |
| Mountains at night | 40–44 |
| Rivers and canyons | 34–36 |
| Dense jungle facing the sun | 33–35 |

</details>

## License

Created by **rimixyz** and distributed under the [MIT license](LICENSE).
