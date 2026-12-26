local _, ns = ...

-- Writs, and the items they ask for, on their way to you: bought at the auction house and not taken out of the
-- mailbox yet. The cheapest list and the buy lists count them like what is in your bags (ns.HoldsWrit,
-- ns.HoldsWritItem). CommerceAuthorityDB.mailed[player GUID][item ID] = { time (bought, or first seen in the
-- mailbox), count }.
-- A purchase is seen by any window or addon that buys through C_AuctionHouse. One won with a bid is only known
-- once the mailbox was opened.

local MAIL_LIFE = 30 * 24 * 3600 -- the game deletes auction mail after 30 days
local DELIVERY = 3600            -- a purchase missing from the mailbox is kept this long (it may be on its way)
local ATTACHMENTS = 16

local function Store()
  local db = CommerceAuthorityDB
  if not db then
    return nil
  end
  local ok, key = pcall(UnitGUID, "player")
  if not ok or type(key) ~= "string" or (issecretvalue and issecretvalue(key)) then
    return nil
  end
  db.mailed = db.mailed or {}
  db.mailed[key] = db.mailed[key] or {}
  for itemID, entry in pairs(db.mailed[key]) do
    if type(entry) ~= "table" then -- (only the time, before counts were kept)
      db.mailed[key][itemID] = { time = tonumber(entry) or 0, count = 1 }
    end
  end
  return db.mailed[key]
end

local function Now()
  return time and time() or 0
end

-- How many of an item wait in the mail.
function ns.MailedCount(itemID)
  local store = Store()
  local entry = store and store[itemID]
  return entry and Now() - entry.time < MAIL_LIFE and entry.count or 0
end

function ns.WritMailed(writID)
  return ns.MailedCount(writID) > 0
end

-- Writs and the items they ask for; everything else in the mail is ignored.
local wanted
local function Tracked(itemID)
  if not wanted then
    wanted = {}
    for writID = ns.FOREVER_WRIT_FIRST, ns.FOREVER_WRIT_LAST do
      local writ = ns.WRITS[writID]
      if writ then
        wanted[writID] = true
        wanted[writ[1] or 0] = true
      end
    end
  end
  return itemID and wanted[itemID] or false
end

local function Add(itemID, count)
  local store = Store()
  if store and Tracked(itemID) then
    store[itemID] = { time = Now(), count = ns.MailedCount(itemID) + (tonumber(count) or 1) }
    ns.RequestRefresh()
  end
end

-- The reputation of the writs in the mail (not counted among those in your bags).
function ns.MailedRep(counts)
  local rep = 0
  for writID in pairs(Store() or {}) do
    if ns.WritMailed(writID) and (counts[writID] or 0) == 0 then
      rep = rep + (ns.WritReputation(writID) or 0)
    end
  end
  return rep
end

-- Bags or quest log changed: what arrived there (or was turned in) is no longer in the mail.
function ns.CheckMailed()
  local store = Store()
  if not store or next(store) == nil then
    return
  end
  local counts = ns.BagCounts()
  for itemID, entry in pairs(store) do
    if (counts[itemID] or 0) >= entry.count or ns.MailedCount(itemID) == 0 or ns.WritAccepted(itemID)
      or ns.WritDone(itemID) then
      store[itemID] = nil
    end
  end
end

-- The mailbox shows its mail: writs and items attached there are yours (not those to pay for), and a purchase that should have
-- arrived but isn't there was taken, returned or deleted. Only when every mail is shown (the game lists 50 or so).
function ns.ScanMailbox()
  local store = Store()
  if not (store and GetInboxNumItems and GetInboxItem and GetInboxHeaderInfo) then
    return
  end
  local shown, total = GetInboxNumItems()
  shown = shown or 0
  local found = {}
  for index = 1, shown do
    local cod = select(6, GetInboxHeaderInfo(index))
    if (tonumber(cod) or 0) == 0 then
      for slot = 1, ATTACHMENTS_MAX_RECEIVE or ATTACHMENTS do
        local _, itemID, _, count = GetInboxItem(index, slot)
        if Tracked(itemID) then
          found[itemID] = (found[itemID] or 0) + (tonumber(count) or 1)
        end
      end
    end
  end
  for itemID, count in pairs(found) do
    local entry = store[itemID]
    if not entry then
      store[itemID] = { time = Now(), count = count }
    else
      entry.count = math.max(entry.count, count)
    end
  end
  if shown >= (total or shown) then
    for itemID, entry in pairs(store) do
      if Now() - entry.time > DELIVERY then
        entry.count = found[itemID] or 0
        if entry.count == 0 then
          store[itemID] = nil
        end
      end
    end
  end
  ns.RequestRefresh()
end

-- Purchases ------------------------------------------------------------------------------------------------

local bids = {}   -- [auction ID] = item ID, for the buyouts sent
local commodity   -- { item ID, quantity } of the commodity purchase sent

local function AuctionItem(auctionID)
  local get = C_AuctionHouse and C_AuctionHouse.GetAuctionInfoByID
  local ok, info = pcall(get or error, auctionID)
  local key = ok and type(info) == "table" and info.itemKey
  return key and key.itemID or nil
end

-- Only watches what is bought (hooksecurefunc): nothing is bought or changed here.
function ns.HookPurchases()
  local house = C_AuctionHouse
  if not (house and hooksecurefunc) then
    return
  end
  if house.PlaceBid then
    hooksecurefunc(house, "PlaceBid", function(auctionID)
      if auctionID then
        bids[auctionID] = AuctionItem(auctionID)
      end
    end)
  end
  if house.ConfirmCommoditiesPurchase then
    hooksecurefunc(house, "ConfirmCommoditiesPurchase", function(itemID, quantity)
      commodity = { itemID, quantity }
    end)
  end
end

-- AUCTION_HOUSE_PURCHASE_COMPLETED
function ns.OnAuctionBought(auctionID)
  if auctionID then
    Add(bids[auctionID] or AuctionItem(auctionID))
    bids[auctionID] = nil
  end
end

-- COMMODITY_PURCHASE_SUCCEEDED / COMMODITY_PURCHASE_FAILED
function ns.OnCommodityBought(succeeded)
  if succeeded and commodity then
    Add(commodity[1], commodity[2])
  end
  commodity = nil
end
