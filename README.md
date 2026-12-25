# ☀️ Helios GT

> **Realistic, cinematic Minecraft visuals engineered from scratch to fly on entry-level GPUs — built and benchmarked on a 1 GB GeForce GT 710.**

[![Minecraft](https://img.shields.io/badge/Minecraft-1.21.4%20--%2026.4.1+-2ea44f?style=flat-square)](https://github.com/rimixyz/helios-gt/releases)
[![Iris Shaders](https://img.shields.io/badge/Loader-Iris%201.8%2B%20%7C%20OpenGL%203.30-4c8bf5?style=flat-square)](https://irisshaders.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-f59e0b?style=flat-square)](LICENSE)
[![Author](https://img.shields.io/badge/Author-rimixyz-8b5cf6?style=flat-square)](https://github.com/rimixyz)

*Leia em [Português (Brasil)](README.pt-BR.md).*

---

## ✨ Why Helios GT?

The name **Helios GT** carries a triple meaning:
- **Helios** — the Greek god of the Sun, inspiring blazing golden sunlight, crisp real-time shadows, godrays, and cinematic sunsets.
- **Helium (He)** — one of the lightest elements in the universe (named after *Helios* because it was discovered in sunlight first), reflecting an ultra-lightweight GPU footprint.
- **GT** — tuned and forged directly on an **NVIDIA GeForce GT 710 (1 GB DDR3)**, proving you don't need an RTX card to enjoy realistic lighting, reflective water, and filmic color.

The shader pack uses GLSL 3.30 with Iris and Sodium.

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

---

## 🌟 Key Features

- **Real-Time Distorted Shadows:** Non-linear radial distortion packs high near-player shadow detail into a tiny `512×512` Z-only shadow map (zero `shadowcolor` buffers), with 1-tap hardware 2×2 PCF, 2-tap, and 4-tap IGN options.
- **Tone mapping and bloom:** **Natural GT**, **AgX Punchy**, **AgX Natural** and **ACES**, with an optional quarter-resolution (`0.25×0.25`, `236 KB`) HDR bloom pre-filter designed to stay inside low-end GPU L2 caches.
- **Physically Inspired Sky & Volumetric-Style 2D Clouds:** Rayleigh/Mie atmospheric scattering, HDR sun disc, procedural moon maria, twinkling night stars, directional-lit fluffy 2D clouds with horizon melt, plus vanilla cloud and custom Skyboxify support.
- **Early-Out Radial Godrays:** Soft golden sunbeams cutting through trees and cliffs — automatically skipped underground (via `eyeBrightnessSmooth`) and when facing away from the sun.
- **Realistic Water & Reflections:** Multi-wave animated normals with distance LOD, Beer-Lambert depth absorption, sun-projected riverbed caustics (masked cleanly off vertical walls), GGX golden specular sparkle, long-range half-res Screen-Space Reflections (SSR), optional refraction, and underwater Snell's Window.
- **Atmospheric Nights & Caves:** True starry midnight skies with a subtle **Purkinje shift** so moonlight feels cool and natural while torches, campfires, lanterns, and lava pop with a **blackbody warm-to-amber firelight gradient**.
- **Gameplay Essentials Included:** GPU dynamic handheld lighting (zero chunk rebuilds!), subtle emissive ores, rain-wet reflective ground, foliage subsurface scattering (SSS) & optional waving foliage, Blindness/Darkness compatibility, and custom **Nether** & **The End** atmospheres (with End Flash support).
- **Customizable options** fully localized in **English (`en_US`)** and **Brazilian Portuguese (`pt_BR`)**.

---

## ⚙️ Built-In Profiles

| Profile | Best For | Highlights |
|---|---|---|
| **Ultra Light** (`ULTRA_LEVE`) | Intel HD / UHD, older laptops | Shadows & godrays off, Natural GT + bloom + SSR water + sky & clouds |
| **GT 710 Smooth** (`GT710_FLUIDO`, *Default*) | Low frame times | 32 m projection, gradual shadow transition, vertex lighting, waves and reflected sky. Bloom, sun shafts, SSR and caustics off |
| **GT 710 Optimized** (`GT710_OTIMIZADO`) | GT 710 / 730 / 1030, Vega/Radeon/Iris iGPUs | Crisp `512px` 32 m shadows (1-tap HW PCF), 5-sample godrays, 6-step SSR, caustics, SSS, rain wetness, Natural GT |
| **GT 710 Turbo** (`GT710_TURBO`) | Better frame times around water | Keeps 32 m shadows, reflected sky and waves. Disables screen-space reflections of objects and caustics |
| **Cinema** (`CINEMA`) | GTX / RTX / RX GPUs & screenshots | `1024px` 96m 4-tap rotated PCF shadows, grass & entity shadows, 10-sample godrays, 12-step SSR, water refraction, waving foliage |

---

## 📊 In-game results for v1.0 (GeForce GT 710 1 GB DDR3)

These are observations from v1.0. In-game performance for v1.4 has yet to be measured under the same conditions.
- **Reference GPU:** **NVIDIA GeForce GT 710 (1 GB DDR3, 14 GB/s)** · 4-core CPU · 720p-class resolution
- **Setup:** Minecraft Java **26.4.1** · Fabric · **Sodium 0.9.4** · **Iris 1.12.5** · View Distance **8** · Singleplayer · Profile: **`GT710_OTIMIZADO`** (real-time shadows ON)

| Scene | Median FPS (`p50`) | Notes |
|---|---:|---|
| Caves (with torchlight & emissive ores) | **60 FPS** | Zero daytime godray leak underground |
| Nighttime mountains & starry sky | **40–44 FPS** | Real-time moon shadows + lava bloom |
| Rivers & canyons with SSR water | **34–36 FPS** | Half-res SSR + caustics + waves |
| Dense Jungle treetops (facing sun + godrays) | **33–35 FPS** | With Sodium `cutoutLeaves: false` (Early-Z) |


---

## ⚡ Recommended Minecraft & Sodium Settings (Low-End GPUs)

To get the absolute most out of **Helios GT** on low-end or integrated GPUs:
1. Try disabling **Cutout Leaves** in areas with dense foliage.
2. **Simulation Distance → `5` or `6`** (Singleplayer): Keeps 4-core CPUs from bottlenecking the integrated server while generating chunks.
3. **Disable LambDynamicLights** (if installed): Helios GT already includes 100% GPU-based **Handheld Light** (`HANDHELD_LIGHT`) that never triggers chunk mesh rebuilds.
4. With opaque leaves, try `solidLeaves: true` in EntityCulling.

---

## 🔧 Requirements & Installation

- **Minecraft Java Edition:** `1.21.4` – `26.4.1+`
- **Shader Loader:** **Iris Shaders** (recommended with **Sodium**) · OpenGL **3.30** or newer
- **Install:**
  1. Download **`Helios GT v1.4.zip`**.
  2. Place the `.zip` file inside your `.minecraft/shaderpacks/` folder (do **not** extract it).
  3. Open **Options → Video Settings → Shader Packs**, select **`Helios GT v1.4.zip`**, and click **Apply**.

---

## 🛠️ Engineering Highlights (Under the Hood)

- **Zero `pow()` and zero `computeSkyTime()`** across all fragment shaders.
- **AgX Punchy** with a fitted contrast curve and combined saturation and outset matrices.
- **Full vertex hoisting:** world sky ray, cloud colors, sun shaft parameters, and first-person hand shadow lookup run once per quad/vertex instead of per pixel.
- **Orthographic diagonal shadow projection** (skips full `mat4 * vec4` and `/w` division) and exact 2-MAD `screenDepthToViewZ` in the projected SSR march and refinement.
- **Dedicated `gbuffers_terrain_solid` Early-Z path** and Z-only `shadow_solid` pass (`shadowTranslucent=false`, zero `shadowcolor` attachments).
- **Iris-safe auxiliary buffer layout:** `colortex0` (full-res `R11F_G11F_B10F`), `colortex4` (`0.5×0.5` Overworld water SSR), `colortex5` (`0.25×0.25` bloom and sun shafts).

---

## 📜 License

Created by **rimixyz** and released under the **[MIT License](LICENSE)** — free to use, modify, share, and include in modpacks (including Modrinth & CurseForge) with attribution.
