-- Infernalist rework in the predicted 1.0 tree (spec_1_0.INFERNALIST, applied by build_1_0_tree.py's rework_ascendancy)
describe("TestInfernalist", function()
	before_each(function()
		newBuild()
	end)

	local function selectInfernalist()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Witch"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Infernalist"].ascendClassId)
		return spec
	end

	local function infernalistNode(tree, name)
		for _, node in pairs(tree.nodes) do
			if node.dn == name and node.ascendancyName == "Infernalist" then
				return node
			end
		end
	end

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function alloc(spec, name)
		local node = infernalistNode(spec, name)
		assert.is_not_nil(node, name)
		spec:AllocNode(node)
		recalc()
		return node
	end

	local function activeSkill(name)
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.name == name then
				return skill
			end
		end
	end

	it("removes Grinning Immolation, Seething Body and Bringer of Flame, keeping the other 0.5 node ids", function()
		local tree = main:LoadTree("1_0")
		for _, name in ipairs({ "Grinning Immolation", "Seething Body", "Bringer of Flame" }) do
			assert.is_nil(infernalistNode(tree, name), name)
		end
		for _, name in ipairs({ "Infernal Covenant", "Vassal of K'Tash", "Loyal Pack", "Loyal Hellhound", "Pyromantic Pact" }) do
			assert.is_not_nil(infernalistNode(tree, name), name)
		end
		-- same passive, same id
		assert.are.equals("Pyromantic Pact", tree.nodes[13174].dn)
		assert.are.equals("Altered Flesh", tree.nodes[18348].dn)
		assert.are.equals("Loyal Hellhound", tree.nodes[17754].dn)
		-- 1.0 patch notes: Loyal Pack is a new node behind Loyal Hellhound; Altered Flesh takes Physical as Fire
		assert.are.equals("Loyal Pack", tree.nodes[212].dn)
		assert.are.equals("15% of Physical Damage taken as Fire Damage", tree.nodes[18348].sd[1])
		-- the 0.5 tree is untouched
		local old = main:LoadTree("0_5")
		assert.is_not_nil(infernalistNode(old, "Grinning Immolation"))
		assert.are.equals("Reserves 25% of Life", infernalistNode(old, "Beidat's Hand").sd[1])
	end)

	it("has 22 nodes plus 3 Covenant options, all reachable from the start", function()
		local tree = main:LoadTree("1_0")
		local start = tree.nodes[tree.ascendNameMap["Infernalist"].ascendClass.startNodeId]
		local count, options = 0, 0
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Infernalist" and node ~= start then
				if node.isMultipleChoiceOption then
					options = options + 1
				else
					count = count + 1
				end
			end
		end
		assert.are.equals(22, count)
		assert.are.equals(3, options)
		local seen, todo = { [start.id] = true }, { start }
		while #todo > 0 do
			local node = table.remove(todo)
			for _, otherId in ipairs(node.linkedId) do
				local other = tree.nodes[otherId]
				if other.ascendancyName == "Infernalist" and not seen[other.id] then
					seen[other.id] = true
					table.insert(todo, other)
				end
			end
		end
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Infernalist" then
				assert.is_true(seen[node.id] == true, node.dn)
			end
		end
		-- the revealed paths
		local function linked(a, b)
			for _, otherId in ipairs(infernalistNode(tree, a).linkedId) do
				if tree.nodes[otherId] == infernalistNode(tree, b) then
					return true
				end
			end
		end
		assert.is_true(linked("Critical Chance", "Infernal Covenant"))
		assert.is_true(linked("Minion Life", "Pyromantic Pact"))
		assert.is_true(linked("Infernal Covenant", "Covenant of K'Tash"))
		assert.is_true(linked("Flammability Magnitude", "Loyal Hellhound"))
	end)

	it("parses every line except the mechanics PoB has no model for", function()
		local textOnly = {
			["Summon 2 additional Infernal Hounds"] = true,
		}
		-- second line of a two-line stat, parsed with the first
		local continuation = { ["contributes to Flammability and Ignite Magnitudes"] = true }
		for _, node in pairs(main:LoadTree("1_0").nodes) do
			if node.ascendancyName == "Infernalist" then
				for i, line in ipairs(node.sd) do
					if continuation[line] then
						goto nextLine
					end
					local mods = node.mods[i]
					local parsed = mods and not mods.extra and #mods.list > 0
					if line:match("^Grants Skill: ") then
						parsed = parsed and mods.list[1].name == "ExtraSkill"
					end
					assert.are.equals(not textOnly[line], parsed and true or false, line)
					::nextLine::
				end
			end
		end
	end)

	it("makes the Beidat notables reserve 33% of Life", function()
		local spec = selectInfernalist()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		recalc()
		local life = build.calcsTab.mainOutput.Life
		alloc(spec, "Life")
		alloc(spec, "Altered Flesh")
		alloc(spec, "Beidat's Hand")
		local output = build.calcsTab.mainOutput
		assert.are.near(math.ceil(output.Life * 0.33), output.LifeReserved, 1)
	end)

	it("grants Summon Demon Magus, Pyromantic Pact and one Covenant at a time", function()
		local spec = selectInfernalist()
		alloc(spec, "Vassal of K'Tash")
		assert.is_not_nil(activeSkill("Summon Demon Magus"))
		alloc(spec, "Pyromantic Pact")
		assert.is_not_nil(activeSkill("Pyromantic Pact"))
		alloc(spec, "Infernal Covenant")
		alloc(spec, "Covenant of Beidat")
		assert.is_not_nil(activeSkill("Covenant of Beidat"))
		alloc(spec, "Covenant of Ghorr")
		assert.is_not_nil(activeSkill("Covenant of Ghorr"))
		assert.is_nil(activeSkill("Covenant of Beidat"))
	end)

	it("gives spells Pyromantic Pact's extra fire per 100 Mana and its Mana cost, doubled on High Mana", function()
		local spec = selectInfernalist()
		build.characterLevel = 52
		build.characterLevelAutoMode = false
		build.skillsTab:PasteSocketGroup("Fireball 13/0  1")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		recalc()
		local fireball = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Fireball", fireball.activeEffect.grantedEffect.name)
		local env = build.calcsTab.mainEnv
		local baseGain = env.player.mainSkill.skillModList:Sum("BASE", fireball.skillCfg, "DamageGainAsFire")
		local function extraCost(skill)
			return skill.skillModList:Sum("BASE", skill.skillCfg, "ManaCostNoMult")
		end
		local baseCost = extraCost(fireball)
		alloc(spec, "Minion Life")
		alloc(spec, "Pyromantic Pact")
		env = build.calcsTab.mainEnv
		local skill = env.player.mainSkill
		local mana = env.player.output.ManaUnreserved
		-- the node's own 5%, plus the level 13 skill's 4% per 100 current Mana
		local gain = skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsFire") - baseGain
		assert.are.near(5 + 4 * math.floor(mana / 100), gain, 0.01)
		-- PercentStat rounds each mod up, as for Archmage
		assert.are.equals(math.ceil(env.player.output.Mana * 0.068), extraCost(skill) - baseCost)

		build.configTab.input.conditionHighMana = true
		recalc()
		env = build.calcsTab.mainEnv
		skill = env.player.mainSkill
		gain = skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsFire") - baseGain
		assert.are.near(5 + 8 * math.floor(mana / 100), gain, 0.01)
		assert.are.equals(2 * math.ceil(env.player.output.Mana * 0.068), extraCost(skill) - baseCost)
	end)

	it("applies the Covenant Buff only within the Covenant", function()
		local spec = selectInfernalist()
		alloc(spec, "Critical Chance")
		alloc(spec, "Infernal Covenant")
		alloc(spec, "Covenant of Beidat")
		local modDB = build.calcsTab.mainEnv.player.modDB
		local spellCfg = { flags = ModFlag.Spell }
		assert.are.equals(1, modDB:More(spellCfg, "Damage"))
		build.configTab.input.conditionInCovenant = true
		recalc()
		modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.near(1.11, modDB:More(spellCfg, "Damage"), 0.0001)
		assert.are.equals(1, modDB:More({ flags = ModFlag.Attack }, "Damage"))

		alloc(spec, "Covenant of K'Tash")
		local found
		for _, value in ipairs(build.calcsTab.mainEnv.player.modDB:List(nil, "MinionModifier")) do
			if value.mod.name == "Damage" and value.mod.type == "MORE" and value.mod.value == 11 then
				found = true
			end
		end
		assert.is_true(found)
	end)
end)
