local _, ns = ...
local L = ns.L

-- The Commerce Authority window (/aca), in two tabs (2026-11-28, the user's request: writs and crates are not the
-- same thing, give crates their own section). Writs: reputation, the writs in your bags, the ones you hold grouped
-- by who takes them (with waypoints), how far each standing is and the cheapest reputation on the auction house
-- (with a buy list for Auctionator). Crates: Merchant's Favor, the crates in your bags, the ones you have to fill
-- and every crate on the auction house by crate price + cheapest fill. Under both: this session's turn-ins.

local WIDTH = 400
local HEIGHT = 636 -- (580 before the goal rows, 2026-12-20; room for a two-line goal line above the session line)
local PAD = 16
local INNER = WIDTH - PAD * 2
local CHEAP_ROWS = 8
local DELIVERY_ROWS = 4
local FILL_ROWS = 5 -- the Crates tab: crates to fill
local RANK_ROWS = 13 -- the Crates tab: the crate ranking (scrolls)
local CHAR_ROWS = 13 -- the Characters tab (scrolls)
local CHAR_ROW_HEIGHT = 30
local GOAL_Y = -534 -- the goal rows at the foot of the Writs and Crates tabs
local TAB_LABELS = { writs = L["Writs"], crates = L["Crates"], characters = L["Characters"] }
-- the cheapest list's rankings, switched by one button
local MODE_LABELS = { writ = L["By writ"], npc = L["By NPC"], zone = L["By zone"] }
local NEXT_MODE = { writ = "npc", npc = "zone", zone = "writ" }
local MODE_HELP = {
  writ = L["Writs sorted by what each costs per 100 reputation (the writ and the item it asks for)."],
  npc = L["The NPCs who take writs, by what buying all their priced writs costs per 100 reputation: one shopping list, one trip."],
  zone = L["Zones, by what buying all the priced writs their NPCs take costs per 100 reputation: one shopping list, one trip around the zone."],
}
-- the crate ranking's order, switched by one button (ns.CrateSort)
local SORT_LABELS = { total = L["Cheapest"], favor = L["Per Favor"] }
local SORT_HELP = {
  total = L["Crates by what turning one in costs (the crate and its cheapest fill), cheapest first."],
  favor = L["Crates by what each Merchant's Favor costs (the crate and its cheapest fill over the Favor it gives): the most Favor for your gold first."],
}
local SORT_HINT = {
  total = L["Crate price + its cheapest fill, cheapest first"],
  favor = L["Crate price + cheapest fill, least per Favor first"],
}
local SORT_HINT_SCROLL = {
  total = L["Crate price + its cheapest fill, cheapest first (%d-%d of %d, scroll for more)"],
  favor = L["Crate price + cheapest fill, least per Favor first (%d-%d of %d, scroll for more)"],
}
local crateOffset = 0 -- the crate ranking scrolls (with the mouse wheel)
local charOffset = 0 -- so does the character list
local cheapOffset = 0 -- and the writ list (cheapest or Self-Found), three rows a step (up to 150 writs)
local CHEAP_STEP = 3
-- the cheapest list and its tooltips (ns.HeldState): grey when you have the writ and its item, green with one of them
local COLORS = { both = "|cff6a6a6a%s|r", one = "|cff40ff40%s|r" }
local Cheapest -- (counts): redraws the cheapest list, below
local window

-- "1 writ" / "5 writs" and the like.
local function Writs(count)
  return count == 1 and L["1 writ"] or L["%d writs"]:format(count)
end

local function Text(parent, template, color)
  local text = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
  text:SetJustifyH("LEFT")
  if color then
    text:SetTextColor(color[1], color[2], color[3])
  end
  return text
end

-- A check box clickable over its own label only: the shared check boxes reach 200+ px to the right, and in a row
-- of controls they covered the next one (hovering "Not done today" lit "My professions", 2026-11-19).
function ns.FitCheck(check)
  local label = check.label or check.Text
  local width = label and label.GetStringWidth and label:GetStringWidth()
  if type(width) ~= "number" or width <= 0 then
    -- not measured yet (before the first show): about 6 px a letter at these sizes
    local text = label and label.GetText and label:GetText()
    width = type(text) == "string" and #text * 6 or 90
  end
  check:SetHitRectInsets(0, -(math.ceil(width) + 6), 0, 0)
end

local function SavePosition(frame)
  local point, _, relativePoint, x, y = frame:GetPoint(1)
  CommerceAuthorityDB.position = { point, relativePoint, x, y }
end

local function RestorePosition(frame)
  frame:ClearAllPoints()
  local position = CommerceAuthorityDB and CommerceAuthorityDB.position
  if type(position) == "table" and position[1] then
    frame:SetPoint(position[1], UIParent, position[2], position[3], position[4])
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
  end
end

local function HideTooltip()
  GameTooltip:Hide()
end

local function ItemTooltip(owner, itemID, hint)
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if GameTooltip.SetItemByID then
    GameTooltip:SetItemByID(itemID)
  else
    GameTooltip:SetHyperlink("item:" .. itemID)
  end
  if hint then
    GameTooltip:AddLine(hint, 0.6, 0.6, 0.6)
  end
  GameTooltip:Show()
end

local function Heading(y, text)
  local heading = ns.T.Heading(window, text, INNER)
  heading:SetPoint("TOPLEFT", PAD, y)
  return heading
end

-- Cheapest list rows ---------------------------------------------------------------------------------

-- Tooltip lines for writs, in the list's colours: with its price, or what you have of it.
local function WritLines(entries, indent)
  for _, entry in ipairs(entries) do
    local name = ns.WritItemName(entry.writID)
    local color = COLORS[ns.HeldState({ entry })]
    if color then
      local writ = ns.WRITS[entry.writID]
      local state
      if not entry.held then
        state = L["you have the item, not the writ"]
      elseif not entry.hasItem then
        state = L["yours, needs the item"]
      elseif ns.WritMailed(entry.writID) or ns.MailedCount(ns.WantedItem(writ)) > 0 then
        state = L["yours, in the mail"]
      else
        state = L["yours, ready"]
      end
      GameTooltip:AddDoubleLine(color:format(indent .. name), color:format(state))
    else
      GameTooltip:AddDoubleLine(("%s%s |cff999999(%s, %d)|r"):format(indent, name,
        ns.TierName(ns.WritTier(entry.writID).name), entry.rep), ns.Money(entry.total), 1, 1, 1, 1, 1, 1)
    end
  end
end

local function CustomerTooltip(row)
  local group = row.group
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  local customer = group.customer
  GameTooltip:AddLine(customer.name)
  GameTooltip:AddLine(("%s %.1f, %.1f"):format(ns.MapName(customer.mapID), customer.x, customer.y), 0.6, 0.6, 0.6)
  WritLines(group.writs, "")
  WritLines(group.held, "")
  if #group.writs > 0 then
    GameTooltip:AddLine(L["All %d: %s for %s reputation, %s per 100"]:format(#group.writs, ns.Money(group.total),
      ns.Number(group.rep), ns.Money(group.per100)), 0.25, 1, 0.25)
  end
  if group.have > 0 then
    local text = group.have == 1 and L["You also hold 1 writ for %s: deliver it on the same trip."]:format(customer.name)
      or L["You also hold %d writs for %s: deliver them on the same trip."]:format(group.have, customer.name)
    GameTooltip:AddLine(text, 1, 0.82, 0, true)
  end
  local missing = #ns.CustomerWrits(customer) - #group.writs - group.have
  if missing > 0 then
    local text = missing == 1 and L["1 more writ for %s with no auction price yet."]:format(customer.name)
      or L["%d more writs for %s with no auction price yet."]:format(missing, customer.name)
    GameTooltip:AddLine(text, 0.6, 0.6, 0.6, true)
  end
  GameTooltip:AddLine(L["Click: search the auction house for these writs and their items (the materials, for items cheaper to craft) when it's open, else make the Auctionator buy list. Way: waypoint to %s."]:format(customer.name), 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

local function ZoneTooltip(row)
  local zone = row.zone
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:AddLine(zone.name)
  for _, group in ipairs(zone.npcs) do
    local customer = group.customer
    GameTooltip:AddLine(("%s |cff999999%.1f, %.1f|r"):format(customer.name, customer.x, customer.y), 1, 0.82, 0)
    WritLines(group.writs, "  ")
    WritLines(group.held, "  ")
  end
  if #zone.writs > 0 then
    GameTooltip:AddLine(L["All %d writs: %s for %s reputation, %s per 100"]:format(#zone.writs, ns.Money(zone.total),
      ns.Number(zone.rep), ns.Money(zone.per100)), 0.25, 1, 0.25)
  end
  if zone.have > 0 then
    local text = zone.have == 1 and L["You also hold 1 writ for NPCs here: deliver it on the same trip."]
      or L["You also hold %d writs for NPCs here: deliver them on the same trip."]:format(zone.have)
    GameTooltip:AddLine(text, 1, 0.82, 0, true)
  end
  GameTooltip:AddLine(L["Click: search the auction house for these writs and their items (the materials, for items cheaper to craft) when it's open, else make the Auctionator buy list. Way: waypoints to the NPCs (all of them with TomTom, else the first)."], 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

-- A crate of the By crate ranking (row.ranked, from ns.CheapestCrates): what it costs and what it gives.
local function RankedCrateTooltip(row)
  local entry = row.ranked
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:AddLine(entry.name)
  GameTooltip:AddLine(L["About %s Merchant's Favor"]:format(ns.Number(entry.favor)), 1, 1, 1)
  if entry.work then -- (Self-Found: every way to fill it, then what the best one takes)
    for _, option in ipairs(entry.options) do
      GameTooltip:AddDoubleLine(L["Fill: %d %s"]:format(option.count, option.name), ns.SelfFoundColored(option.work),
        1, 1, 1, 1, 1, 1)
    end
    if entry.work.parts then
      GameTooltip:AddLine(entry.fill.name, 1, 0.82, 0)
      ns.SelfFoundLines(entry.work, function(text, color)
        GameTooltip:AddLine(text, color[1], color[2], color[3])
      end)
    end
    GameTooltip:AddLine(L["Shift-click to link it."], 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
    return
  end
  GameTooltip:AddDoubleLine(L["The crate"], ns.Money(entry.price), 1, 1, 1, 1, 1, 1)
  if entry.fill then
    GameTooltip:AddDoubleLine(L["Fill: %d %s"]:format(entry.fill.count, entry.fill.name), ns.Money(entry.fillCost),
      1, 1, 1, 1, 1, 1)
  else
    GameTooltip:AddLine(L["Already filled: turn it in as it is."], 0.6, 0.6, 0.6, true)
  end
  GameTooltip:AddDoubleLine(L["Total"], ns.Money(entry.total), 1, 0.82, 0, 1, 0.82, 0)
  GameTooltip:AddDoubleLine(L["Per Merchant's Favor"], ns.Money(entry.perFavor), 0.25, 1, 0.25, 0.25, 1, 0.25)
  GameTooltip:AddLine(L["Click at the auction house to search for the crate and what fills it, else put both on the buy list. Shift-click to link it."], 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

local function CheapRow(index, parent)
  local row = CreateFrame("Button", nil, parent or window)
  row:SetSize(INNER, 16)
  local highlight = row:CreateTexture(nil, "HIGHLIGHT")
  highlight:SetAllPoints()
  highlight:SetColorTexture(ns.T.GOLD[1], ns.T.GOLD[2], ns.T.GOLD[3], 0.12)
  row.way = ns.T.Button(row, 40, 15, L["Way"])
  row.way:SetPoint("RIGHT", 0, 0)
  row.way:SetScript("OnClick", function()
    if row.zone then
      ns.SetZoneWaypoints(row.zone)
    elseif row.group then
      ns.SetCustomerWaypoint(row.group.customer)
    end
  end)
  row.way:Hide()
  row.name = Text(row)
  row.name:SetPoint("LEFT", 2, 0)
  row.name:SetPoint("RIGHT", -110, 0)
  row.name:SetWordWrap(false)
  row.cost = Text(row)
  row.cost:SetPoint("RIGHT", -2, 0)
  row.cost:SetJustifyH("RIGHT")
  row:SetScript("OnEnter", function(self)
    if self.ranked then
      RankedCrateTooltip(self)
    elseif self.zone then
      ZoneTooltip(self)
    elseif self.group then
      CustomerTooltip(self)
    elseif self.writID then
      ItemTooltip(self, self.writID, ns.SelfFound() and L["Click: waypoint to the NPC who takes it. Shift-click to link it."] or L["Click at the auction house to search for it and its item (or the item's materials, when crafting it is cheaper). Shift-click to link it."])
    end
  end)
  row:SetScript("OnLeave", HideTooltip)
  row:EnableMouseWheel(true)
  row:SetScript("OnMouseWheel", function(self, delta)
    if self.rankList then
      crateOffset = math.max(crateOffset - delta, 0)
      ns.RefreshWindow()
      return
    end
    cheapOffset = math.max(cheapOffset - delta * CHEAP_STEP, 0)
    Cheapest(ns.BagCounts())
    if GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
      self:GetScript("OnEnter")(self) -- the tooltip follows the row's new writ
    end
  end)
  row:SetScript("OnClick", function(self)
    local linkID = self.writID or (self.ranked and self.ranked.itemID)
    if linkID and IsShiftKeyDown and IsShiftKeyDown() then
      local link = ns.ItemLink(linkID)
      if link and ChatEdit_InsertLink then
        ChatEdit_InsertLink(link)
      end
      return
    end
    if ns.SelfFound() then
      local customer = self.writID and ns.WritCustomer(self.writID)
      if customer then
        ns.SetCustomerWaypoint(customer)
      end
      return
    end
    if self.ranked then
      if ns.AuctionHouseOpen() then
        ns.SearchRankedCrate(self.ranked)
      else
        ns.CreateRankedCrateBuyList(self.ranked)
      end
      return
    end
    local list = self.zone or self.group
    -- (you hold every writ: search what those still need)
    local entries = list and (#list.writs > 0 and list.writs or list.held)
    if ns.AuctionHouseOpen() then
      local writIDs = {}
      for _, entry in ipairs(entries or {}) do
        writIDs[#writIDs + 1] = entry.writID
      end
      if self.writID then
        writIDs[1] = self.writID
      end
      ns.SearchWrits(writIDs, ns.HeldWrits())
    elseif self.zone then
      ns.CreateZoneBuyList(self.zone)
    elseif self.group then
      ns.CreateCustomerBuyList(self.group)
    end
  end)
  row.index = index
  return row
end

-- The cheapest list's scroll bar, at the right of its rows: drag it, click its track or turn the wheel on it. Shown
-- only while the list is longer than its rows, which are then BAR_SPACE narrower.
local BAR_SPACE = 10
local BAR_WIDTH = 6
local BAR_MIN_THUMB = 16

local function CheapBar(parent)
  local bar = CreateFrame("Slider", nil, parent)
  bar:SetOrientation("VERTICAL")
  bar:SetSize(BAR_WIDTH, CHEAP_ROWS * 16)
  bar:SetHitRectInsets(-3, -4, 0, 0) -- easier to grab than it is wide
  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  track:SetColorTexture(0, 0, 0, 0.4)
  local thumb = bar:CreateTexture(nil, "ARTWORK")
  thumb:SetColorTexture(ns.T.GOLD_DEEP[1], ns.T.GOLD_DEEP[2], ns.T.GOLD_DEEP[3], 0.9)
  thumb:SetSize(BAR_WIDTH, BAR_MIN_THUMB)
  bar:SetThumbTexture(thumb)
  bar.thumb = thumb
  bar:SetMinMaxValues(0, 0)
  bar:SetValueStep(1)
  if bar.SetObeyStepOnDrag then
    bar:SetObeyStepOnDrag(true)
  end
  bar:SetValue(0)
  bar:EnableMouseWheel(true)
  bar:SetScript("OnMouseWheel", function(_, delta)
    cheapOffset = math.max(cheapOffset - delta * CHEAP_STEP, 0)
    Cheapest(ns.BagCounts())
  end)
  bar:SetScript("OnValueChanged", function(self, value)
    local offset = math.floor(value + 0.5)
    if self.updating or offset == cheapOffset then
      return -- set by UpdateCheapBar, or still on the same row
    end
    cheapOffset = offset
    Cheapest(ns.BagCounts())
  end)
  bar:Hide()
  return bar
end

-- Fits the scroll bar to a list of `total` rows at cheapOffset.
local function UpdateCheapBar(total)
  local bar = window.cheapBar
  local scrolls = total > CHEAP_ROWS
  for _, row in ipairs(window.rows) do
    row:SetWidth(scrolls and INNER - BAR_SPACE or INNER)
  end
  if scrolls then
    bar.updating = true -- (SetMinMaxValues and SetValue call OnValueChanged)
    bar.thumb:SetHeight(math.max(CHEAP_ROWS * 16 * CHEAP_ROWS / total, BAR_MIN_THUMB))
    bar:SetMinMaxValues(0, total - CHEAP_ROWS)
    bar:SetValue(cheapOffset)
    bar.updating = false
  end
  bar:SetShown(scrolls)
end

-- Lays a cheapest row out for a writ (cost at the right edge) or an NPC (cost left of the Way button).
local function CheapLayout(row, byNPC)
  row.way:SetShown(byNPC)
  row.cost:ClearAllPoints()
  row.cost:SetPoint("RIGHT", byNPC and -46 or -2, 0)
  row.name:SetPoint("RIGHT", byNPC and -200 or -110, 0)
end

-- Delivery rows: one per customer, with the writs you hold for them ------------------------------------

local function WritName(writID)
  return ns.WritItemName(writID)
end

local function Way(row)
  local group = row.group
  if not group then
    return
  end
  if group.customer then
    ns.SetCustomerWaypoint(group.customer)
  elseif group.writs[1].questID then
    ns.SetWritWaypoint(group.writs[1].questID, WritName(group.writs[1].writID))
  end
end

-- A crate to fill (row.crate, from ns.CratesToFill): its Favor and every way to fill it, cheapest first.
local function CrateTooltip(row)
  local crate = row.crate
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:AddLine(crate.info.name)
  GameTooltip:AddLine(L["%d in your bags: about %s Merchant's Favor each"]:format(crate.count,
    ns.Number(crate.favor)), 1, 1, 1, true)
  for _, option in ipairs(crate.options) do
    local have = option.owned > 0 and (" |cff999999" .. L["(you have %d)"]:format(option.owned) .. "|r") or ""
    GameTooltip:AddDoubleLine(L["Fill: %d %s"]:format(option.count, option.name) .. have,
      option.work and ns.SelfFoundColored(option.work) or option.cost and ns.Money(option.cost)
        or ("|cff999999" .. L["no price"] .. "|r"), 1, 1, 1, 1, 1, 1)
  end
  if #crate.options == 0 then
    GameTooltip:AddLine(L["What fills it isn't known."], 0.6, 0.6, 0.6, true)
  end
  GameTooltip:AddLine(ns.SelfFound() and L["Shift-click to link it."] or L["Click: search the auction house for what fills it when it's open, else make the Auctionator buy list with the cheapest fill for all of them."], 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

local function DeliveryTooltip(row)
  if row.crate then
    CrateTooltip(row)
    return
  end
  local group = row.group
  if not group then
    return
  end
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  local customer = group.customer
  if customer then
    GameTooltip:AddLine(customer.name)
    GameTooltip:AddLine(("%s %.1f, %.1f%s"):format(ns.MapName(customer.mapID), customer.x, customer.y,
      customer.learned and (" " .. L["(seen at your turn-in)"]) or customer.collected and (" " .. L["(players' data)"])
      or ""), 0.6, 0.6, 0.6)
  else
    GameTooltip:AddLine(WritName(group.writs[1].writID))
    GameTooltip:AddLine(L["Who takes this writ isn't known yet. Use it, and the game marks the spot on your map; the addon remembers the NPC once you turn it in."], 1, 1, 1, true)
  end
  local mine = {}
  for _, entry in ipairs(group.writs) do
    mine[entry.writID] = true
    local state
    if entry.ready then
      state = "|cff40ff40" .. L["ready"] .. "|r"
    elseif entry.questID then
      state = "|cffffd100" .. L["needs the item"] .. "|r"
    else
      state = "|cff999999" .. L["not opened, needs the item"] .. "|r"
    end
    GameTooltip:AddDoubleLine(WritName(entry.writID), state, 1, 1, 1, 1, 1, 1)
  end
  if customer then
    local others = {}
    for _, writID in ipairs(ns.CustomerWrits(customer)) do
      if not mine[writID] then
        others[#others + 1] = WritName(writID)
      end
    end
    if #others > 0 then
      GameTooltip:AddLine(L["Also takes: %s"]:format(table.concat(others, ", ")), 0.6, 0.6, 0.6, true)
    end
  end
  GameTooltip:Show()
end

local function DeliveryRow(parent)
  local row = CreateFrame("Button", nil, parent or window)
  row:SetSize(INNER, 18)
  local highlight = row:CreateTexture(nil, "HIGHLIGHT")
  highlight:SetAllPoints()
  highlight:SetColorTexture(ns.T.GOLD[1], ns.T.GOLD[2], ns.T.GOLD[3], 0.12)
  row:SetScript("OnEnter", DeliveryTooltip)
  row:SetScript("OnLeave", HideTooltip)
  row.way = ns.T.Button(row, 44, 16, L["Way"])
  row.way:SetPoint("RIGHT", 0, 0)
  row.way:SetScript("OnClick", function()
    Way(row)
  end)
  row.way:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Waypoint"])
    GameTooltip:AddLine(L["Puts a waypoint on who takes these writs (TomTom when installed)."], 1, 1, 1, true)
    GameTooltip:Show()
  end)
  row.way:SetScript("OnLeave", HideTooltip)
  row.start = ns.T.Button(row, 48, 16, L["Start"])
  row.start:SetPoint("RIGHT", row.way, "LEFT", -4, 0)
  row.start:SetScript("OnClick", function()
    local writID = row.group and ns.StartableWrit(row.group)
    if writID then
      local ok, why = ns.StartWrit(writID)
      if not ok and why then
        print(ns.T.Prefix("Commerce Authority") .. why)
      end
    end
  end)
  row.start:SetScript("OnEnter", function(self)
    local writID = row.group and ns.StartableWrit(row.group)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Start"])
    GameTooltip:AddLine(L["Opens the quest of %s: your bags hold what it asks for. Each click starts one writ."]:format(
      writID and WritName(writID) or L["the writ"]), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  row.start:SetScript("OnLeave", HideTooltip)
  row.start:Hide()
  row.name = Text(row)
  row.name:SetPoint("LEFT", 2, 0)
  row.name:SetPoint("RIGHT", row.way, "LEFT", -6, 0)
  row.name:SetWordWrap(false)
  -- a crate to fill: search for what fills it (or the buy list away from the auction house)
  row:SetScript("OnClick", function(self)
    if not self.crate then
      return
    end
    if IsShiftKeyDown and IsShiftKeyDown() then
      local link = ns.ItemLink and ns.ItemLink(self.crate.itemID)
      if link and ChatEdit_InsertLink then
        ChatEdit_InsertLink(link)
      end
    elseif ns.SelfFound() then
      return -- (nothing to search or buy)
    elseif ns.AuctionHouseOpen() then
      ns.SearchCrate(self.crate)
    else
      ns.CreateCrateBuyList(self.crate)
    end
  end)
  return row
end

-- Goal rows (2026-12-20, like WaylaidCost's progress goals): a heading with the goal button (click: the next goal,
-- right-click: the one before; ns.StepGoal), a bar of how far you are with the Add to buy list button beside it,
-- and a line of what it takes. `kind` "writs" or "crates"; the goal is saved per character (Shopping.lua).
local GOAL_HELP = {
  writs = L["A standing with your side's Commerce faction, or more reputation from now: how far you are, how many writs it takes in the ranking you chose (By writ, NPC or zone) and what they cost. Saved for this character."],
  crates = L["An amount of Merchant's Favor: how far you are, how many crates it takes (the one with the least gold per Favor) and what they cost. Saved for this character."],
}
local GOAL_EMPTY = {
  writs = L["No goal. Pick a standing or more reputation with the button to see what it takes."],
  crates = L["No goal. Pick an amount of Merchant's Favor with the button to see what it takes."],
}
-- (the Writs tab without "+N" goals: the game doesn't give your reputation yet, or you are Exalted)
local GOAL_EMPTY_NOREP = L["No goal. Pick a standing with the button to see what it takes (+N reputation goals wait until the game shows your reputation with the faction)."]
local GOAL_EMPTY_EXALTED = L["%s: no reputation goal left. Merchant's Favor goals are on the Crates tab."]

local function GoalRows(pane, kind)
  local T = ns.T
  local block = { kind = kind }
  local heading = T.Heading(pane, L["Goal"], INNER - 104)
  heading:SetPoint("TOPLEFT", PAD, GOAL_Y)
  local pick = T.Button(pane, 96, 18, ns.GoalLabel(ns.Goal(kind), true))
  pick:SetPoint("TOPRIGHT", -PAD, GOAL_Y + 2)
  pick:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  pick:SetScript("OnClick", function(self, button)
    ns.StepGoal(kind, button == "RightButton" and -1 or 1)
    ns.RefreshWindow()
    if GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
      self:GetScript("OnEnter")(self) -- the tooltip follows the new goal
    end
  end)
  pick:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Goal"] .. ": " .. ns.GoalLabel(ns.Goal(kind)))
    GameTooltip:AddLine(GOAL_HELP[kind], 1, 1, 1, true)
    GameTooltip:AddLine(L["Click: the next goal. Right-click: the one before."], 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
  pick:SetScript("OnLeave", HideTooltip)
  block.pick = pick

  local bar = CreateFrame("Frame", nil, pane)
  bar:SetPoint("TOPLEFT", PAD, GOAL_Y - 22)
  bar:SetSize(INNER - 106, 12)
  local back = bar:CreateTexture(nil, "BACKGROUND")
  back:SetAllPoints()
  back:SetColorTexture(0, 0, 0, 0.6)
  bar.fill = bar:CreateTexture(nil, "ARTWORK")
  bar.fill:SetPoint("TOPLEFT")
  bar.fill:SetPoint("BOTTOMLEFT")
  bar.fill:SetColorTexture(T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.75)
  bar.bags = bar:CreateTexture(nil, "ARTWORK", nil, -1)
  bar.bags:SetPoint("TOPLEFT", bar.fill, "TOPRIGHT")
  bar.bags:SetPoint("BOTTOMLEFT", bar.fill, "BOTTOMRIGHT")
  bar.bags:SetColorTexture(T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.3)
  T.Outline(bar, 0, T.BRONZE, 1)
  bar.text = Text(bar)
  bar.text:SetPoint("LEFT", 4, 0)
  bar.text:SetPoint("RIGHT", -4, 0)
  bar.text:SetJustifyH("CENTER")
  bar.text:SetWordWrap(false)
  block.bar = bar

  local buy = T.Button(pane, 100, 20, L["Add to buy list"])
  buy:SetPoint("TOPRIGHT", -PAD, GOAL_Y - 18)
  buy:SetScript("OnClick", function()
    ns.CreateGoalBuyList(kind)
  end)
  buy:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Add to buy list"])
    local progress = ns.GoalProgress(kind)
    if kind == "crates" then
      GameTooltip:AddLine(L["Makes the Auctionator shopping list \"%s\" with the crates this goal takes (the one with the least gold per Favor) and what fills them."]:format(ns.SHOPPING_LIST), 1, 1, 1, true)
      if progress and progress.crate and progress.afterBags > 0 then
        GameTooltip:AddLine(L["%s: about %s for %s Favor"]:format(("%d x %s"):format(progress.count, progress.crate.name),
          ns.Money(progress.cost), ns.Number(progress.count * progress.crate.favor)), 0.25, 1, 0.25, true)
      end
      if progress and #progress.fills.items > 0 then
        GameTooltip:AddLine(L["(+ %s to fill your crates)"]:format(ns.Money(progress.fills.cost)), 0.25, 1, 0.25, true)
      end
    else
      GameTooltip:AddLine(L["Makes the Auctionator shopping list \"%s\" with the writs this goal takes (at most %d) and the items they ask for."]:format(ns.SHOPPING_LIST, ns.GOAL_LIST_WRITS), 1, 1, 1, true)
      local plan = progress and progress.plan
      if plan and #plan.picks > 0 then
        GameTooltip:AddLine(L["%d writs, about %s reputation, about %s"]:format(#plan.picks, ns.Number(plan.rep),
          ns.Money(plan.cost)), 0.25, 1, 0.25)
      end
    end
    GameTooltip:Show()
  end)
  buy:SetScript("OnLeave", HideTooltip)
  block.buy = buy

  block.detail = Text(pane)
  block.detail:SetPoint("TOPLEFT", PAD + 2, GOAL_Y - 40)
  block.detail:SetPoint("RIGHT", -PAD, 0)
  block.detail:SetWordWrap(true) -- at most two lines: the window keeps room for them above the session line
  if block.detail.SetMaxLines then
    block.detail:SetMaxLines(2)
  end
  return block
end

-- What a goal still takes: "By writ: 24 writs, about 12g 40s", "3 x Sealed Expert Crate, about 1g 80s".
local function GoalDetail(kind, progress)
  if progress.reached then
    return "|cff40ff40" .. L["Goal reached."] .. "|r"
  elseif progress.unknown then
    return "|cffffd100" .. L["Your reputation with the faction can't be read yet (a folded header in the reputation window?): this goal waits for it."] .. "|r"
  end
  if ns.SelfFound() then
    return ns.SelfFoundGoalText(kind, progress)
  end
  local fills = kind == "crates" and progress.fills
  local fillText = fills and (#fills.items > 0 or fills.unpriced > 0)
    and (ns.ShortMoney(fills.cost) .. (fills.unpriced > 0 and "+" or ""))
  if progress.afterBags <= 0 then
    if fillText then
      return "|cff40ff40" .. L["Your crates reach it once filled: their fill costs about %s."]:format(fillText) .. "|r"
    end
    return "|cff40ff40" .. (kind == "crates" and L["The crates in your bags reach it: turn them in."]
      or L["The writs in your bags reach it: turn them in."]) .. "|r"
  elseif kind == "crates" then
    if not progress.crate then
      return "|cff999999" .. L["No priced crates yet: scan the auction house."] .. "|r"
    end
    local text = L["%d x %s, about %s"]:format(progress.count, progress.crate.name, ns.ShortMoney(progress.cost))
    if fillText then
      text = text .. " |cff999999" .. L["(+ %s to fill your crates)"]:format(fillText) .. "|r"
    end
    return text
  end
  local plan = progress.plan
  if #plan.picks == 0 then
    return "|cff999999" .. L["No priced writs yet: scan the auction house."] .. "|r"
  end
  local text
  if plan.mode == "npc" then
    text = L["%d writs from %d NPCs, about %s"]:format(#plan.picks, plan.groups, ns.ShortMoney(plan.cost))
  elseif plan.mode == "zone" then
    text = L["%d writs in %d zones, about %s"]:format(#plan.picks, plan.groups, ns.ShortMoney(plan.cost))
  else
    text = L["%d writs, about %s"]:format(#plan.picks, ns.ShortMoney(plan.cost))
  end
  text = ("%s: %s"):format(MODE_LABELS[plan.mode] or MODE_LABELS.writ, text)
  if plan.short then
    text = text .. " |cffffd100" .. L["(only %s reputation on sale)"]:format(ns.Number(plan.rep)) .. "|r"
  end
  return text
end

local function RefreshGoal(block, counts)
  local progress = ns.GoalProgress(block.kind, counts)
  block.pick:SetText(ns.GoalLabel(progress and progress.goal, true))
  local bar = block.bar
  if not progress then
    bar:Hide()
    block.buy:Hide()
    local empty = GOAL_EMPTY[block.kind]
    if block.kind == "writs" then
      local faction = ns.Faction()
      if faction and (faction.standingID or 0) >= 8 then
        empty = GOAL_EMPTY_EXALTED:format(ns.StandingName(8))
      elseif not (faction and tonumber(faction.value)) then
        empty = GOAL_EMPTY_NOREP
      end
    end
    block.detail:SetText("|cff999999" .. empty .. "|r")
    return progress
  end
  bar:Show()
  block.buy:SetShown(ns.GoalBuyable(block.kind, progress))
  local width = bar:GetWidth()
  local done = math.min(math.max(progress.done or 0, 0), 1)
  bar.fill:SetWidth(math.max(done * width, 0.01))
  local bags = math.min(progress.bags or 0, progress.needed) / math.max(progress.span or 1, 1)
  bar.bags:SetWidth(math.max(math.min(bags, 1 - done) * width, 0.01))
  local text
  if progress.reached then
    text = progress.label
  else
    text = L["%s to go"]:format(ns.Number(math.ceil(progress.needed)))
    if (progress.bags or 0) > 0 then
      text = text .. " " .. L["(%s after your bags)"]:format(ns.Number(math.ceil(progress.afterBags)))
    end
  end
  bar.text:SetText(("%s  |cff999999%d%%|r"):format(text, math.floor(done * 100)))
  block.detail:SetText(GoalDetail(block.kind, progress))
  return progress
end

local function Create()
  local T = ns.T
  window = CreateFrame("Frame", "CommerceAuthorityWindow", UIParent)
  window:SetSize(WIDTH, HEIGHT)
  window:SetFrameStrata("MEDIUM")
  window:SetClampedToScreen(true)
  window:SetMovable(true)
  window:EnableMouse(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    SavePosition(self)
  end)
  window:SetScript("OnShow", function()
    ns.RefreshWindow()
  end)
  T.Stone(window)
  T.TitleBar(window, "Commerce Authority")
  local close = T.CloseButton(window)
  close:SetPoint("TOPRIGHT", -10, -9)
  close:SetScript("OnClick", function()
    window:Hide()
  end)
  -- Esc closes it, like other windows.
  if UISpecialFrames then
    table.insert(UISpecialFrames, "CommerceAuthorityWindow")
  end
  -- Alt + drag a corner: bigger or smaller (after the OnShow script above: SetScript would drop the hook)
  T.Scalable(window, "window", CommerceAuthorityDB and CommerceAuthorityDB.panelScale)

  -- the two tabs and their panes (each pane covers the window; its parts keep window coordinates)
  window.panes, window.tabs = {}, {}
  for index, key in ipairs({ "writs", "crates", "characters" }) do
    local pane = CreateFrame("Frame", nil, window)
    pane:SetAllPoints(window)
    pane:Hide()
    window.panes[key] = pane
    local tab = T.Button(window, 96, 22, TAB_LABELS[key])
    tab:SetPoint("TOPLEFT", PAD + (index - 1) * 100, -38)
    tab.mark = tab:CreateTexture(nil, "OVERLAY")
    tab.mark:SetPoint("BOTTOMLEFT", 3, 2)
    tab.mark:SetPoint("BOTTOMRIGHT", -3, 2)
    tab.mark:SetHeight(2)
    tab.mark:SetColorTexture(T.GOLD[1], T.GOLD[2], T.GOLD[3], 1)
    tab.key = key
    tab:SetScript("OnClick", function()
      ns.SelectWindowTab(key)
    end)
    window.tabs[key] = tab
  end
  local writs, crates, characters = window.panes.writs, window.panes.crates, window.panes.characters
  local function PaneHeading(pane, y, text)
    local heading = T.Heading(pane, text, INNER)
    heading:SetPoint("TOPLEFT", PAD, y)
    return heading
  end

  -- Writs ------------------------------------------------------------------------------------------------
  window.faction = Text(writs, "GameFontNormal")
  window.faction:SetPoint("TOPLEFT", PAD, -70)
  window.faction:SetPoint("RIGHT", -PAD, 0)
  window.faction:SetWordWrap(false)

  local bar = CreateFrame("Frame", nil, writs)
  bar:SetPoint("TOPLEFT", PAD, -90)
  bar:SetSize(INNER, 12)
  local barBack = bar:CreateTexture(nil, "BACKGROUND")
  barBack:SetAllPoints()
  barBack:SetColorTexture(0, 0, 0, 0.6)
  bar.fill = bar:CreateTexture(nil, "ARTWORK")
  bar.fill:SetPoint("TOPLEFT")
  bar.fill:SetPoint("BOTTOMLEFT")
  bar.fill:SetColorTexture(0.2, 0.7, 0.3, 1)
  bar.bags = bar:CreateTexture(nil, "ARTWORK", nil, -1)
  bar.bags:SetPoint("TOPLEFT", bar.fill, "TOPRIGHT")
  bar.bags:SetPoint("BOTTOMLEFT", bar.fill, "BOTTOMRIGHT")
  bar.bags:SetColorTexture(0.2, 0.7, 0.3, 0.35)
  T.Outline(bar, 0, T.BRONZE, 1)
  bar.text = Text(bar)
  bar.text:SetPoint("CENTER")
  window.bar = bar

  PaneHeading(writs, -112, L["In your bags"])
  window.bags = Text(writs)
  window.bags:SetPoint("TOPLEFT", PAD, -132)
  window.bags:SetPoint("RIGHT", -PAD, 0)
  window.bags:SetSpacing(2)

  -- shorter on both sides (title still centred like the others), leaving room for the button at the right
  local deliveries = T.Heading(writs, L["Deliveries"], INNER - 2 * 84)
  deliveries:SetPoint("TOP", window, "TOP", 0, -176)
  local allNPCs = T.Button(writs, 76, 18, L["All NPCs"])
  allNPCs:SetPoint("RIGHT", window, "TOPRIGHT", -PAD, -184) -- vertically on the heading's middle
  allNPCs:SetScript("OnClick", function()
    ns.ToggleNPCWindow()
  end)
  allNPCs:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Writ NPCs"])
    GameTooltip:AddLine(L["Every NPC who takes writs, with all its writs and which of them you have (%s)."]:format(
      "/aca npcs"), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  allNPCs:SetScript("OnLeave", HideTooltip)
  local route = T.Button(writs, 76, 18, L["Route"])
  route:SetPoint("LEFT", window, "TOPLEFT", PAD, -184) -- on the heading's middle, left, like All NPCs on the right
  route:SetScript("OnClick", function()
    ns.SetDeliveryRoute()
  end)
  route:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Delivery route"])
    GameTooltip:AddLine(L["Waypoints to the NPCs who take your ready writs, nearest first (every writ you hold when none is ready). With TomTom every stop gets one; else the first, and chat names the rest (%s)."]:format("/aca route"), 1, 1, 1, true)
    local stops = ns.DeliveryRoute()
    if stops[1] then
      GameTooltip:AddLine(L["Next: %s, %s"]:format(stops[1].group.customer.name,
        ns.MapName(stops[1].group.customer.mapID)), 0.25, 1, 0.25)
    end
    GameTooltip:AddLine(L["The world map shows these NPCs too (option Writ NPCs on the map)."], 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
  route:SetScript("OnLeave", HideTooltip)
  window.route = route
  window.deliveries = {}
  for index = 1, DELIVERY_ROWS do
    local row = DeliveryRow(writs)
    row:SetPoint("TOPLEFT", PAD, -194 - (index - 1) * 18)
    window.deliveries[index] = row
  end
  window.noDeliveries = Text(writs, "GameFontDisableSmall")
  window.noDeliveries:SetPoint("TOPLEFT", PAD + 2, -196)
  window.noDeliveries:SetPoint("RIGHT", -PAD, 0)

  PaneHeading(writs, -276, L["Next standings"])
  window.goals = Text(writs)
  window.goals:SetPoint("TOPLEFT", PAD, -296)
  window.goals:SetPoint("RIGHT", -PAD, 0)
  window.goals:SetSpacing(2)

  window.cheapHeading = PaneHeading(writs, -356, L["Cheapest reputation"])
  local mine = T.Check(writs, L["Only my professions"], "GameFontHighlightSmall")
  mine:SetPoint("TOPLEFT", PAD - 4, -372)
  mine:SetScript("OnShow", function(self)
    self:SetChecked(CommerceAuthorityDB.onlyMyProfessions)
  end)
  mine:SetScript("OnClick", function(self)
    CommerceAuthorityDB.onlyMyProfessions = self:GetChecked() and true or false
    cheapOffset = 0
    ns.InvalidateCheapest()
    ns.RefreshWindow()
  end)
  mine:SetChecked(CommerceAuthorityDB.onlyMyProfessions)
  ns.FitCheck(mine)
  window.mine = mine
  local mode = T.Button(writs, 84, 20, MODE_LABELS[ns.CheapestMode()])
  mode:SetPoint("TOPLEFT", PAD + 160, -373)
  mode:SetScript("OnClick", function(self)
    ns.SetCheapestMode(NEXT_MODE[ns.CheapestMode()])
    cheapOffset = 0
    self:SetText(MODE_LABELS[ns.CheapestMode()])
    ns.RefreshWindow()
    if GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
      self:GetScript("OnEnter")(self) -- the tooltip follows the new ranking
    end
  end)
  mode:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(MODE_LABELS[ns.CheapestMode()])
    GameTooltip:AddLine(MODE_HELP[ns.CheapestMode()], 1, 1, 1, true)
    GameTooltip:AddLine(L["Click to switch: by writ, by NPC, by zone."], 0.6, 0.6, 0.6)
    GameTooltip:AddLine(L["(scroll for more)"], 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  mode:SetScript("OnLeave", HideTooltip)
  window.mode = mode
  window.selfHint = Text(writs, "GameFontDisableSmall")
  window.selfHint:SetPoint("TOPLEFT", PAD + 2, -377)
  window.selfHint:SetPoint("RIGHT", -PAD, 0)
  window.selfHint:SetWordWrap(false)
  window.selfHint:Hide()
  local buy = T.Button(writs, 96, 20, L["Buy list"])
  buy:SetPoint("TOPRIGHT", -PAD, -373)
  buy:SetScript("OnClick", function()
    if ns.CheapestMode() == "zone" then
      ns.CreateZoneBuyList(ns.CheapestZones(1)[1])
    elseif ns.CheapestMode() == "npc" then
      ns.CreateCustomerBuyList(ns.CheapestCustomers(1)[1])
    else
      ns.CreateBuyList()
    end
  end)
  buy:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Buy list"])
    if ns.CheapestMode() == "zone" then
      local zone = ns.CheapestZones(1)[1]
      GameTooltip:AddLine(L["Makes the Auctionator shopping list \"%s\" with every priced writ taken in the cheapest zone, and the items they ask for. Click a zone's row for that zone's."]:format(ns.SHOPPING_LIST), 1, 1, 1, true)
      if zone then
        GameTooltip:AddLine(L["%s: %d writs for %d NPCs, %s reputation, about %s"]:format(zone.name, #zone.writs,
          #zone.npcs, ns.Number(zone.rep), ns.Money(zone.total)), 0.25, 1, 0.25)
      end
      GameTooltip:Show()
      return
    end
    if ns.CheapestMode() == "npc" then
      local group = ns.CheapestCustomers(1)[1]
      GameTooltip:AddLine(L["Makes the Auctionator shopping list \"%s\" with every priced writ the cheapest NPC takes, and the items they ask for. Click an NPC's row for that NPC's."]:format(ns.SHOPPING_LIST), 1, 1, 1, true)
      if group then
        GameTooltip:AddLine(L["%s: %d writs, %s reputation, about %s"]:format(group.customer.name, #group.writs,
          ns.Number(group.rep), ns.Money(group.total)), 0.25, 1, 0.25)
      end
      GameTooltip:Show()
      return
    end
    local plan = ns.PlanPurchases()
    GameTooltip:AddLine(L["Makes the Auctionator shopping list \"%s\": the cheapest writs for the reputation you still need to your next standing, and the items they ask for."]:format(ns.SHOPPING_LIST), 1, 1, 1, true)
    if #plan.picks > 0 then
      GameTooltip:AddLine(L["%d writs, about %s reputation, about %s"]:format(#plan.picks, ns.Number(plan.rep),
        ns.Money(plan.cost)), 0.25, 1, 0.25)
    end
    GameTooltip:Show()
  end)
  buy:SetScript("OnLeave", HideTooltip)
  window.buy = buy

  window.rows = {}
  for index = 1, CHEAP_ROWS do
    local row = CheapRow(index, writs)
    row:SetPoint("TOPLEFT", PAD, -398 - (index - 1) * 16)
    window.rows[index] = row
  end
  window.cheapBar = CheapBar(writs)
  window.cheapBar:SetPoint("TOPRIGHT", -PAD, -398)
  window.empty = Text(writs, "GameFontDisableSmall")
  window.empty:SetPoint("TOPLEFT", PAD + 2, -400)
  window.empty:SetPoint("RIGHT", -PAD, 0)

  -- Crates -----------------------------------------------------------------------------------------------
  window.favor = Text(crates, "GameFontNormal")
  window.favor:SetPoint("TOPLEFT", PAD, -70)
  window.favor:SetPoint("RIGHT", -PAD, 0)
  window.favor:SetWordWrap(false)

  PaneHeading(crates, -92, L["In your bags"])
  window.crateBags = Text(crates)
  window.crateBags:SetPoint("TOPLEFT", PAD, -112)
  window.crateBags:SetPoint("RIGHT", -PAD, 0)
  window.crateBags:SetSpacing(2)

  PaneHeading(crates, -150, L["Crates to fill"])
  window.fills = {}
  for index = 1, FILL_ROWS do
    local row = DeliveryRow(crates)
    row:SetPoint("TOPLEFT", PAD, -168 - (index - 1) * 18)
    window.fills[index] = row
  end
  window.noFills = Text(crates, "GameFontDisableSmall")
  window.noFills:SetPoint("TOPLEFT", PAD + 2, -170)
  window.noFills:SetPoint("RIGHT", -PAD, 0)

  local rankHeading = PaneHeading(crates, -266, L["Cheapest Merchant's Favor"])
  window.rankHeading = rankHeading
  rankHeading:SetWidth(INNER - 92) -- (room for the sort button)
  local sort = T.Button(crates, 86, 18, SORT_LABELS[ns.CrateSort()])
  sort:SetPoint("TOPRIGHT", -PAD, -262)
  sort:SetScript("OnClick", function(self)
    ns.SetCrateSort(ns.CrateSort() == "favor" and "total" or "favor")
    self:SetText(SORT_LABELS[ns.CrateSort()])
    crateOffset = 0
    ns.RefreshWindow()
    if GameTooltip.IsOwned and GameTooltip:IsOwned(self) then
      self:GetScript("OnEnter")(self) -- the tooltip follows the new order
    end
  end)
  sort:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(SORT_LABELS[ns.CrateSort()])
    GameTooltip:AddLine(SORT_HELP[ns.CrateSort()], 1, 1, 1, true)
    GameTooltip:AddLine(L["Click to switch: cheapest, per Favor."], 0.6, 0.6, 0.6)
    GameTooltip:Show()
  end)
  sort:SetScript("OnLeave", HideTooltip)
  window.crateSort = sort
  window.rankHint = Text(crates, "GameFontDisableSmall")
  window.rankHint:SetPoint("TOPLEFT", PAD + 2, -288)
  window.rankHint:SetPoint("RIGHT", -PAD - 104, 0)
  window.rankHint:SetWordWrap(false)
  window.rankHint:SetText(SORT_HINT[ns.CrateSort()])
  local rankBuy = T.Button(crates, 96, 20, L["Buy list"])
  rankBuy:SetPoint("TOPRIGHT", -PAD, -283)
  rankBuy:SetScript("OnClick", function()
    ns.CreateRankedCrateBuyList(ns.CheapestCrates(1)[1])
  end)
  rankBuy:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L["Buy list"])
    local entry = ns.CheapestCrates(1)[1]
    GameTooltip:AddLine(L["Makes the Auctionator shopping list \"%s\" with the list's first crate and what fills it. Click a crate's row for that crate."]:format(ns.SHOPPING_LIST), 1, 1, 1, true)
    if entry then
      GameTooltip:AddLine(L["%s: about %s for %s Favor"]:format(entry.name, ns.Money(entry.total),
        ns.Number(entry.favor)), 0.25, 1, 0.25)
    end
    GameTooltip:Show()
  end)
  rankBuy:SetScript("OnLeave", HideTooltip)
  window.rankBuy = rankBuy
  window.rankRows = {}
  for index = 1, RANK_ROWS do
    local row = CheapRow(index, crates)
    row.rankList = true
    row:SetPoint("TOPLEFT", PAD, -310 - (index - 1) * 16)
    window.rankRows[index] = row
  end
  window.rankEmpty = Text(crates, "GameFontDisableSmall")
  window.rankEmpty:SetPoint("TOPLEFT", PAD + 2, -312)
  window.rankEmpty:SetPoint("RIGHT", -PAD, 0)

  -- the goal rows at the foot of both tabs
  window.writGoal = GoalRows(writs, "writs")
  window.crateGoal = GoalRows(crates, "crates")

  -- Characters -------------------------------------------------------------------------------------------
  PaneHeading(characters, -70, L["Your characters"])
  window.charRows = {}
  for index = 1, CHAR_ROWS do
    local row = CreateFrame("Button", nil, characters)
    row:SetSize(INNER, CHAR_ROW_HEIGHT - 2)
    row:SetPoint("TOPLEFT", PAD, -90 - (index - 1) * CHAR_ROW_HEIGHT)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetColorTexture(T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.12)
    row.name = Text(row, "GameFontNormalSmall")
    row.name:SetPoint("TOPLEFT", 2, -2)
    row.name:SetPoint("RIGHT", -110, 0)
    row.name:SetWordWrap(false)
    row.favor = Text(row)
    row.favor:SetPoint("TOPRIGHT", -2, -2)
    row.favor:SetJustifyH("RIGHT")
    row.detail = Text(row, "GameFontDisableSmall")
    row.detail:SetPoint("TOPLEFT", 2, -15)
    row.detail:SetPoint("RIGHT", -90, 0)
    row.detail:SetWordWrap(false)
    row.seen = Text(row, "GameFontDisableSmall")
    row.seen:SetPoint("TOPRIGHT", -2, -15)
    row.seen:SetJustifyH("RIGHT")
    row:RegisterForClicks("AnyUp")
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta)
      charOffset = math.max(charOffset - delta, 0)
      ns.RefreshWindow()
    end)
    row:SetScript("OnClick", function(self, button)
      if button == "RightButton" and IsShiftKeyDown and IsShiftKeyDown() and self.entry and not self.entry.current then
        ns.ForgetCharacter(self.entry.key)
        ns.RefreshWindow()
      end
    end)
    row:SetScript("OnEnter", function(self)
      local entry = self.entry
      if not entry then
        return
      end
      local record = entry.record
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine(("%s - %s"):format(record.name, record.realm or "?"))
      local standing, bags = ns.CharacterLines(record)
      GameTooltip:AddLine(("%s: %s"):format(ns.FactionNameOf(record.side), standing), 1, 1, 1)
      GameTooltip:AddLine(L["Merchant's Favor: %s"]:format(ns.Number(record.favor or 0)), 1, 1, 1)
      GameTooltip:AddLine(bags, 1, 1, 1, true)
      if (record.crateFavor or 0) > 0 then
        GameTooltip:AddLine(L["Its filled crates: about %s Favor"]:format(
          ns.Number(ns.ExpectedFavor(record.crateFavor))), 0.25, 1, 0.25)
      end
      GameTooltip:AddLine(L["Last seen %s."]:format(ns.SeenText(record.time)), 0.6, 0.6, 0.6)
      if not entry.current then
        GameTooltip:AddLine(L["Shift-right-click to forget this character."], 0.6, 0.6, 0.6)
      end
      GameTooltip:Show()
    end)
    row:SetScript("OnLeave", HideTooltip)
    window.charRows[index] = row
  end
  window.charEmpty = Text(characters, "GameFontDisableSmall")
  window.charEmpty:SetPoint("TOPLEFT", PAD + 2, -92)
  window.charEmpty:SetPoint("RIGHT", -PAD, 0)
  window.charTotal = Text(characters)
  window.charTotal:SetPoint("TOPLEFT", PAD, -94 - CHAR_ROWS * CHAR_ROW_HEIGHT)
  window.charTotal:SetPoint("RIGHT", -PAD, 0)
  window.charTotal:SetWordWrap(false)

  window.session = Text(window, "GameFontDisableSmall")
  window.session:SetPoint("BOTTOMLEFT", PAD, 14)
  window.session:SetPoint("RIGHT", -PAD, 0)
  window.session:SetWordWrap(false)

  RestorePosition(window)
  ns.SelectWindowTab(CommerceAuthorityDB.windowTab, true)
  window:Hide()
end

-- Shows a tab of the window ("writs", "crates" or "characters"; anything else = writs), saved for next time.
function ns.SelectWindowTab(key, quiet)
  key = (key == "crates" or key == "characters") and key or "writs"
  if CommerceAuthorityDB then
    CommerceAuthorityDB.windowTab = key
  end
  if not window then
    return
  end
  for name, pane in pairs(window.panes) do
    pane:SetShown(name == key)
    local tab = window.tabs[name]
    tab.mark:SetShown(name == key)
    if tab.label and tab.label.SetTextColor then
      local color = name == key and ns.T.GOLD or { 0.75, 0.75, 0.75 }
      tab.label:SetTextColor(color[1], color[2], color[3])
    end
  end
  window.tab = key
  if not quiet then
    ns.RefreshWindow()
  end
end

-- The Writs tab's "In your bags": writs and sealed writs.
local function Bags(summary)
  local lines = {}
  if summary.writs > 0 then
    lines[#lines + 1] = L["%d writs: %s reputation"]:format(summary.writs, ns.Number(summary.writRep))
  end
  if summary.sealedWrits > 0 then
    lines[#lines + 1] = L["%d sealed writs: %s reputation once done"]:format(summary.sealedWrits,
      ns.Number(summary.sealedRep))
  end
  if #lines == 0 then
    return L["No writs in your bags."]
  end
  return table.concat(lines, "\n")
end

-- The Crates tab's "In your bags": filled crates and crates to fill.
local function CrateBags(summary)
  local lines = {}
  if summary.crates > 0 then
    lines[#lines + 1] = L["%d filled crates: about %s Favor + %s"]:format(summary.crates,
      ns.Number(ns.ExpectedFavor(summary.crateFavor)), ns.Money(summary.crateFavor * ns.COPPER_PER_FAVOR))
  end
  if summary.toFill > 0 then
    lines[#lines + 1] = L["%d crates to fill: about %s Favor"]:format(summary.toFill,
      ns.Number(ns.ExpectedFavor(summary.fillFavor)))
  end
  if #lines == 0 then
    return L["No crates in your bags."]
  end
  return table.concat(lines, "\n")
end

local function Goals(faction, bagRep)
  local upcoming = ns.NextStandings(faction)
  if #upcoming == 0 then
    return faction and L["Exalted. Nothing left to earn here but Merchant's Favor."] or
      L["Turn in your first crate at the trade hub to start."]
  end
  local lines = {}
  local fewest = ns.TierRep(ns.WRIT_TIERS[3])
  local most = ns.TierRep(ns.WRIT_TIERS[1])
  local quest = ns.HubQuestText()
  for index = 1, math.min(#upcoming, quest and 2 or 3) do -- room for the quest line (four lines in all)
    local goal = upcoming[index]
    local needed = math.max(goal.needed - bagRep, 0)
    local text = L["%s: %s more"]:format(ns.StandingName(goal.standingID), ns.Number(goal.needed))
    if bagRep > 0 then
      text = text .. " " .. L["(%s after your bags)"]:format(ns.Number(needed))
    end
    if needed > 0 then
      text = text .. ", " .. L["%d-%d writs"]:format(math.ceil(needed / fewest), math.ceil(needed / most))
    end
    lines[#lines + 1] = text
  end
  if quest then
    lines[#lines + 1] = "|cffffd100" .. quest .. "|r"
  end
  return table.concat(lines, "\n")
end

-- "Kzixx, Duskwood: 2 writs, 1 ready" or "Radiant Circlet (Artisan): who takes it isn't known yet"
local function DeliveryText(group)
  local ready = group.ready > 0 and (" |cff40ff40" .. L["%d ready"]:format(group.ready) .. "|r") or ""
  if group.customer then
    local what = #group.writs == 1 and WritName(group.writs[1].writID) or Writs(#group.writs)
    return ("%s |cff999999%s|r: %s%s"):format(group.customer.name, ns.MapName(group.customer.mapID), what,
      ready ~= "" and "," .. ready or "")
  end
  return ("%s |cff999999%s|r%s"):format(WritName(group.writs[1].writID), L["(not known who takes it)"], ready)
end

-- "Waylaid Crate: Journeyman Ore x2: fill 20 Iron Ore, 1g 20s" (or "ready to fill" when your bags hold enough)
local function CrateText(crate)
  local short = crate.info.name:match("^Waylaid Crate: (.+)$")
  local name = short and L["Crate: %s"]:format(short) or crate.info.name
  local times = crate.count > 1 and (" x%d"):format(crate.count) or ""
  if crate.ready then
    return ("%s%s |cff40ff40%s|r"):format(name, times, L["ready to fill"])
  end
  local option = crate.options[1]
  if not option then
    return ("%s%s |cff999999%s|r"):format(name, times, L["(fill not known)"])
  end
  return ("%s%s|cff999999: %s%s|r"):format(name, times, L["fill %d %s"]:format(option.count, option.name),
    option.work and (", " .. (ns.SelfFoundText(option.work))) or option.cost and (", " .. ns.ShortMoney(option.cost)) or "")
end

local function Deliveries(counts)
  local groups = ns.Deliveries(counts)
  for index, row in ipairs(window.deliveries) do
    local group = groups[index]
    row.group, row.crate = group, nil
    if group then
      row.name:SetText(DeliveryText(group))
      row.way:SetShown(group.customer ~= nil or group.writs[1].questID ~= nil)
      local startable = ns.StartableWrit(group) ~= nil and not (InCombatLockdown and InCombatLockdown())
      row.start:SetShown(startable)
      row.name:SetPoint("RIGHT", startable and row.start or row.way, "LEFT", -6, 0)
      row:Show()
    else
      row:Hide()
    end
  end
  if #groups == 0 then
    window.noDeliveries:SetText(L["No writs. The writs you hold show here, grouped by who takes them."])
  elseif #groups > DELIVERY_ROWS then
    window.noDeliveries:SetText("")
    local last = window.deliveries[DELIVERY_ROWS]
    last.name:SetText(last.name:GetText() .. " |cff999999" .. L["+%d more"]:format(#groups - DELIVERY_ROWS) .. "|r")
  else
    window.noDeliveries:SetText("")
  end
end

-- The Crates tab: the Waylaid Crates in your bags that still need filling, the cheapest fill on each row.
local function Fills(counts)
  local crates = ns.CratesToFill(counts)
  for index, row in ipairs(window.fills) do
    local crate = crates[index]
    row.group, row.crate = nil, crate
    row.way:Hide()
    row.start:Hide()
    if crate then
      row.name:SetText(CrateText(crate))
      row.name:SetPoint("RIGHT", row, "RIGHT", -2, 0)
      row:Show()
    else
      row:Hide()
    end
  end
  if #crates == 0 then
    window.noFills:SetText(L["No crates to fill. The Waylaid Crates in your bags show here, with the cheapest way to fill each."])
  elseif #crates > FILL_ROWS then
    window.noFills:SetText("")
    local last = window.fills[FILL_ROWS]
    last.name:SetText(last.name:GetText() .. " |cff999999" .. L["+%d more"]:format(#crates - FILL_ROWS) .. "|r")
  else
    window.noFills:SetText("")
  end
end

-- Keeps the scroll place inside a cheapest list of `total` rows.
local function ClampCheap(total)
  cheapOffset = math.min(cheapOffset, math.max(total - CHEAP_ROWS, 0))
end

-- "Spek Riverglades: 4 writs" with "1g 90s / 100", for the By NPC ranking (coloured by ns.HeldState of all
-- its writs). Returns how many there are.
local function CheapestByNPC(counts)
  local groups = ns.CheapestCustomers(nil, counts, true)
  ClampCheap(#groups)
  for index, row in ipairs(window.rows) do
    local group = groups[cheapOffset + index]
    row.writID, row.zone = nil, nil
    CheapLayout(row, true)
    if group then
      row.group = group
      local taken = #group.writs == 0
      local writs = taken and group.held or group.writs
      local what = #writs == 1 and ns.WritItemName(writs[1].writID) or Writs(#writs)
      local color = COLORS[ns.HeldState(group.writs, group.held)]
      if color then
        row.name:SetText(color:format(("%s %s: %s"):format(group.customer.name, ns.MapName(group.customer.mapID), what)))
        row.cost:SetText(color:format(ns.ShortMoney(group.per100) .. " / 100"))
      else
        row.name:SetText(("%s |cff999999%s|r: %s"):format(group.customer.name, ns.MapName(group.customer.mapID),
          what))
        row.cost:SetText(("%s |cff999999· %s / 100|r"):format(ns.ShortMoney(group.total), ns.ShortMoney(group.per100)))
      end
      row:Show()
    else
      row.group = nil
      row:Hide()
    end
  end
  return #groups
end

-- "Tanaris: 3 NPCs, 5 writs" with "1g 20s / 100", for the By zone ranking (coloured by ns.HeldState of all
-- its writs). Returns how many there are.
local function CheapestByZone(counts)
  local zones = ns.CheapestZones(nil, counts, true)
  ClampCheap(#zones)
  for index, row in ipairs(window.rows) do
    local zone = zones[cheapOffset + index]
    row.writID, row.group = nil, nil
    CheapLayout(row, true)
    if zone then
      row.zone = zone
      local taken = #zone.writs == 0
      local count = taken and #zone.npcs or zone.buyNPCs
      local npcs = count == 1 and L["1 NPC"] or L["%d NPCs"]:format(count)
      local color = COLORS[ns.HeldState(zone.writs, zone.held)]
      if color then
        row.name:SetText(color:format(("%s: %s, %s"):format(zone.name, npcs, Writs(taken and #zone.held or #zone.writs))))
        row.cost:SetText(color:format(ns.ShortMoney(zone.per100) .. " / 100"))
      else
        row.name:SetText(("%s|cff999999:|r %s, %s"):format(zone.name, npcs, Writs(#zone.writs)))
        row.cost:SetText(("%s |cff999999· %s / 100|r"):format(ns.ShortMoney(zone.total), ns.ShortMoney(zone.per100)))
      end
      row:Show()
    else
      row.zone = nil
      row:Hide()
    end
  end
  return #zones
end

-- "Waylaid Crate: Journeyman Ore (10)" with "45s · 4s 50c / Favor", the Crates tab's ranking: crate price plus the
-- cheapest fill, scrolled by crateOffset (mouse wheel).
local function CrateRanking(counts)
  local selfFound = ns.SelfFound()
  local crates = selfFound and ns.SelfFoundCrates(counts) or ns.CheapestCrates()
  crateOffset = math.min(crateOffset, math.max(#crates - RANK_ROWS, 0))
  for index, row in ipairs(window.rankRows) do
    local entry = crates[crateOffset + index]
    CheapLayout(row, false)
    row.name:SetPoint("RIGHT", -150, 0)
    row.ranked = entry
    if entry and selfFound then
      row.name:SetText(("%s |cff999999(%s)|r"):format(entry.name, ns.Number(entry.favor)))
      row.cost:SetText(ns.SelfFoundColored(entry.work))
      row:Show()
    elseif entry then
      row.name:SetText(("%s |cff999999(%s)|r"):format(entry.name, ns.Number(entry.favor)))
      row.cost:SetText(("%s |cff999999· %s|r"):format(ns.ShortMoney(entry.total),
        L["%s / Favor"]:format(ns.ShortMoney(entry.perFavor))))
      row:Show()
    else
      row:Hide()
    end
  end
  if selfFound then
    window.rankHint:SetText(L["Self-Found: by what you can gather or craft (%d-%d of %d, scroll)"]:format(
      math.min(crateOffset + 1, #crates), math.min(crateOffset + RANK_ROWS, #crates), #crates))
    window.rankEmpty:SetText("")
    return
  end
  local sort = ns.CrateSort()
  window.rankHint:SetText(#crates > RANK_ROWS
    and SORT_HINT_SCROLL[sort]:format(crateOffset + 1, math.min(crateOffset + RANK_ROWS, #crates), #crates)
    or SORT_HINT[sort])
  if #crates > 0 then
    window.rankEmpty:SetText("")
  elseif #ns.PriceSourceNames() == 0 then
    window.rankEmpty:SetText(L["Install Auctionator, TradeSkillMaster or Auctioneer to see auction prices."])
  else
    window.rankEmpty:SetText(L["No priced crates yet. Scan the auction house, or search for \"%s\"."]:format("Waylaid Crate"))
  end
end

-- The Characters tab: every saved character, the one you play first (saved again before it is shown).
local function CharacterList(counts)
  ns.SaveCharacter(counts)
  local list = ns.Characters()
  charOffset = math.min(charOffset, math.max(#list - CHAR_ROWS, 0))
  for index, row in ipairs(window.charRows) do
    local entry = list[charOffset + index]
    row.entry = entry
    if entry then
      local record = entry.record
      local color = record.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[record.class]
      local name = color and color.colorStr and ("|c%s%s|r"):format(color.colorStr, record.name) or record.name
      if entry.current then
        name = name .. " |cff999999" .. L["(this character)"] .. "|r"
      elseif ns.OtherRealm(record) then
        name = name .. " |cff999999- " .. ns.OtherRealm(record) .. "|r"
      end
      local standing, bags = ns.CharacterLines(record)
      row.name:SetText(name)
      row.favor:SetText(L["%s Favor"]:format(ns.Number(record.favor or 0)))
      row.detail:SetText(standing .. " |cff999999-|r " .. bags)
      row.seen:SetText(entry.current and "" or ns.SeenText(record.time))
      row:Show()
    else
      row:Hide()
    end
  end
  if #list == 0 then
    window.charEmpty:SetText(L["No characters yet. Each character shows here once it has reputation, Merchant's Favor, writs or crates."])
    window.charTotal:SetText("")
  else
    window.charEmpty:SetText("")
    local totals = ns.CharacterTotals(list)
    window.charTotal:SetText(L["All %d: %s Favor, %d writs, %d filled crates, %d to fill"]:format(#list,
      ns.Number(totals.favor), totals.writs, totals.crates, totals.toFill)
      .. (#list > CHAR_ROWS and (" |cff999999" .. L["(scroll for more)"] .. "|r") or ""))
  end
end

-- The Self-Found ranking of the writs: "Iron Buckle (Expert, 225)" with "you can craft it, 40%", scrolled by
-- cheapOffset (mouse wheel, scroll bar).
local function SelfFoundWrits(counts)
  local list = ns.SelfFoundWrits(counts)
  ClampCheap(#list)
  UpdateCheapBar(#list)
  for index, row in ipairs(window.rows) do
    local entry = list[cheapOffset + index]
    row.group, row.zone, row.writID = nil, nil, entry and entry.writID
    if entry then
      CheapLayout(row, false)
      row.name:SetPoint("RIGHT", -150, 0)
      row.name:SetText(("%s |cff999999(%s, %d)|r"):format(ns.WritItemName(entry.writID, ns.WRITS[entry.writID]),
        ns.TierName(ns.WritTier(entry.writID).name), entry.rep))
      row.cost:SetText(ns.SelfFoundColored(entry.work))
      row:Show()
    else
      row:Hide()
    end
  end
  window.empty:SetText(#list == 0 and L["No writs left for your level."] or "")
  window.selfHint:SetText(L["Self-Found: by what you can gather or craft (%d-%d of %d, scroll)"]:format(
    math.min(cheapOffset + 1, #list), math.min(cheapOffset + CHEAP_ROWS, #list), #list))
end

-- Self-Found mode: the buttons that rank by price or make buy lists go, the headings say what the lists rank by.
local function SelfFoundLayout()
  local on = ns.SelfFound()
  for _, key in ipairs({ "mine", "mode", "buy", "crateSort", "rankBuy" }) do
    window[key]:SetShown(not on)
  end
  window.selfHint:SetShown(on)
  window.cheapHeading:SetText(on and L["Writs you can do yourself"] or L["Cheapest reputation"])
  window.rankHeading:SetText(on and L["Crates you can fill yourself"] or L["Cheapest Merchant's Favor"])
end

-- The writ list, scrolled by cheapOffset (mouse wheel, scroll bar); the heading of the priced one says which rows show.
function Cheapest(counts)
  if ns.SelfFound() then
    SelfFoundWrits(counts)
    return
  end
  local shown
  local mode = ns.CheapestMode()
  if mode == "zone" then
    shown = CheapestByZone(counts)
  elseif mode == "npc" then
    shown = CheapestByNPC(counts)
  end
  local cheapest = shown and {} or ns.CheapestWrits(nil, true, counts)
  if not shown then
    ClampCheap(#cheapest)
  end
  local total = shown or #cheapest
  window.cheapHeading:SetText(total > CHEAP_ROWS
    and ("%s (%d-%d / %d)"):format(L["Cheapest reputation"], cheapOffset + 1, cheapOffset + CHEAP_ROWS, total)
    or L["Cheapest reputation"])
  UpdateCheapBar(total)
  for index, row in ipairs(window.rows) do
    local entry = cheapest[cheapOffset + index]
    if shown then
      -- laid out by CheapestByNPC
    elseif entry then
      local writ = ns.WRITS[entry.writID]
      local tier = ns.WritTier(entry.writID)
      CheapLayout(row, false)
      row.group, row.zone = nil, nil
      row.writID = entry.writID
      local name, level = ns.WritItemName(entry.writID, writ), ns.TierName(tier.name)
      local color = COLORS[ns.HeldState({ entry })]
      if color then
        row.name:SetText(color:format(("%s (%s, %d)"):format(name, level, entry.rep)))
        row.cost:SetText(color:format(ns.Money(entry.per100) .. " / 100"))
      else
        row.name:SetText(("%s |cff999999(%s, %d)|r"):format(name, level, entry.rep))
        row.cost:SetText(("%s |cff999999/ 100|r"):format(ns.Money(entry.per100)))
      end
      row:Show()
    else
      row.writID, row.group, row.zone = nil, nil, nil
      row:Hide()
    end
  end
  if total > 0 then
    window.empty:SetText("")
  elseif #ns.PriceSourceNames() == 0 then
    window.empty:SetText(L["Install Auctionator, TradeSkillMaster or Auctioneer to see auction prices."])
  elseif CommerceAuthorityDB.onlyMyProfessions and next(ns.PlayerProfessions()) == nil then
    window.empty:SetText(L["No crafting profession found on this character."])
  else
    window.empty:SetText(L["No priced writs yet. Scan the auction house, or search for \"%s\"."]:format(
      "Craftsman's Writ"))
  end
end

function ns.RefreshWindow()
  if not (window and window:IsShown()) then
    return
  end
  local faction = ns.Faction()
  local counts = ns.BagCounts()
  local summary = ns.BagSummary(counts)
  local bagRep = summary.writRep
  local bar = window.bar
  if faction then
    window.faction:SetText(("%s: |cffffffff%s|r"):format(faction.name, ns.StandingName(faction.standingID)))
    local span = math.max((faction.max or 1) - (faction.min or 0), 1)
    local done = math.min(math.max((faction.value or 0) - (faction.min or 0), 0), span)
    local width = bar:GetWidth()
    bar.fill:SetWidth(math.max(done / span * width, 0.01))
    bar.bags:SetWidth(math.max(math.min(bagRep, span - done) / span * width, 0.01))
    bar.text:SetText(("%s / %s"):format(ns.Number(done), ns.Number(span)))
  else
    window.faction:SetText(ns.MyFactionName() .. ": |cff999999" .. L["no reputation yet"] .. "|r")
    bar.fill:SetWidth(0.01)
    bar.bags:SetWidth(0.01)
    bar.text:SetText(L["Trade hub: %s"]:format(ns.HubText()))
  end

  local favor = ns.Favor()
  if favor then
    local text = L["Merchant's Favor: %s"]:format("|cffffffff" .. ns.Number(favor) .. "|r")
    local coming = ns.ExpectedFavor(summary.crateFavor)
    if coming > 0 then
      text = text .. "  " .. L["(about %s after your crates)"]:format(ns.Number(favor + coming))
    end
    window.favor:SetText(text)
  else
    window.favor:SetText(L["Merchant's Favor: not on this game version"])
  end
  window.bags:SetText(Bags(summary))
  Deliveries(counts)
  window.goals:SetText(Goals(faction, bagRep))
  SelfFoundLayout()
  Cheapest(counts)
  window.crateBags:SetText(CrateBags(summary))
  Fills(counts)
  CrateRanking(counts)
  RefreshGoal(window.writGoal, counts)
  RefreshGoal(window.crateGoal, counts)
  ns.CheckCrateAlert()
  if window.tab == "characters" then
    CharacterList(counts)
  end

  local session = ns.session
  window.session:SetText(L["This session: +%s Favor, +%s reputation, %d crates, %d writs"]:format(
    ns.Number(session.favor), ns.Number(session.rep), session.crates, session.writs)
    .. (session.bonuses > 0 and (", " .. L["%d bonus"]:format(session.bonuses)) or ""))
end

local function RefreshAll()
  ns.RefreshWindow()
  if ns.RefreshNPCWindow then
    ns.RefreshNPCWindow()
  end
end

-- Refreshes the windows (this one and Writ NPCs) at most twice a second, while one is shown.
local refreshPending = false
function ns.RequestRefresh()
  if not ((window and window:IsShown()) or (ns.NPCWindowShown and ns.NPCWindowShown())) then
    return
  end
  if not (C_Timer and C_Timer.After) then
    RefreshAll()
    return
  end
  if refreshPending then
    return
  end
  refreshPending = true
  C_Timer.After(0.5, function()
    refreshPending = false
    RefreshAll()
  end)
end

function ns.ToggleWindow()
  if not window then
    Create()
  end
  window:SetShown(not window:IsShown())
end

function ns.Window()
  return window
end

-- The window, made the first time it is needed (Dock.lua opens it beside the auction house).
function ns.EnsureWindow()
  if not window then
    Create()
  end
  return window
end

-- Back to the player's own place (after it was docked beside the auction house).
function ns.RestoreWindowPosition()
  if window then
    RestorePosition(window)
  end
end
