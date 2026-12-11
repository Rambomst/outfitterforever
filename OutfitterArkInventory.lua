-- ArkInventory (a bag addon) has a rule function, outfit("Name"), that puts the
-- items of an outfit in a bag category of their own. Its Outfitter support only
-- runs when an addon called "Outfitter" is loaded, which this one isn't
-- ("OutfitterForever"), so outfit("Resto") only ever looked at the game's
-- Equipment Manager sets. Outfitter Forever registers its own outfit() through
-- ArkInventory's public API, which answers from Outfitter's outfits first and
-- then hands over to ArkInventory's own (ItemRack, GearQuipper, Equipment
-- Manager):
--
--   ArkInventoryRules.Register(addon, name, func, overwrite)
--   ArkInventoryRules.Object  the item being checked: h (link), loc_id, bag_id, slot_id
--   ArkInventoryRules.ItemCacheClear()  rules are cached per item; clear after a change
--
-- Nothing here runs unless ArkInventory's rules module is installed.

Outfitter.ArkInventory =
{
	Registered = false,
}

local function Trim(pText)
	return (pText:match("^%s*(.-)%s*$"))
end

local function GetRules()
	local vRules = _G["ArkInventoryRules"]

	if type(vRules) ~= "table" or type(vRules.Register) ~= "function"
	or type(vRules.Environment) ~= "table" or type(vRules.Object) ~= "table" then
		return nil
	end

	return vRules
end

-- Outfitter's item info for the item ArkInventory is checking: from its bag
-- slot when it's in your bags (so the right copy of an item is matched), else
-- from its link. During a swap ArkInventory can ask about a slot that already
-- holds another item (and it caches the answer per slot and item), so the slot
-- is only used while it still holds the item being checked.
local function GetItemInfo(pObject)
	local vArk = _G["ArkInventory"]

	if pObject.bag_id and pObject.slot_id and type(vArk) == "table" and type(vArk.Util) == "table"
	and type(vArk.Util.getBlizzardBagIdFromWindowId) == "function" then
		local vSucceeded, vBag = pcall(vArk.Util.getBlizzardBagIdFromWindowId, pObject.loc_id, pObject.bag_id)

		local vSameItem = false

		if vSucceeded and vBag and type(pObject.h) == "string" then
			local vSucceeded3, vSlotLink = pcall(C_Container.GetContainerItemLink, vBag, pObject.slot_id)
			local vSlotCode = vSucceeded3 and type(vSlotLink) == "string" and Outfitter:ItemCodeOfLink(vSlotLink)

			vSameItem = vSlotCode and vSlotCode == Outfitter:ItemCodeOfLink(pObject.h)
		end

		if vSameItem then
			local vSucceeded2, vItemInfo = pcall(Outfitter.GetBagItemInfo, Outfitter, vBag, pObject.slot_id)

			if vSucceeded2 and vItemInfo then
				return vItemInfo
			end
		end
	end

	if type(pObject.h) == "string" then
		return Outfitter:GetItemInfoFromLink(pObject.h)
	end
end

-- Whether the item being checked is in an outfit with one of the given names
-- (any outfit when no name is given), as ArkInventory's own Outfitter support did
function Outfitter.ArkInventory:Matches(...)
	if not Outfitter:IsInitialized() then
		return false
	end

	local vRules = GetRules()
	local vObject = vRules and vRules.Object

	if not vObject or not vObject.h then
		return false
	end

	-- Another character's bags, or the bank while you're away from it: no
	-- way to tell which copy of an item it is
	local vArk = _G["ArkInventory"]
	local vLocations = type(vArk) == "table" and type(vArk.Global) == "table" and vArk.Global.Location
	local vLocation = type(vLocations) == "table" and vObject.loc_id and vLocations[vObject.loc_id]

	if type(vLocation) == "table" and vLocation.isOffline then
		return false
	end

	local vItemInfo = GetItemInfo(vObject)

	if not vItemInfo then
		return false
	end

	local vOutfits = Outfitter:GetOutfitsUsingItem(vItemInfo)

	if not vOutfits or #vOutfits == 0 then
		return false
	end

	local vNumNames = select("#", ...)

	if vNumNames == 0 then
		return true
	end

	for vIndex = 1, vNumNames do
		local vName = select(vIndex, ...)

		if type(vName) == "string" then
			vName = Trim(vName):lower()

			for _, vOutfit in ipairs(vOutfits) do
				local vOutfitName = vOutfit.GetName and vOutfit:GetName() or vOutfit.Name

				if type(vOutfitName) == "string" and Trim(vOutfitName):lower() == vName then
					return true
				end
			end
		end
	end

	return false
end

-- ArkInventory caches each item's category: after an outfit changes, it has to
-- work them out again
function Outfitter.ArkInventory:Refresh()
	local vRules = GetRules()

	if vRules and type(vRules.ItemCacheClear) == "function" then
		pcall(vRules.ItemCacheClear)
	end

	local vArk = _G["ArkInventory"]

	if type(vArk) == "table" and type(vArk.Frame_Main_Generate) == "function"
	and type(vArk.Const) == "table" and type(vArk.Const.Window) == "table" and type(vArk.Const.Window.Draw) == "table" then
		pcall(vArk.Frame_Main_Generate, nil, vArk.Const.Window.Draw.Recalculate)
	end
end

-- After an outfit goes on or comes off, ArkInventory's bag window keeps the
-- items on the bars they were on until it's redrawn. Once the swap is done
-- (or after 6 seconds if it never says so), redraw the bags only, as
-- ArkInventory's Refresh button does. Redrawing every location on a timer made
-- items vanish for a player. Not in combat: it waits for combat to end.
Outfitter.ArkInventory.cSwapTimeout = 6
Outfitter.ArkInventory.cRedrawDelay = 0.5

function Outfitter.ArkInventory:OutfitWornOrRemoved()
	if not self.SwapPending then
		self.SwapPending = true
		Outfitter.EventLib:RegisterCustomEvent("OUTFITTER_SWAP_COMPLETE", self.SwapComplete, self)
	end

	Outfitter.SchedulerLib:RescheduleTask(self.cSwapTimeout, self.SwapComplete, self)
end

function Outfitter.ArkInventory:SwapComplete()
	if not self.SwapPending then
		return
	end

	self.SwapPending = false
	Outfitter.EventLib:UnregisterCustomEvent("OUTFITTER_SWAP_COMPLETE", self.SwapComplete, self)
	Outfitter.SchedulerLib:UnscheduleTask(self.SwapComplete, self)
	Outfitter.SchedulerLib:RescheduleTask(self.cRedrawDelay, self.RedrawBags, self)
end

function Outfitter.ArkInventory:CombatEnded()
	Outfitter.EventLib:UnregisterEvent("PLAYER_REGEN_ENABLED", self.CombatEnded, self)
	self.RedrawAfterCombat = false
	self:RedrawBags()
end

function Outfitter.ArkInventory:RedrawBags()
	if InCombatLockdown() then
		if not self.RedrawAfterCombat then
			self.RedrawAfterCombat = true
			Outfitter.EventLib:RegisterEvent("PLAYER_REGEN_ENABLED", self.CombatEnded, self)
		end
		return
	end

	local vRules = GetRules()

	if vRules and type(vRules.ItemCacheClear) == "function" then
		pcall(vRules.ItemCacheClear)
	end

	local vArk = _G["ArkInventory"]
	local vConst = type(vArk) == "table" and vArk.Const

	if type(vArk) == "table" and type(vArk.Frame_Main_Generate) == "function"
	and type(vConst) == "table" and type(vConst.Location) == "table" and vConst.Location.Bag
	and type(vConst.Window) == "table" and type(vConst.Window.Draw) == "table" then
		pcall(vArk.Frame_Main_Generate, vConst.Location.Bag, vConst.Window.Draw.Recalculate)
	end
end

function Outfitter.ArkInventory:Register()
	if self.Registered then
		return true
	end

	local vRules = GetRules()

	if not vRules then
		return false
	end

	-- ArkInventory's own outfit(), for ItemRack, GearQuipper and the Equipment Manager
	local vOriginal = vRules.Environment.outfit

	local function Outfit(...)
		-- An error in here must not break ArkInventory's bag window
		local vSucceeded, vResult = pcall(self.Matches, self, ...)

		if vSucceeded and vResult then
			return true
		end

		if type(vOriginal) == "function" then
			return vOriginal(...)
		end

		return false
	end

	local vAddon = { GetName = function () return "OutfitterForever" end }
	local vSucceeded, vResult = pcall(vRules.Register, vAddon, "outfit", Outfit, true)

	if not vSucceeded or vRules.Environment.outfit ~= Outfit then
		return false
	end

	self.Registered = true

	local function Update()
		self:Refresh()
	end

	Outfitter:RegisterOutfitEvent("OUTFITTER_INIT", Update)
	Outfitter:RegisterOutfitEvent("ADD_OUTFIT", Update)
	Outfitter:RegisterOutfitEvent("DELETE_OUTFIT", Update)
	Outfitter:RegisterOutfitEvent("EDIT_OUTFIT", Update)
	Outfitter:RegisterOutfitEvent("DID_RENAME_OUTFIT", Update)

	local function Swapped()
		self:OutfitWornOrRemoved()
	end

	Outfitter:RegisterOutfitEvent("WEAR_OUTFIT", Swapped)
	Outfitter:RegisterOutfitEvent("UNWEAR_OUTFIT", Swapped)

	if Outfitter:IsInitialized() then
		self:Refresh()
	end

	return true
end

-- ArkInventory sets itself up as it loads, so register once you're logged in,
-- or when its rules module loads later (it can load on demand)
do
	local vWatcher = CreateFrame("Frame")

	vWatcher:RegisterEvent("PLAYER_LOGIN")
	vWatcher:RegisterEvent("ADDON_LOADED")
	vWatcher:SetScript("OnEvent", function (pFrame, pEvent, pAddonName)
		if pEvent == "ADDON_LOADED" and (pAddonName ~= "ArkInventoryRules" or not IsLoggedIn()) then
			return
		end

		if Outfitter.ArkInventory:Register() then
			pFrame:UnregisterAllEvents()
		end
	end)
end
