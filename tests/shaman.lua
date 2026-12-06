-- A shaman with a Ghost Wolf outfit that swaps the boots (issue #19: it never
-- went on with the Improved Ghost Wolf talent). Run by tests/run.lua.

local failures = 0
local function Check(condition, message)
	if not condition then
		failures = failures + 1
		print("FAIL [shaman] " .. message)
	end
	return condition
end

_G.W = nil
local W = dofile("tests/wow.lua")
W.expansionLevel, W.projectId = 0, 18
dofile("tests/fakes.lua")
local env = W.env
W.player.class, W.player.className, W.player.classID = "SHAMAN", "Shaman", 7
W.equipped = { [1] = 1001, [5] = 1003, [8] = 1005, [16] = 1008 }
W.bags = { [0] = { [1] = { id = 1006, count = 1 } } }

-- The game's spell names
local spellNames = { [2645] = "Ghost Wolf" }
local GetSpellName = W.Fakes.C_Spell.GetSpellName
W.Fakes.C_Spell.GetSpellName = function(id) return spellNames[id] or GetSpellName(id) end

W.LoadToc("OutfitterForever.toc")
W.Fire("ADDON_LOADED", W.addonName)
W.Fire("VARIABLES_LOADED")
W.loggedIn = true
W.Fire("PLAYER_LOGIN")
W.Fire("PLAYER_ENTERING_WORLD", true, false)
W.Fire("BAG_UPDATE", 0)
W.Fire("UNIT_INVENTORY_CHANGED", "player")
W.Tick(5)
local O = env.Outfitter

local function Aura(...)
	W.auras = { ... }
	W.Fire("UNIT_AURA", "player")
	W.Tick(3)
end
local function Boots() return tostring(W.equipped[8]) end

-- Ghost Wolf: the speed boots (1006) instead of the iron boots (1005)
local wolf = O:NewEmptyOutfit("Ghost Wolf")
wolf:AddItem("FeetSlot", O:GetItemInfoFromLink(W.ItemLink(1006)))
O:AddOutfit(wolf)
O:SetScriptID(wolf, "GhostWolf")
O:SetScriptEnabled(wolf, true)
O:ActivateScript(wolf)
W.Tick(3)
Check(W.equipped[8] == 1005, "the iron boots are on to start with (boots " .. Boots() .. ")")

local LIGHTNING_SHIELD = { name = "Lightning Shield", icon = 136051, spellId = 324 }
local GHOST_WOLF = { name = "Ghost Wolf", icon = 136095, spellId = 2645 }

-- Without the talent (3 second cast)
Aura(LIGHTNING_SHIELD, GHOST_WOLF)
Check(O:WearingOutfit(wolf) and W.equipped[8] == 1006, "Ghost Wolf puts the speed boots on (boots " .. Boots() .. ")")
Aura(LIGHTNING_SHIELD)
Check(not O:WearingOutfit(wolf) and W.equipped[8] == 1005, "leaving Ghost Wolf takes them off (boots " .. Boots() .. ")")

-- With Improved Ghost Wolf the buff can come from another spell ID with the same name
Aura(LIGHTNING_SHIELD, { name = "Ghost Wolf", icon = 132266, spellId = 987654 })
Check(O:WearingOutfit(wolf) and W.equipped[8] == 1006,
	"a Ghost Wolf buff with another spell ID still counts, by its name (boots " .. Boots() .. ")")
Aura(LIGHTNING_SHIELD)
Check(W.equipped[8] == 1005, "and comes off again (boots " .. Boots() .. ")")

-- ... or by its icon, if the name differs
Aura({ name = "Spirit Wolf", icon = 136095, spellId = 987655 })
Check(O:WearingOutfit(wolf), "a buff with Ghost Wolf's icon counts too")
Aura()
Check(not O:WearingOutfit(wolf), "no buffs: the outfit comes off")

-- A buff whose name the game hides (an Enhancement talent's passive, say) came
-- first and ended the scan, so Ghost Wolf after it was never seen
Aura({ name = W.Secret("Hidden"), icon = W.Secret(1), spellId = W.Secret(2) }, GHOST_WOLF)
Check(O:WearingOutfit(wolf) and W.equipped[8] == 1006,
	"Ghost Wolf after a hidden buff still puts the boots on (boots " .. Boots() .. ")")
Aura({ name = W.Secret("Hidden"), icon = W.Secret(1), spellId = W.Secret(2) })
Check(not O:WearingOutfit(wolf) and W.equipped[8] == 1005, "and they come off with it (boots " .. Boots() .. ")")

-- An instant cast: the spell events and the buff in one go
W.Fire("UNIT_SPELLCAST_SENT", "player", "", "Cast-1", 2645)
W.auras = { LIGHTNING_SHIELD, GHOST_WOLF }
W.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-1", 2645)
W.Fire("UNIT_AURA", "player")
W.Tick(3)
Check(W.equipped[8] == 1006, "an instant Ghost Wolf puts the boots on (boots " .. Boots() .. ")")
-- the buff comes before the cast finishes
Aura(LIGHTNING_SHIELD)
W.Fire("UNIT_SPELLCAST_SENT", "player", "", "Cast-2", 2645)
W.auras = { LIGHTNING_SHIELD, GHOST_WOLF }
W.Fire("UNIT_AURA", "player")
W.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "Cast-2", 2645)
W.Tick(3)
Check(W.equipped[8] == 1006, "also when the buff comes before the cast ends (boots " .. Boots() .. ")")

return failures
