----------------------------------------
-- ItemStatsLib
--
-- Provides functions for converting item references (links, locations) into structured info about the item
--
-- Requires: MC2AddonLib, MC2TooltipLib
----------------------------------------

local _, Addon = ...

local function stripColonFromBlizzardLabel(label)
	if not label then
		return "nil"
	end

	return label:gsub(":$", "")
end

----------------------------------------
Addon.ItemStatsLib = {
----------------------------------------
	version = 1,
}

Addon.ItemStatsLib.strings = {}
Addon.ItemStatsLib.strings.Stamina = ITEM_MOD_STAMINA_SHORT
Addon.ItemStatsLib.strings.Strength = ITEM_MOD_STRENGTH_SHORT
Addon.ItemStatsLib.strings.Intellect = ITEM_MOD_INTELLECT_SHORT
Addon.ItemStatsLib.strings.Agility = ITEM_MOD_AGILITY_SHORT
Addon.ItemStatsLib.strings.Spirit = ITEM_MOD_SPIRIT_SHORT
Addon.ItemStatsLib.strings.Haste = STAT_HASTE
Addon.ItemStatsLib.strings.Versatility = STAT_VERSATILITY
Addon.ItemStatsLib.strings.Mastery = STAT_MASTERY
Addon.ItemStatsLib.strings.CriticalStrike = STAT_CRITICAL_STRIKE
Addon.ItemStatsLib.strings.Power = ATTACK_POWER
Addon.ItemStatsLib.strings.Dodge = STAT_DODGE
Addon.ItemStatsLib.strings.ItemLevel = "Item Level"
Addon.ItemStatsLib.strings.Hit = ITEM_MOD_HIT_RATING_SHORT
Addon.ItemStatsLib.strings.SpellHit = ITEM_MOD_HIT_SPELL_RATING_SHORT

Addon.ItemStatsLib.strings.FrostResist = RESISTANCE4_NAME
Addon.ItemStatsLib.strings.NatureResist = RESISTANCE3_NAME --Miv
Addon.ItemStatsLib.strings.FireResist = RESISTANCE2_NAME
Addon.ItemStatsLib.strings.ShadowResist = RESISTANCE5_NAME --Miv
Addon.ItemStatsLib.strings.ArcaneResist = RESISTANCE6_NAME

Addon.ItemStatsLib.statNormalization = {}
----[[
-- Forever: the base stats are stored under Outfitter's stat IDs (STA, STR, INT,
-- AGI, SPI), which is what "Rebuild for" and Total stats look up. Stored under
-- their tooltip names ("Intellect"), they were never found, every item scored 0
-- and a rebuild kept whatever came first (usually the gear being worn).
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Stamina] = "STA"
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Strength] = "STR"
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Intellect] = "INT"
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Agility] = "AGI"
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Spirit] = "SPI"
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Haste] = STAT_HASTE
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Versatility] = STAT_VERSATILITY
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Mastery] = STAT_MASTERY
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.CriticalStrike] = STAT_CRITICAL_STRIKE
--]]
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.ItemLevel] = "ITEM_LEVEL"
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.FireResist] = RESISTANCE2_NAME
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.NatureResist] = RESISTANCE3_NAME
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.FrostResist] = RESISTANCE4_NAME
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.ShadowResist] = RESISTANCE5_NAME
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.ArcaneResist] = RESISTANCE6_NAME
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.Hit] = ITEM_MOD_HIT_RATING_SHORT
Addon.ItemStatsLib.statNormalization[Addon.ItemStatsLib.strings.SpellHit] = ITEM_MOD_HIT_SPELL_RATING_SHORT
-- Forever: the stats the stat menu offers, from the names TooltipLib gives the
-- item's "Equip:" lines and from its "+N Stat" and "N Armor" lines (English).
-- Only the base stats were read before, so every other stat found no items
-- ("Couldn't generate an outfit because no items with that stat were found").
do
	local normalization = Addon.ItemStatsLib.statNormalization
	local function Map(name, id)
		if name and id then normalization[name] = id end
	end
	Map("SpellHealing", ITEM_MOD_SPELL_HEALING_DONE_SHORT)
	Map("SpellDamage", ITEM_MOD_SPELL_DAMAGE_DONE_SHORT)
	Map("SpellPower", ITEM_MOD_SPELL_POWER_SHORT)
	Map("SpellCrit", ITEM_MOD_CRIT_SPELL_RATING_SHORT)
	Map("SpellHit", ITEM_MOD_HIT_SPELL_RATING_SHORT)
	Map("Crit", ITEM_MOD_CRIT_RATING_SHORT)
	Map("Hit", ITEM_MOD_HIT_RATING_SHORT)
	Map("Dodge", ITEM_MOD_DODGE_RATING_SHORT)
	Map("Parry", ITEM_MOD_PARRY_RATING_SHORT)
	Map("Block", ITEM_MOD_BLOCK_RATING_SHORT)
	Map("Defense", ITEM_MOD_DEFENSE_SKILL_RATING_SHORT)
	Map("ManaRegen", ITEM_MOD_POWER_REGEN0_SHORT)
	Map("HealthRegen", ITEM_MOD_HEALTH_REGEN_SHORT)
	Map("Haste", ITEM_MOD_HASTE_RATING_SHORT)
	Map("Spell Power", ITEM_MOD_SPELL_POWER_SHORT)
	Map("Attack Power", ITEM_MOD_ATTACK_POWER_SHORT)
	Map("Ranged Attack Power", ITEM_MOD_RANGED_ATTACK_POWER_SHORT)
	Map("ranged Attack Power", ITEM_MOD_RANGED_ATTACK_POWER_SHORT)
	Map("Mana", ITEM_MOD_MANA_SHORT)
	Map("Health", ITEM_MOD_HEALTH_SHORT)
	Map("Armor", ITEM_MOD_EXTRA_ARMOR_SHORT)
	-- "+10 Fire Resistance" (the stat IDs are the school names, "Fire")
	for index = 2, 6 do
		local school = _G["RESISTANCE" .. index .. "_NAME"]
		if school then Map(school .. " Resistance", school) end
	end
end


function Addon.ItemStatsLib:statsForBagItem(bag, slot)
	local stats = Addon:new(self._Stats)
	stats:setToBagItem(bag, slot)
	return stats
end

function Addon.ItemStatsLib:statsForLink(link)
	local stats = Addon:new(self._Stats)
	stats:setToLink(link)
	return stats
end

----------------------------------------
Addon.ItemStatsLib._Stats = {}
----------------------------------------

function Addon.ItemStatsLib._Stats:setToInventoryItem(inventorySlot)
	local stats = Addon.TooltipLib:StatsForInventoryItem(inventorySlot)
	self:setTooltipStats(stats)

	local link = GetInventoryItemLink(inventorySlot)
	self:setInfoFromLink(link)
end

function Addon.ItemStatsLib._Stats:setToBagItem(bag, slot)
	local stats = Addon.TooltipLib:StatsForBagItem(bag, slot)
	self:setTooltipStats(stats)

	local link = C_Container.GetContainerItemLink(bag, slot)
	self:setInfoFromLink(link)
end

function Addon.ItemStatsLib._Stats:setToLink(link)
	local stats = Addon.TooltipLib:StatsForLink(link)
	self:setTooltipStats(stats)
	self:addGameStats(link)
	self:setInfoFromLink(link)
end

-- Forever: anything the tooltip lines didn't give, from the game's own list of
-- the item's stats (keys like ITEM_MOD_SPELL_HEALING_DONE), under the stat
-- IDs the stat menu uses (the _SHORT global strings)
function Addon.ItemStatsLib._Stats:addGameStats(link)
	if not link or not C_Item or not C_Item.GetItemStats then return end
	local ok, gameStats = pcall(C_Item.GetItemStats, link)
	if not ok or type(gameStats) ~= "table" then return end
	for key, value in pairs(gameStats) do
		if type(key) == "string" and type(value) == "number"
		and not (issecretvalue and issecretvalue(value)) then
			local name = key:match("_SHORT$") and _G[key] or _G[key .. "_SHORT"]
			local id = type(name) == "string" and (Addon.ItemStatsLib.statNormalization[name] or name)
			if id and self.values[id] == nil then
				self.values[id] = value
			end
		end
	end
end

function Addon.ItemStatsLib._Stats:setTooltipStats(tooltipStats)
	self.values = {}
	for key, value in pairs(Addon.ItemStatsLib.statNormalization) do
		if tooltipStats[key] then
			self.values[value] = tooltipStats[key]
		end
	end
end

function Addon.ItemStatsLib._Stats:setInfoFromLink(link)
	local name, link, rarity, level, minLevel, type, subType, stackCount, equipLoc, texture, sellPrice = C_Item.GetItemInfo(link)

	self.itemLevel = tonumber(level)
	self.minLevel = tonumber(minLevel)
end

-- /dump Outfitter.ItemStatsLib:statsForBagItem(0, 1)
