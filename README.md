# Tylesser - Commerce Authority

A helper for the WoW Forever crafting factions, the **Azeroth Commerce Authority** (Alliance) and **Durotar Supply and Logistics** (Horde): Craftsman's Writs, Waylaid Crates, reputation and Merchant's Favor.

## Features

- **Writ tooltips**: hover a Craftsman's Writ, in your bags or in an auction house search, to see:
  - the reputation it gives (Journeyman 175, Expert 225, Artisan 300, since Blizzard's hotfix of December 8),
  - what it asks for and which profession makes it, like "Needs 1 Black Mageweave Vest (Tailoring, yours)",
  - that item's auction price from every price addon you have (Auctionator, TradeSkillMaster, Auctioneer),
  - your crafting cost, if Tylesser - Auctionator Profit Sort knows the recipe,
  - the total with the writ's own price, and what that comes to per 100 reputation,
  - the gold the writ pays when turned in, and whether you have turned it in already (each writ only once) or need a higher level,
  - **who takes it**: each writ goes to its own NPC somewhere in the world ("Deliver to Kzixx, Duskwood (81.8, 19.8)"), and the other writs that NPC takes, marked when you have them, so you can collect them all and deliver them in one trip.
- **Items writs ask for** (WoW Forever): hover an item a writ asks for and the tooltip says so, in green when you have that writ, so you don't sell or bank it by mistake.
- Sealed writs (Sealed Journeyman's, Expert's and Artisan's Writ) show the reputation of the writ they open into.
- **Crate tooltips**: Waylaid Crates show the Merchant's Favor and silver they give when filled and turned in, and **the cheapest way to fill them**: each crate takes one stack of one item from its list (like 20 Iron Ore or 10 Silver Ore), priced from your auction addon, and whether your bags already hold enough. With the crate's own price you see what each Favor costs. They also remind you that from Friendly an empty crate with a Forged Delivery Receipt (15 Favor) turns in for 50 reputation.
- **The window** (`/aca`), in three tabs: **Writs**, **Crates** and **Characters**. The tab you used last opens next time.
- **Writs** tab:
  - your standing, with the reputation your bags would add shown on the bar,
  - the writs in your bags and the reputation they give,
  - **Deliveries**: the writs you hold (opened or not), grouped by the NPC who takes them, with how many are ready. Hover a row to see each writ and what else that NPC takes; **Way** puts a waypoint on the NPC (TomTom when installed, else the game's own map pin),
  - how much reputation each next standing needs, and how many writs that is,
  - the trade hub's next quest after "Shipping Label" ("You're Hired!", then "Special Deliveries" with the writs you have turned in so far), learned when Dokimi or Marcy Baker shows it to you,
  - the **cheapest reputation** on the auction house: writs sorted by cost per 100 reputation (writ + the item it asks for, or your crafting cost when that's cheaper). Tick **Only my professions** to see only writs you can craft for. Scroll it with the mouse wheel or its scroll bar. A writ is **green** when you have the writ or the item it asks for and **grey** when you have both, in your bags, quest log or mail (a purchase counts as soon as the auction house confirms it; the bank isn't checked); NPCs and zones take the colour when it holds for all their writs. The **By writ** button switches the ranking to **By NPC** (what buying all the priced writs an NPC takes costs per 100 reputation; writs you already hold aren't bought again) and **By zone** (the same for all the NPCs of a zone, so one trip around the zone delivers them all). Each row shows the total and the cost per 100 reputation. Hover a row for its NPCs, writs and prices; click it to put them all on the buy list; **Way** points you to the NPC, or to every NPC of the zone with TomTom (without TomTom: the first, the rest listed in chat),
  - **Buy list**: makes the Auctionator shopping list "Commerce Authority" with the cheapest writs for the reputation you still need to your next standing (**By NPC** or **By zone**: every priced writ of the top NPC or zone), and the items they ask for (or their materials, for items cheaper to craft).
- **Crates** tab:
  - your Merchant's Favor, and about how much your crates would add,
  - the crates in your bags, filled or still to fill,
  - **Crates to fill**: the Waylaid Crates in your bags, with the cheapest way to fill each. Click one at the auction house to search for everything that fills it (picking an item there opens its buy box with the amount your crates still need), or elsewhere to put the cheapest fill on the buy list,
  - **Cheapest Merchant's Favor**: every crate on the auction house by what turning it in costs: the crate's price plus the cheapest way to fill it (a Sealed crate's price alone), cheapest first, with the cost per Favor. The **Cheapest / Per Favor** button sorts it by what each Merchant's Favor costs instead, so the most Favor for your gold comes first. Scroll it with the mouse wheel. Click a crate at the auction house to search for it and everything that fills it, elsewhere to put it and its cheapest fill on the buy list; **Buy list** does that for the first one.
- **Goals**: at the foot of the Writs and Crates tabs, pick a goal (a standing such as Revered, more reputation, or an amount of Merchant's Favor; click for the next, right-click for the one before). It shows how far you are, how many writs or crates of the cheapest kind it takes after what's in your bags, what they cost, and **Add to buy list** puts them on your auction buy list. Saved per character.
- **Self-Found mode**: Self-Found characters can't use the auction house, mail or trade, so for them the Writs and Crates tabs rank by what the character can gather or craft. What is in your bags or can be crafted right now comes first, and what you can't do yet says why, like "needs Mining 125". Tooltips list the materials you have and still need. It switches on by itself for Self-Found characters; other characters can switch it on in the options.
- **Characters** tab: every character's standing, Merchant's Favor and the writs and crates in its bags, with the totals for all of them and when you last played each (`/aca characters`). A character shows up once it has reputation, Favor, writs or crates. Shift-right-click one to forget it.
- Under every tab: this session's Favor, reputation and turn-ins.
- **Delivery route**: **Route** on the Writs tab (`/aca route`) puts waypoints on the NPCs who take your ready writs, nearest first from where you stand. With TomTom every stop gets one; otherwise the game's map pin goes on the first and chat names the rest. When no writ is ready yet, the route takes every NPC.
- **Writ NPCs on the map**: the world map shows the NPCs who take the writs you hold, on zone and continent maps: green when one is ready, gold while it still needs its item. Hover a pin for the writs, click it for a waypoint. With Wuber installed the pins go under its drivers. Untick **Writ NPCs on the map** on the options page to hide them.
- **Crate price alert** (off until you switch it on): tick **Tell me when a crate is cheap** on the options page and type an amount (like 50s or 1g 20s). Every crate whose price plus its cheapest fill is at or under it gets a chat line, once per crate each session, after a scan or a search; with a sound if you like.
- **Writ NPCs** (`/aca npcs`, or **All NPCs** in the window, which lays the list over the window like a page on top): every NPC who takes writs, grouped by continent and zone, with all the writs it takes and which of them you have (ready, needs the item, not opened) or what each costs on the auction house ("done" once turned in: each writ can be turned in only once; "needs level 20" or 35 for Expert and Artisan writs above your level). **Not done yet** hides the ones you have turned in. Zone and NPC lines show how many writs are yours and what buying the rest costs ("+" when some have no auction price yet). Zones and NPCs you hold writs for come first; **Way** puts a waypoint on an NPC or on every NPC of a zone, and the search box finds an NPC, zone or writ. Writs whose NPC isn't known yet are listed at the end. A ready writ you haven't opened (your bags hold what it asks for) gets a **Start** button there and in your Deliveries: it opens the writ's quest.
- **Search the auction house with a click**: while the auction house is open, click a writ, an NPC or a zone (in the cheapest list or in Writ NPCs) to search for those writs and the items they ask for (the ones you don't have yet), or the items' materials when crafting them is cheaper (from Profit Sort). With Auctionator all of them at once in its Shopping tab; without it the game's search box takes the first.
- **Vendor marks**: at the Commerce Authority vendors, everything that costs Merchant's Favor shows "Can buy" or how much more you need, and its tooltip says how many crates that is.
- **Learns the real numbers**: the first values come from player guides. Each time you turn in a crate or a writ, the addon remembers what it actually gave and uses that from then on. Tooltips say "(guide)" or "(a guess)" until then. Who takes each writ is known for 133 of the 150 writs; for the rest (Artisan writs) the addon remembers the NPC the first time you turn one in.
- **Legacy talents**: when you have Performance Bonus (15% chance of double Favor from a crate) or Diplomat (+10% reputation), the estimates count them in. The addon sees which ones you have; the options page lists them.
- **Bigger or smaller windows**: hold Alt and drag a corner of either window to change its size; Alt + right-click a corner gives it its normal size back.

## How the numbers are estimated

| | Reputation or Favor |
| --- | --- |
| Journeyman / Expert / Artisan writ | 175 / 225 / 300 reputation (each writ once; Expert needs level 20, Artisan level 35) |
| Apprentice crate | 5 Favor (raw goods) or 10 (made goods: fabrics, ingots, parts) |
| Journeyman crate | 10 or 20 Favor |
| Expert crate | 15 or 30 Favor |
| Artisan crate | 20 or 40 Favor (a guess) |

Each crate also pays half a silver per Favor. All WoW Forever writs are counted as asking for 1 item; while you have a writ's quest, the count comes from your quest log.

## Requirements

None. For auction prices, install Auctionator, TradeSkillMaster or Auctioneer and scan the auction house.

Optional: [Tylesser - Data](https://tylesser.com/tylesserdata/) fills in what the addon doesn't know yet (who takes the last Artisan writs, the Favor of Artisan and Elite crates) from what players recorded with Tylesser - Collector.

## Usage

| Command | Action |
| --- | --- |
| `/aca` or `/commerce` | Show or hide the window |
| `/aca options` | Open the options page (also Esc > Options > AddOns > Tylesser) |
| `/aca npcs` | Show or hide the Writ NPCs window |
| `/aca route` | Waypoints to the NPCs who take your writs, nearest first |
| `/aca characters` | Open the window on the Characters tab |
| `/aca buy` | Make the Auctionator buy list |
| `/aca debug` | Show what the addon sees: faction, Favor, price addons, professions, bags |
| `/aca feedback` | Get the link to report a bug or suggest an idea |

The window can be dragged anywhere. Shift-click a writ in the cheapest list to link it in chat.

**Beside the auction house**: the **Commerce Authority** tab at the bottom of the auction house (after its own tabs and Auctionator's) opens the window docked to the auction house's right edge, and a second click closes it. It also closes with the auction house. Drag it away to keep it where you put it. Tick **Open beside the auction house** on the options page to have it open by itself each time. On the old auction house of Classic Era, a **Commerce Authority** button on its edge opens it instead.

Languages: English, German, French, Spanish (Spain and Mexico), Russian and Brazilian Portuguese, following your game client.

## Look

Every Tylesser addon has the same eight looks (themes) as Codex: Runestone (dark stone, gold borders and studs, the
default), Hearthwood, Classic, Slate, Dusk, Obsidian, Onyx and Bronze. Pick one with **Theme** at the top of the
Tylesser settings window. One theme goes for every Tylesser addon, and for Codex when it's installed; it shows after a
reload (**Reload now** in the picker).

## Feedback

Found a bug or have an idea? Click **Feedback** on the options page or type `/aca feedback` in game to get the link, or go straight to [tylesser.com/feedback](https://tylesser.com/feedback/#commerceauthority).

No GitHub account? Join the [Tylesser Discord](https://discord.gg/n2rEB6mRxF) and post in #bug-reports or #ideas with the addon's tag; each post is copied to GitHub and the bot answers with the link.

Like the addons? You can support them on [GitHub Sponsors](https://github.com/sponsors/Tylesser) or [Buy Me a Coffee](https://buymeacoffee.com/tylesser). They stay free either way: supporting doesn't unlock anything in the game.

## Installation

Install from CurseForge, or download the latest zip from [Releases](https://github.com/Tylesser/CommerceAuthority/releases) and extract it to `Interface/AddOns`. The folder must be named `CommerceAuthority`.

## Releasing (maintainers)

Releases are built by [BigWigsMods/packager](https://github.com/BigWigsMods/packager). Push a version tag to publish to GitHub Releases and CurseForge:

```
git tag v1.0.0
git push origin v1.0.0
```

## License

[MIT](LICENSE)
