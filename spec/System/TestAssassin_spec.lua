-- Assassin, the Shadow's second ascendancy in the predicted 1.0 tree (spec_1_0.ASSASSIN, built by build_1_0_tree.py), from
-- the official 1.0 patch notes (pathofexile2.com/community/post/683)
describe("TestAssassin", function()
	before_each(function()
		newBuild()
	end)

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	local function selectAssassin()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Shadow"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Assassin"].ascendClassId)
		return spec
	end

	local function assassinNode(spec, name)
		-- 1.0 choice notables are one node with variant options; an option is found by its name or by the skill it grants
		for _, node in pairs(spec.nodes) do
			local treeNode = spec.tree.nodes[node.id]
			if node.ascendancyName == "Assassin" and treeNode and treeNode.isMultipleChoiceVariant then
				for _, option in ipairs(treeNode.options) do
					local match = option.dn == name and option.dn ~= treeNode.dn
					for _, line in ipairs(option.sd) do
						match = match or line == "Grants Skill: " .. name
					end
					if match then
						return node, option.effectId
					end
				end
			end
		end
		for _, node in pairs(spec.nodes) do
			if node.dn == name and node.ascendancyName == "Assassin" then
				return node
			end
		end
	end

	local function alloc(spec, name)
		local node, effectId = assassinNode(spec, name)
		assert.is_not_nil(node, name)
		if effectId then
			assert.is_true(spec:SwitchVariantNode(node.id, effectId), name)
		end
		if not node.alloc then
			spec:AllocNode(node)
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return node
	end

	local function activeSkill(name)
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.name == name then
				return skill
			end
		end
	end

	-- a mace attack as the main skill, whatever socket groups the tree grants; equipped once per test, later calls only
	-- change the custom modifiers
	local function slamWithMods(mods)
		if not next(build.itemsTab.items) then
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
			build.itemsTab:AddDisplayItem()
			build.skillsTab:PasteSocketGroup("Rolling Slam 20/0  1")
		end
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if group.gemList[1] and group.gemList[1].nameSpec == "Rolling Slam" then
				build.mainSocketGroup = index
			end
		end
		build.configTab.input.customMods = mods
		return recalc()
	end

	it("adds the Assassin as the Shadow's second ascendancy", function()
		local tree = main:LoadTree("1_0")
		local shadow = tree.classes[tree.classNameMap["Shadow"]]
		local names = { }
		for _, ascendancy in pairs(shadow.classes) do
			names[ascendancy.id or ascendancy.name] = true
		end
		assert.is_true(names["Infiltrator"])
		assert.is_true(names["Assassin"])
		local assassin = tree.ascendNameMap["Assassin"]
		assert.are.equals("Shadow", assassin.class.name)
		assert.is_not_nil(tree:GetAssetByName(assassin.ascendClass.background.image))
		assert.are_not.equals(tree.ascendNameMap["Infiltrator"].ascendClass.startNodeId, assassin.ascendClass.startNodeId)
	end)

	it("has the 17 nodes from the patch notes plus 2 choice options, all reachable from the start", function()
		local tree = main:LoadTree("1_0")
		local start = tree.nodes[tree.ascendNameMap["Assassin"].ascendClass.startNodeId]
		local count, options = 0, 0
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Assassin" and node ~= start then
				count = count + 1
				if node.isMultipleChoiceVariant then
					options = options + #node.options
				end
			end
		end
		assert.are.equals(17, count)
		assert.are.equals(2, options)
		local seen, todo = { [start.id] = true }, { start }
		while #todo > 0 do
			local node = table.remove(todo)
			for _, otherId in ipairs(node.linkedId) do
				local other = tree.nodes[otherId]
				if other.ascendancyName == "Assassin" and not seen[other.id] then
					seen[other.id] = true
					table.insert(todo, other)
				end
			end
		end
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Assassin" then
				assert.is_true(seen[node.id] == true, node.dn)
			end
		end
	end)

	it("parses every line, with no effect for loot, Stealth upkeep and Reaper's Touch, and none for Darkness", function()
		local noEffect = {
			-- spent one per Hit and gained only from Rare and Unique kills: not an always-on infinite cull
			["Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies"] = true,
			["Unlocks: Soul Contracts"] = true,
			["Unique Bosses drop Prospero's Coins when slain"] = true,
			["Deflected Hits do not break Stealth"] = true,
		}
		local unsupported = {
			["Regenerate 3 Darkness per second"] = true,
			["Skills that consume Darkness count as consuming 8% increased amount of Darkness"] = true,
			["Enemies within 10 metres have 15% reduced Stealth detection range"] = true,
		}
		for _, node in pairs(main:LoadTree("1_0").nodes) do
			if node.ascendancyName == "Assassin" then
				-- a choice notable lists its options by name; their lines are on the options
				for _, source in ipairs(node.isMultipleChoiceVariant and node.options or { node }) do
					for i, line in ipairs(source.sd) do
						local mods = source.mods[i]
						local kind = (not mods or mods.extra) and "unsupported" or (#mods.list == 0 and "noEffect") or "modelled"
						if line:match("^Grants Skill: ") then
							assert.are.equals("ExtraSkill", mods.list[1].name, line)
						end
						assert.are.equals(unsupported[line] and "unsupported" or noEffect[line] and "noEffect" or "modelled", kind, line)
					end
				end
			end
		end
	end)

	it("grants Bloodstalker, Assassin's Mark and Into the Shadows, with one of Veil of Night and Elusive Shade", function()
		local spec = selectAssassin()
		alloc(spec, "First Blood")
		alloc(spec, "Marked for Death")
		assert.is_not_nil(activeSkill("Bloodstalker"))
		assert.is_not_nil(activeSkill("Assassin's Mark"))
		assert.are.equals(0.6, data.skills.BloodstalkerPlayer.castTime)
		assert.are.equals(0.5, data.skills.AssassinsMarkPlayer.castTime)
		alloc(spec, "Into the Shadows")
		alloc(spec, "Veil of Night")
		assert.is_not_nil(activeSkill("Into the Shadows"))
		alloc(spec, "Elusive Shade")
		-- the node keeps one variant at a time
		local choiceNode, replacedEffectId = assassinNode(spec, "Veil of Night")
		assert.are_not.equals(replacedEffectId, spec.hashOverrides[choiceNode.id].variantEffectId)
		assert.is_not_nil(activeSkill("Into the Shadows"))
	end)

	it("makes Assassin's Mark's Critical Weakness 42% stronger", function()
		local before = slamWithMods("").PreEffectiveCritChance
		build.configTab.input.conditionEnemyCriticalWeakness = true
		local output = recalc()
		assert.are.near(before + 10, output.PreEffectiveCritChance, 0.01)
		local spec = selectAssassin()
		alloc(spec, "Marked for Death")
		output = recalc()
		assert.is_true(build.calcsTab.mainEnv.player.modDB:Flag(nil, "ApplyCriticalWeakness"))
		-- the Mark's "increased Critical Weakness Magnitude" grows with its level
		local magnitude = activeSkill("Assassin's Mark").skillModList:Max(nil, "CriticalWeaknessMagnitude")
		assert.is_true(magnitude >= 25)
		assert.are.near(before + 10 * (1 + magnitude / 100), output.PreEffectiveCritChance, 0.01)
		build.configTab.input.enemyCriticalWeaknessStacks = 5
		output = recalc()
		assert.are.near(before + 5 * (1 + magnitude / 100), output.PreEffectiveCritChance, 0.01)
	end)

	describe("Lethal Venom", function()
		local poisonOnHit = "100% chance to Poison on Hit\n"
		local single = "Cannot inflict non-Necrotic Poison on targets already inflicted with non-Necrotic Poison\n"
		local reinflict = "Non-Necrotic Poison you inflict has 20% chance to be re-inflicted as Necrotic Poison after expiring, with an unscalable duration of 20 seconds\n"

		it("keeps one non-Necrotic Poison on the target, there s / (1 + s) of the time", function()
			local inflicted = slamWithMods(poisonOnHit).PoisonStackPotential
			assert.is_true(inflicted > 0)
			local output = slamWithMods(poisonOnHit .. single)
			assert.are.near(inflicted / (1 + inflicted), output.PoisonStackPotential, 1e-6)
			assert.are.equals(50, output.PoisonRollAverage)
			assert.are.equals(1, output.PoisonStacksMax)
		end)

		it("adds the Necrotic Poisons that expiring Poisons leave behind", function()
			local output = slamWithMods(poisonOnHit .. single)
			local poisoned, dps = output.PoisonStackPotential, output.PoisonDPS
			output = slamWithMods(poisonOnHit .. single .. reinflict)
			local necrotic = poisoned / output.PoisonDuration * 0.2 * 20
			assert.are.near(necrotic, output.NecroticPoisonStacks, 1e-6)
			assert.are.near(dps * (poisoned + necrotic) / poisoned, output.PoisonDPS, dps * 1e-6)
		end)

		it("does nothing when every Poison is already Necrotic", function()
			local necrotic = "Poisons you inflict are Necrotic\n"
			local output = slamWithMods(poisonOnHit .. necrotic)
			local stacks, dps = output.PoisonStackPotential, output.PoisonDPS
			output = slamWithMods(poisonOnHit .. necrotic .. single .. reinflict)
			assert.are.near(stacks, output.PoisonStackPotential, 1e-9)
			assert.are.near(dps, output.PoisonDPS, dps * 1e-9)
			assert.is_nil(output.NecroticPoisonStacks)
		end)
	end)

	it("gives Reaper's Touch more Damage against Unique enemies only, and no cull", function()
		slamWithMods("")
		local spec = selectAssassin()
		alloc(spec, "Reaper's Touch")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		-- the default enemy is a Pinnacle boss
		assert.are.equals(1.15, mainSkill.skillModList:More(mainSkill.skillCfg, "Damage"))
		build.configTab.input.enemyIsBoss = "None"
		recalc()
		mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(1, mainSkill.skillModList:More(mainSkill.skillCfg, "Damage"))
		assert.are.equals(0, build.calcsTab.mainOutput.CullPercent)
		assert.is_true(build.calcsTab.mainOutput.CombinedDPS < math.huge)
	end)

	it("applies the Killstreak milestones reached", function()
		slamWithMods("")
		local spec = selectAssassin()
		alloc(spec, "Soul Collector")
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(1, modDB:More(nil, "Evasion"))
		build.configTab.input.multiplierKillstreak = 250
		recalc()
		modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.near(1.15, modDB:More(nil, "Evasion"), 1e-9)
		assert.are.near(1.15, modDB:More(nil, "EnergyShield"), 1e-9)
		assert.are.equals(8, modDB:Sum("INC", nil, "Speed"))
		assert.are.equals(0, modDB:Sum("INC", nil, "CritChance"))
		build.configTab.input.multiplierKillstreak = 600
		build.configTab.input.multiplierKillstreakSecondsWithoutCrit = 10
		recalc()
		-- 5% per second, up to 40%
		assert.are.equals(40, build.calcsTab.mainEnv.player.modDB:Sum("INC", nil, "CritChance"))
		-- 1000: Culling Strike against Unique enemies with 100% increased threshold (the default enemy is a Pinnacle boss)
		assert.are.equals(0, build.calcsTab.mainOutput.CullPercent)
		build.configTab.input.multiplierKillstreak = 1000
		recalc()
		assert.are.equals(data.gameConstants["CullingStrikeUniqueThreshold"] * 2, build.calcsTab.mainOutput.CullPercent)
	end)

	it("makes Elusive Shade deflect every Hit while in Stealth", function()
		local spec = selectAssassin()
		alloc(spec, "Into the Shadows")
		alloc(spec, "Elusive Shade")
		local output = recalc()
		assert.is_true(output.DeflectChance < 100)
		build.configTab.input.conditionInStealth = true
		output = recalc()
		assert.are.equals(100, output.DeflectChance)
	end)

	it("makes each Shadowcloak from Dark Fortune take 1 off a Hit's Physical Damage", function()
		local spec = selectAssassin()
		alloc(spec, "Dark Fortune")
		build.configTab.input.multiplierShadowcloak = 5
		local output = recalc()
		assert.are.equals(-5, output.PhysicaltakenFlat)
	end)
end)
