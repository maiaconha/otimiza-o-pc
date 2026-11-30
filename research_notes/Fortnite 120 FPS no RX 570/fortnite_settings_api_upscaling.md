# Fortnite (UE5, 2025-2026): per-setting cost, rendering API and upscaling on RX 570-class GPUs at 1366x768

Research date: 2026-11-10. Current client per a UE forum report: v43.00 (CL-59596594), see VRAM section. Many Epic help pages (epicgames.com/help) and the UE tech blog returned HTTP 403 to the fetch tool; facts from them come from search-result excerpts of the official page and are marked "(excerpt)". Third-party "settings guide" and "FPS calculator" sites are low-reliability and are marked as such.

## 1. Per-setting FPS cost (GPU-heavy vs CPU-heavy), benchmarks on RX 570/580/GTX 1060/1650-class GPUs (2024-2026)

### Takeaway
No independent, controlled per-setting benchmark of current (Chapter 6/7, v40+) Fortnite on RX 570/580/1060/1650 was found. The best available numbers come from low-authority guide sites and FPS calculators. They agree on the ranking: Shadows, then Lumen GI/Reflections, Nanite and Virtual Shadow Maps cost the most GPU time. View Distance costs CPU more than GPU. On the RX 570 (no hardware ray tracing), Lumen has not been selectable since v40.00, so GI and Reflections are the cheap non-Lumen paths anyway.

### Cited Findings
- **Lumen no longer available on non-HWRT GPUs since v40.00 (reported May 3, 2026).** The Hardware Ray Tracing toggle was removed and users say the update "unified the ray tracing and nanite rendering paths". On non-HWRT GPUs (an RX 5700 XT in the report), Nanite runs but Lumen GI and Lumen Reflections are unavailable: GI is forced to "Ambient Occlusion" and Reflections to "Screen Space". The logs show `r.Lumen.DiffuseIndirect.Allow:0` and `r.Lumen.Reflections.Allow:0`, and presets jump from Medium to Custom, skipping High and Epic. Epic bug ticket FORT-1097660 moved to "Ready for QA" on July 15, 2026, with no technical reply from Epic staff. — [UE forums, "Fortnite v40.00 regression: Lumen GI/Reflections unavailable on non-HWRT GPUs"](https://forums.unrealengine.com/t/fortnite-v40-00-regression-lumen-gi-reflections-unavailable-on-non-hwrt-gpus-software-lumen-path-appears-blocked/2719652)
- **Historical feature gating (Chapter 4 launch, Dec 4, 2022):** DX12 became the default rendering mode on PCs with "certain higher-end GPUs". Hardware RT required Nanite plus a Lumen option at High or Epic. Epic's recommended specs for these features were an NVIDIA RTX 2080 or AMD RX 5700 or newer. Lumen GI/Reflections at High/Epic were the Lumen tiers. — [Fortnite news, "Drop into the next generation of Fortnite Battle Royale, powered by Unreal Engine 5.1"](https://fortnite.com/news/drop-into-the-next-generation-of-fortnite-battle-royale-powered-by-unreal-engine-5-1) (excerpt)
- **Nanite minimum GPU:** "AMD: GCN-generation cards or newer" (the RX 570 is GCN 4 / Polaris, so it qualifies on paper), with an RX 5700 or newer recommended. — [Fortnite news, UE 5.1 post](https://fortnite.com/news/drop-into-the-next-generation-of-fortnite-battle-royale-powered-by-unreal-engine-5-1?lang=en-US) (excerpt). A Ginx guide instead lists RTX 2080 / RX 5700 as the *minimum* (conflict) — [Ginx](https://ginx.tv/en/fortnite/next-gen-pc-specs). UE5 Nanite needs 64-bit atomics on DX12/Vulkan, and an older UE thread reports Nanite stopped working on an RX 580 with driver 22.4.1 — [UE forum, "Nanite on RX 580 Not working"](https://forums.unrealengine.com/t/nanite-on-rx-580-not-working/522470) (excerpt, no resolution seen).
- **Per-setting percentages from guide sites (LOW reliability; test GPUs and resolutions mostly unstated, figures conflict):**
  - Shadows off: "up to 53% more FPS", attributed to unverifiable "Hone / FRAMESYNC LABS" benchmarks. Other guides say +15-25% or "20-30 FPS".
  - Lumen GI off: "up to 50% more FPS".
  - One 2024 guide: Nanite off +97%, Virtual Shadow Maps off +39%, Lumen GI off +31%.
  - View Distance is "a CPU cost, not a GPU one" and costs only "~5 FPS".
  - Performance Mode gives "more than double FPS" vs DX12 (another guide says +40%).
  - Sources: [IQON](https://iqondigital.com/learn/games/optimize-fortnite-performance), [FrozenTweaks](https://frozentweaks.com/guides/fortnite-fps-boost), [MissOutPC](https://missoutpc.com/en/optimization/fortnite/), [PCOptimizedSettings 2024](https://pcoptimizedsettings.com/fortnite-optimization-guide-best-settings-for-240-fps-on-pc-2024/), [GameBoost](https://gameboost.com/blog/best-fortnite-graphics-settings). The search tool aggregated these, and exact per-site attribution of each number was not verified.
- **GTX 1080 Ti with an "optimized preset" vs maxed (guide site):** 1440p 49 → 65 FPS, 4K 28 → 60 FPS, but 1080p 82 → 81 FPS. At 1080p this card was not GPU-limited. — [TheFrameCoach, GTX 1080 Ti](https://theframecoach.com/best-settings/nvidia-gtx-1080-ti/fortnite)
- **Scale of the DX12 vs Performance gap (very different GPU):** RTX 5080 at 1440p with DLSS and High: ~180 FPS. Same GPU in Performance mode: ~620 FPS. Performance mode disables advanced features and upscalers (TSR, DLSS, XeSS). — [ProSettings, Best GPU for Fortnite](https://prosettings.net/guides/fortnite-gpu/)
- **RX 570/580 numbers are estimates or unlabeled user submissions, not controlled tests:**
  - CheckFPS (estimate) for RX 570 4 GB: ~42 FPS at 1080p Ultra, ~54 FPS at High — [CheckFPS RX 570 4GB](https://checkfps.io/pt/calculadora-fps/fortnite/rx-570-4gb).
  - CheckFPS (estimate) for RX 580 4 GB at 1080p: 47 Ultra / 61 High / ~102 Low — [CheckFPS RX 580 4GB](https://checkfps.io/en/fps-calculator/fortnite/rx-580-4gb).
  - FrameCoach (estimate): RX 570 ~62 FPS at 1080p "balanced" — [TheFrameCoach RX 570](https://theframecoach.com/can-run/amd-rx-570/fortnite).
  - HowManyFPS user submission: "RX 580 Series" + Ryzen 7 3700X, 1080p, 130 FPS avg / 104 FPS 1% low, with settings and render mode not stated — [HowManyFPS](https://howmanyfps.com/benchmarks/fortnite/69fb7248be6ab68a169dd951).
- **UE4-era data (Chapter 2, ~2019-2020, NOT current):** the RX 580 / GTX 1060 offer "a reasonable performance increase" over the RX 570, and at 1440p the RTX 2080 Ti was only 41% faster than the RX 570 (CPU-limited). — [TechSpot, Fortnite Chapter 2 GPU Benchmark Update](https://www.techspot.com/review/1928-fortnite-chapter-2-benchmarks)
- **Competitive/optimizer consensus:** shadows off, Lumen GI off and ray tracing off, "even on powerful hardware" — [ProSettings options guide](https://prosettings.net/guides/fortnite-options/) and the guide sites above.
- **Optimizer tiers (Nov 2024, r/OptimizedGaming verified optimizer):** TSR Epic for "Optimized Quality", TSR Medium for "Balanced", and "Off, FXAA or TSR Medium" for Low. "Off & FXAA" does not reconstruct the image. — [r/OptimizedGaming Fortnite Optimized Settings (Nov 13 '24), via search excerpt](https://reddit.birdcat.cafe/r/OptimizedGaming/comments/1gqg6l7/fortnite_optimized_settings/lwzlrjb/?context=3)

### Inferences
- On the RX 570 since v40, "GI Medium" and "Reflections Medium" are already the non-Lumen paths (AO / screen-space reflections), so the expensive Lumen cost the guides measure does not apply. The remaining big GPU levers are Shadows, Post Processing, Effects, 3D resolution and TSR quality. Shadows is the most consistently cited single biggest GPU cost.
- View Distance and object/draw-call density are CPU-side costs, as are many effects/particles and Nanite-off LOD selection. With a throttled Zen+ CPU at ~2.76 GHz and 294 of 295 hitches CPU-side, lowering View Distance (High → Medium) is the main *in-game* lever that targets CPU frame time. Its visual cost is pop-in at range.
- The guide percentages come from mixed hardware (mostly modern GPUs at 1080p+). Applying them to an RX 570 at 768p is extrapolation. At 768p the GPU share of frame time is smaller, so CPU-bound scenes will gain less from GPU-setting cuts than the percentages suggest.
- Nanite: whether the RX 570 can enable it is not reliably documented. Even where it runs, guides report it as the single largest cost (+97% FPS when off), so leaving it off on a 4 GB Polaris card is the expected choice.

### Gaps
- No controlled 2025-2026 per-setting test (A/B per option with frametime and 1% low) on RX 570/580/GTX 1060/1650 at any resolution was found. Digital Foundry, Hardware Unboxed and TechSpot optimization guides for Chapter 5-7 were not found in searches.
- The CPU cost of Effects, Post Processing and Foliage (bShowGrass) on current builds is not documented anywhere I could find.
- I could not confirm what "Mesh Quality" or other Performance-Mode-specific options do now.

## 2. DirectX 11 vs DirectX 12 vs Performance Mode on Polaris (2025-2026)

### Takeaway
DirectX 11 no longer exists in Fortnite. Epic removed it from Rendering Mode in v40.10 (April 1, 2026). The choice is now DirectX 12 vs Performance Mode, which itself moved from DX11 to DX12 in v37.00 (Aug 7, 2025) and since v40.40 (May 14, 2026) "picks the best DirectX rendering path for a device". Performance Mode is the low-fidelity mobile-style renderer (D3D12 with feature level ES3.1). It typically gives much higher FPS but drops TSR and the UE5 feature set. No RX 570-specific DX12 vs Performance benchmark was found.

### Cited Findings
- **v37.00 (Aug 7, 2025):** "We're rolling out DirectX 12 Performance Mode on PC, as a replacement to the existing DirectX 11 Performance Mode." "The old Performance Mode remains available as a legacy option." The new mode offers "a performance increase and improved stability on certain configurations". To select it, go to Video Settings > Rendering Mode > Performance. In UEFN, the DX11 mode was renamed "Legacy Performance", and "Auto-Set Quality" became visible in Performance mode. — [Epic, 37.00 Fortnite Ecosystem Updates and Release Notes](https://dev.epicgames.com/documentation/en-us/fortnite/37-00-fortnite-ecosystem-updates-and-release-notes)
- **v40.10 (April 1, 2026):** "The DirectX 11 option from the Rendering Mode setting under Video Settings has been removed." — [Epic, 40.10 release notes](https://dev.epicgames.com/documentation/en-us/fortnite/40-10-fortnite-ecosystem-updates-and-release-notes). Epic's help center confirms: "the DirectX 11 option has been removed from the Rendering Mode setting in Video Settings" — [Epic Player Support (excerpt)](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/gameplay-c-202300000001721/has-the-directx-11-option-been-permanently-removed-from-rendering-mode-in-fortnite-a202300000083887)
- **v40.40 (May 14, 2026):** Performance Mode "now picks the best DirectX rendering path for a device" — [Fortnite Wiki, Update v40.40 (excerpt; page not fetchable)](https://fortnite.fandom.com/wiki/Update_v40.40). This is secondary; it is consistent with the Epic notes above.
- **v42.20 (Sep 17, 2026):** a "GPU Crash Debugging" setting was added to Performance mode — [Epic, 42.20 release notes (excerpt)](https://dev.epicgames.com/documentation/fortnite/42-20-fortnite-ecosystem-updates-and-release-notes)
- **Performance Mode = D3D12 ES3.1:** a Nov 2026 bug report describes "Performance mode (D3D12 ES3.1)" — [UE forums memory-commit report](https://forums.unrealengine.com/t/pc-client-memory-commit-grows-140-kb-per-rendered-frame-since-v42-10-crashes-with-out-of-video-memory-at-700-000-frames-while-vram-is-mostly-free/2850990). Guides disagree on the equivalent launch flags (`-d3d12 -FeatureLevelES31` vs `-es31`) — [OnlyFarms launch options](https://onlyfarms.gg/wiki/fortnite/launch-options-what-does-it-mean) (low reliability).
- **Performance mode disables advanced rendering features and upscalers (TSR, DLSS, XeSS).** Gap example on an RTX 5080: 180 vs 620 FPS. — [ProSettings](https://prosettings.net/guides/fortnite-gpu/)
- **Stability notes:** Intel's support article (reviewed 08/14/2025) says Fortnite Performance Mode crashes randomly on Intel graphics, "most likely after playing multiple rounds in a row", and that DX12 does not crash — [Intel support 000101416](https://www.intel.com/content/www/us/en/support/articles/000101416.html). This is Intel-specific.
- **AMD anecdote (low reliability):** "a clean driver install plus Performance Mode resolves the worst DX12 stutter" on AMD cards — third-party guide, [Evetech](https://evezone.evetech.co.za/quick-bytes/fortnite-stuttering-fix-complete-solutions)

### Inferences
- For a 120 FPS target on an RX 570 + throttled Ryzen 5 1600 AF, Performance Mode is the only realistic path to ~120 FPS average. It is a much lighter renderer: mobile feature level, no TSR, and no UE5 features. The trade is a clear visual downgrade (simpler lighting, shadows and materials).
- DX12 "full" mode at 768p with tuned settings can likely be raised from 64 FPS but probably not to a stable 120 on this CPU. The 64 FPS average with 80-88% GPU busy suggests both GPU and CPU limits are close.
- The old DX11-vs-DX12 debate (and DX11 as a "fallback" for stutter, still recommended in some 2026 guides and forum replies) is obsolete for Fortnite now. Any advice to "switch to DX11" is outdated.
- Because Performance Mode is now DX12-based, it also uses PSOs and a DX12 shader cache. First-match compile stutter can apply to it too, though with far fewer and simpler shaders. This is an inference; no Epic text was found on it.

### Gaps
- No measured RX 570/580/Polaris comparison of DX12 vs DX12 Performance Mode (avg, 1% low, hitch counts) from 2025-2026 was found.
- I could not confirm whether "Legacy Performance" (DX11) survived v40.10 or was removed with the DX11 option. The Epic text says only "DirectX 11 option" was removed.
- I could not fetch the exact list of options available in Performance Mode today (e.g. mesh quality, texture quality, view distance).

## 3. Shader compilation / PSO precaching stutter in Fortnite DX12

### Takeaway
Epic says Fortnite DX12 precaches PSOs but still compiles new shaders in the first match after updates or cache clears. Fortnite BR compiles ~30,000 PSOs per match and uses ~10,000. Epic's own fix for runaway recompiling is to clear the GPU vendor's DX shader cache, then expect the first match to stutter again. Precaching "prevents most kinds" of shader stutter but not all. I found no Epic number for how many matches it takes to settle; Epic's wording is the "first match".

### Cited Findings
- **Fortnite PSO scale:** Fortnite Battle Royale "compila alrededor de 30 000 PSO para una partida y usa alrededor de 10 000 de ellos" (compiles ~30,000 PSOs for a match and uses ~10,000) — [Unreal Engine tech blog, "Game engines and shader stuttering: Unreal Engine's solution to the problem" (ES excerpt)](https://www.unrealengine.com/tech-blog/game-engines-and-shader-stuttering-unreal-engines-solution-to-the-problem?lang=es-ES)
- **What precaching covers:** PSO precaching was introduced experimentally in UE 5.2. It "has evolved a lot" and "prevents most kinds of shader compilation stutters", but precaching can be burdensome for large projects and "still leave gaps in the cache leading to hitches". Epic is still improving it. — [GamingOnLinux, Feb 2025](https://gamingonlinux.com/2025/02/epic-games-devs-talk-about-solutions-to-the-unreal-engine-stuttering-issues-in-games); [PC Gamer](https://pcgamer.com/hardware/graphics-cards/epic-talks-shop-about-stuttering-in-games-that-use-its-unreal-engine-and-offers-solutions-to-the-problem)
- **Fortnite loading-screen precaching (secondary, unconfirmed):** Epic lengthened Fortnite's loading screen to precache PSOs beforehand — [GamesHorizon](https://gameshorizon.com/news/epic-games-claims-to-have-fixed-pso-stutters-using-unreal-engine-5-2/)
- **Epic support article (pubDate 2026-10-02 in URL):** "your first match may still be stuttery, this is due to game client compiling new shaders". The article also warns that the "Fortnite client will try to repeatedly recompile DirectX shaders without stopping, which results in heavy stuttering while playing on DirectX 12". The fix is to clear the shader cache. For AMD: open `%LocalAppData%\AMD\DxCache` and delete the files, skipping files in use. — [Epic Help, "Fortnite stutters heavily and has below expected performance on DirectX 12" (excerpt)](https://www.epicgames.com/help/c-34254770/c-38015632/fortnite-stutters-heavily-and-has-below-expected-performance-on-directx-12-a11302262?pubDate=20261002); [mirror](https://www.epicgames.com/help/c-202300000001636/c-202300000001719/fortnite-stutters-heavily-and-has-below-expected-performance-on-directx-12-a202300000018050?lang=en-US)
- **Residual stutter (anecdotal):** "Fortnite does actually use precaching but it doesn't encompass everything that could be cached so there's always going to be some kind of stuttering" — [r/pcgaming comment, Feb 2025](https://redlib.ssps.io/r/pcgaming/comments/1ihks0j/game_engines_and_shader_stuttering_unreal_engines/mayodzl/?context=3)
- **Epic forum tutorial version of the PSO blog** (dated Sep 22, 2025) covers causes and best practices, but the fetched page contains no Fortnite-specific numbers — [UE forums tutorial](https://forums.unrealengine.com/t/tutorial-game-engines-shader-stuttering-ues-solution/2658912)

### Inferences
- The measured hitch profile (294/295 hitches >100 ms CPU-side, CPU ~265 ms vs GPU ~21 ms) is consistent with on-the-fly PSO/shader compilation or asset streaming/IO on the render/game thread, rather than a GPU limit. If hitches cluster in the first match after a game patch or driver update and drop in later matches, PSO compilation is the likely cause. If they persist match after match, the cache may be in the "repeated recompile" failure state Epic describes.
- Each Fortnite patch (weekly/biweekly) and each AMD driver update invalidates or extends the cache. Expect the first match after either to be worse. Measuring "before vs after" should skip the first match after a patch or driver change.
- Project rule 4 says regenerable caches only via official tools. The official in-driver option is AMD Adrenalin's "Reset Shader Cache" (Graphics > Advanced). That is my knowledge, not a fetched source. Epic's manual DxCache deletion is the Epic-documented alternative, and the next match will recompile.
- A throttled 6-core Zen+ CPU compiles PSOs slowly, so compile hitches will be longer on this PC than on modern CPUs.

### Gaps
- No Epic statement on how many matches are needed for the cache to "settle" beyond "first match".
- No source quantifies the effect of the AMD driver "Shader Cache" toggle (AMD optimized / on / off) on Fortnite DX12.
- I could not fetch the English Epic tech blog (HTTP 403). The Fortnite-specific numbers come from the Spanish-language excerpt.

## 4. VRAM: is 4 GB enough for Textures High at 768p; what reduces spill; does spill cause CPU-side hitches?

### Takeaway
No source quantifies Fortnite DX12 VRAM use by texture setting or resolution, or the cost of spilling into shared memory. Epic's own pages don't mention VRAM. Third-party guides (low reliability) say DX12 Fortnite is hard on cards with 4 GB or less and recommend lowering texture quality. A new, unrelated-but-relevant bug (since v42.10, Sept 2026) makes the client's committed memory grow ~130-160 KB per rendered frame, which matters for a 12 GB RAM PC.

### Cited Findings
- **Guides (low reliability):** DX12 uses more VRAM. Cards with "6GB or less" are "particularly vulnerable", and those with "4 GB or less" especially so. When VRAM fills, the GPU "may stall instead of gracefully offloading data", and low-VRAM GPUs "should avoid high-resolution textures". — [MacMyths (DX12 crashing guide)](https://macmyths.com/how-to-fix-directx-12-crashing-freezing-in-fortnite); [laptops251](https://laptops251.com/how-to-fix-directx-12-crashing-freezing-in-fortnite); [errorcodex](https://errorcodex.pages.dev/games/fortnite/fortnite_fortnite-stuttering-pc-performance-fix-guide.html)
- **Epic's DX12 stutter article does not mention VRAM or shared memory**, only shader caches — [Epic Help (excerpt)](https://www.epicgames.com/help/c-202300000001636/c-202300000001719/fortnite-stutters-heavily-and-has-below-expected-performance-on-directx-12-a202300000018050)
- **High Resolution Textures is a separate install option:** Epic: "High Resolution textures increase the file size for Pre-Download Streamed assets", and you can "uncheck High Resolution Textures to save space" — [Epic Help, Fortnite install size taking too much space (excerpt)](https://www.epicgames.com/help/c-202300000001636/c-202300000001719/fortnite-install-size-taking-too-much-space-a202300000009950)
- **Memory-commit growth bug since v42.10 (2026-09-03), still present in v43.00 (report dated Nov 5, 2026):**
  - The PC client's committed memory grows ~130-160 KB per rendered frame, in matches and in the lobby.
  - After ~700,000 frames (~95 min at 120 FPS) the game crashes with "Out of video memory trying to allocate a rendering resource" (D3D12 CreateCommittedResource E_OUTOFMEMORY), while VRAM use was only 4-7 GB of 24 GB.
  - Performance mode (D3D12 ES3.1) did not fix it.
  - Suspected trigger: v42.10 added `r.D3D12.MaximumFrameLatency=1` and a frame-latency waitable object.
  - Workaround: restart roughly every 90 minutes.
  - No Epic staff reply. The reporter's system was an i9-14900K, 48 GB RAM and an RTX 3090, so this is a single-system report.
  - Source: [UE forums, "PC client memory commit grows ~140 KB per rendered frame since v42.10..."](https://forums.unrealengine.com/t/pc-client-memory-commit-grows-140-kb-per-rendered-frame-since-v42-10-crashes-with-out-of-video-memory-at-700-000-frames-while-vram-is-mostly-free/2850990)

### Inferences
- At 768p, render targets are small (~1 MP), so most VRAM goes to textures, meshes/geometry and streaming pools. Texture quality is the setting most likely to cut dedicated VRAM use and the ~3.5 GB shared-memory spill. View Distance (more resident objects) and Nanite-off LOD meshes come second. This is general UE behavior, not a Fortnite-specific measurement.
- On a 12 GB RAM, single/flex-channel DDR4-2400 system, 3.5 GB of GPU data in shared system memory competes with the game and OS for RAM and bandwidth. When the GPU touches spilled resources over PCIe, frames can stall. If system RAM is also short, paging to disk produces long stalls. Paging shows up as CPU-side hitches in PresentMon, because the CPU/driver waits on residency and paging. So VRAM/RAM pressure is a plausible second cause of the CPU-side hitches, alongside PSO compilation. Reducing Textures High → Medium is the cheapest test.
- On the commit-growth bug: at ~64 FPS, 130-160 KB/frame ≈ 8-10 MB/s ≈ 30-37 GB of commit per hour (arithmetic from the report's figures). Commit is not necessarily resident memory, but on a 12 GB machine it raises pagefile use and commit-limit pressure. Worth checking: FortniteClient "Commit size / Private Bytes" at the start vs end of a match (read-only measurement), and whether hitch frequency increases with session length.

### Gaps
- No measured VRAM usage of Fortnite by texture setting (Low/Medium/High/Epic) at any resolution in 2025-2026.
- No source directly measured whether VRAM spill to shared memory causes CPU-side hitches in Fortnite specifically.
- I could not confirm whether the commit-growth bug reproduces on AMD GPUs or lower-RAM systems.

## 5. Upscaling at 1366x768: TSR modes, 3D resolution, FSR availability, TSR cost on Polaris

### Takeaway
FSR is not offered in Fortnite. Epic's help page lists TSR, DLSS, XeSS, FXAA, SMAA or TAA depending on hardware, and TSR requires DX12 (not Performance mode). At a 1366x768 output, TSR at 66-77% renders roughly 900x507 to 1050x590, which is very low input. The TSR docs say the spatial anti-aliaser needed to hide low resolution is off at the Low level and on from Medium up. Epic "carries a higher GPU cost", so Epic recommends High when the frame budget is tight. TSR's main cost (history update) scales with the *output* resolution, which is tiny at 768p.

### Cited Findings
- **FSR not available:** "AMD FidelityFX Super Resolution (FSR) is not currently available as an in-game option in Fortnite". The page lists "TSR, NVIDIA DLSS, Intel XeSS, FXAA, SMAA or TAA" depending on hardware, and says you must set Rendering Mode to DirectX 12 before choosing AA/upscaling. "If the selected method has a quality mode affecting 3D resolution, you can adjust it." — [Epic Help, How to enable Anti-Aliasing or Super Resolution in Fortnite on PC (excerpt)](https://www.epicgames.com/help/fortnite-battle-royale-c-34254770/technical-support-c-38015632/how-to-enable-anti-aliasing-or-super-resolution-in-fortnite-on-pc-a20987201)
- **SMAA** ("Subpixel Morphological Anti-Aliasing") was added in v37.00 (Aug 2025, listed in UEFN notes) — [Epic 37.00 notes](https://dev.epicgames.com/documentation/en-us/fortnite/37-00-fortnite-ecosystem-updates-and-release-notes)
- **TSR quality levels (`sg.AntiAliasingQuality` 0 Low / 1 Medium / 2 High / 3 Epic):**
  - Spatial anti-aliaser (`r.TSR.RejectionAntiAliasingQuality`): Medium and up.
  - History resurrection: Medium and up.
  - Flickering analysis (`r.TSR.ShadingRejection.Flickering`): High and up.
  - Reprojection field: High and up.
  - Nyquist history (`r.TSR.History.ScreenPercentage=200`): Epic and up. The doc contradicts itself, with a sample also setting it at High.
  - "The spatial anti-aliaser is essential to hiding lower rendering resolution", and it is on by default except at Low.
  - Epic scalability "carries a higher GPU cost"; use High if the frame budget is tight.
  - Source: [UE docs, Temporal Super Resolution](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine)
- **TSR cost numbers (UE docs):**
  - Valley of the Ancient: ~0.79 ms at 100% screen percentage vs ~0.43 ms at 50% (hardware not named).
  - Fortnite Chapter 4 on PS5/Xbox Series X: effective TSR cost 1.5 ms, critical path 1.1 ms, with async compute saving ~0.1 ms on average.
  - "The History Update is the most expensive pass", because it runs at display resolution.
  - Below 50% screen percentage "should only be considered" for >4K outputs or exceptional console cases.
  - TSR "works on any SM5 and later capable GPU". 16-bit packed math optimizations target RDNA consoles.
  - Convergence: at 50% and 60 Hz, TSR needs ~66.6 ms to reach one sample per pixel (133 ms at 30 Hz), so convergence slows at lower resolution and frame rate.
  - Source: [UE docs, TSR](https://dev.epicgames.com/documentation/en-us/unreal-engine/temporal-super-resolution-in-unreal-engine)
- **Community tiering (Nov 2024):** TSR Epic = "Optimized Quality", TSR Medium = "Balanced", "Off, FXAA or TSR Medium" = Low. "Off & FXAA does not reconstruct the image." — [r/OptimizedGaming (excerpt)](https://reddit.birdcat.cafe/r/OptimizedGaming/comments/1gqg6l7/fortnite_optimized_settings/lwzlrjb/?context=3)
- **DLSS history (context):** removed at Chapter 4 launch and later restored — [Prima Games](https://primagames.com/news/fortnite-chapter-4-graphics-update); [Epic Help](https://www.epicgames.com/help/en-US/c-Category_Fortnite/c-Fortnite_TechnicalSupport/how-to-enable-nvidia-dlss-and-reflex-in-fortnite-a000092415). Irrelevant for AMD.

### Inferences
- At a 1366x768 output, TSR's display-resolution passes are ~1/8 the pixels of 4K. TSR High's own cost on an RX 570 is probably around 1 ms or less, which is small relative to a 15.6 ms (64 FPS) frame. This is extrapolated from the UE doc numbers, not measured on Polaris. The bigger lever is the 3D resolution percentage, which scales every other GPU pass.
- **Visual expectation at 768p:**
  - 66-77% (≈900x507 to 1050x590 input) will look noticeably soft and shimmer more on foliage and thin geometry. TSR has few input pixels to work with, and the docs' "approaches native 4K from 1080p" claim does not transfer to sub-600p inputs.
  - 85-90% plus TSR High (or Medium) is a more acceptable compromise at 768p.
  - Running at 120 FPS helps TSR converge about twice as fast as at 60 FPS.
- TSR Medium vs High: Medium keeps spatial AA and history resurrection but drops flicker analysis and the reprojection field. Expect more foliage and fine-detail flicker for a small GPU saving. TSR Low drops spatial AA and is the worst for low-resolution inputs.
- FXAA/SMAA at 100% removes the TSR cost but gives an aliased or softer image with no reconstruction. With a CPU-limited, hitch-limited frame, switching AA saves little CPU time; the AA choice mainly affects GPU frame time.
- Since the hitches are CPU-side, lowering 3D resolution or TSR quality will raise average FPS (the GPU is 80-88% busy) but will not remove the >100 ms CPU hitches.

### Gaps
- No measured TSR cost (ms) on Polaris/RX 570 or at 1366x768 output.
- No visual comparison of TSR at 66/77/85% at 768p in Fortnite.
- Whether Fortnite still exposes TSR "Low" in the menu (vs Medium/High/Epic only) was not confirmed from an Epic source.

## 6. "Pre-download streamed content/assets": size, effect on stutter, location

### Takeaway
The Epic Games Launcher option "Pre-download Streamed Assets" (Cosmetic Streaming) has been intentionally removed; Epic's help center says its absence "is intended". I found no reliable source for a current in-game equivalent. Pages claiming a toggle under "Advanced Graphics" are low-quality SEO sites. Its size was "nearly as much space as the game itself" (Aug 2025). It could reduce cosmetic-asset loading hitches, but it was never a guaranteed FPS or stutter fix.

### Cited Findings
- **Removed from the launcher on purpose:** "the Pre-download streamed assets option is missing from the Fortnite options on the Epic Games launcher. This is intended." — [Epic Help, "Why can I not find the 'Pre-download Streamed Assets' option for Fortnite?" (excerpt)](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/technical-support-c-202300000001719/fortnite-a202300000080378)
- **Old method (outdated):** to disable Cosmetic Streaming, go to Launcher library > Fortnite "..." > Options > check "Pre-download Streamed Assets" > Apply — [Epic Fortnite Help, older article (excerpt)](https://fortnitehelp.epicgames.com/help/en-US/technical-support-c90/general-support-c91/a000085683)
- **Size:** pre-downloading streamed assets "requires nearly as much space as the game itself" — [VideoGamer, Aug 2025 (thin client article, excerpt)](https://www.videogamer.com/news/fortnite-thin-client-release). Epic does not publish one universal size; it depends on the High Resolution Textures option — [Epic Help, install size (excerpt)](https://www.epicgames.com/help/c-202300000001636/c-202300000001719/fortnite-install-size-taking-too-much-space-a202300000009950); [Epic Help, update size differences (excerpt)](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/technical-support-c-202300000001719/fortnite-a202300000015197)
- **Effect:** it "could reduce some asset-loading hitches caused by cosmetic content being retrieved during gameplay", but was "not a guaranteed fix for lag, ping, or low FPS" — [Cloudspress (secondary)](https://www.cloudspress.com/what-is-pre-download-streamed-assets-fortnite/)
- **Conflicting low-quality claims** of an in-game "Pre-Download Streamed Assets" toggle under Advanced Graphics (Pabau, Publisher Collective, errorcodex) conflict with Epic's statement. — [errorcodex example](https://errorcodex.pages.dev/games/fortnite/fortnite_nice-job-removing-pre-download-streamed-assets-fortnite-stutter-fix-guide.html)

### Inferences
- Since the option no longer exists in the launcher, the project can't use it as a lever. Any in-game toggle should be verified by looking at the actual settings menu (read-only), not by trusting SEO pages.
- Cosmetic streaming loads skins and emotes from disk or network mid-match. On a system where hitches are CPU-side, streaming I/O and decompression can contribute. The disk type and free space matter more than any setting here.

### Gaps
- No Epic statement on *why* it was removed or what replaced it, and no date of removal.
- No measured hitch reduction from pre-downloading streamed assets.
- I could not verify whether an in-game "Pre-download" setting exists in Chapter 7 (2026).

## 7. Engine.ini / GameUserSettings.ini tweaks: allowed vs blocked vs ineffective

### Takeaway
I found no official Epic whitelist or blacklist of Engine.ini console variables for Fortnite, and no Epic statement that Engine.ini edits are bannable or ignored. Epic's anti-cheat communications cover EAC's kernel driver and statistical detection, not .ini files. Community practice edits only GameUserSettings.ini (the game's own settings file, e.g. stretched resolution), and 2026 guides say patches overwrite such edits. Given the project rules (no game-file modification, no "miracle" tweaks, no read-only .ini), the safe recommendation is to use only in-game settings.

### Cited Findings
- **Epic anti-cheat posture (Feb 27, 2025):** protects the running game with Easy Anti-Cheat's kernel driver and uses "statistical analysis and machine learning" to spot suspicious activity. No mention of Engine.ini. — [Fortnite news, Anti-Cheat Update Feb 27, 2025](https://www.fortnite.com/news/fortnite-anti-cheat-update-february-27-2025?lang=de) (excerpt); [Fortnite competitive rules, New anti-cheat PC requirements](https://www.fortnite.com/competitive/rules-guidelines/rules-library/new-fortnite-anti-cheat-pc-requirements-and-latest-legal-action?lang=fr)
- **File changes (secondary):** "only a few things are allowed up to a certain extent". This is vague and lists no settings. — [Sportskeeda, Can you get banned for changing Fortnite files?](https://www.sportskeeda.com/fortnite/can-get-banned-changing-fortnite-files-explained)
- **GameUserSettings.ini edits** (stretched resolution: `ResolutionSizeX/Y`, `LastUserConfirmedResolutionSize...`) are commonly documented. A 2026 guide notes they get "overwritten by patches" and are "the easiest way to break your settings". — [ProSettings stretched-res guide](https://prosettings.net/blog/how-to-use-stretched-resolution-in-fortnite); [Sportskeeda, why no official stretched res](https://www.sportskeeda.com/fortnite/why-fortnite-still-stretched-resolution-likely-never-will)
- **General UE context:** client-side config can't be fully locked; developers can verify or ignore .ini values. Another UE game (Marvel Rivals) began ignoring user Engine.ini after an update. — [UE forums, prevent users changing ini](https://forums.unrealengine.com/t/can-we-prevent-users-from-changing-ini-config-files/467236); [Steam, Marvel Rivals](https://steamcommunity.com/app/2767030/discussions/0/591758125124565684)
- **Epic itself ships frame-latency cvars:** v42.10 added `r.D3D12.MaximumFrameLatency=1` (seen in client logs) — [UE forums memory-commit report](https://forums.unrealengine.com/t/pc-client-memory-commit-grows-140-kb-per-rendered-frame-since-v42-10-crashes-with-out-of-video-memory-at-700-000-frames-while-vram-is-mostly-free/2850990). Users don't need to add latency cvars.

### Inferences
- With no whitelist found and the project's anti-cheat rule (no modifying game files, no forced priority/IFEO, no read-only .ini), the recommendation is in-game settings only. GameUserSettings.ini should be treated as read-only for backup purposes (copy it as a backup before changes), not tuned by hand.
- Common "Fortnite Engine.ini FPS tweaks" circulating online (texture streaming pool, `r.` cvars, etc.) are unverified for the current client. They may be silently ignored, and they fall under the project's "miracle tweak" prohibition.

### Gaps
- No official Epic document listing which Engine.ini cvars Fortnite honors or ignores.
- No Epic statement on whether editing Engine.ini can trigger EAC or a ban.
