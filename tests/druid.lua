-- A druid with Bear and Cat form outfits and a Healing outfit with no script
-- (issue #13). Run by tests/run.lua.

local failures = 0
local function Check(condition, message)
	if not condition then
		failures = failures + 1
		print("FAIL [druid] " .. message)
	end
	return condition
end

_G.W = nil
local W = dofile("tests/wow.lua")
W.expansionLevel, W.projectId = 0, 18
dofile("tests/fakes.lua")
local env = W.env
W.player.class, W.player.className, W.player.classID = "DRUID", "Druid", 11
W.equipped = { [1] = 1001, [5] = 1003, [8] = 1005, [16] = 1008 }
W.bags = { [0] = { [1] = { id = 1002, count = 1 }, [2] = { id = 1006, count = 1 }, [3] = { id = 1011, count = 1 } } }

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

local function MakeOutfit(name, items, scriptID)
	local outfit = O:GetInventoryOutfit(name) -- every slot, so it's a Complete outfit
	for slotName, itemID in pairs(items) do
		outfit:AddItem(slotName, O:GetItemInfoFromLink(W.ItemLink(itemID)))
	end
	O:AddOutfit(outfit)
	if scriptID then
		O:SetScriptID(outfit, scriptID)
		O:SetScriptEnabled(outfit, true)
		O:ActivateScript(outfit)
	end
	return outfit
end
local function Form(index)
	W.player.form = index
	W.Fire("UPDATE_SHAPESHIFT_FORM")
	W.Fire("UNIT_AURA", "player")
	W.Tick(3)
end

-- The player's setup: helm for Bear, riding boots for Cat, the hat and boots for Healing
local bear = MakeOutfit("1. Bear", { HeadSlot = 1001, FeetSlot = 1005, MainHandSlot = 1008 }, "Bear")
local cat = MakeOutfit("2. Cat", { HeadSlot = 1001, FeetSlot = 1006, MainHandSlot = 1008 }, "Cat")
local healing = MakeOutfit("3. Healing", { HeadSlot = 1002, FeetSlot = 1006, MainHandSlot = 1011 })
Check(bear.CategoryID == "Complete" and healing.CategoryID == "Complete", "the outfits are Complete outfits")
Check(not O:GetScript(healing), "Healing has no script")

-- They put on Healing once, then go Bear
O:WearOutfit(healing)
W.Tick(3)
Check(W.equipped[1] == 1002, "Healing is on (head has " .. tostring(W.equipped[1]) .. ")")
Form(1)
Check(O:WearingOutfit(bear) and W.equipped[1] == 1001, "Bear Form puts on the Bear outfit (head has " .. tostring(W.equipped[1]) .. ")")

-- A loading screen (Hearthstone, Moonglade) or anything else that refreshes talents
-- fires PLAYER_TALENT_UPDATE without a spec change, while still a bear
W.Fire("PLAYER_TALENT_UPDATE")
W.Tick(3)
Check(O:WearingOutfit(bear), "still a bear after a talent update: Bear stays on")
Check(not O:WearingOutfit(healing) and W.equipped[1] == 1001,
	"and Healing doesn't come back by itself (head has " .. tostring(W.equipped[1]) .. ")")

W.Fire("PLAYER_ENTERING_WORLD", false, false)
W.Fire("PLAYER_TALENT_UPDATE")
W.Tick(5)
Check(O:WearingOutfit(bear) and not O:WearingOutfit(healing), "a loading screen as a bear keeps Bear on")

-- Cat Form, then a talent update as a cat
Form(2)
Check(O:WearingOutfit(cat) and W.equipped[8] == 1006, "Cat Form puts on the Cat outfit")
W.Fire("PLAYER_TALENT_UPDATE")
W.Tick(3)
Check(O:WearingOutfit(cat) and not O:WearingOutfit(healing), "a talent update as a cat keeps Cat on")

-- Back to caster form: a Complete form outfit stays on (as it always has, unless
-- "Allow Complete outfits to unequip" is ticked), and a talent update doesn't
-- swap it for Healing either
Form(0)
W.Fire("PLAYER_TALENT_UPDATE")
W.Tick(3)
Check(O:WearingOutfit(cat) and not O:WearingOutfit(healing), "a talent update in caster form doesn't put Healing on")

-- With "Allow Complete outfits to unequip" ticked, leaving the form still takes it off
Form(2)
cat.ScriptSettings.UnequipComplete = true
Form(0)
Check(not O:WearingOutfit(cat), "leaving Cat Form takes Cat off when Complete outfits may unequip")

-- Dungeon options (from a bear tank's request): Cat doesn't go on in dungeons,
-- Bear stays on there whatever the form, and goes on when entering one
local function Zone(instanceType)
	W.instance = instanceType
	W.Fire("PLAYER_ENTERING_WORLD", false, false)
	W.Tick(5)
end
cat.ScriptSettings.DisableInstance = true
bear.ScriptSettings.KeepInstance = true
bear.ScriptSettings.EquipInstance = true
bear.ScriptSettings.UnequipComplete = true -- so only "Keep on" can hold it on
O:WearOutfit(healing)
W.Tick(3)
Zone(nil)
Check(O:WearingOutfit(healing) and not O:WearingOutfit(bear), "a loading screen outside a dungeon doesn't put Bear on")
Form(2)
Check(O:WearingOutfit(cat), "outside a dungeon Cat Form still puts Cat on")
Form(0)
Zone("party")
Check(O:WearingOutfit(bear) and W.equipped[8] == 1005, "entering a dungeon (or a summon) puts Bear on in caster form (feet have " .. tostring(W.equipped[8]) .. ")")
Form(2)
Check(O:WearingOutfit(bear) and not O:WearingOutfit(cat) and W.equipped[8] == 1005, "in a dungeon Cat Form leaves Bear on (feet have " .. tostring(W.equipped[8]) .. ")")
Form(1)
Form(0)
Check(O:WearingOutfit(bear), "in a dungeon leaving Bear Form keeps Bear on")
W.Fire("PLAYER_TALENT_UPDATE")
W.Tick(3)
Check(O:WearingOutfit(bear), "in a dungeon a talent update keeps Bear on")

-- Summoned into a raid mid-fight: Bear goes on when the fight ends
Zone(nil)
Form(2)
Check(O:WearingOutfit(cat), "back outside, Cat Form puts Cat on again")
W.combat = true
W.Fire("PLAYER_REGEN_DISABLED")
Zone("raid")
W.combat = false
W.Fire("PLAYER_REGEN_ENABLED")
W.Tick(5)
Check(O:WearingOutfit(bear) and W.equipped[8] == 1005, "a summon into a raid in combat puts Bear on by the end of the fight")

-- With the option off, entering a dungeon changes nothing
Zone(nil)
Form(0)
O:WearOutfit(healing)
W.Tick(3)
bear.ScriptSettings.EquipInstance = false
Zone("party")
Check(O:WearingOutfit(healing) and not O:WearingOutfit(bear), "with \"Wear when entering\" off, entering a dungeon doesn't put Bear on")
bear.ScriptSettings.KeepInstance = false
Form(1)
Form(0)
Check(not O:WearingOutfit(bear), "with \"Keep on\" off, leaving Bear Form in a dungeon takes it off as before")
Zone(nil)

-- Aquatic Form (issue #21): its outfit goes on in the form and comes off after
O:WearOutfit(healing)
W.Tick(3)
local aquatic = MakeOutfit("4. Aquatic", { FeetSlot = 1005 }, "Aquatic")
aquatic.ScriptSettings.UnequipComplete = true
Check(O:GetScript(aquatic) and O:GetScript(aquatic):find("AQUATIC_FORM", 1, true), "Aquatic has the Aquatic Form script")
Form(4)
Check(O:WearingOutfit(aquatic) and W.equipped[8] == 1005, "Aquatic Form puts on the Aquatic outfit (feet have " .. tostring(W.equipped[8]) .. ")")
Check(not O:WearingOutfit(bear) and not O:WearingOutfit(cat), "and no other form outfit")
Form(0)
Check(not O:WearingOutfit(aquatic), "leaving Aquatic Form takes it off")
local listed
for _, info in ipairs(O.cClassSpecialOutfits.DRUID) do listed = listed or info.ScriptID == "Aquatic" end
Check(listed, "Aquatic Form is in the druid's special outfits")

-- Issue #22: a druid from before 1.13.0 already has the other form outfits, and
-- gets Druid: Aquatic Form on the list once; deleted, it stays deleted
local function AquaticOutfits()
	local found = {}
	for _, outfits in pairs(O.Settings.Outfits) do
		for _, outfit in ipairs(outfits) do
			if outfit.ScriptID == "Aquatic" then table.insert(found, outfit) end
		end
	end
	return found
end
Check(O:FindOutfitByName(O.cDruidAquaticForm), "a new druid gets Druid: Aquatic Form on the list")
for _, outfit in ipairs(AquaticOutfits()) do O:DeleteOutfit(outfit) end
local catClass = O:FindOutfitByName(O.cDruidCatForm)
Check(catClass, "a new druid gets Druid: Cat Form on the list")
if catClass then O:DeleteOutfit(catClass) end
O.Settings.ClassOutfitsAdded = nil -- saved by a version before 1.13.0
O:CheckDatabase()
local made = AquaticOutfits()
Check(not O:FindOutfitByName(O.cDruidCatForm), "but a form outfit they deleted before doesn't come back")
Check(#made == 1 and made[1]:GetName() == O.cDruidAquaticForm, "an older druid gets Druid: Aquatic Form after updating (" .. #made .. " made)")
O:DeleteOutfit(made[1])
O:CheckDatabase()
Check(#AquaticOutfits() == 0, "a deleted Druid: Aquatic Form doesn't come back")

for _, message in ipairs(W.errors) do Check(false, "Lua error: " .. message:sub(1, 300)) end
return failures
