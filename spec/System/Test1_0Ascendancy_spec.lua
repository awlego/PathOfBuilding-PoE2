-- 1.0 patch notes ascendancy changes in the predicted 1.0 tree (spec_1_0.ASCENDANCY_PATCHES, applied by
-- build_1_0_tree.py's patch_ascendancy) and the skills and calculations behind them
describe("Test1_0Ascendancy", function()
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

	local function linked(tree, a, b)
		for _, otherId in ipairs(a.linkedId) do
			if tree.nodes[otherId] == b then
				return true
			end
		end
		return false
	end

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function activeSkill(name)
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.name == name then
				return skill
			end
		end
	end

	-- allocate a node and every node on the way from the ascendancy start
	local function allocPath(spec, ascendancy, name)
		local node = findNode(spec.tree, ascendancy, name)
		assert.is_not_nil(node, name)
		spec:AllocNode(spec.nodes[node.id])
		recalc()
		return node
	end

	it("removes Gore Spike and Inner Turmoil and adds the new notables, leaving 0.5 alone", function()
		local tree = main:LoadTree("1_0")
		assert.is_nil(findNode(tree, "Blood Mage", "Gore Spike"))
		assert.is_nil(findNode(tree, "Acolyte of Chayula", "Inner Turmoil"))
		assert.are.equals("Dominion of Blood", tree.nodes[213].dn)
		assert.are.equals("Order of the Keepers", tree.nodes[214].dn)
		assert.are.equals("Shared Teachings", tree.nodes[215].dn)
		local old = main:LoadTree("0_5")
		assert.is_not_nil(findNode(old, "Blood Mage", "Gore Spike"))
		assert.is_not_nil(findNode(old, "Acolyte of Chayula", "Inner Turmoil"))
		assert.are.equals("Inevitable Critical Hits", old.nodes[55135].sd[1])
		assert.are.equals(1, #old.nodes[55135].sd)
	end)

	it("puts Sanguine Tides behind Vitality Siphon and Unravelling behind Waking Dream, with 4 options", function()
		local tree = main:LoadTree("1_0")
		local tides = findNode(tree, "Blood Mage", "Sanguine Tides")
		local flasks = findNode(tree, "Blood Mage", "Life Flasks")
		assert.are.equals("Grants Skill: Blood Reservoir", tides.sd[1])
		assert.is_true(linked(tree, findNode(tree, "Blood Mage", "Vitality Siphon"), flasks))
		assert.is_true(linked(tree, flasks, tides))
		assert.is_false(linked(tree, findNode(tree, "Blood Mage", "Sanguimancy"), flasks))

		local unravelling = tree.nodes[3781]
		assert.is_true(unravelling.isMultipleChoice)
		assert.is_true(linked(tree, findNode(tree, "Acolyte of Chayula", "Waking Dream"), unravelling))
		assert.is_false(linked(tree, findNode(tree, "Acolyte of Chayula", "Chaos Damage"), unravelling))
		local options = 0
		for _, otherId in ipairs(unravelling.linkedId) do
			if tree.nodes[otherId].isMultipleChoiceOption then
				options = options + 1
			end
		end
		assert.are.equals(4, options)
	end)

	it("keeps the nodes The Unseen Path reveals, with the new First Sting", function()
		local tree = main:LoadTree("1_0")
		local sting = tree.nodes[6088]
		assert.is_not_nil(sting)
		assert.are.equals(5571, sting.unlockConstraint.nodes[1])
		assert.are.equals("50% chance to Poison on Hit against Enemies that are not Poisoned", sting.sd[1])
		assert.are.equals("30% increased Magnitude of Poison you inflict on targets that are not Poisoned", sting.sd[2])
	end)

	it("parses every changed ascendancy line except the mechanics PoB has no model for", function()
		local textOnly = {
			["Banners gain 5 Glory per second"] = true,
			["Hit damage is taken from Mana before Life if your current Mana is higher than your current Life"] = true,
			["Skills can store up to double their maximum Glory"] = true,
			["Grants Skill: Ruzhan's Gambit"] = true, -- a command of the Ruzhan minion, not a skill PoB grants
		}
		local tree = main:LoadTree("1_0")
		local checked = 0
		for _, node in pairs(tree.nodes) do
			-- nodes only renamed keep their 0.5 lines; the Shadow's new ascendancies have their own specs (TestInfiltrator,
			-- TestAssassin)
			local shadow = node.ascendancyName == "Infiltrator" or node.ascendancyName == "Assassin"
			if node.ascendancyName and not shadow and node.predictionNote and node.predictionNote:match("1%.0 patch notes") and not node.predictionNote:match("^[^:]+: renamed from") then
				for i, line in ipairs(node.sd) do
					local mods = node.mods[i]
					-- lines that gained parsing after the last ModCache regeneration (Loyal Pack, round-2 asctree)
					if line == "Summon 2 additional Infernal Hounds" then
						modLib.parseModCache[line] = nil
						local list, extra = modLib.parseMod(line)
						mods = { list = list, extra = extra }
					end
					local parsed = mods and not mods.extra and #(mods.list or { }) > 0
					if line:match("^Grants Skill: ") then
						parsed = parsed and mods.list[1].name == "ExtraSkill"
					end
					assert.are.equals(not textOnly[line], parsed and true or false, line)
					checked = checked + 1
				end
			end
		end
		assert.is_true(checked >= 20)
	end)

	it("grants the new ascendancy skills", function()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Witch"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Blood Mage"].ascendClassId)
		allocPath(spec, "Blood Mage", "Dominion of Blood")
		allocPath(spec, "Blood Mage", "Blood Barbs")
		allocPath(spec, "Blood Mage", "Sanguine Tides")
		for _, name in ipairs({ "Dominate", "Exsanguinate", "Blood Reservoir" }) do
			assert.is_not_nil(activeSkill(name), name)
		end

		spec:SelectClass(spec.tree.classNameMap["Monk"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Acolyte of Chayula"].ascendClassId)
		allocPath(spec, "Acolyte of Chayula", "Shared Teachings")
		for _, name in ipairs({ "Keeper of the Flame", "Dreamer's Path" }) do
			assert.is_not_nil(activeSkill(name), name)
		end
	end)

	it("makes Infernal Hounds a commandable non-Companion with a Command skill", function()
		local skill = data.skills.SummonInfernalHoundPlayer
		assert.is_nil(skill.skillTypes[SkillType.Companion])
		assert.is_true(skill.skillTypes[SkillType.CommandableMinion])
		assert.are.equals("CommandInfernalHoundChargePlayer", data.gems["Metadata/Items/Gems/SkillGemAscendancySummonInfernalHound"].additionalGrantedEffectId1)
		assert.is_not_nil(data.skills.CommandInfernalHoundChargePlayer)
	end)

	it("gives Forced Outcome's Inevitable Critical Hits 50% less Critical Damage Bonus per failed roll", function()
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
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")
		local averageHit = build.calcsTab.mainOutput.MainHand.AverageHit
		local critMult = build.calcsTab.mainOutput.CritMultiplier

		build.configTab.input.customMods = [[
			+10% to critical hit chance
			inevitable critical hits
			inevitable critical hits have 50% less critical damage bonus for each time you failed to critically hit
		]]
		build.configTab:BuildModList()
		runCallback("OnFrame")
		build.calcsTab:BuildOutput()
		runCallback("OnFrame")

		-- 100% of the bonus on the first roll, 50% after one failure, none after two
		local critChance = 0.1
		local multiplier = critChance + 0.5 * (1 - critChance) * critChance
		multiplier = math.floor(multiplier * 100 + 0.5) / 100
		assert.are.equals(averageHit * (1 + (critMult - 1) * multiplier), build.calcsTab.mainOutput.MainHand.AverageHit)
	end)

	it("caps Sorcery Ward's barrier at 5000", function()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Mercenary"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Witchhunter"].ascendClassId)
		allocPath(spec, "Witchhunter", "Obsessive Rituals")
		build.configTab.input.customMods = "+1000 to Armour"
		recalc()
		local low = build.calcsTab.mainOutput.sharedElementalAegis
		assert.is_true(low > 0 and low < 5000)
		build.configTab.input.customMods = "+100000 to Armour"
		recalc()
		assert.are.equals(5000, build.calcsTab.mainOutput.sharedElementalAegis)
	end)

	it("gives Skills used by Totems Harmony Within's Cost Efficiency", function()
		local mods = modLib.parseMod("Skills used by Totems have 50% increased Cost Efficiency")
		assert.are.equals("CostEfficiency", mods[1].name)
		assert.are.equals(KeywordFlag.Totem, mods[1].keywordFlags)
	end)
end)
