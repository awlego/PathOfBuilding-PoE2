-- 1.0 patch notes, second pass (package fixtu)
local function findRaw(name)
	for _, list in pairs(data.uniques) do
		for _, text in ipairs(list) do
			if text:match("^" .. name:gsub("%p", "%%%0") .. "\n") then
				return text
			end
		end
	end
end

local function newItem(name, variant)
	local raw = findRaw(name)
	assert.is_not_nil(raw, name)
	local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
	if variant then
		item.variant = variant
		item:BuildAndParseRaw()
	end
	return item
end

local function activeLines(item)
	local lines = { }
	for _, list in ipairs({ item.implicitModLines, item.explicitModLines }) do
		for _, modLine in ipairs(list) do
			if item:CheckModLineVariant(modLine) then
				lines[modLine.line] = modLine
			end
		end
	end
	return lines
end

describe("1.0 fixes (fixtu)", function()
	before_each(function()
		newBuild()
		-- ModCache.lua still holds the 0.5 mapping of these lines; it is regenerated after the 1.0 packages are merged
		for _, line in ipairs({ "30% of Mana Recovery from Flasks also applies to Life" }) do
			modLib.parseModCache[line] = nil
		end
	end)

	it("applies Wellspring's share of Mana Flask recovery to Life", function()
		build.skillsTab:PasteSocketGroup("Ball Lightning 1/0  1")
		build.itemsTab:CreateDisplayItemFromRaw([[
			Test Flask
			Ultimate Mana Flask
			Effect is not removed when Unreserved Mana is Filled
		]])
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Flask 2"]:SetSelItemId(build.itemsTab.items[1].id)
		build.itemsTab.slots["Flask 2"].active = true
		build.configTab.input.customMods = "30% of Mana Recovery from Flasks also applies to Life"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")

		local output = build.calcsTab.calcsOutput
		assert.are.equals(30, build.calcsTab.calcsEnv.player.modDB:Sum("BASE", nil, "ManaFlaskRecoveryAppliesToLife"))
		assert.is_true(output.ManaRecovery > 0)
		assert.are.near(output.ManaRecovery * 0.30, output.LifeRecovery, 0.01)
	end)

	local function parse(line)
		modLib.parseModCache[line] = nil
		return modLib.parseMod(line)
	end

	it("parses the tree's additional Aftershock chance lines into AftershockChance", function()
		for _, line in ipairs({
			"20% chance for Mace Slam Skills you use yourself to cause an additional Aftershock",
			"15% chance for Shapeshift Slam Skills you use yourself to cause an additional Aftershock",
			"25% chance for Slam Skills you use yourself to cause an additional Aftershock",
			"5% chance for Slam Skills to cause an additional Aftershock",
			"Slams have 20% chance to cause an additional Aftershock",
		}) do
			local mods, extra = parse(line)
			-- 1.0 (round 2): Aftershock chance is calculated, no longer display-only
			assert.are.equals("AftershockChance", mods[1].name, line)
			assert.is_nil(extra, line)
		end
	end)

	it("reads 'within 2 metres' as the old Close Range condition", function()
		local mods, extra = parse("15% increased Melee Damage with Hits within 2 metres")
		assert.is_nil(extra)
		assert.are.equals("Damage", mods[1].name)
		assert.are.same({ type = "Condition", var = "AtCloseRange" }, mods[1][1])

		mods, extra = parse("3% increased Attack Speed per Enemy within 2 metres")
		assert.is_nil(extra)
		assert.are.same({ type = "Condition", var = "AtCloseRange" }, mods[1][1])
		assert.are.same({ type = "Multiplier", var = "NearbyEnemies" }, mods[1][2])

		mods, extra = parse("16% increased Accuracy Rating within 2 metres")
		assert.is_nil(extra)
		assert.are.equals("AccuracyVsEnemy", mods[1].name)

		-- "against enemies within N metres" keeps its distance check
		mods = parse("30% increased Stun Buildup against enemies within 2 metres")
		assert.are.equals("MultiplierThreshold", mods[1][1].type)
	end)

	it("moves Killjoy to Buckled Wraps (level 45) on the 1.0 variant", function()
		local item = newItem("Killjoy")
		assert.are.equals("1.0 (Preview)", item.variantList[item.variant])
		assert.are.equals("Buckled Wraps", item.baseName)
		assert.are.equals(45, item.requirements.level)
		item = newItem("Killjoy", 2)
		assert.are.equals("Linen Wraps", item.baseName)
	end)

	it("keeps the Knight-errant's plain Stun Threshold off the 1.0 variant", function()
		local lines = activeLines(newItem("The Knight-errant"))
		assert.is_nil(lines["+(30-50) to Stun Threshold"])
		assert.is_not_nil(lines["+(30-50) to Stun Threshold and Ailment Threshold"])
		assert.is_not_nil(activeLines(newItem("The Knight-errant", 2))["+(30-50) to Stun Threshold"])
	end)

	it("drops Dreadfist's Extract Impale line and adds Melting Maelstrom's one-instance line on 1.0", function()
		assert.is_nil(activeLines(newItem("Dreadfist"))["Critical Hits cannot Extract Impale"])
		assert.is_not_nil(activeLines(newItem("Dreadfist", 1))["Critical Hits cannot Extract Impale"])
		local item = newItem("Melting Maelstrom")
		assert.are.equals("1.0 (Preview)", item.variantList[item.variant])
		local line = activeLines(item)["Only one instance of this Flask's Effect can be active at a time"]
		assert.is_not_nil(line)
		assert.is_nil(line.extra)
		assert.is_not_nil(activeLines(item)["Every 3 seconds during Effect, deal 100% of Mana spent in those seconds as Chaos Damage to Enemies within 3 metres"])
	end)

	it("limits Archon of Undeath's Command Skill cooldown recovery to Undead Minions", function()
		for _, line in ipairs(data.archonOfUndeathStats) do
			assert.is_truthy(line:match("^Undead Minions") or not line:match("Cooldown Recovery"), line)
		end
	end)
end)
