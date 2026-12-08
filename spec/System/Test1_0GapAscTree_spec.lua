-- Official 1.0 patch notes, round-2 gaps in ascendancy skills, the predicted tree and item mods (package asctree)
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
		local permyriad = set.levels[level][2]
		assert.are.equals(20, set.levels[1][2])
		assert.are.equals(30, set.levels[20][2])
		local enemyLevel = build.calcsTab.mainEnv.enemyLevel
		local life = data.monsterLifeTable[enemyLevel] * (data.mapLevelLifeMult[enemyLevel] or 1)
		local base = life * 0.5 * permyriad / 10000 * 3 / math.max(interval, 1)
		assert.are.equals(3, build.calcsTab.mainOutput.BloodBoilsOnEnemy)
		-- the base before any damage modifiers; the enemy takes 100% more damage from 50% Corrupted Blood
		assert.is_true(math.abs(skill.skillData.PhysicalDot - base) < 0.01)
		assert.is_true(build.calcsTab.mainOutput.TotalDot > 0)
	end)

	it("scales Kelari's Malediction's Corpse consumption with Cooldown Recovery Rate", function()
		allocGranting("Sorceress", "Disciple of Varashta", "Grants Skill: Kelari's Malediction")
		selectMainSkill("Kelari's Malediction")
		local base = build.calcsTab.mainOutput.Cooldown
		assert.is_true(base and base > 0)
		build.configTab.input.customMods = "100% increased Cooldown Recovery Rate"
		recalc()
		assert.is_true(math.abs(build.calcsTab.mainOutput.Cooldown - base / 2) < 0.05)
		build.configTab.input.customMods = "100% increased Skill Effect Duration"
		recalc()
		assert.is_true(math.abs(build.calcsTab.mainOutput.Cooldown - base) < 0.05)
	end)

	it("gives Loyal Pack 2 additional Infernal Hounds and the Hound its Instability explosion", function()
		allocGranting("Witch", "Infernalist", "Grants Skill: Summon Infernal Hound")
		selectMainSkill("Summon Infernal Hound")
		assert.are.equals(1, build.calcsTab.mainOutput.ActiveInfernalHoundLimit)
		setMods("Summon 2 additional Infernal Hounds")
		assert.are.equals(3, build.calcsTab.mainOutput.ActiveInfernalHoundLimit)

		assert.are.equals("Command: Instability", data.skills.CommandInfernalHoundChargePlayer.name)
		local instability = data.skills.InfernalHoundInstabilityMinion
		assert.are.same({ 1632, 2447 }, { instability.statSets[1].levels[1][1], instability.statSets[1].levels[1][2] })
		local found = false
		for _, id in ipairs(data.minions.SummonedHellhound.skillList) do
			found = found or id == "InfernalHoundInstabilityMinion"
		end
		assert.is_true(found)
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
	it("scales slows on you by Legacy of Wanderlust's Slowing Potency", function()
		setMods("20% reduced Action Speed")
		assert.is_true(math.abs(build.calcsTab.mainOutput.ActionSpeedMod - 0.8) < 0.0001)
		setMods("20% reduced Action Speed\n66% reduced Slowing Potency of Debuffs on You\n10% increased Action Speed")
		-- only the slowing part is reduced: 1 + 0.10 - 0.20 * 0.34
		assert.is_true(math.abs(build.calcsTab.mainOutput.ActionSpeedMod - (1 + 0.10 - 0.20 * 0.34)) < 0.0001)
		local wanderlust = data.itemMods.Runes["Legacy of Wanderlust"].boots
		assert.are.equals("66% reduced Slowing Potency of Debuffs on You", wanderlust[1])
	end)

	it("adds the new belt and weapon mods, the rune restrictions and the fractured Liquid Contempt", function()
		local belt = data.itemMods.Item.FlaskChargesPerSecondBeltPreview1_0
		assert.are.equals("Flasks gain (0.56-0.62) charges per Second", belt[1])
		assert.are.equals("Prefix", belt.type)
		modLib.parseModCache["Flasks gain 0.6 charges per Second"] = nil
		assert.are.equals("FlaskChargesGenerated", modLib.parseMod("Flasks gain 0.6 charges per Second")[1].name)
		for _, id in ipairs({ "MaximumRageWeaponPreview1_0_15", "ArmourBreakWeaponPreview1_0", "GloryOnKillWeaponPreview1_0" }) do
			assert.are.equals("Suffix", data.itemMods.Item[id].type)
		end
		-- Thrud's Might: no more Speed / Critical modifier magnitude mods
		assert.are.same({ 0, 0 }, data.itemMods.Item.DestructionInfluenceSpeedModifierEffect.weightVal)
		assert.are.same({ 0, 0 }, data.itemMods.Item.DestructionInfluenceCriticalModifierEffect.weightVal)
		assert.are.same({ 1, 0 }, data.itemMods.Item.DestructionInfluencePhysicalModifierEffect.weightVal)
		-- Vision Runes and Legacy of Kingsguard are no longer offered for new sockets
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Crude Bow
			Quality: 0
			Sockets: S S
		]])
		local offered = { }
		for _, rune in ipairs(build.itemsTab:GetValidRunesForItem(build.itemsTab.displayItem)) do
			offered[rune.name] = true
		end
		assert.is_true(offered["Iron Rune"])
		assert.is_nil(offered["Vision Rune"])
		assert.is_true(data.itemMods.Runes["Legacy of Kingsguard"]["body armour"].unobtainable)
		-- Ancient Potent Liquid Contempt's mods are Fractured
		assert.is_true(data.emotions["Metadata/Items/Currency/EndgameDistilledEmotionTimeLost3"].fractured)
		assert.is_nil(data.emotions["Metadata/Items/Currency/EndgameDistilledEmotion3"].fractured)
	end)
end)
