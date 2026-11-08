# Отчёт: Oh The Biomes We've Gone (BWG) — порт для Minecraft 26.1.2 / NeoForge 26.1.2.122 / Java 25

Дата: 2026-11-04 → 2026-11-05 (UTC+3). Исполнитель: OpenCode-агент на DE, сборка/QA — на fi (vdsfi).
Ограничения соблюдены: пользовательские миры не открывались, чужие worktree не трогались, push не выполнялся,
в производственную сборку BWG не включался.

---

## 1. UPSTREAM

| Параметр | Значение |
|---|---|
| Репозиторий | https://github.com/Potion-Studios/Oh-The-Biomes-Weve-Gone |
| Проверка | `git ls-remote --heads` (04.11.2026) + полный клон в `/root/home/forks/Oh-The-Biomes-Weve-Gone` |
| Default branch | `1.21.1` (HEAD `4233a5be`, 2026-10-10, «2.6.4-SNAPSHOT Cycle») |
| **`26.1.2-Update`** | **`da101e1df40632858a5f3e4a5c7c677d9700712f`**, 2026-09-23 16:47 -0700, Corgi Taco |
| **`26.1.2-WIP`** | **`a391f339f3a0eac5101c8ebfbc589cf44f4b5bdc`**, 2026-09-23 16:48 -0700, Corgi Taco |
| Ещё ветки | `1.21.11` (373db209, 2026-10-10), `1.20.1`, `1.21.1-Content-Update`, `archive/*` |
| Активность | availability.json: `pushed: 2026-11-01`, `archived: false` (репо живое; свежие пушы — на линии 1.21.x) |
| Лицензия | `LICENSE`: **«All Rights Reserved»** + только текст MIT-дисклеймера (грантовый абзац отсутствует); `neoforge.mods.toml: license = "All Rights Reserved"`; GitHub API — `NOASSERTION`. CONTRIBUTING/«No AI» политик в репо **нет** (`.github/` = FUNDING + 2 workflow). Для внутренней сборки не блокирует, но **публикация форка/джаров — только по решению владельца**. |

### Статус ветки 26.1.2-WIP (проверен повторно)
- Обе 26.1.2-ветки отрезаны от `051f4149` (2026-07-01, линия 1.21.11): `merge-base = 051f4149`.
- **WIP = июльская попытка порта** (01.07 `Start 26.1.2` → `It Boots Now` → `Rebase Fixes` → 17.07 `Readd Mixins to Forge` → 23.09 только два градл-фикса). 24 коммита не влиты в Update.
- **Update = сентябрьский перепорт от 1.21.11** (22–23.09): `26.1.2 Port from 1.21.11`, `Add compostables from 1.21.1 branch`, `Fix Compostables on NeoForge`, `Fix Fabric Compostables Crash`, `Fix tree density and use newest TYG`, `Strip air blocks from tree structure NBT files`, `AW fix`. 10 коммитов не влиты в WIP.
- **Критическое расхождение метаданных WIP**: `NeoForge/src/main/resources/META-INF/neoforge.mods.toml` в WIP до сих пор объявляет `neoforge [21.11.1-beta,)`, `minecraft [1.21.11,)`, `terrablender [21.11.0.0,)` — т.е. ветка **не доехала до 26.1.2 по метаданным** (при `minecraft_version=26.1.2` в gradle.properties). Update-ветка имеет корректные диапазоны `[26.1.2.76,)`, `[26.1.2,)`, `[26.1.2.0.3,)`, geckolib `[5.5.2,)`, TYG `[10.1.1,)`.
- Содержимое: обе ветки ≈ одинаковы по worldgen-данным (155 biome-теговых/байомных json, 502 configured_feature, 171 placed_feature, 34 structure-файла, 5 biome_modifier, 447/445 тегов, 599 nbt). Update содержит +150 файлов данных (villager_trade/trade_set) и −3 (2 ванильных тега `supports_crops/supports_vegetation` и `math/BlendingFunction`, заменённый на `world/level/levelgen/util/BlendingFunction`).
- **Вывод:** ветка `26.1.2-WIP` актуальна по дате, но **устарела по содержанию и некорректна по метаданным**; `26.1.2-Update` — более полная и правильная. REBASE выполнен на `26.1.2-Update`.

---

## 2. REBASE

| Параметр | Значение |
|---|---|
| Дерево | `/root/home/forks/Oh-The-Biomes-Weve-Gone` (новый клон upstream; на DE, зеркалировано на fi) |
| Рабочая ветка | **`port/26.1.2`** = `origin/26.1.2-Update` (da101e1d) + наши правки |
| Изменения (только необходимые для NeoForge 26.1.2.122) | 1) `git mv Common/src/main/resources/biomeswevegone.accesswidener → biomeswevegone.accessWidener` — в Update файл переименован в lowercase, а все 6 ссылок в `Common/Fabric/Forge/NeoForge/build.gradle.kts` указывают `biomeswevegone.accessWidener`; на Linux (case-sensitive) сборка падает. 2) `gradle.properties: neoforge_version=26.1.2.76 → 26.1.2.122` |
| Коммит | локальный коммит в `port/26.1.2` (без push) |
| Заглушек нет | 55 биомов, все configured/placed features, структуры, теги, деревни — реальные данные апстрима; реестры не подменялись |

Diff: `2 файла, 1 insertion(+), 1 deletion(-)` + переименование (0 содержательных правок кода/данных).

---

## 3. ЗАВИСИМОСТИ

| Артефакт | Версия в ветке | Источник | Проверка | Нужен паку |
|---|---|---|---|---|
| NeoForge | 26.1.2.122 (наш бамп) | maven.neoforged.net | HTTP 200 | да (уже в паку) |
| Minecraft | 26.1.2 | mojang/loom | ✓ (сборка) | да |
| **TerraBlender-neoforge** | `26.1.2-26.1.2.0.3` (`com.github.glitchfiend`) | **maven.minecraftforge.net** | HTTP 200 (на architectury — 404!) | **да, в паке НЕТ → новая зависимость** |
| **Oh The Trees You'll Grow** | `10.1.2-b` (`dev.corgitaco`) | maven.jt-dev.tech/releases | HTTP 200 (и 10.1.1 — 200) | да, **в паке уже есть** (TYG NF 26.1.2 ✓) — нужен ≥10.1.1 |
| **GeckoLib-neoforge** | `5.5.2` | dl.cloudsmith.io/geckolib3 | HTTP 200 | да; в паке упоминается **5.5.1** (Neo Vitae) → mods.toml требует `[5.5.2,)` → **вероятно нужен апгрейд GeckoLib** |
| SereneSeasons-neoforge | `26.1.2-26.1.2.0.3` | maven (тот же, что TB) | загружается как мод в dev | **нет** (только compile-time для datagen-тегов `sereneseasons/*`; в mods.toml не объявлен) |
| GlitchCore | транзитив TerraBlender | — | загружен в dev | приходит с TerraBlender |
| WTHIT / badpackets / DevAuth / LuckPerms-api | dev-only | — | ✓ | нет |
| Java | 25 (`options.release=25`) | — | ✓ (Java 25.0.4.1) | да |

Рантайм-зависимости, которые **обязаны** быть в паке (по `neoforge.mods.toml`): `neoforge`, `minecraft`, `terrablender`, `ohthetreesyoullgrow`, `geckolib`.

---

## 4. СОСТАВ WORLDGEN (инвентаризация)

- **Биомы:** 55 json в `data/biomeswevegone/worldgen/biome` (generated) + 50 тегов `biomeswevegone/tags/worldgen/biome` + 12 `c/tags/worldgen/biome` + 9 ванильных `minecraft/tags/worldgen/biome`.
- **Фичи:** 502 `configured_feature`, 171 `placed_feature` (включая `vanilla/*` — ванильные фичи BWG-версии).
- **Структуры:** 18 `worldgen/structure` (+6 деревень в `structure/village/`), 11 `structure_set`, 44 `template_pool`, 31 `processor_list`; **599 структурных NBT** (29 деревьев `structure/features/trees/oak`, 269 домов/улиц деревень `structure/village/*`, 304 `structure/features`).
- **Biome modifiers:** 5 шт. (`neoforge/biome_modifier/vanilla/*`): `add_features` в `minecraft:beach/plains/forest/...` под условием `biomeswevegone:vanilla_feature_config` — аддитивные, конфликт маловероятен. (Для Forge — отдельные `forge/biome_modifier`, в наш таргет не идут.)
- **Теги:** 445 (block/item/worldgen/entity_type/damage_type/point_of_interest_type + `c:*`).
- **Прочее:** 966 loot_table blocks, 568+170 advancement, 2 neoforge data_maps (`item/compostables`, `worldgen/*`), 5 `sereneseasons/tags/*`, 12 `rs_pool_additions` + 12 `rs_pieces_spawn_counts` (compat Repurposed Structures), villager_trade/trade_set (Update-only, 150 файлов).
- **Регистрация биомов:** TerraBlender — `BWGTerraBlenderRegion` (REGION_1/2/3 + селекторы `TerraBlenderBiomeSelectors.*`), `TerraBlenderRegister`; в nether — тоже TB-регион.
- **Миксины (common, `biomeswevegone-common.mixins.json`, `compatibilityLevel: JAVA_21`):** `ChunkAccessMixin`, `ChunkStatusTasksMixin`, `SurfaceSystemMixin`, `EatBlockGoalMixin` — 4 шт., worldgen-ориентированные (SurfaceSystem → `erodedBadlandsExtension`, Bands-правила).
- **Деревья:** 599 NBT + `BWGOverworldTreeConfiguredFeatures` (560 строк диффа между ветками) + TYG (`ohthetreesyoullgrow`) как обязательная библиотека.

---

## 5. КОНФЛИКТЫ ГЕНЕРАЦИИ С МОДАМИ СБОРКИ

| Мод пака | Тип риска | Результат проверки |
|---|---|---|
| **Regions Unexplored** (0.7.0+beta4, USE✓) | два независимых биомных инжектора | **run3 (BWG+RU+Lithostitched, seed 1337)**: старт ✓, сохранение ✓, 8/8 биомов BWG locate ✓, ошибок BWG нет. **run5 (RU-only)**: воспроизводится ERROR `NeoForgeDevDistCleaner: Attempted to load class net.minecraft.client.gui.screens.CreateBuffetWorldScreen$BiomeList ... not present on the dedicated server` → **ошибка исходит от RU (dev-среда), не от BWG** (при BWG-only её нет). |
| **Lithostitched** (1.8.1, USE✓) | шум/террейн vs BWG customterrain (`BasaltBarreraExtension`, `CragGardenExtension`, `SurfaceSystemMixin`) | в run3 — без ошибок worldgen |
| YUNG ×4 / D&T / Sparse Structures / Chunky | структуры/преген | **не проверялись** (jar недоступны на серверах) — риск низкий (аддитивные structure_set), но не закрыт |
| Regrowth / Dynamic Trees | вегетация vs `EatBlockGoalMixin`/spreadable-блоки | не проверялся |
| Biomes O' Plenty (опц.) | второй TerraBlender-мод | не проверялся (BOP в пак не входит) |
| Farmer's Cutting: BWG → Culinary Compendium | требует BWG | позитивная зависимость (план MERGE) |
| C2ME | — | в паке нет (SKIP) |

**Новые зависимости для пака:** TerraBlender `26.1.2-26.1.2.0.3` (обязательно), GeckoLib ≥5.5.2 (проверить текущую версию), TYG ≥10.1.1 (уже есть).

---

## 6. BUILD

| Параметр | Значение |
|---|---|
| Команда | `./gradlew :NeoForge:build` (Architectury Loom 1.17.493, Gradle 9.7.1 wrapper, Java 25) на fi |
| Результат | **BUILD SUCCESSFUL in 3m 18s**, 12 actionable tasks (включая `:NeoForge:validateAccessWidener`, `:Common:transformProductionNeoForge`, `:NeoForge:shadowJar`) |
| Тесты | `:NeoForge:test NO-SOURCE` — **unit-тестов у апстрима нет** |
| JAR | `NeoForge/build/libs/Oh-The-Biomes-Weve-Gone-NeoForge-5.0.0-SNAPSHOT.jar`, **20 581 007 байт** |
| **SHA256** | **`681b1e7ebd01dbaaff9636298d70370ef95fe3b96c1e6bea4f32a856da4a383a`** |
| Прочие jar | `-raw.jar` `f3cb161c54b2d5b64f642ebfe077f142d6d45c0e97246d7a09d1e6c1a6ca36c8`; `-sources.jar` `61bd1a24be8584c62f1536ec0d95204de1a6337444b725aef4869b493964d940` |
| Содержимое jar | `META-INF/neoforge.mods.toml`, `META-INF/accesstransformer.cfg` (AW сконвертирован), `biomeswevegone-common.mixins.json`, 56 biome json, 504 configured_feature, 599 nbt |

---

## 7. DATA VALIDATION

| Проверка | Результат |
|---|---|
| Загрузка datapack сервером (run1/run2/run4) | **0 ошибок** парсинга/реестров; в логе ровно 1 ERROR — ванильный `minecraft:allay` «not registered to RegisterSpawnPlacementsEvent» (существует и без BWG, к моду не относится) |
| Регистрация контента BWG | в логе: Registering … Blocks/Wood/Block Entities/Entities/Creative Tabs/Sounds/Block Predicate/State Providers/Tree Decorators/Custom Features/Structure Pieces/Custom Structure Types ✓ |
| TerraBlender | `Registered region minecraft:overworld/nether`, `Initialized TerraBlender biomes for level stem overworld/the_nether` ✓ |
| Регистрация в паке (dev) | мод загружен: `Oh The Biomes We've Gone 5.0.0-SNAPSHOT (biomeswevegone)` + все обязательные зависимости найдены |
| **Datagen** (`:NeoForge:runDatagen`, xvfb) | провайдеры отработали: `All providers took: 2756 ms`, `total files: 7971, written: 7971` **без ошибок провайдеров**; затем обёртку градла убили извне (`Gradle build daemon disappeared`, exit-паттерн того же внешнего kill, что и у клиента) |
| Дрейф datagen vs закоммиченные данные | **284 файла, +17/−1028**: datagen **убирает** `can_logs_place_filter` из tree configured_feature и ~197 записей из `neoforge/data_maps/item/compostables.json`. Т.е. закоммиченные данные апстрима — **суперсет** (компосты добавлены ручным коммитом «Add compostables from 1.21.1 branch»). **Принято решение: оставить апстримовые закоммиченные данные** (они валидируются сервером), вывод datagen откачен (`git checkout -- Common/src/main/generated`). Дрейф — находка для апстрима/следующего синка. |

---

## 8. WORLDGEN (QA-прогоны, все на fi, dev-ран `:NeoForge:runServer`)

| Прогон | Мир / seed | Результат |
|---|---|---|
| **run1** | новый мир `qa-bwg`, **seed 424242** | `Done (15.736s)`, RCON ✓. **locate: 8/8 биомов BWG** (shattered_glacier, tropical_rainforest, atacama_outback, cypress_swamplands, sakura_grove, red_rock_valley, baobab_savanna, howling_peaks) + `minecraft:plains`; структура `biomeswevegone:lush_arch` ✓; **forceload в 4 биома** (чанки сгенерированы, исключений генерации нет); `save-all flush` → **saved=yes** (`All dimensions are saved`) |
| **run2** | тот же мир (reload) | `Done (7.164s)` → **saved=yes**; `crag_gardens` в0 блоках от спавна; биомы locate ✓ |
| **run4** | тот же мир (reload №2) | **saved=yes**; **locate 4/6 деревень** (`village/salem`, `village/skyris`, `village/forgotten`, `village/swamp`) + биомы ✓ |
| **run3** | новый мир `qa-bwg-ru`, seed 1337, **+ Regions Unexplored + Lithostitched** | `Done (17.994s)`, **saved=yes**, 8/8 биомов BWG ✓, `sharpened_rock` ✓, `lush_arch` ✓; ошибок BWG нет (см. §5) |
| **run5** | мир `qa-bwg-ru` (reload), RU-only | **saved=yes**; ошибка `DevDistCleaner` воспроизводится → RU-сторона |
| **spawn** | мир `qa-bwg`, `/setworldspawn -895 110 1205` (sakura_grove) | `Set the world spawn point to -895, 110, 1205`, **saved=yes** |

Итог: **6 из 6 серверных прогонов стартовали и корректно сохранили мир; повторная загрузка сохранённого мира проверена 3 раза (run2, run4, run5) — без ошибок.**

---

## 9. CLIENT

| Параметр | Значение |
|---|---|
| Запуск | `:NeoForge:runClient` под `xvfb-run :102` (1280×720, GL llvmpipe), dev-сессия, мир — **копия** нашего QA-мира в `NeoForge/run/saves/qa-bwg-client` (пользовательские миры не трогались) |
| Старт | ✓ (первый запуск — диалог Narrator, закрыт xdotool), GeckoLib: `Loaded 3 models and 3 animations` ✓, атласы текстур собраны ✓ |
| Загрузка мира | ✓ `Time elapsed: 36830 ms`, `Loaded 3010 advancements` (ванильные + BWG) |
| **Скриншоты** | `probe3.png` — спавн в `biomeswevegone:crag_gardens` (BAMBOO, фиолетовые деревья, вода, рельеф); `shot-sakura-live.png` — спавн после `/setworldspawn -895 110 1205` в `sakura_grove` (розово-белая растительность, дерево с белым цветением, оранжевые лиственные, холмистый рельеф). F3-оверлей (`shot-f3-spawn.png`) фиксирует **Minecraft 26.1.2 (26.1.2.122/neoforge), Java 25.0.4.1, XYZ -88.5/69/-553.5** |
| Ошибки клиента | 2, обе несущественные: `Error starting SoundSystem` (headless — аудиоустройства нет) + ванильный `minecraft:allay` из интегрированного сервера. **Ошибок рендера/моделей/регистраций нет** |
| Завершение | сессия клиента убита **извне** (exit 137 = SIGKILL) параллельным прогоном другого агента на fi (его хвост `remote-build.sh` градлит все процессы с путём `build-farm/gradle-home`) — к BWG отношения не имеет; скриншоты сняты до этого |

---

## 10. НЕ ПРОВЕРЕНО / ОСТАТКИ

1. **Визуально в клиенте проверены 2 биома из 55** (crag_gardens, sakura_grove); остальные биомы подтверждены только `locate` на сервере. Телепорт по командам в клиенте заблокирован (мир от dedicated-сервера, `allowCommands=false`) — обход через `/setworldspawn`+пересоздание спавна.
2. **Деревья/фичи по факту в блоках** — не подсчитывались (нет игрока/читов в клиенте); косвенно: forceload-чанки в4 биомах сгенерированы без исключений, 502 configured_feature загружены без ошибок.
3. **YUNG ×4, Dungeons and Taverns, Sparse Structures, Chunky, Regrowth, Biomes O' Plenty, Farmer's Cutting: BWG** — совместность не тестировалась (jar'ов нет на серверах; BOP/FC в пак не входят).
4. **Multiplayer/присоединение игрока** — не проверялось (только консоль/RCON); поведение при входе игрока и сохранение с игроком — отдельный прогон.
5. **Производительность worldgen** (chunkgen time/memory), гонки TerraBlender-регионов с RU при большом view-distance — не измерялись.
6. **Datagen-дрейф** (§7) не устранён — это правки в данных/коде апстрима, в порт не тянулись.
7. **Версия GeckoLib в паке** (5.5.1 vs требуемых 5.5.2) и наличие **TerraBlender** в паке — не сверялись с реальным набором модов сборки (нет доступа к манифесту пака; pc-qa-туннель недоступен).
8. **Публикация/интеграция**: jar не публиковался (push запрещён), BWG **не включался** в производственную сборку — по условию задачи.
9. Лицензия «All Rights Reserved» — решение по использованию/публикации за владельцем.

---

## 11. АРТЕФАКТЫ И ЛОГИ

- Ветка: `/root/home/forks/Oh-The-Biomes-Weve-Gone` → `port/26.1.2` (локальный коммит, без push)
- JAR: `NeoForge/build/libs/Oh-The-Biomes-Weve-Gone-NeoForge-5.0.0-SNAPSHOT.jar`
  SHA256 `681b1e7ebd01dbaaff9636298d70370ef95fe3b96c1e6bea4f32a856da4a383a`
- Логи/скриншоты: `.port-tools/qa-out/bwg-2026-11-04/`
  (`build-fi-1.log`, `run1..run5.log`, `run*-locate.txt`, `spawn-locate.txt`, `datagen.log`, `client.log`, `summary.txt`,
  скриншоты `probe3.png`, `shot-f3-spawn.png`, `shot-sakura-live.png`, `shot-chat.png`)
- QA-скрипты: `.port-tools/qa-bwg.sh` (run1..run5/spawn/summary, RCON), `.port-tools/qa-bwg-client.sh` (xvfb-клиент + скриншоты)
- На fi: дерево зеркалировано в `/root/home/forks/Oh-The-Biomes-Weve-Gone` (включая `.git` и `NeoForge/run` с QA-мирами `qa-bwg`, `qa-bwg-ru`), моды-участники конфликт-теста удалены из `run/mods`, процессов BWG не осталось; диск fi — 5 ГБ свободно.
