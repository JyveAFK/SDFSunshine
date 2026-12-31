# SDFSunshine

Raymarched volumetric clouds for Godot, drawn by a compositor effect. The addon here, **SunshineSDF**, is a modified version of [SunshineClouds3](https://github.com/Bonkahe/SunshineClouds3) by Bonkahe (David House), up to date with its commit `6d2d09a` (13 November 2026). It adds a distance map that lets rays skip clear air, plus the changes below.

Needs Godot 4.8 and the Forward+ renderer.

## Install

1. Copy `addons/SunshineSDF` into your project's `addons` folder.
2. Enable **SunshineSDF** in Project Settings > Plugins.
3. Open your scene and choose Project > Tools > **Add SunshineSDF Clouds to Scene**.

The original's [README](https://github.com/Bonkahe/SunshineClouds3#readme) explains the settings, screen-space reflections, terrain heightmaps and cloud shadows. They work the same here, under the names below. `demo.tscn` and `demo_spherical.tscn` are the original's example scenes; open them in the editor, as they have no camera.

## Just the atmosphere

`addons/SunshineAtmosphere` is a standalone addon with only the sky, sun and distance haze, without the clouds. It needs nothing else from this repository.

1. Copy `addons/SunshineAtmosphere` into your project. Any folder works, if its files stay together.
2. On your scene's `WorldEnvironment`, add a `Compositor`, and a new `SunshineAtmosphere` to its Compositor Effects.
3. Add a `DirectionalLight3D` as the sun, and rotate it to change the time of day.

It sets the light's colour to match the sky (turn off **Bol Color Sunlight** to stop that), and uses its sky for reflections and ambient light (**Bol Replace Sky**). With several directional lights, put the sun in the `atmosphere_sun` group. Don't use it together with SunshineSDF, which already draws the same atmosphere.

## What's different from the original

**New**
- **Empty Space Skipping** (on the main effect, on by default): a map of distances to the nearest possible cloud, kept around the camera. Rays jump through clear air and take the usual steps near cloud, so the clouds look the same. It helps most among scattered clouds and makes little difference in dense skies. It turns itself off with Spherical Planet or a terrain heightmap.
- **Draw After Transparent** (on the main effect, off by default): turn it on if your water is transparent, or lakes and sea show through clouds seen from above. Clouds and haze are then also drawn over glass and particles in front of them.
- **Invert Clouds**: the flat base sits at the top of each layer and the cloud hangs down from it.
- **Capsule effectors**, as well as spheres.
- **Negative omni lights** darken cloud down to black, without affecting cloud behind it.

**Changed**
- The coverage noise is 256 × 256, where the original's is 1024 × 1024, so the same settings give a different cloud pattern. To match the original, set the width and height in `addons/SunshineSDF/Compute/NoiseTextures/CoverageNoise.tres` to 1024.

**Fixed**
- Lights and effectors stay on the clouds while the game is paused.
- In VR, each eye sees the clouds from its own position.
- Changing the planet settings updates which lights and effectors reach the clouds.
- `add_sample` callbacks run on the main thread, and are skipped if their object has been freed.

## Names

Everything is renamed, file IDs included, so this addon and the original can be in the same project.

| SunshineClouds3 | SunshineSDF |
|---|---|
| `addons/SunshineClouds3` | `addons/SunshineSDF` |
| `SunshineClouds3` | `SunshineSDF` |
| `SunshineClouds3Driver` | `SunshineSDFDriver` |
| `CloudLayer` | `SunshineSDFCloudLayer` |
| `SunshineEffector` | `SunshineSDFEffector` |
| `SunshineOmniLight` | `SunshineSDFOmniLight` |
| `CloudEffectorSettings` | `SunshineSDFEffectorSettings` |
| `CloudOmniLightSettings` | `SunshineSDFOmniLightSettings` |
| `CloudDirectionalLightSettings` | `SunshineSDFDirectionalLightSettings` |
| `sunshine_clouds_reflection` (shader global) | `sunshine_sdf_reflection` |

Scenes made with SunshineClouds3 keep using it. They aren't converted automatically.

## Licences

- SunshineClouds3 is under the MIT License, Copyright (c) 2025 David House: `addons/SunshineSDF/LICENSE.txt`.
- The atmosphere code is under Eric Bruneton's BSD licence: `addons/SunshineSDF/Compute/atmosphere/LICENSE.txt`.
- `addons/SunshineAtmosphere` is made from both: `addons/SunshineAtmosphere/LICENSE.txt`.
- The changes in this repository are under the MIT License: `LICENSE`.
