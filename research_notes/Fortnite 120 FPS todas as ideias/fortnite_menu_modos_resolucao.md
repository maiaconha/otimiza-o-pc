# Fortnite (PC, v42-v43, UE5, Nov 2026): every in-game option, rendering mode and resolution trick for FPS / visuals on a weak PC

Research date: 2026-11-10. This builds on `research_notes\Fortnite 120 FPS no RX 570\fortnite_settings_api_upscaling.md`. The facts already there are not repeated, only referenced as "(prior notes)": DX11 removed in v40.10; Performance Mode on DX12 since v37.00; no Lumen on non-HWRT GPUs since v40.00; no FSR; TSR levels; SMAA added in v37.00; "pre-download streamed assets" removed; memory-commit growth bug since v42.10.

Source caveats:
- Epic help-center pages, the Epic Store news article and X/Twitter returned HTTP 403/402 to the fetch tool. Their content comes from search-engine excerpts or third-party summaries, marked "(excerpt)" or "(via summary)".
- Most per-setting FPS numbers on the web come from low-authority guide sites, tool vendors and FPS "calculators". They are marked LOW reliability.
- No controlled 2025-2026 benchmark on an RX 570/580/GTX 1050 Ti/1060-class GPU was found for any setting below. Every number for this PC's hardware is an estimate unless it says "measured".

Pixel arithmetic used below (my own calculation, not from a source). UE's screen percentage scales each axis, so pixels scale with the square:

| Output / 3D res | Rendered resolution | Pixels | vs 1366x768 @100% |
|---|---|---|---|
| 1366x768 @100% | 1366x768 | 1,049,088 | — |
| @90% | ~1229x691 | ~849k | −19% |
| @85% | ~1161x653 | ~758k | −28% |
| @80% | ~1093x614 | ~671k | −36% |
| @75% | ~1025x576 | ~590k | −44% |
| 1280x720 @100% | 1280x720 | 921,600 | −12% |
| 1024x768 (4:3) @100% | 1024x768 | 786,432 | −25% |

## 1. Every option in the current Video/Graphics menu: what it does to FPS and CPU load on low-end GPUs

### Takeaway
In DX12 mode, the current menu has:
- **Display:** window mode, resolution, VSync, frame rate limit.
- **Graphics Quality:** auto-set/presets, AA & Super Resolution (TSR/TAA/FXAA/SMAA; no FSR), 3D resolution, Dynamic 3D Resolution, Nanite, Shadows, GI, Reflections, View Distance, Textures, Effects, Post Processing.
- **Advanced:** Motion Blur, Show FPS, Rendering Mode, Hardware RT (removed from non-HWRT paths in v40), CPU/GPU Crash Debugging, Latency Markers, Report Performance Stats, NVIDIA Reflex (NVIDIA only).

Epic's own 2026 competitive guide recommends Performance mode, View Distance Near, 3D resolution 100% (lower in 10% steps), Textures and Meshes Low, VSync off, fullscreen, and Unlimited or a refresh-rate cap. No source gives per-setting FPS numbers on Polaris. The ranking (Shadows > GI/Reflections > Effects/Post > View Distance) comes from guide sites only.

### Cited Findings
- **Epic's official 2026 competitive guide** (Epic Games Store news, ~194 days old at search time, so ~April-May 2026; excerpt):
  - Fullscreen mode "to cut input lag".
  - V-Sync off, paired with FreeSync/G-Sync to avoid tearing.
  - Frame rate limit Unlimited, "but if you see screen tearing, match it to your monitor's refresh rate".
  - Rendering mode Performance, "which uses DirectX 12 and turns off most rendering features".
  - View distance Near. 3D resolution starts at 100%, lowered "by 10% steps if FPS is short".
  - Textures and Meshes Low, since "the goal is performance over looks".
  - Show FPS on. NVIDIA Reflex On + Boost if NVIDIA.
  - Source: [Epic Games Store, "Fortnite on PC: Best settings for competitive play in 2026" (excerpt)](https://store.epicgames.com/news/fortnite-on-pc-best-settings-for-competitive-play-in-2026?lang=en-US)
- **Epic's wording on Meshes:** "at this setting, the game renders objects with less detail, freeing up performance" — [Epic Store 2026 guide (excerpt via search)](https://store.epicgames.com/news/fortnite-on-pc-best-settings-for-competitive-play-in-2026)
- **ProSettings options guide (page modified May 13, 2026), DX12 recommendations:**
  - AA & Super Resolution Off, or FXAA/TAA if shimmering.
  - TSR at 50% "only when TSR is enabled".
  - 3D resolution 100%, or 80% if performance suffers. Dynamic 3D Resolution Off "since it makes performance less consistent".
  - Nanite Off ("big performance cost"). Shadows Off. GI Off. Reflections Off ("purely eye candy"). View Distance Near ("affects only terrain, not players").
  - Textures Low. Effects Low ("more detailed effects raise the risk of unstable framerates in fights"). Post Processing Low ("high settings add blur at long range").
  - Motion Blur off. Hardware Ray Tracing Off. Use CPU Crash Debugging Off "to avoid performance issues". Latency Markers Off. Report Performance Stats Off.
  - No numeric FPS gains are given.
  - Source: [ProSettings, Fortnite Best Settings and Options Guide](https://prosettings.net/guides/fortnite-options/)
- **GPU Crash Debugging** was added to Performance mode in v42.20 (Sep 17, 2026) — (prior notes) [Epic 42.20 release notes (excerpt)](https://dev.epicgames.com/documentation/fortnite/42-20-fortnite-ecosystem-updates-and-release-notes). Crash-debugging options add GPU breadcrumbs/validation work, and guides recommend Off — [ProSettings](https://prosettings.net/guides/fortnite-options/)
- **"Allow Multithreaded Rendering"** existed as a Video option in the UE4 era. **OLD (Oct 2019):** recommended On "so the game can use more CPU cores" — [esportstales, Oct 2019](https://www.esportstales.com/fortnite/how-to-increase-fps-video-options-gameusersettings). No 2025-2026 source confirms it is still in the menu, and no Epic notice of its removal was found. Search summary: [no official removal notice found](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/gameplay-c-202300000001721/has-the-directx-11-option-been-permanently-removed-from-rendering-mode-in-fortnite-a202300000083887) (that page covers DX11 removal only).
- **Hi-res textures in-game toggle (OLD, 2020):** a "High-resolution textures" toggle was added in 14.10 (Sep 10, 2020). It worked only on PS4/Android and was disabled on all other platforms ~4 days later — [Mein-MMO](https://mein-mmo.de/en/new-option-in-fortnite-should-beautify-the-game-removed-after-4-days,547733). The current PC equivalent is the launcher install option (prior notes).
- **High-Resolution Textures install component vs in-game slider:** a guide says the HD texture pack is an optional install component, so "increasing the in-game Texture Quality setting cannot restore texture files that are not installed" (LOW-MEDIUM reliability; consistent with Epic help in prior notes) — [search summary of macmyths/positioniseverything guides](https://macmyths.com/how-to-fix-textures-not-loading-in-fortnite/). The launcher option removes ~14-15 GB — [GameRath (Oct 5, 2026)](https://gamerath.com/guides/fortnite-performance-mode-settings); [Epic help, enable performance mode (excerpt: "over 15 GB")](https://www.epicgames.com/help/c-202300000001636/a202300000013270)
- **Fortnite Status (X), ~Aug 5, 2026** (date derived from the tweet's snowflake ID): "We've rolled out the fix to improve texture quality on cosmetic items across all affected platforms. Textures now render at the resolution of your Texture Quality setting. If textures seem blurry and it's set to Low or you're in Performance Mode, raise it for sharper text[ures]" — [Fortnite Status on X (excerpt)](https://x.com/FortniteStatus/status/2085072215075127435)
- **Shadows / GI / Nanite cost percentages** (guide sites, LOW reliability): Shadows off "up to 53%"; Nanite off +97%; VSM off +39%; Lumen GI off +31%; View Distance "~5 FPS", a CPU cost — (prior notes, section 1)
- **"Allow Video Playback":** no 2025-2026 source describing this option was found. The only related Epic doc is about Creative video-player devices — [Epic dev docs, Using Video Player Devices](https://dev.epicgames.com/documentation/fortnite/using-video-player-devices-in-fortnite-creative)
- **Lobby cap:** "in the lobby, your FPS is limited to 60 or 120 depending on the window and rendering mode you use" — [Epic Help, "How do I adjust my FPS in Fortnite if it is locked or capped?" (excerpt)](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/technical-support-c-202300000001719/how-do-i-adjust-my-fps-in-fortnite-if-it-is-locked-or-capped-a202300000010554)

### Inferences
Per-setting catalogue for this PC (DX12 path, RX 570, 768p, CPU partly limiting). All FPS effects are ESTIMATES derived from the sources above, not measured on this PC.

| Setting | Current | Main cost | Expected effect of lowering (estimate) | Visual cost | Risk / reversibility |
|---|---|---|---|---|---|
| Shadows | Medium | GPU, plus some CPU (shadow draw calls) | Largest single GPU lever. Medium→Off probably +10-25% GPU-side FPS. Guides claim up to 53%, but at 768p with no VSM/Nanite it is smaller. | Large: flat look, no contact shadows | None; menu toggle, instant revert |
| GI (non-Lumen = AO path since v40) | Medium | GPU | Small-moderate (est. 3-8%) | Less ambient occlusion | None |
| Reflections (SSR path since v40) | Medium | GPU | Small (est. 2-5%) | Water/wet surfaces flatter | None |
| Post Processing | High | GPU | Moderate (est. 3-8%). Bloom, DOF, etc. | Less bloom/DOF; ProSettings says High blurs distance | None |
| Effects | High | GPU and CPU (particles) | Mostly helps in fights/explosions; 1% lows more than average (est.) | Simpler explosions/particles | None |
| View Distance | High | **CPU** (objects/draw calls) and VRAM | ~5 FPS (guide claim); targets CPU frame time | Pop-in at range; ProSettings says players are unaffected | None |
| Textures | High | **VRAM**, little GPU time | Small FPS change but reduces VRAM spill (3.5 GB shared measured on this PC). Medium may reduce stutter. | Blurrier surfaces at close range | None |
| Foliage (bShowGrass=False) | High | GPU/CPU | Grass already off | — | — |
| Nanite | Off | — | Keep off | — | — |
| AA/Super Res | TSR High | GPU, small at 768p (~1 ms est., prior notes) | TSR Medium saves a little; FXAA/SMAA saves more but no reconstruction | More shimmer | None |
| 3D Resolution | 100% | GPU (all passes) | 90% = −19% pixels, 85% = −28%; GPU-side FPS scales roughly with pixels when GPU-bound | Softer image; TSR hides some | None |
| Dynamic 3D Resolution | ? | — | Raises the average but makes frametime/clarity inconsistent (ProSettings) | Variable sharpness | None |
| Motion Blur | Off | — | Keep off | — | — |
| Show FPS | ? | Negligible | — | — | — |
| CPU/GPU Crash Debugging, Latency Markers, Report Perf Stats | ? | CPU/GPU overhead (crash debugging) | Turn off if on (small, est. 0-3%) | None | None |
| Rendering Mode → Performance | DX12 | Whole renderer | Very large; see section 2 | Large (mobile-style look) | Restart needed, reversible |

- The measured profile was GPU 80-88% busy at 64 FPS with CPU-side hitches. GPU settings (Shadows, Post, 3D res) can raise the average. Only CPU-side changes (View Distance, Effects, Performance mode's lighter renderer) and VRAM/RAM changes (Textures) are likely to touch the hitches.
- The HD-texture install question matters for visuals: if the High Resolution Textures component is not installed, "Textures High" may not look like High. The install state can be checked read-only in the launcher's Fortnite Options.

### Gaps
- No complete, authoritative list of the v42/v43 PC Video menu items (labels and order) was found. ProSettings' list has no Display, Lumen, Multithreaded Rendering or Allow Video Playback entries.
- Whether "Allow Multithreaded Rendering" and "Allow Video Playback" still exist in v42-v43 could not be confirmed from any source. The menu itself should be checked (read-only).
- No measured per-setting FPS on RX 570/Polaris at any resolution.
- No source on the CPU cost of Effects / Post Processing in current builds.

## 2. Performance Mode: remaining sub-settings, "better-looking" combinations, measured FPS vs DX12

### Takeaway
Performance mode (DX12 ES3.1 since v37.00) keeps a short list of options: Window mode, resolution, VSync, frame rate limit, 3D Resolution, View Distance, Textures, Meshes, Show FPS and Auto-Set Quality, plus GPU Crash Debugging since v42.20. AA/TSR, Shadows, GI, Reflections, Nanite, Effects and Post Processing are not offered.

Since a fix on ~Aug 5, 2026, Epic says textures render at the chosen Texture Quality even in Performance mode. So **Performance + Textures High/Medium + Meshes High + View Distance Medium/Far + 3D res 100%** is the official way to make it look better while keeping most of the FPS gain.

Measured Performance-vs-DX12 gains exist only on high-end or very low-end iGPU hardware (+65-78% on an RTX 4080S; 2.5x on iGPUs). Nothing was measured on RX 570-class cards.

### Cited Findings
- **Sub-settings named for Performance mode:** View Distance, 3D Resolution, Textures, Meshes, VSync and frame rate limit. Performance mode "disables most rendering features to reduce memory usage" (attributed to Epic's 2026 guide). Advice: "lower Textures and Meshes first rather than reducing resolution". Article dated Oct 5, 2026 — [GameRath](https://gamerath.com/guides/fortnite-performance-mode-settings)
- **ProSettings Performance-mode list** (May 2026): Window Mode, Resolution, VSync, Frame Rate Limit, Rendering Mode, 3D Resolution (100%, 80% if needed), View Distance (Near; "raise it if you have spare frames, since pop-in can be distracting"), Textures (Low, "an eye-candy setting"), Meshes (Low; "most pros use Low, but this is mostly preference"), Show FPS, Report Performance Stats — [ProSettings](https://prosettings.net/guides/fortnite-options/)
- **v37.00 (Aug 7, 2025):** DX12 Performance Mode replaced DX11 Performance Mode, and "Auto-Set Quality" became visible in Performance mode — (prior notes) [Epic 37.00 release notes](https://dev.epicgames.com/documentation/en-us/fortnite/37-00-fortnite-ecosystem-updates-and-release-notes)
- **Texture Quality is honored in Performance mode (Aug 2026 fix):** "Textures now render at the resolution of your Texture Quality setting. If textures seem blurry and it's set to Low or you're in Performance Mode, raise it for sharper text[ures]" — [Fortnite Status on X (excerpt)](https://x.com/FortniteStatus/status/2085072215075127435). This contradicts an older guide claim that Performance Mode forces Low textures — [Evetech (LOW reliability)](https://www.evetech.co.za/best-settings-fortnite-pc/e/3807)
- **Evetech claims a "Mesh / Stream High-Detail Models" toggle** ("leave ON, switching off makes player models pixelated"). This is uncorroborated by other sources — [Evetech 2026 guide (LOW reliability)](https://www.evetech.co.za/best-settings-fortnite-pc/e/3807)
- **OLD (Mar 2022):** the Low mesh setting in Performance mode "is not working". Epic tracked it on Trello, and it was later reported fixed — [PiunikaWeb](https://piunikaweb.com/blog/epic-games-confirms-fortnite-low-mesh-settings-not-working-as-intended). **OLD (2022):** trees looked low-res in Performance mode — [PiunikaWeb](https://piunikaweb.com/2022/03/21/fortnite-trees-low-res-or-poor-quality-texture-in-performance-mode-issue)
- **Visual changes in Performance mode:** grass is rendered "as a flat surface with no detail", and the game "looks more like the mobile version". Ray tracing etc. become unavailable after restart — [setup.gg (updated Sep 6, 2024; DX11-era perf mode)](https://www.setup.gg/game/fortnite/performance-mode/)
- **Known Performance-mode bug:** Epic says the Ravenpool outfit "doesn't load properly when Performance Mode is used". A fix is planned — [Epic Help (excerpt)](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/gameplay-c-202300000001721/lmatha-la-ytm-thmyl-zy-ravenpool-bshkl-shyh-fy-fortnite-a202300000085501)
- **Launch-option fallback (official):** if the in-game switch fails, Epic's help article gives `-FeatureLevelES31` via Launcher > Manage > Launch Options — [Epic Help, "How do I enable performance mode in Fortnite?" (excerpt)](https://www.epicgames.com/help/c-202300000001636/a202300000013270). This is an Epic-documented launch argument, not a game-file modification.
- **Measured FPS, Performance vs DX12:**
  - Setup.gg (MEASURED, 2024, DX11-era Performance mode, RTX 4080 Super + 7800X3D, BR): DX12 Low 420-455+ FPS → Performance 700-750+ FPS, best case +78%. Claims "it's common for FPS to at least double on low-end PCs" (not measured) — [setup.gg](https://www.setup.gg/game/fortnite/performance-mode/)
  - ProSettings: RTX 5080, 1440p DLSS High ~180 FPS vs Performance ~620 FPS — (prior notes) [ProSettings GPU guide](https://prosettings.net/guides/fortnite-gpu/)
  - Epic's alpha announcement (OLD, ~Dec 2020/early 2021): A10-5745M APU 18 → 45 FPS; i5-8265U + UHD 620 (720p) 24 → 61 FPS — [Notebookcheck](https://www.notebookcheck.net/Epic-Games-announces-a-new-Performance-Mode-that-might-benefit-Fortnite-gameplay-on-older-PCs.510264.0.html); [GameRath](https://gamerath.com/guides/fortnite-performance-mode-settings)
  - Conflicting user anecdote (2024): one AnandTech user got ~30 FPS more with Epic DX12 settings than with Performance Low, with only 30-40% CPU/GPU use (underutilization). This is a single, unexplained report — [AnandTech forums, Feb 2024](https://forums.anandtech.com/threads/underutilization-of-hardware-in-fortnite.2617788/latest)
- **Competitive visibility note (OLD, ~2021):** a streamer said Performance-mode builds "resemble mobile graphics" and that he "cannot see his opponents through his builds" — [Sportskeeda / SypherPK](https://www.sportskeeda.com/fortnite/fortnite-season-5-got-secret-update-wreak-havoc-players-using-performance-mode-explains-sypherpk)
- **No RX 570 Performance-mode benchmark exists:** FrameCoach (estimate) says RX 570 ~62 FPS at 1080p "optimized", ~33 maxed, and "competitive players set this Off (Performance mode) for a massive FPS jump". Its 1440p ≈ 1080p figures look wrong — [TheFrameCoach RX 570](https://theframecoach.com/best-settings/amd-rx-570/fortnite). User run: "RX 570 Series + Ryzen 5 5500: 187 FPS avg / 114 1% low @1440p", settings unknown — [HowManyFPS](https://howmanyfps.com/benchmarks/fortnite/69e7af554d27e18fc9756fdb)
- **Memory-commit bug also present in Performance mode (D3D12 ES3.1)** since v42.10 — (prior notes) [UE forums](https://forums.unrealengine.com/t/pc-client-memory-commit-grows-140-kb-per-rendered-frame-since-v42-10-crashes-with-out-of-video-memory-at-700-000-frames-while-vram-is-mostly-free/2850990)

### Inferences
- **The best "looks good + high FPS" candidate** is Performance mode with Textures High (or Medium if VRAM spill persists), Meshes High, View Distance Medium/Far and 3D resolution 100% at native 1366x768. Textures mainly cost VRAM, not GPU time, in a mobile-feature-level renderer. Meshes High costs some GPU vertex work and CPU LOD work. The Performance-mode renderer has no TSR, so 3D res below 100% is just blurrier (simple upscale); keep 100%. ESTIMATE.
- **Expected FPS on this PC:** the iGPU (2.5x) and high-end (+65-78%) data bracket the gain. On an RX 570 at 768p with a Zen+ CPU, Performance mode plausibly reaches 100-140+ FPS average (ESTIMATE, not measured). CPU-side hitches from PSO compilation/streaming may shrink but not vanish. Performance mode has far fewer shaders, which is an inference.
- **Fallback test order:** DX12 tuned (Shadows Off/Low, Post Low, Effects Medium, View Distance Medium, Textures Medium, TSR High at 85-90%) vs Performance (Textures High, Meshes High, View Distance Medium). Measure each with PresentMon over equal match segments. Expect Performance to win on FPS and DX12 to win on looks.
- **Ban risk:** none. Both are official menu options. `-FeatureLevelES31` is an Epic-documented launch option.

### Gaps
- No measured DX12-vs-Performance numbers on RX 570/580/1050 Ti/1060 in 2025-2026, and no 1% low data for Performance mode on any GPU.
- The exact list of Meshes levels in v42-v43 (Low/High only, or Low/Medium/High) is not confirmed. Evetech's "High-Detail Models" toggle is unverified.
- No source quantifies the FPS cost of Meshes High vs Low, or Textures High vs Low, inside Performance mode.

## 3. Resolution tricks: 3D resolution %, custom/stretched resolutions, legality, setting method, 1366x768 vs 1280x720

### Takeaway
3D resolution is the official, safe render-scale knob (100% recommended by Epic, lowered in 10% steps). In DX12 it pairs with TSR upscaling; in Performance mode it is a plain upscale. Stretched/custom resolutions are not an in-game option. They need a GameUserSettings.ini edit, a GPU-driver custom resolution and GPU scaling.

Epic banned stretched resolutions in Arena/tournaments in April 2019 and locked vertical FOV. No current (2025-2026) Epic rule statement was found. Vendor/guide sites claim pros use 1600x1080/1728x1080/1440x1080 in 2026. No source reports bans for it, and no reliable source measures an FPS gain beyond pixel count.

For this PC, lowering 3D resolution at native 1366x768 is cleaner than 1280x720 or stretched. It keeps the HUD sharp and avoids monitor rescaling blur.

### Cited Findings
- **Epic: 3D resolution** start at 100%, lower "by 10% steps if FPS is short" — [Epic Store 2026 guide (excerpt)](https://store.epicgames.com/news/fortnite-on-pc-best-settings-for-competitive-play-in-2026?lang=en-US). Lowering 3D resolution "makes the image blurry and harder to read" — [GameRath](https://gamerath.com/guides/fortnite-performance-mode-settings). **OLD (2019):** keep 100%, 90% acceptable, 75% minimum; 720p display resolution "a solid compromise" — [esportstales, Oct 2019](https://www.esportstales.com/fortnite/how-to-increase-fps-video-options-gameusersettings)
- **TSR at 768p:** below 50% "should only be considered" for >4K outputs; TSR convergence slows at lower resolution and frame rate — (prior notes) [UE docs, TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine)
- **Stretched-resolution ban (OLD, April 3, 2019):** Epic announced stretched resolutions banned from competitive Arena mode and in-game tournaments, still allowed in normal play, with "vertical field of view ... locked regardless of resolution" (Kotaku paraphrase; Epic's exact text not in the article) — [Kotaku](https://kotaku.com/epic-bans-stretched-screen-resolutions-from-fortnite-to-1833791581); [Upcomer](https://upcomer.com/epic-bans-stretched-resolution-fortnite-competitive-modes); [Dot Esports, pros wanted it reverted](https://dotesports.com/fortnite/news/why-fortnite-pro-players-want-epic-to-revert-the-stretched-resolution-changes)
- **Current status (conflicting, LOW reliability):** AlphaRes (a tool vendor selling a stretched-res fix) claims "Epic Games has never restricted stretched resolution in any Fortnite competitive format, including FNCS, Cash Cup...". This conflicts with the 2019 Arena/tournament ban — [AlphaRes 2026 list](https://alphares.org/fortnite-pro-stretched-resolution-list-2026/). One blog claims official competitive playlists "force 16:9" (unverified) — [gamertagmythras](https://gamertagmythras.com/blog/fortnite/fortnite-stretched-resolution-guide). The same vendor says 1600x1080 is "the modal pick across the FNCS bracket" — [AlphaRes](https://alphares.org/fortnite-pro-stretched-resolution-list-2026/). ProSettings: ~80% of the 341 tracked pros play 1920x1080 — [ProSettings options guide](https://prosettings.net/guides/fortnite-options/)
- **How it's set:**
  - Edit `GameUserSettings.ini` in `%localappdata%\FortniteGame\Saved\Config\WindowsClient` (ResolutionSizeX/Y and LastUserConfirmedResolutionSizeX/Y).
  - Create the custom resolution in Radeon Software, enable GPU Scaling with "Full panel" scaling, then set the resolution in Windows.
  - ProSettings also advises marking the file Read-Only. A reader reports Fortnite still reverts to the in-game resolution.
  - Sources: [ProSettings stretched-res guide, Jan 9, 2024](https://prosettings.net/blog/how-to-use-stretched-resolution-in-fortnite); [TheSpike 2026 guide](https://www.thespike.gg/fortnite/beginner-guides/how-to-get-stretched-resolution)
- **Patches reset it:** "Fortnite resets stretched resolution after most patches" — [AlphaRes (vendor, LOW)](https://alphares.org/best-stretched-res-for-fortnite-low-end-pc/). The edits are "overwritten by patches" and "the easiest way to break your settings" — (prior notes) [Sportskeeda](https://www.sportskeeda.com/fortnite/why-fortnite-still-stretched-resolution-likely-never-will)
- **FPS effect:** ProSettings says framerate "can" increase because fewer pixels are rendered, gives no benchmark, and credits a placebo effect for some players — [ProSettings](https://prosettings.net/blog/how-to-use-stretched-resolution-in-fortnite)

### Inferences
- **Native 1366x768 + lower 3D resolution beats 1280x720 or stretched on this monitor.** Fortnite's 3D resolution scales only the 3D scene (UE behavior), so the HUD/text stays at native. A 1280x720 output must be rescaled by the GPU or monitor to 1366x768, which blurs everything, including the HUD, for only −12% pixels. 3D res 90% gives −19% pixels with TSR reconstruction. ESTIMATE based on pixel math, not measured.
- **Stretched 4:3 (e.g. 1024x768) on a 1366x768 panel** gives −25% pixels. Because Epic locks vertical FOV, it narrows horizontal FOV (you see less to the sides) and stretches models. GPU-side gain is at most the pixel reduction, and nothing on the CPU side, where the hitches are.
- **Stretched needs:** a manual .ini edit (which project rule 8 says must not be made read-only), a persistent Adrenalin custom resolution and GPU-scaling change (needs approval), patch-time resets, and an unresolved competitive-legality question. Low value, medium hassle. Ban risk for normal play appears low (no ban reports found), but tournament/ranked rules are unconfirmed.
- **Performance mode has no TSR:** any 3D res below 100% is a raw upscale and visibly softer. In Performance mode, keep 100% and lower Meshes/Textures/View Distance first, as Epic and GameRath advise.
- **Dynamic 3D Resolution** (DX12) could hold a target FPS by dropping render scale under load. ProSettings advises Off because of inconsistency. At 768p, dips would get very blurry. Worth a test only if the average is close to target. ESTIMATE.

### Gaps
- No current (2025-2026) official Epic statement on stretched-resolution legality in FNCS/Ranked/Cash Cups was found. The 2019 ban may or may not still be enforced.
- No measured FPS comparison of 1366x768 vs 1280x720 vs 3D-res % in Fortnite.
- No source confirms whether 1366x768-class panels accept a 1024x768 custom resolution cleanly via AMD GPU scaling.

## 4. GameUserSettings.ini edits: common keys, Epic's stance, overwrite behavior, read-only

### Takeaway
The only semi-official Epic statement found is from 2017 (Epic Lead Programmer Michael Noland, quoted secondhand). Only GameUserSettings.ini is meant to be user-modifiable, its settings "are all exposed in the Options menu anyways", and editing other .ini files "was not intended" and was addressed in patch 1.7.2 (Oct 2017).

Epic's current help center tells users to *uncheck* Read-Only on GameUserSettings.ini when settings don't save. So read-only is contrary to Epic's guidance, as well as banned by the project rules.

No source reports a ban for editing GameUserSettings.ini. Engine.ini/other .ini cvar tweaks are likely ignored since 2017, and are risky and out of scope.

### Cited Findings
- **Noland quote (2017, secondhand, original not verified):** "Only the settings in GameUserSettings.ini (resolution, window mode, etc...) are meant to be modifiable, and they are all exposed in the Options menu anyways. Being able to modify other ini files was not intended and is addressed in the upcoming 1.7.2 patch." (esportstales dates 1.7.2 to Oct 17, 2017) — [esportstales, Oct 2019](https://www.esportstales.com/fortnite/how-to-increase-fps-video-options-gameusersettings)
- **Epic Help, "What do I do if Fortnite doesn't save my settings?":** "Navigate to FortniteGame\Saved\Config\WindowsClient. Right-click GameUserSettings.ini, and then click Properties. Uncheck the Read-Only checkbox." (excerpt) — [Epic Help](https://www.epicgames.com/help/fortnite-battle-royale-c-34254770/a22311370)
- **OLD guide advice (2019):** mark the file Read-Only after manual edits, otherwise "it will be overwritten as soon as you start the game". If corrupted, delete or move it and use Verify — [esportstales](https://www.esportstales.com/fortnite/how-to-increase-fps-video-options-gameusersettings). This conflicts with the Epic Help page above.
- **Patches overwrite edits:** (prior notes) [ProSettings](https://prosettings.net/blog/how-to-use-stretched-resolution-in-fortnite); [Sportskeeda](https://www.sportskeeda.com/fortnite/why-fortnite-still-stretched-resolution-likely-never-will)
- **Third-party "settings changer" tools** that rewrite GameUserSettings.ini exist (e.g. a SourceForge "Fortnite Multi-Settings Changer"), with unverified safety — [SourceForge listing](https://www.sourceforge.net/projects/fortnite-resolution-changer). These fall under project rule 5 (no miracle tools).
- **Epic itself ships latency cvars** (`r.D3D12.MaximumFrameLatency=1` since v42.10) — (prior notes) [UE forums](https://forums.unrealengine.com/t/pc-client-memory-commit-grows-140-kb-per-rendered-frame-since-v42-10-crashes-with-out-of-video-memory-at-700-000-frames-while-vram-is-mostly-free/2850990)

### Inferences
- **Keys commonly edited, and their status (my knowledge of UE's GameUserSettings format; not verified against the v43 file — read the file read-only to confirm):**
  - `ResolutionSizeX/Y` and `LastUserConfirmedResolutionSizeX/Y`: custom/stretched res.
  - `FrameRateLimit`: a float. Custom values such as 60 or 72 may or may not be honored or re-clamped to menu values.
  - `bUseVSync`.
  - `sg.ResolutionQuality` (3D res %), `sg.ViewDistanceQuality`, `sg.ShadowQuality`, `sg.TextureQuality`, `sg.EffectsQuality`, `sg.PostProcessQuality`, `sg.FoliageQuality`, `sg.AntiAliasingQuality`.
  - `bShowGrass` (already False here).
  - `bDisableMouseAcceleration`.
  - `PreferredRHI` / feature level: the rendering mode is better set in-menu.
  - Out-of-range `sg.*` values (e.g. below 0 or above the menu max) are typically clamped by UE scalability. No source shows they give gains in Fortnite.
- Since Noland says the file holds only menu-exposed settings, hand edits give little beyond what the menu offers. The exceptions are a non-menu resolution and a non-menu FPS cap value. Both get overwritten on patches unless read-only, and read-only is forbidden by project rule 8 and contradicts Epic Help.
- **Ban risk:** editing GameUserSettings.ini is low risk (Epic intends it to be user-modifiable). Engine.ini/Game.ini/other .ini edits were deliberately blocked in 2017. Even if not bannable, they fall under the project's "modify game files" and "miracle tweak" prohibitions.
- **Reversibility:** back up GameUserSettings.ini before any menu change, as the restore point for all settings. Restore by copying back or by "Reset" in the menu.

### Gaps
- No primary-source (Epic) link for the Noland quote; only the secondhand esportstales citation.
- No 2024-2026 Epic statement on config-file editing and bans.
- Not verified whether v43 honors custom `FrameRateLimit` values (e.g. 60.000000 vs menu steps) or custom resolutions in exclusive fullscreen.

## 5. Frame cap, VSync, "Low Input Latency" mode on a 60 Hz monitor

### Takeaway
Fortnite's in-game limiter goes up to 360 FPS plus Unlimited. Epic says VSync must be off to run above or below the monitor refresh, and the lobby is capped at 60/120 depending on window/rendering mode. Epic's guide says Unlimited, or match refresh if tearing appears.

On a 60 Hz non-FreeSync monitor, frames above 60 only reduce input latency and add more, smaller tear lines; they don't add visible smoothness. No controlled Fortnite test of 60 vs 120 caps on 60 Hz was found.

"Low Input Latency mode" as a Fortnite option could not be confirmed from 2025-2026 sources. Since v42.10 Epic forces `r.D3D12.MaximumFrameLatency=1`, which already does what driver-level low-latency modes do. AMD Anti-Lag 2 support in Fortnite is unconfirmed and would not apply to Polaris anyway (Anti-Lag 2 supports RDNA1+).

### Cited Findings
- **Epic Help (excerpt):**
  - Turn V-Sync off in Display, then pick a Frame Rate Limit. UNLIMITED removes the limit.
  - "the highest limit available in Fortnite's in-game settings is 360 FPS".
  - "if you would like to set your FPS to a number higher or lower than your monitor's refresh rate, you will need to turn off V-Sync".
  - In the lobby, FPS is limited to 60 or 120 depending on window and rendering mode.
  - Source: [Epic Help, "How do I adjust my FPS in Fortnite if it is locked or capped?"](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/technical-support-c-202300000001719/how-do-i-adjust-my-fps-in-fortnite-if-it-is-locked-or-capped-a202300000010554)
- **Menu values (third party):** 30, 60, 120, 144, 165, 240, Unlimited (Epic adds 360) — [Cyberpost](https://cyberpost.co/what-is-the-max-fps-in-fortnite/)
- **Epic 2026 guide:** Unlimited; if tearing, match the monitor's refresh rate. VSync off, with FreeSync/G-Sync for tearing. Fullscreen to cut input lag — [Epic Store guide (excerpt)](https://store.epicgames.com/news/fortnite-on-pc-best-settings-for-competitive-play-in-2026?lang=en-US). Same advice: [ProSettings](https://prosettings.net/guides/fortnite-options/); [jeu.video, Aug 2026](https://jeu.video/en/guide/fortnite-pc-competitive-settings-2026)
- **60 Hz-specific advice (blogs, conflicting, LOW reliability):**
  - Cap at 120 on a 60 Hz monitor "to reduce input lag" — [Blix](https://blix.gg/?p=21178)
  - Cap at 59 or 58 for consistency — [Geekchamp](https://geekchamp.com/?p=695232)
  - Intel: a 60 Hz monitor "only refreshes the image onscreen 60 times per second, so you won't benefit from reaching over 60 FPS" — [Intel, How to Improve Your Fortnite FPS](https://intel.com/content/www/us/en/gaming/resources/how-to-improve-fps-in-fortnite.html)
- **OLD (2019):** "match your monitor refresh rate"; unlocking "may cause overheating" — [esportstales](https://www.esportstales.com/fortnite/how-to-increase-fps-video-options-gameusersettings)
- **"Low Input Latency Mode" in Fortnite:** only ~4-year-old YouTube videos mention it, one titled "Why Fortnite REMOVED This Popular Setting! (Low Input Latency Mode)". No Epic patch note was found — [YouTube](https://www.youtube.com/watch?v=cCPvxzxxTmk); [YouTube](https://www.youtube.com/watch?v=TnvvAlTgqaA)
- **Epic-set frame latency:** v42.10 added `r.D3D12.MaximumFrameLatency=1` and a frame-latency waitable object — (prior notes) [UE forums](https://forums.unrealengine.com/t/pc-client-memory-commit-grows-140-kb-per-rendered-frame-since-v42-10-crashes-with-out-of-video-memory-at-700-000-frames-while-vram-is-mostly-free/2850990)
- **AMD Anti-Lag 2** is game-integrated (not driver-only) and supports RDNA1 (RX 5000) and newer — [AMD GPUOpen Anti-Lag 2](https://gpuopen.com/anti-lag-2/); [AntiLag2 SDK](https://github.com/GPUOpen-LibrariesAndSDKs/AntiLag2-SDK). No source confirms Fortnite integration. The old driver Anti-Lag listed Fortnite before Anti-Lag 2 — [igorslab](https://igorslab.de/en/?p=243246)

### Inferences
- **The 120 FPS goal on a 60 Hz monitor** buys input latency, not motion smoothness. At 120 FPS, the newest frame at scanout is ≤8.3 ms old vs ≤16.7 ms at 60 (arithmetic), and tear lines are smaller. On this PC the bigger perceptual problem is the 1% low (~43) and >100 ms hitches. A stable 60 that never drops may *feel* smoother than an unstable 64-120. ESTIMATE / reasoning, not measured.
- **Cap options to test** (all in-menu, reversible, zero ban risk):
  - **(a) 60 cap, VSync off:** lowest GPU/CPU heat and power. Frametimes are consistent if the PC sustains 60. Tearing persists.
  - **(b) 120 cap, VSync off:** lowest latency, more tearing.
  - **(c) VSync on:** no tearing, but adds latency and falls to 30-ish when FPS drops below 60, unless the driver uses triple buffering. Not recommended by any source.
  - There is no 58/59 option in the menu. That would need a custom `FrameRateLimit` in the .ini (unverified, gets overwritten) or Radeon Chill/FRTC in the driver (outside this scope).
- **With MaximumFrameLatency=1 already forced by Epic,** a separate in-game "low latency" toggle (if present) or the driver Anti-Lag adds little. The existing "Low Input Latency mode" entry in the person's settings should be identified in the menu before judging it.
- A frame cap below what the PC can reach leaves CPU idle time, which lowers CPU temperature. That matters on a Zen+ chip that was throttling. It does not prevent PSO/streaming hitches.

### Gaps
- No controlled Fortnite measurement of input latency or frametime consistency at 60 vs 120 cap on a 60 Hz panel.
- Could not identify the exact current Fortnite "Low Input Latency" option (name, version added, what it does). It may be the NVIDIA Reflex entry (NVIDIA-only) or something else. This needs a read-only look at the menu or GameUserSettings.ini.
- Whether Fortnite's limiter accepts non-menu values from the .ini is unverified.

## 6. Everything else: HUD, replays, notifications, cosmetics, sound, multithreaded rendering, Creative/UEFN

### Takeaway
No reliable source quantifies FPS effects of HUD, replay, notification, sound or cosmetic options in current Fortnite.
- No in-game option hides other players' cosmetics for performance. The "Hide Sprites" option affects only your own view.
- Replay recording, CPU/GPU crash debugging, Latency Markers and Report Performance Stats are the background-cost options worth turning off.
- 3D Headphones and Visualize Sound Effects are recommended for competitive play, with no known FPS cost.
- Creative/UEFN maps vary with each creator's content and can be much heavier or lighter than BR. No source quantifies this.

### Cited Findings
- **No "hide others' cosmetics" performance option** was found. "Hide Sprites On My Back" (Game tab) hides your own Sprite, and "your equipped Sprite remains visible to other players" — [TheSpike, how to hide sprites](https://www.thespike.gg/fortnite/beginner-guides/how-to-hide-sprites). Other related options are about names or emotes: "Hide Other Display Names On Your Stream" — [Alviran 2026](https://alviran.net/blog/fortnite-anonymous-mode-hide-display-names-guide-2026/); hide "Confrontational" emotes — [Dexerto](https://www.dexerto.com/fortnite/how-to-hide-confrontational-emotes-in-fortnite-2659187/)
- **Report Performance Stats:** "does nothing useful in-game" → Off. **Latency Markers:** Off. **Use CPU Crash Debugging:** Off "to avoid performance issues" — [ProSettings](https://prosettings.net/guides/fortnite-options/)
- **Audio:** enable 3D Headphones and Visualize Sound Effects for competitive play. No performance data — [jeu.video, Aug 2026](https://jeu.video/en/guide/fortnite-pc-competitive-settings-2026)
- **Multithreaded rendering (OLD, 2019):** "Allow Multithreaded Rendering: On, so the game can use more CPU cores" — [esportstales](https://www.esportstales.com/fortnite/how-to-increase-fps-video-options-gameusersettings). Current presence unconfirmed (see section 1).
- **Creative video players:** Creative maps can include video player devices — [Epic dev docs](https://dev.epicgames.com/documentation/fortnite/using-video-player-devices-in-fortnite-creative). No performance data.
- **Testing method:** enable the FPS display, change one setting at a time, and test in Creative or Arena Boxfights — [jeu.video](https://jeu.video/en/guide/fortnite-pc-competitive-settings-2026)

### Inferences
- **Replays:** Fortnite's "Record Replays" (Game settings) writes match replay data during play. On a CPU-limited, hitch-prone PC with limited RAM, turning it off is a cheap, reversible test. Any FPS effect is likely small (ESTIMATE, 0-2%; no source).
- **UE5 DX12 rendering is always multithreaded** (RHI/render threads), so a "multithreaded rendering" toggle, if it exists, matters mostly for the Performance/ES3.1 path. Leave it On if present. ESTIMATE, no current source.
- **Testing in Creative** (as jeu.video suggests) is repeatable. But BR matches have more players, cosmetics streaming and PSO variety, which is where this PC's CPU hitches occur. Final validation must happen in real BR matches.
- **Ban risk** for everything in this section: none (official menu options). Reversibility: instant via menu.

### Gaps
- No source on the FPS cost of: Record Replays, HUD scale/elements, notifications, kill feed, Sound Visualization, 3D Headphones, "Allow Video Playback" (existence unconfirmed), or cosmetic streaming in v42-v43.
- No data on how much heavier typical UEFN/Creative maps are than BR on low-end GPUs.
