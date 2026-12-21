-- Pyromantic Pact (Infernalist, 1.0): extra Fire damage per 100 current Mana and an added Mana cost, doubled on High Mana
describe("TestPyromanticPact", function()
	local pact
	before_each(function()
		newBuild()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Witch"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Infernalist"].ascendClassId)
		for _, node in pairs(spec.tree.nodes) do
			if node.ascendancyName == "Infernalist" and node.dn == "Pyromantic Pact" then
				pact = node.id
			end
		end
		build.skillsTab:PasteSocketGroup("Spark 20/0  1\n")
		build.configTab.input.customMods = "+3000 to maximum Mana"
	end)

	local function recalc(manaPercent)
		build.configTab.input.multiplierCurrentManaPercentage = manaPercent
		build.configTab:BuildModList()
		for i, group in ipairs(build.skillsTab.socketGroupList) do
			if group.gemList[1] and group.gemList[1].nameSpec == build.mainSpecName then
				build.mainSocketGroup = i
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local skill = build.calcsTab.mainEnv.player.mainSkill
		local pactSkill
		for _, activeSkill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "PyromanticPactPlayer" then
				pactSkill = activeSkill
			end
		end
		return build.calcsTab.mainOutput, skill.skillModList:Sum("BASE", skill.skillCfg, "ManaCostBase"), skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsFire"), pactSkill
	end

	-- percent of maximum Mana the Pact adds at the level it was granted
	local function costPercent(pactSkill)
		return pactSkill.activeEffect.grantedEffect.statSets[1].levels[pactSkill.activeEffect.level][1] / 100
	end

	it("doubles its cost and damage from 65% of maximum Mana", function()
		build.mainSpecName = "Spark"
		local _, cost, gain = recalc(100)
		assert.are.equals(0, cost)
		local _, _, baseGain = recalc(100)
		build.spec:AllocNode(build.spec.nodes[pact])

		local pactSkill
		local output
		output, cost, gain, pactSkill = recalc(100)
		local perCast = math.ceil(costPercent(pactSkill) * output.Mana / 100 - 1e-6)
		-- the passive itself also gains 5% of Damage as extra Fire Damage
		assert.are.equals(2 * perCast, cost)
		assert.are.equals(baseGain + 5 + 2 * 4 * math.floor(output.Mana / 100), gain)

		output, cost, gain = recalc(65)
		assert.are.equals(2 * perCast, cost)
		assert.are.equals(baseGain + 5 + 2 * 4 * math.floor(output.Mana * 0.65 / 100), gain)

		output, cost, gain = recalc(64)
		assert.are.equals(perCast, cost)
		assert.are.equals(baseGain + 5 + 4 * math.floor(output.Mana * 0.64 / 100), gain)
	end)

	it("does not affect Channelling Spells", function()
		build.skillsTab:PasteSocketGroup("Incinerate 20/0  1\n")
		build.mainSpecName = "Incinerate"
		build.spec:AllocNode(build.spec.nodes[pact])
		local _, cost, gain = recalc(100)
		assert.are.equals("Incinerate", build.calcsTab.mainEnv.player.mainSkill.activeEffect.grantedEffect.name)
		assert.are.equals(0, cost)
		assert.are.equals(5, gain)
	end)
end)
