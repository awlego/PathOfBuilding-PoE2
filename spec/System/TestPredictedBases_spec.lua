-- Best-guess 1.0 dagger and trap bases (Data/Bases/predicted.lua, built by src/Export/Predictions/build_1_0_bases.py)
describe("TestPredictedBases", function()
	before_each(function()
		newBuild()
	end)

	it("reproduces the rare Medallion Trap of the Act 5 demo", function()
		-- G 0:00:01: Quality +4%, Physical Damage 78-131, Critical Hit Chance 10.00%, Attacks per Second 1.70,
		-- Requires Level 54, 42 Dex, 42 Int
		local item = new("Item"):Item([[
Rarity: RARE
Armageddon Instrument
Medallion Trap
Quality: 4
Implicits: 1
Grants Skill: Shrapnel Trap
50% increased Physical Damage
Adds 22 to 37 Physical Damage
+166 to Accuracy Rating
20% reduced Attribute Requirements
Grants 2 Life per Enemy Hit
5% increased Light Radius]])
		assert.are.equals("TrapTool", item.base.type)
		local weapon = item.weaponData[1]
		assert.are.equals(78, weapon.PhysicalMin)
		assert.are.equals(131, weapon.PhysicalMax)
		assert.are.near(1.7, weapon.AttackRate, 0.001)
		assert.are.near(10, weapon.CritChance, 0.001)
		assert.are.equals(54, item.requirements.level)
		assert.are.equals(53, item.requirements.dex)
		-- "20% reduced Attribute Requirements"
		assert.are.equals(42, item.requirements.dexMod)
		assert.are.equals(42, item.requirements.intMod)
		-- every line of the tooltip is understood
		for _, line in ipairs(item.explicitModLines) do
			assert.is_nil(line.extra, line.line)
		end
		assert.is_nil(item.implicitModLines[1].extra)
	end)

	it("reproduces the magic Phantom Kris of the ExileCon stream", function()
		-- Day1 6:32:07: Physical Damage 34-78, Critical Hit Chance 15.00%, Attacks per Second 1.75, Requires Level 49, 57 Dex, 40 Int
		local item = new("Item"):Item([[
Rarity: MAGIC
Razor-sharp Phantom Kris of Infusion
Quality: 0
Implicits: 1
+1 to Shade Limit
Adds 20 to 35 Physical Damage
Gain 7 Mana per enemy killed]])
		assert.are.equals("Phantom Kris", item.baseName)
		assert.are.equals("Dagger", item.base.type)
		local weapon = item.weaponData[1]
		assert.are.equals(34, weapon.PhysicalMin)
		assert.are.equals(78, weapon.PhysicalMax)
		assert.are.near(1.75, weapon.AttackRate, 0.001)
		assert.are.near(15, weapon.CritChance, 0.001)
		assert.are.equals(49, item.requirements.level)
		assert.are.equals(57, item.requirements.dexMod)
		assert.are.equals(40, item.requirements.intMod)
	end)

	it("gives every trap base weapon stats, and the trap class a place in the weapon tables", function()
		local count = 0
		for name, base in pairs(data.itemBases) do
			if base.type == "TrapTool" then
				count = count + 1
				assert.is_not_nil(base.weapon, name)
				assert.is_true(base.weapon.PhysicalMax > base.weapon.PhysicalMin, name)
				assert.is_true(base.tags.twohand, name)
			end
		end
		assert.are.equals(14, count)
		assert.are.equals("Trap", data.weaponTypeInfo["TrapTool"].label)
		assert.is_false(data.weaponTypeInfo["TrapTool"].oneHand)
		-- damage rises with level along the ladder
		local order = { "Clay Trap", "Dart Trap", "Medallion Trap", "Refined Trap", "Expert Refined Trap" }
		for i = 2, #order do
			assert.is_true(data.itemBases[order[i]].weapon.PhysicalMax > data.itemBases[order[i - 1]].weapon.PhysicalMax, order[i])
			assert.is_true(data.itemBases[order[i]].req.level > (data.itemBases[order[i - 1]].req.level or 1), order[i])
		end
	end)

	it("equips a trap in the main hand, attacks with it, and keeps the off hand free of weapons", function()
		local trap = new("Item"):Item("Rarity: NORMAL\nMedallion Trap")
		local dagger = new("Item"):Item("Rarity: NORMAL\nPhantom Kris")
		build.itemsTab:AddItem(trap, true)
		build.itemsTab:AddItem(dagger, true)
		local itemSet = build.itemsTab.activeItemSet
		assert.is_true(build.itemsTab:IsItemValidForSlot(trap, "Weapon 1", itemSet))
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(trap.id)
		assert.is_falsy(build.itemsTab:IsItemValidForSlot(dagger, "Weapon 2", itemSet))
		build.itemsTab:PopulateSlots()
		build.itemsTab:AddUndoState()
		build.buildFlag = true
		runCallback("OnFrame")
		local weaponData = build.calcsTab.mainEnv.player.weaponData1
		assert.are.equals("TrapTool", weaponData.type)
		assert.are.equals(28, weaponData.PhysicalMin)
		-- two daggers can be dual wielded
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(dagger.id)
		assert.is_true(build.itemsTab:IsItemValidForSlot(dagger, "Weapon 2", itemSet))
	end)

	it("lets a trap roll the weapon affixes seen on the demo's rare", function()
		local trap = new("Item"):Item("Rarity: RARE\nTest Trap\nMedallion Trap")
		local function rolls(text)
			-- several affixes can share a text (a local and a global attack speed, say): any of them will do
			for _, mod in pairs(data.itemMods.Item) do
				if mod[1] == text and trap:GetModSpawnWeight(mod) > 0 then
					return true
				end
			end
		end
		assert.is_true(rolls("Adds (16-24) to (28-42) Physical Damage"))        -- one-handed values, as on bows: "Adds 22 to 37" was seen
		assert.is_falsy(rolls("Adds (23-35) to (39-59) Physical Damage"))       -- not the two-handed ones
		assert.is_true(rolls("(5-7)% increased Attack Speed"))
		assert.is_falsy(rolls("+(25-50)% Surpassing chance to fire an additional Arrow"))
		-- daggers already roll the one-handed pool
		local dagger = new("Item"):Item("Rarity: RARE\nTest Dagger\nPhantom Kris")
		for _, mod in pairs(data.itemMods.Item) do
			if mod[1] == "Adds (16-24) to (28-42) Physical Damage" then
				assert.is_true(dagger:GetModSpawnWeight(mod) > 0)
			end
		end
	end)

	it("moves the dagger requirements to the split seen on the Phantom Kris, and adds endgame estimates", function()
		-- 57 Dex / 40 Int at level 49; the 0.5 data has 49 / 49
		local parrying = data.itemBases["Parrying Dagger"]
		assert.is_true(parrying.req.dex > parrying.req.int)
		assert.are.equals(52, parrying.req.level)
		assert.is_true(data.itemBases["Kris Knife"].hidden)
		local top, expert = data.itemBases["Cinquedea"], data.itemBases["Expert Cinquedea"]
		assert.are.equals(77, expert.req.level)
		assert.is_true(expert.weapon.PhysicalMax > top.weapon.PhysicalMax)
		assert.are.equals(top.weapon.AttackRateBase, expert.weapon.AttackRateBase)
		assert.are.equals("+1 to Shade Limit", data.itemBases["Expert Phantom Kris"].implicit)
	end)
	it("offers endgame trap rare templates that throw trap skills", function()
		local found = 0
		for name, item in pairs(main.rareDB.list) do
			if item.base and item.base.type == "TrapTool" then
				found = found + 1
				assert.are.equals("Expert Refined Trap", item.baseName, name)
				-- every affix the template names rolls on the base and is understood
				assert.are.equals(3, #item.prefixes, name)
				assert.are.equals(3, #item.suffixes, name)
				for _, line in ipairs(item.explicitModLines) do
					assert.is_nil(line.extra, line.line)
				end
				newBuild()
				build.itemsTab:CreateDisplayItemFromRaw(item:BuildRaw())
				build.itemsTab:AddDisplayItem()
				build.skillsTab:PasteSocketGroup("Fire Trap 20/0  1")
				runCallback("OnFrame")
				-- the trap's granted Shrapnel Trap group comes first
				for index, group in ipairs(build.skillsTab.socketGroupList) do
					if group.gemList[1].skillId == "FireTrapPlayer" then
						build.mainSocketGroup = index
					end
				end
				build.buildFlag = true
				runCallback("OnFrame")
				local player = build.calcsTab.mainEnv.player
				assert.are.equals("TrapTool", player.weaponData1.type, name)
				assert.are.equals("Fire Trap", player.mainSkill.activeEffect.grantedEffect.name, name)
				-- +4 to Level of all Trap Skill Gems
				assert.are.equals(24, player.mainSkill.activeEffect.level, name)
				assert.is_nil(player.mainSkill.disableReason, name)
				assert.is_true(build.calcsTab.mainOutput.TotalDPS > 0, name)
			end
		end
		assert.are.equals(3, found)
	end)
	it("offers endgame dagger rare templates that dagger skills can use", function()
		local expected = {
			["+4 Physical Dagger"] = { base = "Expert Cinquedea", level = 23 },
			["+4 Elemental Dagger"] = { base = "Expert Cinquedea", level = 23 },
			["Critical Dagger"] = { base = "Expert Phantom Kris", level = 20 },
		}
		local found = 0
		for name, item in pairs(main.rareDB.list) do
			if item.base and item.base.type == "Dagger" then
				found = found + 1
				local want = expected[item.title]
				assert.is_not_nil(want, name)
				assert.are.equals(want.base, item.baseName, name)
				-- every affix the template names rolls on the base and is understood
				assert.are.equals(3, #item.prefixes, name)
				assert.are.equals(3, #item.suffixes, name)
				for _, line in ipairs(item.explicitModLines) do
					assert.is_nil(line.extra, line.line)
				end
				newBuild()
				build.itemsTab:CreateDisplayItemFromRaw(item:BuildRaw())
				build.itemsTab:AddDisplayItem()
				build.skillsTab:PasteSocketGroup("Blade of Night 20/0  1")
				runCallback("OnFrame")
				-- the dagger's default attack (Dagger Stab) adds a group of its own after the pasted one
				for index, group in ipairs(build.skillsTab.socketGroupList) do
					if group.gemList[1] and group.gemList[1].nameSpec == "Blade of Night" then
						build.mainSocketGroup = index
					end
				end
				build.buildFlag = true
				runCallback("OnFrame")
				local player = build.calcsTab.mainEnv.player
				assert.are.equals("Dagger", player.weaponData1.type, name)
				assert.are.equals("Blade of Night", player.mainSkill.activeEffect.grantedEffect.name, name)
				-- +3 to Level of all Melee Skills on the +4 templates
				assert.are.equals(want.level, player.mainSkill.activeEffect.level, name)
				assert.is_nil(player.mainSkill.disableReason, name)
				assert.is_true(build.calcsTab.mainOutput.TotalDPS > 0, name)
			end
		end
		assert.are.equals(3, found)
	end)
end)
