# SDFSunshine

A modified version of [SunshineClouds3](https://github.com/Bonkahe/SunshineClouds3) by Bonkahe (David House): raymarched volumetric clouds for Godot, drawn by a compositor effect. This version adds a distance map that lets rays skip clear air, plus the changes below.

Tested on Godot 4.8 with the Forward+ renderer.

## Install

Copy `addons/SunshineClouds3` into your project's `addons` folder and enable the plugin in Project Settings > Plugins. It uses the same folder and class names as the original, so it replaces the original rather than running beside it.

## What's different from the original

**New**
- **Empty Space Skipping** (on the main effect, on by default): a map of distances to the nearest possible cloud, kept around the camera. Rays jump through clear air and take the usual steps near cloud, so the clouds look the same. It helps most among scattered clouds and makes little difference in dense skies. Not used with Spherical Planet.
- **Invert Clouds**: the flat base sits at the top of each layer and the cloud hangs down from it.
- **Capsule effectors**, as well as spheres.
- **Negative omni lights** darken cloud down to black, without affecting cloud behind it.

**Fixed**
- Lights and effectors stay on the clouds while the game is paused.
- In VR, each eye sees the clouds from its own position.
- Changing the planet settings updates which lights and effectors reach the clouds.
- `add_sample` callbacks run on the main thread, and are skipped if their object has been freed.

## Licences

- SunshineClouds3 is under the MIT License, Copyright (c) 2025 David House: `addons/SunshineClouds3/LICENSE.txt`.
- The atmosphere code is under Eric Bruneton's BSD licence: `addons/SunshineClouds3/Compute/atmosphere/LICENSE.txt`.
- The changes in this repository are under the MIT License: `LICENSE`.
