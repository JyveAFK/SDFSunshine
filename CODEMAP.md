# Code map

A Godot 4.8 (Forward+) addon that raymarches volumetric clouds, in `addons/SunshineSDF/`, and a small standalone one with only its sky, sun and haze, in `addons/SunshineAtmosphere/`. The rest of the repo is a small project for opening the demo scenes. Everything below is about the clouds, except the section on the standalone atmosphere. The [README](README.md) covers installing, how this differs from the original SunshineClouds3, and how the names map to it.

## How it fits together

- **`SunshineSDF`** is a `CompositorEffect` that draws the clouds. It holds the settings and the GPU resources, and runs the compute shaders.
- **`SunshineSDFDriver`** is a scene node that feeds the effect every frame: lights, effectors and wind. It also puts the effect's skybox and shadow map onto the scene.
- **Frame order**, in `_render_callback()`, before transparent objects are drawn (after them with `draw_after_transparent`, on the resolved picture, so without the MSAA versions): atmosphere tables (only after a change), empty space map, shadow map, skybox, queued density samples, raymarch, resolve (accumulates and composites), MSAA composite (3D MSAA only), reflection image (if on).
- The editor scripts only add an inspector, gizmos and a setup menu.

## Scripts

`addons/SunshineSDF/`
- `SunshineSDF.gd`: the effect, and by far the largest script. Exported settings come first, then heightmap and reflections, shader loading, noise builders, the empty space map, light and effector encoding, `_render_callback()`, and the skybox.
- `SunshineSDFDriver.gd`: the driver. Keeps the light and effector lists (`LISTS`), moves the wind offsets on the layers, drives light colour and hides lights below the horizon, and applies the shadow projector and sky.
- `SunshineSDFEffector.gd`: a sphere or capsule node that adds or clears cloud.
- `SunshineSDFOmniLight.gd`: an omni light with its own cloud radius and settings.
- `plugin.cfg`: starts `Resources/SunshineSDFPlugin.gd`.

`addons/SunshineSDF/Resources/`: settings
- `SunshineSDFCloudLayer.gd`: one cloud layer: heights, density, profile curves, noise and wind speeds. The effect holds an array of these.
- `SunshineSDFDirectionalLightSettings.gd`, `SunshineSDFOmniLightSettings.gd`, `SunshineSDFEffectorSettings.gd`: per-entry settings in the driver's lists. The effector and omni light nodes above use their own values instead.

`addons/SunshineSDF/Resources/`: editor only
- `SunshineSDFPlugin.gd`: registers the three below.
- `SunshineSDFDriverInspector.gd`: the driver's light and effector lists in the inspector.
- `SunshineSDFGizmo.gd`: viewport shapes and handles for effectors and omni lights.
- `SunshineSDFEditorSetup.gd`: the "Add SunshineSDF Clouds to Scene" menu item, and connecting new effectors and omni lights to a driver. Those nodes load it by path, only in the editor, to keep it out of exports.

## Shaders

`addons/SunshineSDF/Compute/` (compiled in several versions, listed at the top of each file that has them)
- `SunshineSDFRaymarch.glsl`: everything that samples cloud density: the view raymarch, shadow map, skybox and point samples. Cloud shape is in `sample_layer_density()`.
- `SunshineSDFResolve.glsl`: rebuilds full resolution, blends with the history, then composites clouds, sky, haze and screen space shadows.
- `SunshineSDFEmptySpace.glsl`: the distance map that lets view rays skip clear air.
- `SunshineSDFMsaaComposite.glsl`: applies the resolve's result per sample with 3D MSAA.
- `SunshineSDFReflection.glsl`: writes colour and distance to an image for reflection materials.
- `SunshineSDFCurlNoise.glsl`: used only by the "Build Curl Noise" button.
- `SunshineSDFCommon.glslinc`: shared uniform blocks and helpers. `SunshineSDFSky.glslinc`: sky, haze and background, for the resolve and skybox.
- `atmosphere/`: Eric Bruneton's atmosphere model. `AtmosphereDefinitions.glslinc` and `AtmosphereFunctions.glslinc` are his code; `AtmosphereHeader.glslinc` and `AtmosphereParameters.glslinc` connect it to the addon, and `AtmospherePrecompute.glsl` fills the tables.
- `NoiseTextures/`: by default the clouds use `NoiseComposite.res`, `CoverageNoise.tres` and `curl_noise_packed.png`. The `Composite*.tres` files are inputs for rebuilding `NoiseComposite.res`. `CurlNoise.res` is the curl builder's output.

`addons/SunshineSDF/Resources/Shaders/`
- `SunshineSDFSkybox.gdshader`, `SunshineSDFShadowBlit.gdshader`: used by the driver for the sky and the shadow projector.
- `SunshineSDFSSR.gdshader`: a basic reflective surface material, used in `demo.tscn`. `SunshineSDFGlassUI.gdshader`: frosted glass for UI. Both are optional.

## Standalone atmosphere

`addons/SunshineAtmosphere/` shares no files with the clouds, so it can be copied to other projects by itself.
- `SunshineAtmosphere.gd`: the whole effect, a `CompositorEffect`. The main thread half finds the sun, colours its light and swaps in the sky; the render thread half fills the lookup textures (`_build_tables()`) and draws each frame (`_render_callback()`). It also holds the small sky and MSAA shaders.
- `SunshineAtmosphere.glsl`: every compute pass, with a cut down copy of Bruneton's model. `haze()` and `sky()` make the look.
- The `Atmosphere` and `View` blocks in the shader are filled by byte offset in `_encode_atmosphere()` and `_encode_view()`. Change both sides together.
- It's a copy, so a fix to the clouds' atmosphere (`SunshineSDFSky.glslinc`, `Compute/atmosphere/`) may be needed here too.

## Keep in step

- The uniform blocks in `SunshineSDFCommon.glslinc`, `SunshineSDFSky.glslinc`, `SunshineSDFRaymarch.glsl` and `AtmosphereParameters.glslinc` are filled by byte offset in `SunshineSDF.gd`. Change both sides together, along with the `*_BYTES` and `MAX_*` constants.
- `could_hold_cloud()` in `SunshineSDFEmptySpace.glsl` must never rule out cloud that `sample_layer_density()` in `SunshineSDFRaymarch.glsl` could make. If you change cloud shape in one, check the other, and add any new setting to the `key` in `_update_empty_space()`.
- Godot doesn't reimport shaders when an included `.glslinc` changes. Use the effect's **Reload Shaders** button.

## Using it in another project

- Copy the whole `addons/SunshineSDF` folder to the same path, since the scripts load files by `res://addons/SunshineSDF/...`. Keep its licence files.
- A scene needs a `WorldEnvironment` whose compositor has a `SunshineSDF` effect, and a `SunshineSDFDriver` pointing at both. The setup menu item adds them.
- Reflection materials need **Reflections Enabled** on the effect, and the `sunshine_sdf_reflection` shader global (**Add To Project Shader Globals** on the effect).
- Projector cloud shadows need a Godot build with directional light projectors. Without one, the driver falls back to screen space shadows.
- From code: `add_directional_light()`, `add_omni_light()`, `add_effector()` (each with a `remove_` version) and `add_sample()` on the driver; `set_heightmap()` and `get_light_color()` on the effect.

## Where to start for common jobs

- **Cloud shape or noise:** `SunshineSDFCloudLayer.gd`, then `sample_layer_density()` in `SunshineSDFRaymarch.glsl`.
- **Cloud lighting:** `main()` of the raymarch version in `SunshineSDFRaymarch.glsl`; ambient light is added in `composite()` in `SunshineSDFResolve.glsl`.
- **A new effect setting:** export it in `SunshineSDF.gd`, encode it in `_render_callback()`, then add it to the matching uniform block.
- **Lights or effectors:** `set_lights()` and `set_effectors()` in `SunshineSDF.gd`, and the lists in `SunshineSDFDriver.gd`. A new per-entry setting also needs a row in `SunshineSDFDriverInspector.gd`.
- **Wind, time of day or skybox hookup:** `SunshineSDFDriver.gd`.
- **Ghosting or noise:** `reconstruct()` in `SunshineSDFResolve.glsl`.
- **Speed:** the Quality settings in `SunshineSDF.gd`, then `_update_empty_space()` and `SunshineSDFEmptySpace.glsl`.
- **Trying a change:** open `demo.tscn` (flat) or `demo_spherical.tscn` (planet) in the editor.
