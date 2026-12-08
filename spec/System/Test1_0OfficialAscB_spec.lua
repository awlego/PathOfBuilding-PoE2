-- Official 1.0 patch notes, ascendancy changes for Deadeye, Pathfinder, Spirit Walker, Ritualist, Blood Mage, Infernalist,
-- Lich, Abyssal Lich, Disciple of Varashta, Acolyte of Chayula, Martial Artist and Invoker (package asc-b)
describe("Test1_0OfficialAscB", function()
	before_each(function()
		newBuild()
	end)

	local function findNode(tree, ascendancy, name)
		for _, node in pairs(tree.nodes) do
			if node.dn == name and node.ascendancyName == ascendancy then
				return node
			end
		end
	end

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function allocPath(ascendancy, name)
		local spec = build.spec
		local node = findNode(spec.tree, ascendancy, name)
		assert.is_not_nil(node, name)
		spec:AllocNode(spec.nodes[node.id])
		recalc()
	end

	local function selectAscendancy(class, ascendancy)
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap[class])
		spec:SelectAscendClass(spec.tree.ascendNameMap[ascendancy].ascendClassId)
	end

	it("renames the official 1.0 nodes and changes their numbers", function()
		local tree = main:LoadTree("1_0")
		assert.are.equals("Companions gain added Attack damage equal to 60% of your main hand Weapon's damage", findNode(tree, "Spirit Walker", "The M\195\179rrigan's Balance").sd[1])
		assert.are.equals("Gain a Vivid Wisp when Vivid Stampede ends", findNode(tree, "Spirit Walker", "The Catha's Guidance").sd[1])
		assert.is_nil(findNode(tree, "Spirit Walker", "The Catha's Balance"))
		assert.are.equals("Grants Skill: Ruzhan's Gambit", findNode(tree, "Disciple of Varashta", "Ruzhan's Gambit").sd[1])
		assert.are.equals("Gain 15% of Damage as Extra Cold Damage", findNode(tree, "Invoker", "I am the Blizzard...").sd[1])
		assert.are.equals("Gain 15% of Damage as Extra Lightning Damage", findNode(tree, "Invoker", "I am the Thunder...").sd[1])
		assert.are.equals("25% less Evasion Rating", findNode(tree, "Invoker", "...and Protect me from Harm").sd[2])
		assert.are.equals("40% less Movement Speed Penalty from using Skills while moving", findNode(tree, "Pathfinder", "Running Assault").sd[2])
		assert.are.equals("60% of Evasion Rating also grants Elemental Damage reduction", findNode(tree, "Pathfinder", "Sustainable Practices").sd[1])
		assert.are.equals(1, #findNode(tree, "Deadeye", "Gathering Winds").sd)
		assert.are.equals("Grants Skill: Summon Demon Magus", findNode(tree, "Infernalist", "Vassal of K'Tash").sd[1])
		-- Price of Power's new wording keeps its effect
		local mods = findNode(tree, "Lich", "Price of Power").mods[1]
		assert.are.equals("Damage", mods.list[1].name)
		assert.are.equals(40, mods.list[1].value)
		-- 0.5 keeps its names
		local old = main:LoadTree("0_5")
		assert.is_not_nil(findNode(old, "Spirit Walker", "The Catha's Balance"))
		assert.is_not_nil(findNode(old, "Disciple of Varashta", "Ruzhan's Trap"))
	end)

	it("applies the Concoction changes", function()
		local shattering = data.skills.ShatteringConcoctionPlayer
		assert.are.equals(0.9, shattering.levels[1].baseMultiplier)
		assert.are.equals(2.81, shattering.levels[20].baseMultiplier)
		assert.are.equals(12, shattering.levels[20].critChance)
		assert.are.equals("exposure_effect_+%", shattering.qualityStats[1][1])
		local fulminating = data.skills.FulminatingConcoctionPlayer
		assert.are.equals(9, fulminating.levels[1].critChance)
		assert.are.equals("active_skill_shock_effect_+%_final", fulminating.qualityStats[1][1])
		local explosive = data.skills.ExplosiveConcoctionPlayer
		assert.are.equals(1, explosive.levels[1].baseMultiplier)
		assert.are.equals(4.08, explosive.levels[20].baseMultiplier)
		assert.are.same({ 17, 25 }, { explosive.statSets[1].levels[1][1], explosive.statSets[1].levels[1][2] })
		assert.are.same({ 461, 691 }, { explosive.statSets[1].levels[20][1], explosive.statSets[1].levels[20][2] })
		assert.are.equals(2.18, data.skills.BleedingConcoctionPlayer.levels[20].baseMultiplier)
	end)

	it("makes Elemental Expression an Attack converting Physical damage", function()
		local skill = data.skills.ElementalExpressionTriggeredPlayer
		assert.is_true(skill.skillTypes[SkillType.Attack])
		assert.is_nil(skill.skillTypes[SkillType.Spell])
		local expected = { ["Fiery Explosion"] = { 0.95, 2.96, "fire" }, ["Arcing Bolt"] = { 0.85, 2.65, "lightning" }, ["Icy Wave"] = { 0.75, 2.34, "cold" } }
		local found = 0
		for _, set in ipairs(skill.statSets) do
			local want = expected[set.label]
			if want then
				found = found + 1
				assert.is_true(set.baseFlags.attack)
				assert.is_nil(set.baseFlags.spell)
				assert.are.equals(want[1], set.levels[1].baseMultiplier)
				assert.are.equals(want[2], set.levels[20].baseMultiplier)
				local converts = false
				for _, stat in ipairs(set.constantStats) do
					converts = converts or (stat[1] == "skill_physical_damage_%_to_convert_to_" .. want[3] and stat[2] == 100)
				end
				assert.is_true(converts, set.label)
			end
		end
		assert.are.equals(3, found)
	end)

	it("calculates Elemental Expression hits from the weapon", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Crude Bow
			Quality: 0
			Adds 1000 to 2000 Physical Damage
		]])
		build.itemsTab:AddDisplayItem()
		selectAscendancy("Monk", "Invoker")
		allocPath("Invoker", "...and Scatter Them to the Winds")
		local hits = { }
		for i, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel and group.displayLabel:match("Elemental Expression") then
				build.mainSocketGroup = i
				for set = 2, 3 do
					group.gemList[1].statSet = { ElementalExpressionTriggeredPlayer = set }
					group.gemList[1].statSetCalcs = { ElementalExpressionTriggeredPlayer = set }
					recalc()
					hits[set] = build.calcsTab.mainOutput.MainHand.AverageHit
				end
			end
		end
		assert.is_true(hits[2] > 0)
		-- Fiery Explosion 296% and Icy Wave 234% of the same weapon hit at level 20
		assert.is_true(math.abs(hits[2] / hits[3] - 2.96 / 2.34) < 0.01)
	end)

	it("gives Unbound Avatar 50% more Elemental Damage while Unbound", function()
		selectAscendancy("Monk", "Invoker")
		allocPath("Invoker", "...and I Shall Rage")
		local function more()
			return build.calcsTab.mainEnv.player.modDB:More({ flags = 0, keywordFlags = 0 }, "ElementalDamage")
		end
		assert.are.equals(1, more())
		build.configTab.input.Unbound = true
		recalc()
		assert.are.equals(1.5, more())
		assert.is_true(build.calcsTab.mainEnv.player.modDB:Flag(nil, "CanFreeze"))
	end)

	it("gives Primal Bounty's Empowered Projectile skill extra Cold damage", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Crude Bow
			Quality: 0
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Lightning Arrow 20/0  1")
		selectAscendancy("Huntress", "Spirit Walker")
		allocPath("Spirit Walker", "Primal Bounty")
		build.mainSocketGroup = 1
		recalc()
		local skill
		for _, active in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if active.activeEffect.grantedEffect.name == "Primal Bounty" then
				skill = active
			end
		end
		assert.is_not_nil(skill)
		local level = skill.activeEffect.level
		local cold = data.skills.PrimalBountyPlayer.statSets[1].levels[level][2]
		assert.is_true(cold >= 5)
		local before = build.calcsTab.mainEnv.player.modDB:Sum("BASE", build.calcsTab.mainEnv.player.mainSkill.skillCfg, "DamageGainAsCold")
		build.configTab.input.primalBountyEmpowered = true
		recalc()
		local after = build.calcsTab.mainEnv.player.modDB:Sum("BASE", build.calcsTab.mainEnv.player.mainSkill.skillCfg, "DamageGainAsCold")
		assert.are.equals(before + cold, after)
	end)

	it("changes the Umbral Soul bonuses", function()
		build.configTab.input.customMods = "Skeletal Minions you would create instead grant you Umbral Souls for each Minion you would have created"
		build.skillsTab:PasteSocketGroup("Skeletal Warrior 20/0  1")
		build.skillsTab:PasteSocketGroup("Skeletal Brute 20/0  1")
		recalc()
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.is_true(modDB:Sum("INC", nil, "BlockChance") >= 10)
		assert.is_true(modDB:Sum("INC", nil, "EnemyImmobilisationBuildup") >= 25)
		assert.are.equals(0, modDB:Sum("INC", { flags = ModFlag.Attack, keywordFlags = 0 }, "Damage"))
	end)

	it("halves the Fists of Stone per-level defences", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local base = data.itemBases["Fists of Stone"]
		assert.is_truthy(base.implicit:match("per 2 player levels"))
		local item = new("Item"):Item("Rarity: Rare\nTest Subject\nFists of Stone\nImplicits: 2\n" .. base.implicit)
		assert.are.equals(135, item:GetArmourDataValue("Evasion", 90))
		assert.are.equals(45, item:GetArmourDataValue("EnergyShield", 90))
		assert.are.equals("+(1.7-2)% to Critical Hit Chance", data.itemMods.Item.HandWrapsCriticalMultiplier5[1])
		assert.are.equals("(20-22)% increased Area of Effect for Attacks", data.itemMods.Item.HandWrapsStrength8[1])
		assert.are.equals("(31-33)% faster start of Energy Shield Recharge", data.itemMods.Item.HandWrapsEnergyShieldRechargeRate6[1])
	end)
end)
