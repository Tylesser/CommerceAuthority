local _, ns = ...

-- Writs on their way to you: bought at the auction house and not taken out of the mailbox yet. The cheapest list
-- greys them and the buy lists leave them out, like the writs in your bags and quest log (ns.HoldsWrit).
-- CommerceAuthorityDB.mailed[player GUID][writ item ID] = when it was bought (or first seen in the mailbox).
-- A purchase is seen by any window or addon that buys through C_AuctionHouse. A writ won with a bid is only known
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
  return db.mailed[key]
end

local function Now()
  return time and time() or 0
end

-- Whether a writ you bought waits in the mail.
function ns.WritMailed(writID)
  local store = Store()
  local since = store and store[writID]
  return since ~= nil and Now() - since < MAIL_LIFE
end

local function Add(itemID)
  local store = Store()
  if store and itemID and ns.WritTier(itemID) and not store[itemID] then
    store[itemID] = Now()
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

-- Bags or quest log changed: a writ that arrived there (or was turned in) is no longer in the mail.
function ns.CheckMailed()
  local store = Store()
  if not store or next(store) == nil then
    return
  end
  local counts = ns.BagCounts()
  for writID in pairs(store) do
    if (counts[writID] or 0) > 0 or not ns.WritMailed(writID) or ns.WritAccepted(writID) or ns.WritDone(writID) then
      store[writID] = nil
    end
  end
end

-- The mailbox shows its mail: writs attached there are yours (not those to pay for), and a purchase that should have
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
        local _, itemID = GetInboxItem(index, slot)
        if itemID and ns.WritTier(itemID) then
          found[itemID] = true
          Add(itemID)
        end
      end
    end
  end
  if shown >= (total or shown) then
    for writID, since in pairs(store) do
      if not found[writID] and Now() - since > DELIVERY then
        store[writID] = nil
      end
    end
  end
  ns.RequestRefresh()
end

-- Purchases ------------------------------------------------------------------------------------------------

local bids = {}   -- [auction ID] = item ID, for the buyouts sent
local commodity   -- item ID of the commodity purchase sent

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
    hooksecurefunc(house, "ConfirmCommoditiesPurchase", function(itemID)
      commodity = itemID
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
  if succeeded then
    Add(commodity)
  end
  commodity = nil
end
