-- Predicted 1.0 item changes (runes, affix tiers, belts, jewels) from the 1.0.0 patch notes
describe("Test1_0Items", function()
	before_each(function()
		newBuild()
	end)

	local function addItem(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		local item = build.itemsTab.displayItem
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
		return item
	end

	local function runeLines(item)
		local lines = { }
		for _, modLine in ipairs(item.runeModLines) do
			lines[modLine.line] = modLine
		end
		return lines
	end

	it("gives wand runes the 1.0 values", function()
		local item = addItem([[
			Rarity: MAGIC
			Rune Test Wand
			Withered Wand
			Sockets: S
			Rune: Perfect Desert Rune
			Implicits: 0
		]])
		local lines = runeLines(item)
		assert.is_not_nil(lines["Gain 18% of Damage as Extra Fire Damage"])
		assert.are.equals(18, build.calcsTab.mainEnv.modDB:Sum("BASE", nil, "DamageGainAsFire"))
	end)

	it("swaps the Iron Rune wand bonus to Immobilisation buildup", function()
		local rune = data.itemMods.Runes["Greater Iron Rune"].wand
		assert.are.equals("50% increased Spell Damage", rune[1])
		assert.are.equals("15% increased Immobilisation buildup", rune.bonded[1])
	end)

	it("parses the Stone Rune Stun and Ailment Threshold line", function()
		local modList = modLib.parseMod("+140 to Stun and Ailment Threshold")
		assert.are.equals(2, #modList)
		assert.are.equals("StunThreshold", modList[1].name)
		assert.are.equals("AilmentThreshold", modList[2].name)
		assert.are.equals("+140 to Stun and Ailment Threshold", data.itemMods.Runes["Perfect Stone Rune"].armour[1])
	end)

	it("grants a Charm Slot from a Rune of Liberation in a weapon", function()
		assert.is_nil(data.itemMods.Runes["Rune of Acrobatics"])
		addItem([[
			Rarity: MAGIC
			Rune Test Wand
			Withered Wand
			Sockets: S
			Rune: Rune of Liberation
			Implicits: 0
		]])
		assert.are.equals(1, build.calcsTab.mainEnv.modDB:Sum("BASE", nil, "CharmLimit"))
	end)

	it("keeps the Fox Idol's own Bonded line out of its body armour unlock", function()
		local item = addItem([[
			Rarity: MAGIC
			Idol Test Armour
			Rusted Cuirass
			Sockets: S
			Rune: Fox Idol
			Implicits: 0
		]])
		local bonded = runeLines(item)["Bonded: +5% to Quality of all Skills"]
		assert.is_not_nil(bonded)
		assert.are_not.equals("Idol", bonded.augmentType)
	end)

	it("uses the 1.0 affix tiers", function()
		local mods = data.itemMods.Item
		assert.are.equals("(35-40)% increased Fire Damage", mods.FireDamagePercent6[1])
		assert.are.equals("(39-45)% increased Spell Damage", mods.SpellDamage6[1])
		assert.are.equals("+(225-250) to maximum Life", mods.IncreasedLife13[1])
		assert.are.equals("(21-24)% increased Cast Speed", mods.CastSpeedJewellery6[1])
		assert.are.equals("(57-66)% increased Critical Hit Chance", mods.LocalCriticalStrikeChance6[1])
		-- lower tiers scale with the T1 change and stay below it
		assert.are.equals("(30-34)% increased Fire Damage", mods.FireDamagePercent5[1])
	end)

	it("applies martial weapon increased Critical Hit Chance locally", function()
		local item = addItem([[
			Rarity: MAGIC
			Crit Test Sword
			Shortsword
			Quality: 0
			Implicits: 0
			60% increased Critical Hit Chance
		]])
		local base = item.base.weapon.CritChanceBase
		assert.are.near(base * 1.6, item.weaponData[1].CritChance, 0.01)
	end)

	it("gives belts one to two Charm Slots", function()
		assert.is_truthy(data.itemBases["Rawhide Belt"].implicit:find("Has (1-2) Charm Slot", 1, true))
	end)

	it("shrinks every jewel radius by 30% on the 1.0 tree", function()
		data.setJewelRadiiGlobally("0_5")
		local oldLarge = data.jewelRadius[3].outer
		data.setJewelRadiiGlobally("1_0")
		assert.are.near(oldLarge * 0.7, data.jewelRadius[3].outer, 0.001)
		assert.are.near(700, data.jewelRadius[1].outer, 0.001)
		assert.are.equals("Small", data.jewelRadius[1].label)
		data.setJewelRadiiGlobally(latestTreeVersion)
	end)

	it("maps Liquid Fear to Critical Damage Bonus on every jewel", function()
		for _, emotion in pairs(data.emotions) do
			if emotion.name == "Concentrated Liquid Fear" then
				for _, colour in ipairs({ "Ruby", "Sapphire", "Emerald", "Diamond" }) do
					assert.are.equals("JewelCriticalDamage", emotion.mods[colour].Suffix)
				end
			end
		end
	end)

	it("Ancient Potent Liquid Melancholy's radius mod upgrades to Large", function()
		local mod = data.itemMods.Jewel.CraftedJewelRadiusExtraLargeSize
		assert.are.equals("Upgrades Radius to Large", mod[1])
		local mods, extra = modLib.parseMod(mod[1])
		assert.is_nil(extra)
		assert.are.equals(3, mods[1].value.value)
	end)

	it("no longer rolls minion Critical Hit Chance on jewels", function()
		for _, id in ipairs({ "JewelMinionCriticalChance", "JewelRadiusMinionCriticalChance" }) do
			for _, weight in ipairs(data.itemMods.Jewel[id].weightVal) do
				assert.are.equals(0, weight)
			end
		end
	end)

	it("applies the official 1.0 jewel critical damage pool changes", function()
		local jewel = data.itemMods.Jewel
		for _, id in ipairs({ "JewelAttackCriticalDamage", "JewelSpellCriticalDamage", "JewelSpearCriticalDamage",
			"JewelRadiusAttackCriticalDamage", "JewelRadiusSpellCriticalDamage", "JewelRadiusSpearCriticalDamage" }) do
			for _, weight in ipairs(jewel[id].weightVal) do
				assert.are.equals(0, weight)
			end
		end
		for _, id in ipairs({ "JewelCriticalDamage", "JewelCriticalAilmentEffect" }) do
			assert.are.same({ "strjewel", "dexjewel", "intjewel", "jewel" }, jewel[id].weightKey)
			assert.are.same({ 1, 1, 1, 0 }, jewel[id].weightVal)
		end
	end)

	it("applies the official 1.0 belt implicits", function()
		assert.is_truthy(data.itemBases["Rawhide Belt"].implicit:find("(30-40)% increased Life Recovery from Flasks", 1, true))
		assert.is_truthy(data.itemBases["Linen Belt"].implicit:find("(30-40)% increased Mana Recovery from Flasks", 1, true))
		assert.is_truthy(data.itemBases["Fine Belt"].implicit:find("Flasks gain (0.25-0.33) charges per Second", 1, true))
		local mods, extra = modLib.parseMod("Flasks gain 0.3 charges per Second")
		assert.is_nil(extra)
		assert.are.equals("FlaskChargesGenerated", mods[1].name)
	end)

	it("lowers the Medved's soul percentage mods to 1-15%", function()
		assert.are.equals("(1-15)% increased maximum Life", data.itemMods.Item.SoulInfluenceIncreasedLifePercent[1])
		assert.are.equals("(1-15)% increased Spirit", data.itemMods.Item.SoulInfluenceIncreasedSpiritPercent[1])
	end)

	it("renames Sword Spear to Bladed Spear and keeps the old name loading", function()
		assert.is_not_nil(data.itemBases["Bladed Spear"])
		assert.is_true(data.itemBases["Sword Spear"].hidden)
		local item = new("Item"):Item("Rarity: NORMAL\nSword Spear")
		assert.are.equals("Spear", item.base.type)
	end)
end)
