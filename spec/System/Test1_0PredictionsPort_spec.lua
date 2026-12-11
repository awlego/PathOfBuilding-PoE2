describe("1.0 mechanics carried over from the predictions branch", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function unique(name)
		for _, list in pairs(data.uniques) do
			for _, raw in pairs(list) do
				if type(raw) == "string" and raw:match("^%s*([^\n]+)") == name then
					return new("Item"):Item(raw, "UNIQUE", true)
				end
			end
		end
	end

	local function runeNames(item)
		local names = { }
		for _, rune in ipairs(build.itemsTab:GetValidRunesForItem(item)) do
			names[rune.name] = true
		end
		return names
	end

	it("scales slows by the Slowing Potency of Debuffs on You", function()
		build.configTab.input.customMods = "20% reduced Action Speed"
		assert.are.near(0.8, rebuild().ActionSpeedMod, 0.0001)
		build.configTab.input.customMods = "20% reduced Action Speed\n50% reduced Slowing Potency of Debuffs on You"
		assert.are.near(0.9, rebuild().ActionSpeedMod, 0.0001)
		-- increases to Action Speed are not slows
		build.configTab.input.customMods = "10% increased Action Speed\n20% reduced Action Speed\n50% reduced Slowing Potency of Debuffs on You"
		assert.are.near(1.0, rebuild().ActionSpeedMod, 0.0001)
	end)

	it("scales the slow of a Chill on you by Slowing Potency only once", function()
		build.configTab.input.conditionChilled = true
		build.configTab.input.conditionChilledEffect = 20
		assert.are.near(0.8, rebuild().ActionSpeedMod, 0.0001)
		build.configTab.input.customMods = "50% reduced Slowing Potency of Debuffs on You"
		assert.are.near(0.9, rebuild().ActionSpeedMod, 0.0001)
	end)

	it("offers Vision Runes and Legacy of Kingsguard only on items that already have them", function()
		local weapon = new("Item"):Item("Rarity: Rare\nTest Weapon\nMarauding Mace")
		local names = runeNames(weapon)
		assert.is_nil(names["Vision Rune"])
		assert.is_nil(names["Perfect Vision Rune"])
		weapon.runes = { "Vision Rune" }
		names = runeNames(weapon)
		assert.is_true(names["Vision Rune"])
		assert.is_nil(names["Perfect Vision Rune"])
	end)

	it("keeps a Legacy rune out of the unique it comes from", function()
		local rare = new("Item"):Item("Rarity: Rare\nTest Armour\nLeather Vest")
		assert.is_true(runeNames(rare)["Legacy of Bristleboar"])
		local own = unique("Bristleboar")
		assert.are.equal("Bristleboar", own.title)
		local names = runeNames(own)
		assert.is_nil(names["Legacy of Bristleboar"])
		assert.is_true(names["Legacy of Ashrend"])
	end)

	it("keeps Tornado Shot's own projectiles when modifiers to projectile count do not apply", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nCrude Bow")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Tornado Shot 20/0  1")
		-- the arrow that makes the Tornado is a single projectile; the Tornado itself fires 3
		assert.are.equal(1, rebuild().ProjectileCount)
		build.skillsTab.socketGroupList[1].gemList[1].statSet = { TornadoShotPlayer = 2 }
		assert.are.equal(3, rebuild().ProjectileCount)
		build.configTab.input.customMods = "+2 to number of Projectiles"
		assert.are.equal(3, rebuild().ProjectileCount)
	end)

	it("labels shields with the item class the 1.0 client gives them", function()
		local classOf = { }
		for _, base in pairs(data.itemBases) do
			if base.type == "Shield" and base.subType then
				assert.is_truthy(base.itemClass, base.name)
				classOf[base.name] = base.itemClass
			end
		end
		assert.are.equal("Tower Shield", classOf["Splintered Tower Shield"])
		assert.are.equal("Crest Shield", classOf["Blazon Crest Shield"])
		assert.are.equal("Targe", classOf["Hardwood Targe"])
		assert.are.equal("Buckler", classOf["Leather Buckler"])
	end)

	it("draws hidden passives when the option is on, without unlocking them", function()
		local hidden
		for _, node in pairs(build.spec.nodes) do
			if node.unlockConstraint and node.unlockConstraint.nodes[1] and not build.spec.nodes[node.unlockConstraint.nodes[1]].alloc then
				hidden = node
				break
			end
		end
		assert.is_truthy(hidden)
		local viewer = build.treeTab.viewer
		assert.is_false(viewer:checkUnlockConstraints(build, hidden))
		main.showHiddenTreeNodes = true
		local shown = viewer:checkUnlockConstraints(build, hidden)
		main.showHiddenTreeNodes = false
		assert.is_true(shown)
		-- still not reachable: nothing allocates it
		assert.is_nil(hidden.path)
	end)

	it("allows up to 6 Charm slots", function()
		build.configTab.input.customMods = "+3 Charm Slots"
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nLinen Belt\nImplicits: 1\nHas 3 Charm Slots")
		build.itemsTab:AddDisplayItem()
		assert.are.equal(6, rebuild().CharmLimit)
		build.configTab.input.customMods = "+5 Charm Slots"
		assert.are.equal(6, rebuild().CharmLimit)
	end)
end)
