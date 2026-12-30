# Changelog

## Unreleased

- With the Wuber addon installed, the writ NPCs on the world map no longer cover Wuber's drivers or take their clicks. On the game's own zone map this counts for the parts you haven't explored: over explored parts the game's own map art hides Wuber's drivers, which this addon can't change.

## 1.16.0

Made by edalongeville (pull request #3), thank you!

- The cheapest reputation list scrolls, with the mouse wheel or a scroll bar, by writ, by NPC and by zone. The Self-Found list has the scroll bar too.
- The list shows what you already have: a writ is green when you have the writ or the item it asks for, and grey when you have both. NPCs and zones take the colour when it holds for all their writs, and the tooltips say what is missing. A writ you just turned in leaves the list at once.
- What you bought counts as yours before you open the mailbox: writs and their items are looked for in your bags, quest log and mail. Searches, buy lists and reputation goals skip or count them. A writ won with a bid is seen once you open the mailbox; the bank isn't checked.
- WoW Forever: an item a writ asks for says so in its tooltip, in green when you have that writ, so you don't sell or bank it by mistake. The Writ tooltips option turns it off.
- By NPC: an NPC with a single writ shows its item in your game's language.

## 1.15.0

- Self-Found mode: on Self-Found characters, who can't use the auction house, the window ranks writs and crates by what
  the character can gather or craft. What you have in your bags or can craft now comes first, and what you can't do yet
  says which profession, skill or recipe it needs. Tooltips list the materials. You can also switch it on yourself in the
  options.

## 1.14.1

- Since the game's update of 20 November it can leave out your realm's name, and one character could be listed twice on the Characters tab. Each character now has one record; the ones already saved are joined, and goals are kept. An alt's records may join when you next play it.
- The Characters tab shows names in their class colour.

## 1.14.0

- Goals: the Writs and Crates tabs each have a goal row. Pick a standing, more reputation or an amount of Merchant's Favor, and see how far you are, how many writs or crates it takes, what they cost, and put them on the buy list. Saved per character. Empty crates in your bags count toward a Favor goal (only their fill goes on the list).

## 1.13.4

- Ready for WoW Forever 1.60.2: the Commerce Authority tab stays right after the last auction house tab you can see.

## 1.13.3

- The writ NPCs on the world map now work with **OpenMap** (WoW Forever): zoomed in on a zone, the NPCs in the zones around it have their pins too, at OpenMap's own places.

## 1.13.2

- Marked as up to date for retail 12.1.7 and Titan Classic 3.80.2.

## 1.13.1

- On non-English clients the window, the Writ NPCs window, map pins and the "also takes" tooltip line now show the items writs ask for in your game's language (they showed the English names). The search box finds writs by either name. Thanks to edalongeville for the report (issue #2).

## 1.13.0

- Crates tab: a **Cheapest / Per Favor** button sorts the crate ranking by the total cost or by what each Merchant's Favor costs, so the most Favor for your gold comes first. The Buy list takes the first crate of the order you chose.

## 1.12.1

- The Tylesser settings window lists the addons in one column, each with its icon and name.

## 1.12.0

- Themes: pick one of eight looks (Runestone, Hearthwood, Classic, Slate, Dusk, Obsidian, Onyx, Bronze) with **Theme** at the top of the Tylesser settings window. One theme for every Tylesser addon, the same as Codex's when Codex is installed; it shows after a reload.

## 1.11.0

- Blizzard's writ hotfix of December 8: writs give 175 / 225 / 300 reputation (Journeyman / Expert / Artisan), each writ can be turned in only once (they were daily), and Expert writs need level 20, Artisan writs level 35. Tooltips, the cheapest lists and the costs per 100 reputation use the new amounts; the amounts your turn-ins taught before the hotfix are forgotten once. Writ NPCs shows "done" and "needs level 20 / 35", and **Not done yet** replaces Not done today. The cheapest lists leave out writs you have turned in or can't turn in yet.
- Writ tooltips show the gold a writ pays when turned in (up to 1g / 2g 50s / 6g since the hotfix), and say when you have turned it in already or need a higher level for it.
- The trade hub's two new quests after "Shipping Label" show as the last line of **Next standings**: "You're Hired!" (stock 3 more crates: 3,000 reputation, 25 Favor) and then "Special Deliveries" (3 writs, counting the ones you turned in since the hotfix: 4,000 reputation, 30 Favor). While a quest is in your log, the line counts what is left from its objective. The game has no data on these quests yet: the Alliance's are built in, the Horde's are learned when Dokimi shows them to you (until then the line says "(if not done yet)").
- **All NPCs** now opens the Writ NPCs list on top of the main window, like a page laid over it (same corner, drawn above it, moving with it). Opened on its own with `/aca npcs` it still uses its own place.

## 1.10.0

- Commerce Authority's windows (the main window, All NPCs) and the Tylesser settings window work with a controller in gamepad mode: the cursor moves into a window when it opens and B closes it.

## 1.9.0

- Tylesser settings window: the addon list is narrower: each addon is a small square icon tile, three to a row; an addon with sub-pages (Buff Tracker's Party buffs and Dispels, ...) has a +/- in its tile's corner that shows or hides them.
- Writs: the Elixir of Defense writ now asks for the right item (the game renamed the old one Elixir of Lesser Defense, so prices and buy lists showed the wrong potion), the Potion of Demonslaying writ knows its item, and 9 more Artisan writs know who takes them (142 of 150).
- Crates: Artisan crates (20 Merchant's Favor, 40 for made goods) are no longer marked as a guess.
- Crates: an empty Waylaid Crate's tooltip says it can also be turned in with a Forged Delivery Receipt (15 Merchant's Favor, from Friendly) for 50 reputation (55 with Diplomat); not shown at Exalted.

## 1.8.0

- Hold **Alt** and drag a corner of the Commerce Authority or the NPCs window to make it bigger or smaller. Alt + right-click a corner gives it its normal size back; each window keeps its size.

## 1.7.4

- Tylesser settings window: each addon's row in the list shows only its icon (hover it for the name); sub-pages keep their names.

## 1.7.3

- Tylesser settings window: drag its bottom right corner to make it bigger, and each addon in its list shows its icon.

## 1.7.2

- A writ without a known delivery spot no longer opens the world map: its quest is focused, so it shows when you open the map. (Opening the map from an addon left the map's quest pins blocked in fights.)

## 1.7.1

- The window no longer opens by itself with the auction house: the new **Commerce Authority** tab at the bottom of the auction house opens it beside it, and closes it again. Tick **Open beside the auction house** on the options page to have it open by itself as before.

## 1.7.0

- **Delivery route**: **Route** on the Writs tab (or `/aca route`) puts waypoints on the NPCs who take your ready writs, nearest first from where you stand. With TomTom every stop gets one; otherwise the game's map pin goes on the first and chat names the rest. When no writ is ready yet, the route takes every NPC.
- **Writ NPCs on the map**: the world map shows the NPCs who take the writs you hold, green when one is ready, gold while it still needs its item. Hover a pin for the writs, click it for a waypoint. Option **Writ NPCs on the map** (on by default).
- **Characters tab**: every character's standing, Merchant's Favor and the writs and crates in its bags, with the totals for all of them and when you last played each. Shift-right-click one to forget it. Also `/aca characters`.
- **Crate price alert** (off until you switch it on): **Tell me when a crate is cheap** names every crate whose price plus its cheapest fill is at or under the amount you type (like 50s or 1g 20s), once per crate each session, after a scan or a search. With a sound if you like.

## 1.6.0

- **Beside the auction house**: the window opens docked to the auction house's right edge when you open it, and closes with it. When it's closed, a Commerce Authority button on the auction house's edge opens it. Drag it away to keep it open where you put it. Option **Open beside the auction house** (on by default).
- **Writs and crates in their own tabs**: the window has a **Writs** tab (standing, your writs, deliveries, next standings, the cheapest reputation) and a **Crates** tab (Merchant's Favor, your crates, the crates you have to fill and the cheapest Merchant's Favor). The tab you used last opens next time.
- **Cheapest Merchant's Favor** on the Crates tab: every crate on the auction house by what turning it in costs: the crate's price plus the cheapest way to fill it (a Sealed crate's price alone), cheapest first, with the cost per Favor. Scroll it with the mouse wheel. Click a crate at the auction house to search for it and everything that fills it, elsewhere to put it and its cheapest fill on the buy list.
- **Crate fills come with their amount**: when you click a crate at the auction house and pick one of the items that fill it, the buy box already holds how many your crates still need (less what your bags hold), in Auctionator's buy view and in the game's own. You still press Buy yourself.
- **Clearer options page**: a thin line now separates each option from the next.
- **Tylesser settings window**: the options now open in a window of their own with room for everything, every Tylesser addon you have listed on its left. Options > AddOns has one **Tylesser** entry that opens it.

## 1.5.0

- **In your language**: German, French, Spanish, Russian and Brazilian Portuguese game clients now show the addon in their language (other clients stay in English). Russian clients get the game's own font for headings, since the addon's fonts have no Cyrillic letters.
- **Fills its gaps from players' data**: with Tylesser - Data installed, writs whose NPC isn't known yet show who takes them and where, and crates show the Merchant's Favor players' recorded turn-ins gave, once someone has collected them with Tylesser - Collector. Your own turn-ins still come first.
- **The plain Waylaid Crate** says to read its label (using it turns it into a crate of one kind), and **Waylaid Herbs** says to read its shipping bill, or shows the bill from players' data.
- **Other game languages**: your faction is found by its ID, so the window's standing and the reputation per writ work on every client; "Only my professions" finds your professions in any language; the NPC who takes a writ no longer shows twice when you turned one in on another client.
- Four writs that only knew their item by name now know its ID (Catseye Draught, Gyromatic Micro-Adjuster, Draught of Detect Demon, Gnomish Alarm-O-Bot), so they get prices and a buy list on every client.

## 1.4.1

- **Herb crates from Expert on now show their lines**: "Waylaid Crate: Earthly Artisan Herbs" and the other Earthly and Flowering crates showed no Favor, price or fill list in their tooltip. Crates are now known by their item, so this also works in every game language.
- **Sealed Elite Crates** are known too (their Favor is a guess until you turn one in).

## 1.4.0

- **Start**: a writ that is ready but not opened yet (your bags hold what it asks for) gets a Start button: in the window's Deliveries (one writ per click) and on its line in the Writ NPCs window. It opens the writ's quest as a right-click on it does; not in a fight, and not while a vendor, bank, mail, trade or auction house window is open (the writ would go there).
- **More writ NPCs**: 133 of the 150 writs now know who takes them (20 more Artisan writs: Blasted Lands, Deadwind Pass, Winterspring, Silithus and more). The other 17 are still learned at your first turn-in.
- **Writ NPCs window**: zones are grouped under their continents (Eastern Kingdoms, Kalimdor), each folding like a zone; Fold all folds the continents.

## 1.3.0

- **Waylaid Crates in the window**: the crates you still have to fill show under Deliveries, after your writs, with how many you hold and the cheapest way to fill them (or "ready to fill" when your bags hold enough). Hover one for every fill and its price. At the auction house a click searches for everything that fills it (with Auctionator all at once); elsewhere it puts the cheapest fill on the Auctionator buy list, enough for all your crates of that kind.
- **Materials for what you craft**: when a writ's item is cheaper to craft than to buy, a click at the auction house searches for the item's materials instead of the item, and the buy list holds the materials (enough for the writs' count). The materials come from Profit Sort (1.6.0 or later, after you open the profession once); without them it searches the item as before.

## 1.2.1

- Fixed: a Lua error at some writ hand-ins ("attempt to compare local 'name'"): when the game keeps the NPC's name hidden, that hand-in simply isn't used to learn where the customer stands.

## 1.2.0

- Writ NPCs window: a writ level button (all, Journeyman, Expert, Artisan), a "My professions" filter and a "Not done today" filter (every writ can be turned in once a day; writs you turned in today say "done today"); zones fold with the button on their line (or a click on the zone away from the auction house), and "Fold all" folds or unfolds every zone. Your filters and folded zones are kept.
- 8 more writs name who takes them: Silver Skeleton Key, Ornate Mithril Shoulders, Potion of Demonslaying, Dreamless Sleep Potion, Greater Fire Protection Potion, Gift of Arthas, Limited Invulnerability Potion and Major Rejuvenation Potion.
- The Performance Bonus and Diplomat legacy talents are detected: the two check boxes are gone, and the options page shows which of them you have.
- Check boxes react only over their own label: hovering "Not done today" no longer lit "My professions".

## 1.1.0

- **Who takes each writ**: writ tooltips name the NPC the writ is delivered to, where it stands, and the other writs that NPC takes (marked when you have them), so you can collect them and deliver them all in one trip. Known for 105 of the 150 writs; the rest are learned at your first turn-in.
- The window's **Deliveries** section groups the writs you hold by that NPC, shows how many are ready, and puts a waypoint on the NPC.
- **Writ NPCs** window (`/aca npcs`, or **All NPCs** in the window): every NPC, grouped by zone, with all the writs it takes and which of them you have, what buying the rest costs, with a search box and waypoints.
- At the auction house, click a writ, an NPC or a zone to search for those writs and the items they ask for (all at once with Auctionator).
- **By NPC** and **By zone** in the cheapest list: ranks the NPCs, or the zones, by what buying all their writs costs per 100 reputation, with the total. Click a row to put its writs on the Auctionator buy list; **Way** points you to the NPC, or to every NPC of the zone (with TomTom).
- Fixed: the Elixir of Ogre's Strength writ's quest wasn't recognised.

## 1.0.0

- First version: writ and crate tooltips with auction prices from Auctionator, TradeSkillMaster or Auctioneer, reputation and Merchant's Favor estimates that learn from your turn-ins, and the `/aca` window with your standing, your bags, the next standings and the cheapest reputation on the auction house.
- Crate tooltips show the cheapest way to fill each crate, and whether your bags already hold enough.
- Writ quests in the window, with a waypoint to where each is delivered (TomTom or the game's map pin).
- **Buy list**: an Auctionator shopping list of the cheapest writs to your next standing.
- Marks at the Commerce Authority vendors: "Can buy" or how much more Merchant's Favor you need.
- **Only my professions**: writ tooltips name the profession that makes the item, and the cheapest list can show only writs you can craft for.
