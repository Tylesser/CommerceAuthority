# CommerceAuthority ("Tylesser - Commerce Authority")

Shared conventions, release steps and the game client are in the workspace file `../../CLAUDE.md`. This file covers
this addon only. WoW Forever's crafting factions: Azeroth Commerce Authority (Alliance, Three Corners in Redridge) and
Durotar Supply and Logistics (Horde, west of the Crossroads), currency Merchant's Favor (3402). The user chose the name
"Tylesser - Commerce Authority" (2026-11-16) and wanted the writ pricing here instead of in ProfitSort.

## Files (load order from CommerceAuthority.toc)

- `Tylesser.lua`: the shared look (`ns.T`), identical in every Tylesser addon.
- `Data.lua`: `ns.WRITS[writItemID] = { itemID or false, count, englishName }`:
  - Classic Argent Dawn writs 22600-22624 (24): item and count from each quest's "Deliver N ..." text on classicdb
    (quests 9178-9206). Priced only, no Commerce Authority reputation.
  - WoW Forever writs 264011-264160 (150, "Craftsman's Writ: <item>", quest ID = item ID - 169800). Names from the
    SpokenQuestsAudio addon's generated item lookups; item IDs from NeedRoll's profession data and classicdb (vanilla
    IDs: the one cached quest objective, Orange Martial Shirt, asked for item 10052 x1). `false` = not found offline,
    resolved in game with `GetItemInfo(name)` (none left since 2026-12-06). 2026-12-06: every writ's item checked
    against its quest's objectives (QuestieDB 1.1.11) and Forever's item names: Forever renamed elixirs (3389 is
    "Elixir of Lesser Defense", 8951 "Elixir of Defense"; 9224 "Potion of Demon Slaying"), so match by ID, never by
    a classic name. Items 264201-264231 are Engineering schematics (SAF-T / EZ-Thro), not writs.
  - Writ quest = item ID - 169800, except `ns.WRIT_QUEST_EXCEPTIONS` (Elixir of Ogre's Strength 264011 -> quest
    94004; there is no quest 94211). Always go through `ns.WritQuestID` / `ns.WritForQuest`.
  - `ns.WRIT_CUSTOMERS[writItemID] = { npcName, uiMapID, x, y }`: who takes each writ. Every writ has its own
    "customer" NPC somewhere in the world (not the trade hub; the hub's profession NPCs are vendors). 142 of 150
    known (2026-12-06, QuestieDB 1.1.11 + one by hand); the other 8 (Artisan) are learned at the first turn-in. Rows marked "(added by hand)" must be
    kept when a rebuilt table is pasted. How the table is built and where the data comes from:
    `E:/Games/Wow/tools/data/README.md` (workspace, not in this repo: the repo keeps only addon data and names no
    data source, the user's choice 2026-11-20).
  - `ns.WRIT_TIERS`: the Forever IDs come in three blocks (Journeyman to 264055: 75 rep, Expert to 264115: 125,
    Artisan to 264160: 200), confirmed by the Mobalytics guide's examples. Inside each block the professions run
    Alchemy, Blacksmithing, Engineering, Leatherworking, Tailoring (`ns.WRIT_PROFESSIONS`, from NeedRoll's recipe
    data). `ns.SEALED_WRITS` by name.
  - `ns.CRATE_CONTENTS[category][level]` = { { itemID, count, name } }: one stack of one of these fills a crate
    (wow.gg guide). Guides disagree on category names: `ns.CrateCategory` maps Curiosities/Oddities,
    Fabrics/Cloth, Ingots/Bars; Expert/Artisan herbs are Roots and Flowers (plain "Herbs" = both lists).
  - `ns.CRATE_ITEMS` / `ns.SEALED_CRATE_ITEMS` (2026-11-27): the 30 Waylaid Crates (248682-248713) and 15 Sealed
    crates (248765-248779, Apprentice to Elite in three qualities) by item ID from Forever's item table; `ns.CrateInfo`
    tries the ID first, then the name. Expert/Artisan herb crates are named "Waylaid Crate: Earthly Artisan Herbs"
    (kind before the level: the old `^Waylaid Crate: (%a+)` match took "Earthly" as the level). Their contents and
    counts were checked against each crate's use spell (all matched).
  - Tylesser - Data (2026-11-27): `ns.Collected()` (Core.lua) loads it on demand (never in a fight; also picks it up
    when loaded later). `ns.WritCustomer`: learned > WRIT_CUSTOMERS > players' data (`collected = true`, shown as
    "(players' data)"). `ns.CrateFavor`: learned > players' data (quests requiring a Sealed crate, currency 3402) >
    guide. `ns.UNREAD_CRATES`: the plain Waylaid Crate (read its label) and Waylaid Herbs (its bill from `Text`).
  - `ns.CRATE_LEVELS`: Favor per Waylaid Crate level (Apprentice 5, Journeyman 10, Expert 15, Artisan 20 from the
    guides, Artisan since 2026-12-06; Elite 25 is a guess), doubled for made goods (`ns.CRATE_MADE_GOODS` by category; filled "Sealed X Crate": green
    quality). Silver =
    50 copper per Favor. Legacy talents: Performance Bonus 15% chance of double Favor, Diplomat +10% reputation.
- `Prices.lua`: `ns.Prices(itemID)` from Auctionator (`Auctionator.API.v1`), TSM (`TSM_API.GetCustomPriceValue`
  DBMarket, then DBMinBuyout) and Auctioneer (`AucAdvanced.API.GetMarketValue`), each in pcall. Local function names
  must not shadow those globals (a `local function Auctionator` once hid the API). `ns.CraftCost` reads
  `ProfitSortCharDB.products` (Profit Sort's per-character cache) when present.
- `Core.lua`: defaults (`CommerceAuthorityDB`, account-wide), Merchant's Favor (`C_CurrencyInfo`; not on Retail,
  where 3402 may be another currency), the faction of the player's side (looked up by name in the reputation list
  first; the ID saved per side in `factionIDs` only for collapsed headers, because the ID APIs also answer for
  factions you aren't on), professions (`GetProfessions` or the skill list), writ reputation/cost, crate info and
  fill options, bag counts, `ns.CheapestWrits` (cached 10 s; `ns.InvalidateCheapest`; writs you
  hold in bags, mail or quest log, `ns.HoldsWrit`, are left out, or kept with `held` when `withHeld`: plans and buy lists
  never take them; `hasItem` = you have what it asks for; the window greys writs with both, greens those with one of
  the two, `ns.HeldState`), `ns.CheapestCustomers`
  (the cheapest list grouped by customer, minus writs you hold: all priced writs averaged, which the user
  wants kept), `ns.CheapestZones` (those NPCs grouped by map); the window's ranking button `ns.CheapestMode()`
  (`cheapestBy` writ/npc/zone; the old `cheapestByNPC` is still read). `ns.CheapestCrates(max)` (2026-11-28,
  the user's request): every priced crate of `CRATE_ITEMS` / `SEALED_CRATE_ITEMS`, total = crate price + cheapest
  priced fill (sealed: price alone), sorted by total, then per Favor (`ns.CheapestCrates(max, "favor")`: per Favor
  first; nil = `ns.CrateSort()`, the saved `crateSort` "total" / "favor" from the tab's Cheapest / Per Favor button,
  2026-12-13, the user's request; the price alert always walks "total"); the window's Crates tab (scrolls with the
  wheel; a click searches the crate + every fill at the AH, `ns.SearchRankedCrate`, else
  `ns.CreateRankedCrateBuyList`). Learned amounts are read with `ns.UsualValue` (most
  common value seen).
- `SelfFound.lua` + `SelfFoundData.lua` (2026-12-24, the user's request; byte for byte the same in Codex's Modules/Commerce,
  `C` = `ns` here, `ns.commerce` there): Self-Found mode, on by `C_PlayerInfo.IsSelfFoundActive()` or the option
  (per character, `goals.characters[key].selfFound`). `C.SelfFoundWork(itemID, amount, counts)` = how an item can be had (status have / now / can / no, how craft /
  gather / find, share, parts), recipes followed down to raw materials with one shared pool of bag counts. Rankings
  `C.SelfFoundWrits` / `C.SelfFoundCrates` (kept 10 s while the bags hold the same; `ns.InvalidateCheapest` drops them), `C.SelfFoundFills` inside
  `CrateFillOptions`, goals `C.SelfFoundWritPlan` / `BestCrate`. While on: no prices (`Prices`, `CraftCost` give nothing), no
  buy lists, price buttons hidden (`SelfFoundLayout` in Window.lua). The data is generated by `tools/data/self_found.py` (never
  edit). Known recipes: IsPlayerSpell / IsSpellKnown / C_TradeSkillUI.GetRecipeInfo().learned / Profit Sort's list; whether
  Forever answers for a recipe before the profession window was opened is unchecked in game. Checks:
  `tools/harness/selffound_checks.lua` (run by ca_test and codex_commerce_test).
- `Learn.lua`: learns real amounts; each turn-in is its own record with its own bag snapshot (QUEST_COMPLETE) and
  timer. Favor arriving while the dialog is open or up to 3 s after QUEST_TURNED_IN is that turn-in's; it is
  resolved 3 s later or when the next dialog opens (whose bags are its "after"), and only when exactly one crate
  kind left the bags. Learned per `level .. " raw"/" made"` (the key tooltips use). Double the usual amount counts
  as a Performance Bonus only when you have that talent (`ns.HasPerformanceBonus`; Core.lua `ns.HasLegacyTalent`: the
  talents are WoW Forever trait talents, spells 1225456 / 1225485, found with IsPlayerSpell / IsSpellKnown /
  C_SpellBook.IsSpellKnown or their passive aura; no options since 2026-11-19). Writs: the faction chat message within 3 s of a writ quest's
  turn-in, either order (held as pending otherwise). The starting Favor is taken 5 s after PLAYER_ENTERING_WORLD
  (or by the first currency event), never counted as a gain. At a writ's turn-in it also stores the dialog's NPC
  and your map position as that writ's customer (`learned.customers`, kept by "Forget what was learned").
  Stored in `CommerceAuthorityDB.learned`.
- `Tooltip.lua`: writ, wanted item (`ns.WantedItemTooltipLines`: green "keep it" while you hold its writ; WoW Forever only, the items are ordinary ones elsewhere), sealed writ and
  crate lines (an empty crate also gets the Forged Delivery Receipt line,
  2026-12-06: `ns.FORGED_RECEIPT` in Data.lua, `ns.ReceiptReputation()` in Core.lua = reputation with Diplomat and
  whether you are Friendly; nothing at Exalted; the receipt's name from the game by item ID); TooltipDataProcessor or OnTooltipSetItem; skips compare tooltips.
- `Quests.lua`: customers (`ns.WritCustomer`: learned first, then the built-in list; `ns.CustomerWrits`;
  `ns.HeldWrits` (writs in your bags and quest log); `ns.Deliveries` groups them by customer for the window;
  `ns.CustomerDirectory` lists every customer with all its writs for NPCs.lua), writ quests in the log
  (`C_QuestLog.GetInfo` or `GetQuestLogTitle`) and `ns.SetWritWaypoint`
  (`C_QuestLog.GetNextWaypoint`, else the quest's pin from `GetQuestsOnMap`; TomTom or `C_Map.SetUserWaypoint` +
  super-track; without a spot it tracks the quest and opens the map).
- `Mail.lua`: writs and the items they ask for, bought but still in the mail (`ns.MailedCount`, `ns.WritMailed`,
  `CommerceAuthorityDB.mailed[GUID][itemID]` = { time, count }):
  hooks on `C_AuctionHouse.PlaceBid` / `ConfirmCommoditiesPurchase` + AUCTION_HOUSE_PURCHASE_COMPLETED /
  COMMODITY_PURCHASE_SUCCEEDED, and `ns.ScanMailbox` on MAIL_INBOX_UPDATE; `ns.CheckMailed` drops them once in the
  bags or quest log. Goals count their reputation (`ns.MailedRep`). Purchases seen before the mailbox opens: checked in game
  2026-12-26.
- `Route.lua` (2026-11-28, the user's request): the delivery route and the world map pins (on OpenMap's map placed through
  its public `OpenMapAPI`, the neighbouring zones' NPCs too, 2026-12-17). `ns.DeliveryRoute(counts)`
  = the `ns.Deliveries` groups with a known customer (only those with a ready writ while there are any),
  nearest-neighbour from the player in world yards (`ns.WorldPosition`: `C_Map.GetWorldPosFromMapPos` + `CreateVector2D`,
  per continent; other continents and spots without a position last). `ns.SetDeliveryRoute()` (Route button,
  `/aca route`): TomTom gets every stop, the game's user waypoint only the first (`ns.SetCustomerWaypoint(customer,
  quiet)`; Quests.lua's `Waypoint` takes `quiet` and is `ns.SetWaypoint`), one chat line. Pins: our own data provider on
  `WorldMapFrame` (`MapCanvasDataProviderMixin`, `AddDataProvider`; attached at load or on ADDON_LOADED
  Blizzard_WorldMap), frames on the map canvas (holder at u*width, -v*height, the pin scaled 1/`GetCanvasScale`), level
  `PIN_FRAME_LEVEL_AREA_POI`. `ns.MapPinPoints(mapID)`: the customer's own map, or its rect on a parent map
  (`C_Map.GetMapRectOnMap`). Clickable (waypoint), hover lists the writs. Redrawn after BAG_UPDATE_DELAYED /
  QUEST_LOG_UPDATE (0.5 s) while the map shows. Option `mapPins`. With Wuber loaded (2026-12-30) `ns.PlaceMapPins` puts
  the pins just under its drivers (canvas + 500, OpenMap: art + 10), except a pin touching an explored piece of the game's
  zone map, whose art would hide it; same rules as Codex's root `Wuber.lua` (its Commerce Route.lua calls that file).
  Test `ca_wuber_test.lua` (also checks the installed Wuber's numbers). Untested in game.
- `Characters.lua` (2026-11-28, the user's request): `CommerceAuthorityDB.characters["Realm-Name"]` = { name, realm,
  class, side, standingID, value, min, max, favor, writs, writRep, sealedWrits, crates, crateFavor, toFill, time },
  saved 6 s after PLAYER_ENTERING_WORLD, 2 s after currency / faction / bag changes (`ns.RequestSaveCharacter`), at
  PLAYER_LOGOUT and before the Characters tab draws; characters with nothing (no faction, Favor, writs or crates) are not
  saved. `ns.Characters()` (you first, then standing), `ns.ForgetCharacter(key)` (never yourself; shift-right-click).
- Crate price alert (Core.lua, 2026-11-28, the user's request): `crateAlert` (off), `crateAlertBelow` (copper,
  `ns.ParseMoney` = Profit Sort's), `crateAlertSound`. `ns.CheckCrateAlert()` walks `ns.CheapestCrates()` (cheapest
  first) and names each crate at or under the amount once per session (`ns.ResetCrateAlerts` when the option or
  amount changes); run 3 s after Auctionator's `RegisterForDBUpdate` callback and AUCTION_HOUSE_CLOSED
  (`ns.RequestCrateAlert`) and on every window refresh.
- `Vendor.lua`: marks on merchant rows for items costing Merchant's Favor (`GetMerchantItemCostItem`, currency link)
  and a tooltip line. The merchant index comes from `MerchantItemNItemButton:GetID()`, which Vendor Search also sets
  when it filters; updated again next frame after other addons lay the page out.
- `Shopping.lua`: `/aca buy`, the Auctionator shopping list "Commerce Authority" (`ConvertToSearchString` with
  `isExact` and `quantity`, `CreateShoppingList`): cheapest writs up to the next standing (max 20) and the items to
  buy for them; `ns.CreateCustomerBuyList(group)` / `ns.CreateZoneBuyList(zone)` put one NPC's or zone's writs on
  it instead (By NPC / By zone rows). `ns.SetZoneWaypoints` (Quests.lua): TomTom pins every NPC of a zone, the
  game's single pin only the first. `ns.SearchWrits(writIDs, held)`: clicks while the AH is open
  (`ns.AuctionHouseOpen`) search the writs you don't hold and the items not-ready ones need, with Auctionator's
  `MultiSearchExact` (its Shopping tab), else the game's search box (`AuctionHouseFrame.SearchBar`, or the legacy
  `BrowseName`) with the first name. `ns.SearchCrate` (2026-11-27, the user's request) sends each fill with the
  amount the crates need (`ns.CrateNeed`): Auctionator's `MultiSearchAdvanced` with `quantity` (its own buy view
  takes it as `purchaseQuantity`), and for the game's buy view a hook on
  `AuctionHouseFrame.CommoditiesBuyFrame:SetItemIDAndPrice` that sets the box like typing does (Codex's
  `A.SetBuyQuantity` twin), again after `COMMODITY_SEARCH_RESULTS_UPDATED`. Never buys.
- `Dock.lua` (2026-11-28, the user's request for an AH tab or side panel): the window itself is the side panel.
  AUCTION_HOUSE_SHOW (a frame later) opens it docked TOPLEFT to the AH's TOPRIGHT (right of `CodexAuctionPanel`
  when that shows there) when `auctionDock` (default off since 1.7.1, `dockTabSeen` switched it off once for
  everyone: the user wanted it only on request) and it isn't open; AUCTION_HOUSE_CLOSED closes it if the AH opened
  it. The **tab** (1.7.1, `ns.DockTab`, `ns.ToggleDock`): a Button from `AuctionHouseFrameTabTemplate` in a holder
  frame (child of the AH) anchored TOPRIGHT of the row's last tab (LibAHTab-1-0's last when Auctionator made some,
  via `LibStub(..., true)`, else `AuctionHouseFrame.Tabs[#]`), re-anchored on every AH show, gap 3 (Forever/Retail)
  or -14 (LibAHTab's). Never parent the tab to the AH itself: PanelTabButtonTemplate has parentArray="Tabs" and
  would join Blizzard's list. The active look is set by hand (Left/Middle/Right vs *Active, text y -3/2):
  PanelTemplates_SelectTab disables the tab, and a second click must close the window. Without the template or
  a tab row (old AuctionFrame), the "Commerce Authority" button (parented to UIParent, only anchored to the AH)
  shows on that edge while the window is closed. Dragging or closing undocks (`ns.RestoreWindowPosition`).
- `Window.lua`: the `/aca` window (`CommerceAuthorityWindow`, in UISpecialFrames so Esc closes it); refreshes go
  through `ns.RequestRefresh` (at most twice a second, only while shown). Two tabs since 2026-11-28 (the user: writs
  and crates are not the same thing): `window.panes.writs` / `.crates` (full-window frames, parts keep window
  coordinates), `window.tabs`, `ns.SelectWindowTab(key)` (saved in `windowTab`; "characters" since 2026-11-28:
  `window.charRows`, scrolled with the wheel, `window.charTotal`; the Writs tab's `window.route` button left of
  Deliveries). Writs: `window.deliveries` (writs
  only), `window.rows` (By writ / NPC / zone; `cheapOffset`, scrolled with the wheel or `window.cheapBar`, coloured by `ns.HeldState`). Crates: `window.favor`, `window.crateBags`, `window.fills`
  (`ns.CratesToFill`), `window.rankRows` (`ns.CheapestCrates`, `rankList` rows scroll with the wheel),
  `window.rankBuy`. `ns.CheapestMode` maps an old saved "crate" to "writ".
- `NPCs.lua`: the Writ NPCs window (`/aca npcs`, "All NPCs" button; `CommerceAuthorityNPCWindow`, position in
  `npcPosition`): flat lines (zone header, NPC header, its writs, then "NPC not known yet" and those writs) shown in fixed rows
  scrolled with the mouse wheel; search box (`InputBoxTemplate` + `T.EditBox`). Refreshed by `ns.RequestRefresh`.
  Filter row (2026-11-19, the user's request): level button (`npcTier`: nil / Journeyman / Expert / Artisan), "My
  professions" (`npcMine`), "Not done today" (`npcNotDone`; writs are daily quests: `ns.WritDoneToday` =
  `C_QuestLog.IsQuestFlaggedCompleted(ns.WritQuestID(writID))`, also "done today" on the writ line), "Fold all" /
  "Unfold all"; zones grouped under continents (2026-11-24, the user's request: `ns.ContinentOf(mapID)` in Quests.lua walks
  C_Map.GetMapInfo's parents to the continent, else `ns.ZONE_CONTINENT` / the classic map ID ranges; a "continent"
  line with fold key "c<id>", a click on it always folds); folded zones in `npcFolded` ([uiMapID] = true, unknown =
  true, "c<continent>" = true; plus/minus button on the zone line, or a click on the line while the AH is closed). The filters go to
  `ns.CustomerDirectory(counts, search, { tier, mine, notDone })`.
- Start (2026-11-24, the user's request): `ns.StartWrit(writID)` (Core.lua) uses the writ from the bags
  (`C_Container.UseContainerItem`, as a right-click), refused in combat and while MerchantFrame / BankFrame /
  MailFrame / TradeFrame / GuildBankFrame / AuctionHouseFrame shows (UseContainerItem would sell or move it);
  `ns.StartableWrit(group)` = the first ready writ without a quest. Buttons: `row.start` on Deliveries rows
  (Window.lua) and on writ lines of the Writ NPCs window, shown out of combat only.
- `Options.lua`: options page. `Events.lua`: events and `/aca` `/commerce` (`options`, `debug`, `feedback`).

**Twin in Codex:** `Addons/Codex/Modules/Commerce` is this addon ported into Codex (2026-11-19): the same Data,
Core, Learn, Quests, Tooltip and Vendor code on `ns.commerce`, with Codex's prices, shopping lists and widgets. A fix
here goes there too (and back); see Codex's CLAUDE.md.

Tests: `tools/harness/ca_test.lua` (`node run.js ca_test.lua E:/Games/Wow/Addons/CommerceAuthority`).

## Unverified in game (ask the user)

- Crate item names ("Waylaid Crate: Journeyman Ore" to fill, "Sealed Journeyman Crate" filled) and whether the turn-in
  quest is "A Sealed Crate" (quests 91899-91906, giver Marcy Baker / Dokimi).
- Whether the bag count has dropped 3 s after QUEST_TURNED_IN, and the CURRENCY_DISPLAY_UPDATE arguments.
- Whether `C_QuestLog.GetNextWaypoint` or `GetQuestsOnMap` know the writ delivery spots on Forever.
- Where the vendor mark sits on the merchant row, next to Vendor Search's own marks.
- The faction chat message format on Forever, and whether writs ask for more than 1 item.
- The map pins: their level against the game's own pins, the canvas scale on zoom, and whether GetMapRectOnMap
  places zone NPCs on Forever's continent maps. Whether `C_Map.GetWorldPosFromMapPos` gives sensible yards (the
  route's distances) and whether Auctionator's `RegisterForDBUpdate` fires after a scan for the crate alert.
- Customers: whether the table's NPCs and spots are right, and whether `UnitName("npc")` and the player's map
  position at QUEST_COMPLETE give the customer (learned per writ in `learned.customers`).
- Blizzard's writ hotfix (2026-12-08): `WRIT_TIERS` rep 175 / 225 / 300, `level` 1 / 20 / 35, `gold` (most a turn-in
  pays); writs are one-time (`ns.WritDone`, `ns.WritLevel`, cheapest lists skip done / too-high writs); learned writ
  reputation from before it was dropped once (`writRepVersion` 2). The trade hub's new quests ("You're Hired!",
  "Special Deliveries") have no IDs in any game file or quest database yet: `ns.NoteHubQuest` (QUEST_DETAIL /
  QUEST_COMPLETE) learns them at `HUB_QUEST_GIVERS` by NPC ID (a choice of rewards = Special Deliveries) into
  `learned.hubQuests[faction]`, seeded from `HUB_QUEST_IDS` (Alliance You're Hired! 100360, Special Deliveries
  100362, from the user's Tylesser - Collector file; add Horde's when a Collector file has them); `ns.HubQuestText` is Next standings' last
  line (progress from the quest's first objective while it is in the log). Untested in game. Codex's twin is the same.
- Goals (2026-12-20, also in Codex Modules/Commerce): Shopping.lua `Goal`, `SetGoal`, `GoalOptions`, `StepGoal`,
  `GoalLabel`, `GoalWritPlan`, `GoalProgress`, `CreateGoalBuyList` (`GOAL_LIST_WRITS` 50); window rows
  `window.writGoal` / `window.crateGoal` (`GoalRows`, `GOAL_Y`); saved per character in `goals.characters`
  (the key name keeps it out of Codex profiles). Window 636 tall (Codex 660). No +N reputation goals at
  Exalted, `needed` capped at 42999 - value; an unreadable faction value never counts as reached; empty crates in bags
  count toward Favor goals (only their fill is planned). Assumes Forever's `currentStanding`
  counts from 0 at Neutral (unchecked in game).
