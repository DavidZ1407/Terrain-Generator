<p align="center">
  <img src="Picture.png" alt="Island Generator Banner" width="100%">
</p>

<h1 align="center">Godot Island Generator</h1>

<p align="center">
  <em>Automated procedural island generation with dynamic water, biome-based texturing, and stylized toon-shading</em>
</p>

---

## Table of Contents

- [Features](#features)
- [Project Structure](#project-structure)
- [Scene Hierarchy](#scene-hierarchy)
- [Getting Started](#getting-started)
  - [How to Run](#how-to-run)
  - [Camera Controls](#camera-controls)
- [Terrain Configuration](#terrain-configuration)
  - [1. Procedural Generation Settings](#1-procedural-generation-settings)
  - [2. Terrain Shader Parameters](#2-terrain-shader-parameters)
- [Water Configuration](#water-configuration)
  - [1. Terrain & Water Initialization](#1-terrain--water-initialization)
  - [2. Shader Properties](#2-shader-properties)
- [Future Features](#future-features)

---

## Features

| Feature | Description |
|---------|-------------|
| **Terrain Generation** | Procedural mesh construction with automatic biome mapping (sand, grass, rock) based on height and slope |
| **Dynamic Water** | Animated waves featuring Fresnel reflections and depth-based color blending |
| **Stylized Visuals** | Integrated Toon-shading for a clean, low-poly aesthetic |
| **Real-time Customization** | All parameters adjustable in the Godot Inspector while the scene is running |

---

## Project Structure

```
res://
├── scripts/                  # Core logic & controllers
│   ├── camera_controller.gd  # Player movement & camera controls
│   ├── procedural_generator.gd # Island generation algorithms
│   └── water.gd              # Water mesh & animation logic
├── shader/                   # Visual effects & materials
│   ├── outline.gdshader      # Toon outline effect
│   ├── terrain.gdshader      # Biome-based terrain texturing
│   └── water.gdshader        # Dynamic water shader
└── main.tscn                 # Main scene entry point
```

---

## Scene Hierarchy

```
Main
├── WorldEnvironment          # Global lighting & atmosphere
├── DirectionalLight3D        # Sun / light setup
├── water                     # MeshInstance3D (Custom Water Shader)
├── CameraController          # Node for player movement (WASD/QE)
└── terrain                   # MeshInstance3D (Procedural Terrain)
```

---

## Getting Started

### How to Run

<table>
<tr>
<td><strong>Godot Version</strong></td>
<td>4.6.2</td>
</tr>
<tr>
<td><strong>Setup</strong></td>
<td>Download the <code>code-3-generator</code> folder. Open the project in the Godot Editor and load <code>main.tscn</code>.</td>
</tr>
<tr>
<td><strong>Execution</strong></td>
<td>Press <kbd>F6</kbd> or the Play button. Terrain and water systems initialize automatically.</td>
</tr>
<tr>
<td><strong>Live Editing</strong></td>
<td>Select the <code>terrain</code> or <code>water</code> nodes in the Scene Tree and tweak Inspector parameters in real-time.</td>
</tr>
</table>

### Camera Controls

| Key | Action |
|-----|--------|
| <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | Move forward / left / backward / right |
| <kbd>Q</kbd> / <kbd>E</kbd> | Move down / up |
| <kbd>Shift</kbd> (hold) | Speed boost |
| <kbd>ESC</kbd> | Close application |

---

## Terrain Configuration

> Select the `terrain` node in the Scene Tree (top left). All procedural generation settings and shader material properties are available in the Inspector.

### 1. Procedural Generation Settings

Controlled by `procedural_generator.gd` — these parameters define the mesh geometry and overall island shape.

#### Terrain Dimensions

| Parameter | Description |
|-----------|-------------|
| **World Size** | Overall scale of the terrain area |
| **Resolution** | Grid density (vertex count) of the mesh |

#### Height & Shape

| Parameter | Description |
|-----------|-------------|
| **Terrain Height** | Maximum vertical elevation |
| **Noise Frequency** | Ruggedness and distribution of noise patterns |
| **Seed Value** | Random seed for unique island shapes |

#### Island Settings

| Parameter | Description |
|-----------|-------------|
| **Ocean Depth** | Baseline depth for surrounding water |
| **Island Plateau** | Plateau characteristics & overall island massing |

---

### 2. Terrain Shader Parameters

> Access: `terrain` → `GeometryInstance3D` → **Surface Material Override**

#### Terrain Colors

| Parameter | Description |
|-----------|-------------|
| **Color Sand** | Sand biome color |
| **Color Grass** | Grass biome color |
| **Color Rock** | Rock biome color |
| **Color Snow** | Snow biome color |

#### World Settings

| Parameter | Description |
|-----------|-------------|
| **World Max** | Global intensity limit for terrain shading |
| **Ambient** | Ambient light intensity on the terrain surface |
| **Color Saturation** | Color vibrancy of the terrain |

#### Surface Details

| Parameter | Description |
|-----------|-------------|
| **Rock Angle** | Steepness threshold for rock texture appearance |
| **Flat Shading** | Shading intensity on flat terrain areas |
| **Render Priority** | Rendering order for the material |

#### Stylized Toon-Shader (Next Pass)

The terrain uses a **Next Pass** material slot for the outline effect. Navigate to the material assigned to the Next Pass slot (under `GeometryInstance3D`) to adjust:

| Parameter | Description |
|-----------|-------------|
| **Outline Width** | Thickness of the toon outline |
| **Outline Color** | Color of the outline |


---

## Water Configuration

> Select the `WaterMeshInstance3D` node in the Scene Tree (top-left dock). All water parameters appear in the Inspector.

### 1. Terrain & Water Initialization

| Parameter | Description |
|-----------|-------------|
| **World Size** | Total scale and area of the generated environment |
| **Resolution** | Grid density of the terrain/water mesh |

### 2. Shader Properties

> Access: `water` → `GeometryInstance3D` → **Surface Material Override**

#### Water Colors

| Parameter | Description |
|-----------|-------------|
| **Deep** | Water color in deeper areas |
| **Shallow** | Water color near the shore |

#### Wave Settings

| Parameter | Description |
|-----------|-------------|
| **Wave Speed** | Animation speed of wave movement |
| **Wave Amplitude** | Height and intensity of the waves |

#### Material Properties

| Parameter | Description |
|-----------|-------------|
| **Roughness** | Matte vs. glossy appearance |
| **Specular** | Intensity of light reflections |
| **Metallic** | Metallic look of the material |
| **Alpha** | Transparency of the water |

---

## Future Features

*Planned enhancements that didn't make it into the initial release:*

- [ ] **Dynamic Weather System** — Real-time weather states (rain, fog, clear skies) affecting shaders and lighting
- [ ] **Procedural Vegetation** — Automated scattering of trees, rocks, and bushes based on terrain constraints
- [ ] **Biome-Based Regional Partitioning** — Distinct climatic zones (snowy peaks, tropical forests, deserts) for diverse ecosystems
- [ ] **Day/Night Cycle** — Time-based DirectionalLight3D rotation simulating the sun's position

---
