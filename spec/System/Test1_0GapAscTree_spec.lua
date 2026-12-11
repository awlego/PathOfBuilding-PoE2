-- 1.0 ascendancy skill calcs, checked against the client data
describe("Test1_0GapAscTree", function()
	before_each(function()
		newBuild()
	end)

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	-- the ascendancy node granting a line, and every node on the way to it
	local function allocGranting(class, ascendancy, line)
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap[class])
		spec:SelectAscendClass(spec.tree.ascendNameMap[ascendancy].ascendClassId)
		for _, node in pairs(spec.tree.nodes) do
			if node.ascendancyName == ascendancy then
				for _, sd in ipairs(node.sd or { }) do
					if sd == line then
						spec:AllocNode(spec.nodes[node.id])
						recalc()
						return node
					end
				end
			end
		end
		error("no " .. ascendancy .. " node grants " .. line)
	end

	local function activeSkill(name)
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.name == name then
				return skill
			end
		end
	end

	local function selectMainSkill(name)
		for i, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel and group.displayLabel:find(name, 1, true) then
				build.mainSocketGroup = i
				recalc()
				return group
			end
		end
		error("no socket group for " .. name)
	end

	-- ModCache still holds the old parse of these lines until it is regenerated
	local function setMods(text)
		for line in text:gmatch("[^\n]+") do
			modLib.parseModCache[line] = nil
		end
		build.configTab.input.customMods = text
		recalc()
	end

	it("calculates Blood Boil's Physical Damage from the enemy's Corrupted Blood", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		allocGranting("Huntress", "Ritualist", "Grants Skill: Blood Boil")
		selectMainSkill("Blood Boil")
		assert.are.equals(0, build.calcsTab.mainOutput.TotalDot or 0)

		build.configTab.input.enemyCorruptedBloodPercent = 50
		build.configTab.input.bloodBoilsOnEnemy = 3
		recalc()
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Blood Boil", skill.activeEffect.grantedEffect.name)
		local level = skill.activeEffect.level
		local set = data.skills.BloodBoilPlayer.statSets[1]
		local interval = set.levels[level][1] / 1000
		-- "{0}% of their Corrupted Blood as Physical damage over 1 second per Blood Boil", stored per minute
		local percent = set.levels[level][2] / 60
		assert.are.equals(10, set.levels[1][2])
		assert.are.equals(20, set.levels[20][2])
		local enemyLevel = build.calcsTab.mainEnv.enemyLevel
		local life = data.monsterLifeTable[enemyLevel] * (data.mapLevelLifeMult[enemyLevel] or 1)
		local base = life * 0.5 * percent / 100 * 3 / math.max(interval, 1)
		assert.are.equals(3, build.calcsTab.mainOutput.BloodBoilsOnEnemy)
		-- the base before any damage modifiers; the enemy takes 100% more damage from 50% Corrupted Blood
		assert.is_true(math.abs(skill.skillData.PhysicalDot - base) < 0.01)
		assert.is_true(build.calcsTab.mainOutput.TotalDot > 0)
	end)

	it("scales Kelari's Malediction's Corpse consumption with Cooldown Recovery Rate", function()
		allocGranting("Sorceress", "Disciple of Varashta", "Grants Skill: Kelari's Malediction")
		selectMainSkill("Kelari's Malediction")
		local base = build.calcsTab.mainOutput.RepeatInterval
		assert.is_true(base and base > 0)
		build.configTab.input.customMods = "100% increased Cooldown Recovery Rate"
		recalc()
		assert.is_true(math.abs(build.calcsTab.mainOutput.RepeatInterval - base / 2) < 0.05)
		build.configTab.input.customMods = "100% increased Skill Effect Duration"
		recalc()
		assert.is_true(math.abs(build.calcsTab.mainOutput.RepeatInterval - base) < 0.05)
	end)

	it("gives Loyal Pack 2 additional Infernal Hounds", function()
		allocGranting("Witch", "Infernalist", "Grants Skill: Summon Infernal Hound")
		selectMainSkill("Summon Infernal Hound")
		assert.are.equals(1, build.calcsTab.mainOutput.ActiveInfernalHoundLimit)
		setMods("Summon 2 additional Infernal Hounds")
		assert.are.equals(3, build.calcsTab.mainOutput.ActiveInfernalHoundLimit)
	end)

	it("gives Unbound Avatar 50% more Elemental Damage while Unbound", function()
		allocGranting("Monk", "Invoker", "Grants Skill: Unbound Avatar")
		local function more()
			return build.calcsTab.mainEnv.player.modDB:More({ flags = 0, keywordFlags = 0 }, "ElementalDamage")
		end
		assert.are.equals(1, more())
		build.configTab.input.Unbound = true
		recalc()
		assert.are.equals(1.5, more())
	end)

	it("gives the Attack Empowered by Mantra of Destruction extra Chaos damage, and more per Purple Flame", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWrapped Quarterstaff")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Falling Thunder 20/0  1")
		build.skillsTab:PasteSocketGroup("Mantra of Destruction 20/0  1")
		build.mainSocketGroup = 1
		build.configTab.input.purpleFlameStacks = 0 -- defaults to the maximum of 10
		recalc()
		local function chaos()
			local skill = build.calcsTab.mainEnv.player.mainSkill
			return skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsChaos")
		end
		assert.are.equals(0, chaos())
		build.configTab.input.mantraOfDestructionEmpowered = true
		recalc()
		assert.are.equals(69, chaos())
		build.configTab.input.purpleFlameStacks = 3
		recalc()
		assert.are.equals(69 + 3 * 7, chaos())
	end)

	it("caps Sorcery Ward's barrier at 5000", function()
		allocGranting("Mercenary", "Witchhunter", "Grants Skill: Sorcery Ward")
		build.configTab.input.customMods = "+1000 to Armour"
		recalc()
		local low = build.calcsTab.mainOutput.sharedElementalAegis
		assert.is_true(low > 0 and low < 5000)
		build.configTab.input.customMods = "+100000 to Armour"
		recalc()
		assert.are.equals(5000, build.calcsTab.mainOutput.sharedElementalAegis)
	end)

	it("gives Inevitable Critical Hits 50% less Critical Damage Bonus for each re-roll", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Heavy Bow
			Quality: 0
			-100% increased critical hit chance
			-100% increased physical damage
			adds 1 to 1 physical damage to attacks
			nearby enemies have 100% less armour
			nearby enemies have 100% less evasion
		]])
		build.itemsTab:AddDisplayItem()
		recalc()
		local averageHit = build.calcsTab.mainOutput.MainHand.AverageHit
		local critMult = build.calcsTab.mainOutput.CritMultiplier
		build.configTab.input.customMods = "+10% to critical hit chance\ninevitable critical hits"
		recalc()
		-- 100% of the bonus on the first roll, 50% after one re-roll, none after two
		local critChance = 0.1
		local multiplier = critChance + 0.5 * (1 - critChance) * critChance
		multiplier = math.floor(multiplier * 100 + 0.5) / 100
		assert.are.near(averageHit * (1 + (critMult - 1) * multiplier), build.calcsTab.mainOutput.MainHand.AverageHit, 0.0001)
	end)

	it("gives Primal Bounty more Empowerment effect per additional Owl Feather with The Mhacha's Gift", function()
		local mhacha = "Dodging can expend up to 2 Owl Feathers, granting Primal Bounty 100% more Empowerment effect per additional Feather expended"
		modLib.parseModCache[mhacha] = nil
		local mods = modLib.parseMod("Dodging can expend up to 2 Owl Feathers, granting Primal Bounty 100% more Empowerment effect per additional Feather expended")
		assert.are.equals("BuffEffect", mods[1].name)
		assert.are.equals("MORE", mods[1].type)
		assert.are.equals(100, mods[1].value)

		build.characterLevel = 90
		build.characterLevelAutoMode = false
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Crude Bow
			Quality: 0
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Lightning Arrow 20/0  1")
		allocGranting("Huntress", "Spirit Walker", "Grants Skill: Primal Bounty")
		build.mainSocketGroup = 1
		build.configTab.input.primalBountyEmpowered = true
		recalc()
		local function cold()
			return build.calcsTab.mainEnv.player.modDB:Sum("BASE", build.calcsTab.mainEnv.player.mainSkill.skillCfg, "DamageGainAsCold")
		end
		local one = cold()
		assert.is_true(one > 0)
		setMods(mhacha)
		build.configTab.input.primalBountyAdditionalFeathers = 2
		recalc()
		assert.are.equals(3 * one, cold())
		-- at most 2 additional Feathers
		build.configTab.input.primalBountyAdditionalFeathers = 5
		recalc()
		assert.are.equals(3 * one, cold())
	end)

	it("grants Endurance Charges inside the Ancestral Spirit Turtle's aura", function()
		allocGranting("Warrior", "Warbringer", "Grants Skill: Ancestral Spirits")
		build.configTab.input.customMods = "+3 to Maximum Endurance Charges"
		recalc()
		assert.are.equals(0, build.calcsTab.mainOutput.EnduranceCharges)
		build.configTab.input.ancestralSpiritTurtleAura = true
		recalc()
		assert.are.equals(build.calcsTab.mainOutput.EnduranceChargesMax, build.calcsTab.mainOutput.EnduranceCharges)
		assert.is_true(build.calcsTab.mainOutput.EnduranceCharges > 0)
	end)

	it("caps Hollow Form's consumed Power Charges at the maximum, as it cannot gain them while channelling", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		allocGranting("Monk", "Martial Artist", "Grants Skill: Hollow Form")
		assert.is_not_nil(activeSkill("Hollow Form"))
		local env = build.calcsTab.mainEnv
		local max = env.player.output.PowerChargesMax
		build.configTab.input.hollowFormPowerChargesConsumed = max + 5
		recalc()
		local capped = { }
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.skillTypes[SkillType.SupportedByHollowForm] then
				capped = skill.skillModList:Sum("BASE", nil, "QuantityMultiplier")
			end
		end
		build.configTab.input.hollowFormPowerChargesConsumed = max
		recalc()
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.skillTypes[SkillType.SupportedByHollowForm] then
				assert.are.equals(skill.skillModList:Sum("BASE", nil, "QuantityMultiplier"), capped)
			end
		end
	end)
end)
