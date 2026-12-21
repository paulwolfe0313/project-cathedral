# Art direction | Veyr and the Ninth Intake

## 4D.4 production decisions

Use **Project Cathedral** alone on the live opening. Let the tower arch frame a complete walled city. The wall returns behind the cathedral, King's watch and prison. The outside stays concealed. Reserve sharp brass for the player's next decision. Carry the royal circle from the shutter to the sealed report, the number from shoulder to cage and the palm from the Witness Seal to the duplicated record. Compare the living porter's adjusted grip with the externally pulled wrist and the ash raker's independent habit. Give each dangerous hand empty space.

The opening now uses dry cloth, soot, chalk, kiln light, stained glass and blackened iron. Keep the bindings and shelves legible with effects off. See [current evidence](veyr/HANDOFF.md), [room cuts](veyr/masonry.md), [contact sheets](veyr/motion.md) and [future cast](VEYR_CAST.md). The older maritime direction below survives in earlier districts and technical history.

## 4D.3 production decisions

Use the [room register](COUNT_PLACES.md), [Lot 47 sheets](COUNT_HERO.md), [yard mechanisms](RUSK.md) and [record atlas](SECOND_COUNT.md). Keep the same lean, middle-aged 56 px figure in the cell, equipment previews and every animation. Read the frayed hem separately from toes and weapon edges in both directions. Reserve warm brass for decisions, pale dry cloth for changes in water level and the split finger pad for the duplicate record. Show the bell from both levels. Read a moving warning by its shape, timing and point of origin even on mute.

Carry the standard through title, confirmation, overlays, fallback labels and quiet return states. Start with layered, saved Aseprite sources. Keep the body, tools, front and rear garment passes, grip, active tips, heels, pivots and markers independently reviewable. Lua can register, assemble and export. Check individual silhouettes and spacing in Character and Enemy Studio, compare depths in Environment Studio, and listen in Audio Studio. Confirm the final combination on the production camera at 640 × 360 and integer 2×. Use the real room instead of assuming every studio lists the new actors. Preserve master edits, gate replacement on a separate re-export comparison, and retain examples of wall contact, overlaps, approach, recovery, one-frame impacts and quiet poses.

> **4D.2** · Production uses the [prison sheets](INTAKE_ART.md), [barefoot and fitted reels](LOT_47.md) and [royal watchman](WATCHMAN.md) with the revised district opponents. These supersede the comparison-only selection below. Keep the four-way originals and use saved-master exports.

> **4D.1** · The [soldier](POSES_4D1.md) and [opponent](WATCH_4D1.md) comparison masters and published pages live separately under `characters/soldier/trial` and `characters/enemies/watch_trial` in the source and asset trees. Use the corresponding saved-master exporters with `-Trial` for these editions. Keep the original reels available for A/B.

> **Held Sea environment pass** · The [world review](HELD_SEA.md) lists the 26 environmental masters and native room captures. Use [export_world.ps1](../tools/export_world.ps1) to publish edits from saved masters.

> **Phase 3D and 4A** · The [source register](VESPER.md#artwork-and-rebuilding) covers eight additional attack tags and twelve editable UI masters. Export saved layers with `tools/export_soldier.ps1 -FormsOnly` and `tools/export_ui.ps1`. Never rerun authoring over an edited master.

> **Phase 3C** · The approved 56 px Wanderer sets the production benchmark for humanoid proportion, moving joints, material ramps, planted feet and grip placement. Compare every new silhouette at native scale in [Enemy Studio](ENEMY_STUDIO.md). Keep editable ground pivots, hidden contact markers and the untrimmed sheet alongside the packed runtime page. [Character Studio](CHARACTER_STUDIO.md) shows the matching Vial action across the equipment tiers.

> **Phase 2 implementation** · The demo reuses the saved eight-frame torch through a shared wall sconce. The knight attachments, enemies, bosses, scenery, effects and HUD use temporary procedural drawing. The layered master and export settings are unchanged. See the [playtest guide](PLAYTEST.md) for the current build. The original design notes follow.

**Approved direction** · Preserve the detailed dark gothic pixel language of the cathedral prototype. Continue the Aseprite workflow. Keep source art editable and reusable. **Proposed standards** · The palettes, production dimensions and review criteria below are starting points except where marked as existing.

## The first read

At gameplay size, read the knight's facing, the next landing and the nearest danger before noticing the engraving. A second look should reveal a place that once worked. Cut rope channels into stone. Put the high-water line across a row of saint faces. Suspend fish shadows above the stained glass. A room should suggest who maintained it and why they left.

Use tall lancets, clustered piers, cast fittings and heavy lower silhouettes. Keep repeated arches regular enough to establish scale. Break their rhythm at a decision point with a collapsed bay, hanging lift or dry bell. Let labor, water pressure and weathering explain ornament. The proposed Held Sea appears in a few impossible reflections and suspended drops. Avoid filling every surface with symbols.

### Existing references

- [Nave](../scenes/levels/nave.tscn) supplies a 640 × 360 composition, moonlit skyline, arches, burgundy pennants, warm fire, a silver knight and a strong foreground edge. [Masonry](../assets/environment/masonry.gd) and [sky](../assets/environment/sky.gd) are procedural references. Preserve them for comparison while production art develops.
- [Knight](../scenes/player/knight.tscn) has an 18 × 38 collider centered 19 px above the foot origin. Its procedural visual is independent of the collider. The scarlet cape and plume make facing readable.
- [Gothic torch](../art_source/environment/props/gothic_torch.aseprite) demonstrates original layered pixel work. The 32 × 48 source has eight 100 ms frames, a fixed iron mount, selective metal highlights and separate outer, inner, core, ember and smoke layers. Its [preview](../scenes/tests/torch_preview.tscn) compares native and 4× playback. The Nave uses different procedural torches.

## Value, hue and scale

| Purpose | Starting swatches | Rule |
|---|---|---|
| Mortar and deep cutouts | `#090C17` · `#111727` | Preserve separation between silhouette and recess. Avoid burying boots in a black floor. |
| Stone and distant planes | `#243043` · `#46566A` · `#759098` | Cooler, softer edges behind play. Use a narrow light lip on walkable tops. |
| Cloth and blood-warm accents | `#67182F` · `#A22137` · `#F24939` | Reserve the most saturated cloth for the moving knight. Keep wall hangings quieter. |
| Weathered metal | `#462935` · `#AF693A` · `#E89A49` · `#FFDA87` | Cluster corrosion at joins and put isolated glints on raised edges. |
| Fire and reflection | `#E83814` · `#FF6713` · `#FFD426` · `#FFFEE0` | Hold the hottest value for a small moving core. Preserve silhouette without bloom. |
| Player armor | `#566079` · `#A3BAC9` · `#EDF4E9` | Build coherent planes. Brighten the leading shoulder or helmet without outlining every plate. |

Each region gets a limited local ramp, a material accent and a reserved threat value. Keep hazards readable by shape, rhythm and motion as well as hue. Check silhouettes against the darkest and brightest cells. Test color-vision alternatives, grayscale, reduced flash and the smallest intended display.

Use one art pixel per world pixel at native scale. Current viewport stretch is `viewport` with `expand` and a 1280 × 720 default window. Review a native 640 × 360 capture, 2× play and 4× detail. Also inspect non-integer window sizes and wide views for shimmer or exposed room edges. Preserve nearest sampling and pixel-aligned presentation. Physics can retain subpixel precision.

| Production test | Proposed convention |
|---|---|
| Terrain | Start with 32 px modules, 8 px subdivisions and reusable corners, lips, end caps and broken variants. Keep collision explicit. |
| Knight | Trial a 128 × 96 transparent canvas with feet at local (64,72) and a roughly 44–48 px standing silhouette. Check sword extension in both facings. Expand the canvas without moving the pivot if a pose clips. |
| Enemies | Test 64 × 64 small and 128 × 128 large frames. Reserve distinct head, weapon and commitment silhouettes. |
| Bosses | Compose to the camera before choosing a canvas. Split static mass, animated limbs and additive effects where useful. Keep the responding player, tell and usable escape in one view. |
| Props | Preserve mount, hinge, base or waterline across frames. The torch's bottom 24 rows are a regression fixture. |

## Animation brief

Begin with silhouettes for anticipation, commitment, contact, overshoot and recovery. Mark the held pose that teaches timing. Animate cloth and metal weight after the unadorned motion reads. Use strong clusters and deliberate stepped edges, with no resampling or painted antialiasing on pixel contours. Reserve partial alpha for intentional smoke, mist and similar material effects.

| Tag family | Initial study | Acceptance |
|---|---|---|
| `idle`, `walk`, `run` | 6–8 poses per loop, independent cape follow-through | Stationary feet do not slide. Match stride distance to speed at both directions. |
| `jump`, `fall`, `land` | Separate launch and landing clips with a short airborne loop | Gameplay controls apex and landing. A landing clip cannot eat a buffered jump. |
| `roll` | First study of eight poses totaling 320 ms | A clear tuck and recovery. Gameplay owns protection. Check the final vulnerable interval. |
| `attack_01` | First study totaling 330 ms, with a contact pose near 110 ms | Overlay the existing sampled hit and compare against the proposed active interval separately. |
| `guard`, `parry`, `hurt`, `death` | Distinct held, committed and interrupted poses | No accidental animation loop blocks a reset. Match equipment sockets in every pose. |
| `burn` | Existing eight frames at 100 ms | Forward loop, stable iron, no empty seam, visible sparks and a quiet smoke edge. |

For a one-shot, author and inspect explicit repeat metadata. The builder treats a missing repeat as a loop. Check the exported result before depending on an action ending. Never tie a combat hit to the display's frame rate. Author logical attack timings with the corresponding pose and separately track the sound and effect cue.

Plan visible equipment by attachment anchors for hand, head, back and cloak. Start with one base body and a few readable silhouette groups. Keep layers aligned across shared poses. Compare full redraw cost against modular overlays for distant equipment. The current export composites visible layers. Independent runtime equipment layers would need a separate approved export convention.

## Existing production path

1. Edit the master under `art_source/<category>/<name>.aseprite`. The empty [art_source/.gdignore](../art_source/.gdignore) keeps it out of Godot's scan. It remains eligible for Git. Keep palette, layer names, animation tags, durations, canvas bounds and anchor notes with the source. Hide guides before export.
2. Save in Aseprite. The [torch Lua generator](../tools/aseprite/create_gothic_torch.lua) creates an initial master only and refuses an existing output. Do not use it to update manually edited art.
3. On an authorized art task, invoke the [export script](../tools/export_art.ps1) from the project root. The following example uses the actual torch stem. It writes outputs and invokes Godot import.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\tools\export_art.ps1 -Asset environment/props/gothic_torch -Columns 8
```

4. The script calls Aseprite in batch, lists layers and tags, stages an ordered JSON array and PNG under `.godot/`, then copies changed outputs to the matching `assets/` stem. It imports with the console and invokes [build_sprite_frames.gd](../tools/godot/build_sprite_frames.gd). The optional `-ExportOnly` skips import and resource generation. Override `-Aseprite` and `-Godot` for local executable paths. A project-wide PATH edit is unnecessary.
5. Keep untrimmed, unrotated cells. The builder checks imported dimensions, lossless compression and disabled mipmaps. It creates clipped AtlasTexture regions, maps tag direction and durations to `*_frames.tres` and supports a finite repeat count. Review `.png.import` and the actual node's nearest filter. The builder rejects incompatible import settings. Correct them in the texture's import options before rebuilding.
6. Inspect the original in Aseprite, then compare lit and unlit native playback in Godot. For the torch, use L, Space and the arrows. Run [torch checks](../tests/torch_art.gd) and the [relevant regression procedure](TECHNICAL_ARCHITECTURE.md#validation-procedure). Export twice, compare files and ensure the source hash remains unchanged. A failed resource build can leave a new sheet alongside an old resource. Resolve the complete set before handing it off.

Keep editable masters, custom palettes, reproducible scripts, exported image, JSON, Godot import sidecar and generated resource together for review. Keep temporary renders and import caches out of the production asset tree. Never treat screenshots as master artwork.

## Environmental effects and sound

| Effect group | Godot treatment to test | Readability and fallback |
|---|---|---|
| Fire, embers and smoke | Aseprite silhouette loop, warm wall-only lights, a few drifting motes and directional smoke | Reduce light count before sprite detail. Clamp flicker. Keep the unlit source readable. |
| Water and waterfalls | Tiled surface bands, stepped ripples on entry, narrow mirrored silhouettes clipped to pools, foam at the lower impact | Keep a static level mark, visible bank and duplicate hazard telegraph if reflections are off. |
| Depth and atmosphere | Multi-layer parallax silhouettes, sparse dust, translucent scrolling masks for volumetric-style fog | Cull out-of-room layers. No dense mask across combat or HUD. Use a static haze option. |
| Rain, snow, leaves and lightning | Wind-driven clusters at two depths. Lightning uses a short rim change and a paired directional cue. | Limit full-screen contrast changes. Replace strikes with a stable outline for reduced-flash mode. |
| Trees, foliage, ropes and vines | Wind phase shared by distant crowns, local branch and leaf poses. Swingable props have an explicit grab silhouette and physical attachment. | Reduce background motion independently of gameplay. Moving platforms and ropes must agree with contact positions. |

Tie each region to one material sound and one musical interval. Start with the scrape of rope over bronze, damped bells and an upward rush of water in the Nave. Give attacks a dry transient audible above ambience. A return journey can change the instrumentation after a bell is thrown. Commission original music and record or create original effects. Track authorship and project permissions. Keep visual and caption equivalents for essential sounds.

**Approval before volume production** — select a character proportion study, armor modularity, palette family and measured animation labor per action. Review the knight, a porter and one complete boss tell together at gameplay scale. See [roadmap](DEVELOPMENT_ROADMAP.md).
