-- Affinity modifiers (Pale Sovereign's Demand, 1.0): each Affinity has an ordered list of bonuses and grants one of
-- them for each Equipped Item that has a modifier with the Affinity's tag (an item counts once per Affinity)
describe("TestAffinity", function()
	before_each(function()
		newBuild()
	end)

	local function equip(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		build.itemsTab:AddDisplayItem()
	end

	local function recalc()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainEnv
	end

	local jewelLine = "Grants Moderate Thirst Affinity"

	-- increased maximum Life a new character has before any Affinity bonus
	local function baseLifeInc()
		return recalc().modDB:Sum("INC", nil, "Life")
	end

	it("exports the bonuses in order", function()
		local thirst = data.affinities["Moderate Thirst Affinity"]
		assert.are.equals("life", thirst.tag)
		assert.are.equals(5, #thirst.bonuses)
		assert.are.equals("20% increased Life Recovery from Flasks", thirst.bonuses[1])
		assert.are.equals("4% increased maximum Life", thirst.bonuses[2])
	end)

	it("grants nothing with no matching Equipped Items", function()
		local baseInc = baseLifeInc()
		equip("Rarity: RARE\nAffinity Test\nChain Mail\nQuality: 0\n+200 to Armour\n" .. jewelLine)
		local env = recalc()
		assert.are.equals(0, env.modDB:Sum("INC", nil, "FlaskLifeRecovery"))
		assert.are.equals(baseInc, env.modDB:Sum("INC", nil, "Life"))
	end)

	it("grants one bonus per Equipped Item with a matching modifier", function()
		local baseInc = baseLifeInc()
		equip("Rarity: RARE\nAffinity Test\nChain Mail\nQuality: 0\n+100 to maximum Life\n" .. jewelLine)
		local env = recalc()
		assert.are.equals(1, env.modDB.multipliers["ItemWithModTag:life"])
		assert.are.equals(20, env.modDB:Sum("INC", nil, "FlaskLifeRecovery"))
		assert.are.equals(baseInc, env.modDB:Sum("INC", nil, "Life"))

		equip("Rarity: RARE\nAffinity Helm\nRusted Greathelm\nQuality: 0\n+50 to maximum Life")
		env = recalc()
		assert.are.equals(2, env.modDB.multipliers["ItemWithModTag:life"])
		assert.are.equals(20, env.modDB:Sum("INC", nil, "FlaskLifeRecovery"))
		assert.are.equals(baseInc + 4, env.modDB:Sum("INC", nil, "Life"))
	end)

	it("counts an item once however many matching modifiers it has", function()
		local baseInc = baseLifeInc()
		equip("Rarity: RARE\nAffinity Test\nChain Mail\nQuality: 0\n+100 to maximum Life\n5 Life Regeneration per second\n" .. jewelLine)
		local env = recalc()
		assert.are.equals(1, env.modDB.multipliers["ItemWithModTag:life"])
		assert.are.equals(baseInc, env.modDB:Sum("INC", nil, "Life"))
	end)

	it("lists the Affinity's bonuses in the item tooltip", function()
		equip("Rarity: RARE\nAffinity Test\nChain Mail\nQuality: 0\n+100 to maximum Life\n" .. jewelLine)
		recalc()
		local tooltip = new("Tooltip"):Tooltip()
		build.itemsTab:AddItemTooltip(tooltip, build.itemsTab.items[build.itemsTab.slots["Body Armour"].selItemId])
		local text = { }
		for _, line in ipairs(tooltip.lines) do
			text[#text + 1] = line.text or ""
		end
		text = table.concat(text, "\n")
		assert.is_truthy(text:find("Moderate Thirst Affinity", 1, true))
		assert.is_truthy(text:find("Life Flasks gain 1 charges per Second", 1, true))
	end)

	it("offers Pale Sovereign's Demand with every Affinity as a variant", function()
		local found
		for _, raw in ipairs(data.uniques.generated) do
			if raw:match("^Pale Sovereign's Demand\n") then
				found = raw
			end
		end
		assert.is_truthy(found)
		assert.is_truthy(found:find("}Grants Moderate Thirst Affinity", 1, true))
		local item = new("Item"):Item("Rarity: UNIQUE\n" .. found)
		assert.are.equals("Jewel", item.type)
		local affinities = 0
		for _, mod in ipairs(item.modList) do
			if mod.name == "Affinity" then
				affinities = affinities + 1
			end
		end
		assert.are.equals(2, affinities)
	end)
end)
