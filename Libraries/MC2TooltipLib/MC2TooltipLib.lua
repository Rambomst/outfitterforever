----------------------------------------
-- TooltipLib
-- Provides functions for parsing tooltip contents plus a utility Tooltip object
----------------------------------------

local AddonName, Addon = ...

-- Forever: a line's text can be secret; read it as no text (nil) instead
local function ReadableText(fontString)
	local text = fontString:GetText()
	if issecretvalue and issecretvalue(text) then
		return nil
	end
	return text
end

----------------------------------------
Addon.TooltipLib = {
----------------------------------------
	Version = 1,
}

function Addon.TooltipLib:SharedTooltip()
	if not self.tooltip then
		-- Create the tooltip
		local tooltipName = AddonName..".TooltipLib.Tooltip"
		self.tooltip = CreateFrame("GameTooltip", tooltipName, nil, "GameTooltipTemplate")
		self.tooltip:SetOwner(WorldFrame, "ANCHOR_NONE")
	end

	return self.tooltip
end

function Addon.TooltipLib:TooltipLeftLines(tooltip)
	local line = 0
	local numLines = tooltip:NumLines()

	return function ()
		if line >= numLines then
			return
		end

		line = line + 1

		local fontString = tooltip[line]
		if not fontString then
			fontString = _G[tooltip:GetName().."TextLeft"..line]
			tooltip[line] = fontString
		end
		
		-- Forever: "" for a secret line, as nil would end the caller's loop
		return ReadableText(fontString) or ""
	end
end

function Addon.TooltipLib:TooltipLines(tooltip)
	local line = 0
	local numLines = tooltip:NumLines()

	return function ()
		if line >= numLines then
			return
		end

		line = line + 1

		local fontString = tooltip[line]
		if not fontString then
			fontString = _G[tooltip:GetName().."TextLeft"..line]
			tooltip[line] = fontString
		end
		
		-- Get the color
		local rgbColor = {}
		rgbColor.r, rgbColor.g, rgbColor.b = fontString:GetTextColor()
		return {
			leftText = ReadableText(fontString), -- Forever: nil when secret
			leftColor = rgbColor
		}
	end
end

function Addon.TooltipLib:StatsForBagItem(bag, slot)
	local tooltip = self:SharedTooltip()
	tooltip:ClearLines()
	tooltip:SetBagItem(bag, slot)
	return self:StatsForTooltip(tooltip)
end

function Addon.TooltipLib:StatsForInventoryItem(slot)
	local tooltip = self:SharedTooltip()
	tooltip:ClearLines()
	tooltip:SetInventoryItem("player", slot)
	return self:StatsForTooltip(tooltip)
end

function Addon.TooltipLib:StatsForLink(link)
	local tooltip = self:SharedTooltip()
	tooltip:ClearLines()
	tooltip:SetHyperlink(link)
	return self:StatsForTooltip(tooltip)
end

-- Forever: the original game's "Equip:" lines, as its item tooltips write them
-- (English). Each gives a stat under a name of its own, which ItemStatsLib turns
-- into the stat menu's ID. Lines that name the spell school (Fire spells) or a
-- weapon skill aren't counted. Most specific first: the first match wins.
--   Equip: Increases healing done by up to 15 and damage done by up to 5 for all magical spells and effects.
--   Equip: Increases damage and healing done by magical spells and effects by up to 16.
--   Equip: Improves your chance to get a critical strike with spells by 1%.
Addon.TooltipLib.EquipPatterns = {
	{ "healing done by up to (%d+) and damage done by up to (%d+)", "SpellHealing", "SpellDamage" },
	{ "damage and healing done by magical spells and effects by up to (%d+)", "SpellHealing", "SpellDamage", same = true },
	{ "healing done by spells and effects by up to (%d+)", "SpellHealing" },
	{ "increases spell power by (%d+)", "SpellPower" },
	{ "chance to get a critical strike with spells by (%d+)%%", "SpellCrit" },
	{ "chance to hit with spells by (%d+)%%", "SpellHit" },
	{ "chance to get a critical strike by (%d+)%%", "Crit" },
	{ "chance to hit by (%d+)%%", "Hit" },
	{ "chance to dodge an attack by (%d+)%%", "Dodge" },
	{ "chance to parry an attack by (%d+)%%", "Parry" },
	{ "chance to block attacks with a shield by (%d+)%%", "Block" },
	{ "increased defense %+(%d+)", "Defense" },
	{ "restores (%d+) mana per 5 sec", "ManaRegen" },
	{ "restores (%d+) mana every 5 sec", "ManaRegen" },
	{ "restores (%d+) health per 5 sec", "HealthRegen" },
	{ "restores (%d+) health every 5 sec", "HealthRegen" },
	{ "increases your attack speed by (%d+)%%", "Haste" },
}

local function AddStat(stats, stat, value)
	value = tonumber(value)
	if not value then return end
	stats[stat] = (stats[stat] or 0) + value
end

function Addon.TooltipLib:AddEquipStats(stats, text)
	local lower = text:lower()
	for _, pattern in ipairs(self.EquipPatterns) do
		local first, second = lower:match(pattern[1])
		if first then
			AddStat(stats, pattern[2], first)
			if pattern[3] then AddStat(stats, pattern[3], pattern.same and first or second) end
			return true
		end
	end
end

function Addon.TooltipLib:StatsForTooltip(tooltip)
	local stats = {}
	
	local tooltipName = tooltip:GetName()
	--Addon:DebugMessage("StatsForTooltip("..tostring(tooltipName)..") numLines="..tostring(tooltip:NumLines()))

	-- Iterate the lines of the tooltip
	for text in self:TooltipLeftLines(tooltip) do
		-- Remove codes
		text = text:gsub("|r", "")
		text = text:gsub("|c%x%x%x%x%x%x%x%x", "")

		--Addon:DebugMessage(line.." "..tostring(text):gsub("|", "||"))

		-- Ignore missing labels
		if text then
			-- Forever: "Equip: +20 Attack Power." is read like "+20 Attack Power"
			local equip = text:match("^" .. (ITEM_SPELL_TRIGGER_ONEQUIP or "Equip:"):gsub("%p", "%%%0") .. "%s*(.-)%.?$")
			if equip then
				text = equip
			end

			-- Try patterns to extract value/stat pairs
			local value, stat = text:match("^([%d%+%-%,]+) ([%w%s%.]+)$")
			if not value or not stat then
				stat, value = text:match("^([%w%s%.]+) ([%d%+%-%,]+)$")
			end

			if equip and self:AddEquipStats(stats, text) then
				value, stat = nil, nil
			end

			if value and stat then
				-- Strip anything unnecessary from the value so conversion goes smoothly
				value = value:gsub("[^%d%-%.]", "")

				-- Convert to a number
				local numberValue = tonumber(value)

				-- Create or add the value
				if not stats[stat] then
					stats[stat] = numberValue
				else
					stats[stat] = stats[stat] + numberValue
				end
			end

		end
	end

	return stats
end

-- /dump Outfitter.TooltipLib:StatsForBagItem(0, 1)
-- /dump Outfitter.TooltipLib:StatsForInventoryItem(1)
