-- Infiltrator, the Shadow's ascendancy in the 1.0 tree
describe("TestInfiltrator", function()
	before_each(function()
		newBuild()
	end)

	local function selectInfiltrator()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Shadow"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Infiltrator"].ascendClassId)
		return spec
	end

	local function infiltratorNode(spec, name)
		-- 1.0 choice notables are one node with variant options; an option is found by its name or by the skill it grants
		for _, node in pairs(spec.nodes) do
			local treeNode = spec.tree.nodes[node.id]
			if node.ascendancyName == "Infiltrator" and treeNode and treeNode.isMultipleChoiceVariant then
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
			if node.dn == name and node.ascendancyName == "Infiltrator" then
				return node
			end
		end
	end

	local function alloc(spec, name)
		local node, effectId = infiltratorNode(spec, name)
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

	-- Maligaro's Extraction needs a martial weapon and Traps need a Trap, so the Trap goes in the second weapon set
	local function equipDaggerAndTrap()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nGlass Shank\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nSpike Trap\nQuality: 0")
		local trap = build.itemsTab.displayItem
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 1 Swap"]:SetSelItemId(trap.id)
	end

	local function hasActiveSkill(name)
		for _, activeSkill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.name == name then
				return true
			end
		end
		return false
	end

	it("adds the Shadow on the Monk's start, with the Infiltrator", function()
		local tree = main:LoadTree("1_0")
		local shadow = tree.classes[tree.classNameMap["Shadow"]]
		local monk = tree.classes[tree.classNameMap["Monk"]]
		assert.is_not_nil(shadow)
		assert.are.equals(monk.startNodeId, shadow.startNodeId)
		local infiltrator = tree.ascendNameMap["Infiltrator"]
		assert.are.equals("Shadow", infiltrator.class.name)
		assert.is_not_nil(tree:GetAssetByName(infiltrator.ascendClass.background.image))
		-- 0.5 has no Shadow class
		assert.is_nil(main:LoadTree("0_5").classNameMap["Shadow"])
	end)

	it("has the 18 nodes from the still plus 7 choice options, all reachable from the start", function()
		local tree = main:LoadTree("1_0")
		local start = tree.nodes[tree.ascendNameMap["Infiltrator"].ascendClass.startNodeId]
		local count, options = 0, 0
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Infiltrator" and node ~= start then
				count = count + 1
				if node.isMultipleChoiceVariant then
					options = options + #node.options
				end
			end
		end
		assert.are.equals(18, count)
		assert.are.equals(7, options)
		local seen, todo = { [start.id] = true }, { start }
		while #todo > 0 do
			local node = table.remove(todo)
			for _, otherId in ipairs(node.linkedId) do
				local other = tree.nodes[otherId]
				if other.ascendancyName == "Infiltrator" and not seen[other.id] then
					seen[other.id] = true
					table.insert(todo, other)
				end
			end
		end
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Infiltrator" then
				assert.is_true(seen[node.id] == true, node.dn)
			end
		end
	end)

	it("parses every line except the mechanics PoB has no model for", function()
		local textOnly = {
			["Trigger Dart Traps when one of your Hazards detonate"] = true,
		}
		-- what a Detonator detonates is the "Detonated by a Detonator?" config
		local noEffect = {
			-- Shades are only modelled as Echoes of your Ambushes
			["20% of Damage from Hits is taken from your nearest Shade's Life before you"] = true,
			["Shades have 20% increased maximum Life"] = true,
			["Non-Persistent Area Fire Skills are Detonators"] = true,
			-- the flavour line that heads each Target option
			["You infiltrated the forges of Kalguur, and returned with the secrets of Runeforging:"] = true,
			["You discovered Maligaro's Workshop and stole the Black Venom, granting:"] = true,
			["You secretly entered the Lord's Labyrinth, taking its defences for your own:"] = true,
		}
		for _, node in pairs(main:LoadTree("1_0").nodes) do
			if node.ascendancyName == "Infiltrator" then
				-- a choice notable lists its options by name; their lines are on the options
				for _, source in ipairs(node.isMultipleChoiceVariant and node.options or { node }) do
					for i, line in ipairs(source.sd) do
						local mods = source.mods[i]
						local kind = (not mods or mods.extra) and "textOnly" or (#mods.list == 0 and "noEffect") or "modelled"
						if line:match("^Grants Skill: ") or line:match("^Grants Item: ") then
							assert.are.equals("ExtraSkill", mods.list[1].name, line)
						end
						assert.are.equals(textOnly[line] and "textOnly" or noEffect[line] and "noEffect" or "modelled", kind, line)
					end
				end
			end
		end
	end)

	it("gives Leave No Trace's more Damage to skills detonated by a Detonator", function()
		local spec = selectInfiltrator()
		alloc(spec, "Leave No Trace")
		assert.are.equals(1, build.calcsTab.mainEnv.player.modDB:More(nil, "Damage"))
		build.configTab.input.conditionDetonatedByDetonator = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals(1.2, build.calcsTab.mainEnv.player.modDB:More(nil, "Damage"))
	end)

	it("grants Maligaro's Extraction through Maligaro's Perfection", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local spec = selectInfiltrator()
		alloc(spec, "The Grand Heist")
		alloc(spec, "Maligaro's Perfection")
		assert.is_true(hasActiveSkill("Maligaro's Extraction"))
		-- like the other tree-granted skills it follows character level (the client data gives it normal level requirements)
		alloc(spec, "Perfect Crime")
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			local name = skill.activeEffect.grantedEffect.name
			if name == "Maligaro's Extraction" or name == "Scapegoat" then
				assert.is_true(skill.activeEffect.level > 1)
			end
		end
	end)

	it("calculates the Cluster Trap + Maligaro's Extraction Impale rotation", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local spec = selectInfiltrator()
		alloc(spec, "The Grand Heist")
		alloc(spec, "Maligaro's Perfection")
		equipDaggerAndTrap()
		build.skillsTab:PasteSocketGroup("Cluster Trap 20/0  1")
		runCallback("OnFrame")
		local trapGroup, maligaroIndex
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel == "Maligaro's Extraction" then
				maligaroIndex = index
			elseif group.displayLabel == "Cluster Trap" then
				trapGroup = group
			end
		end
		assert.is_not_nil(maligaroIndex)
		assert.is_not_nil(trapGroup)
		build.mainSocketGroup = maligaroIndex
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		assert.is_true(output.ImpaleRotationImpaleDPS > 0)
		assert.is_true(output.ImpaleRotationSourceDPS > 0)
		assert.is_true(output.ImpaleRotationChannelPercent > 0 and output.ImpaleRotationChannelPercent < 100)
		assert.are.near(output.ImpaleRotationSourceDPS + output.ImpaleRotationImpaleDPS + output.ImpaleRotationChannelDPS, output.ImpaleRotationDPS, 0.001)
		local allBombs = output.ImpaleRotationImpaleDPS

		-- Cluster Trap is counted part by part: its explosion Impales 3 times and each of its 15 bombs once, with their own
		-- damage. With no bombs reaching the target only the explosion's 3 Impales are left
		build.configTab.input.impaleRotationSecondaryHitPercent = 0
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local noBombs = build.calcsTab.mainOutput
		assert.is_true(noBombs.ImpaleRotationImpaleDPS > 0)
		assert.is_true(noBombs.ImpaleRotationImpaleDPS < allBombs)
		assert.is_true(noBombs.ImpaleRotationSourceDPS < output.ImpaleRotationSourceDPS)
		build.configTab.input.impaleRotationSecondaryHitPercent = nil
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		output = build.calcsTab.mainOutput

		-- Electrocution Trap Electrifies the Impales it reaches: Lightning instead of Physical, and a 40% explosion, when Extracted
		assert.are.equals(0, output.ImpaleRotationElectrifiedDPS)
		build.skillsTab:PasteSocketGroup("Electrocution Trap 20/0  1")
		build.buildFlag = true
		runCallback("OnFrame")
		local electrified = build.calcsTab.mainOutput
		assert.is_true(electrified.ImpaleRotationElectrifiedDPS ~= 0)
		assert.is_true(electrified.ImpaleRotationElectrifiedPercent > 0 and electrified.ImpaleRotationElectrifiedPercent <= 100)
		assert.is_true(electrified.ImpaleRotationChannelPercent < output.ImpaleRotationChannelPercent)
		build.skillsTab.socketGroupList[#build.skillsTab.socketGroupList].enabled = false

		-- a disabled group is left out of the rotation
		trapGroup.enabled = false
		build.buildFlag = true
		runCallback("OnFrame")
		-- (the Spike Trap's own Shrapnel Trap stays in it)
		assert.is_true((build.calcsTab.mainOutput.ImpaleRotationSourceDPS or 0) < output.ImpaleRotationSourceDPS)
	end)

	-- Cluster Trap -> Freezing Trap: Freezing Trap cannot Impale, so its Hits Extract Cluster Trap's Impales (the primary
	-- explosion 2, each small explosion 1, one more each with Excision), and each Impale Extracted triggers Ice Fragments
	it("calculates the Cluster Trap + Freezing Trap Impale rotation", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		selectInfiltrator()
		equipDaggerAndTrap()
		build.skillsTab:PasteSocketGroup("Cluster Trap 20/0  1")
		build.skillsTab:PasteSocketGroup("Freezing Trap 20/0  1")
		runCallback("OnFrame")
		local freezingIndex, freezingGroup
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel == "Freezing Trap" then
				freezingIndex, freezingGroup = index, group
			end
		end
		assert.is_not_nil(freezingIndex)
		build.mainSocketGroup = freezingIndex
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		assert.is_true(output.ImpaleRotationImpaleDPS > 0)
		assert.is_true(output.ImpaleRotationSourceDPS > 0)
		assert.is_true(output.ImpaleRotationFragmentsDPS > 0)
		assert.are.near(output.ImpaleRotationSourceDPS + output.ImpaleRotationImpaleDPS + output.ImpaleRotationChannelDPS, output.ImpaleRotationDPS, 0.001)
		-- one Ice Fragments for each Impale Extracted
		assert.is_true(output.ImpaleRotationFragmentsPerUse > 0)
		assert.is_true(output.ImpaleRotationFragmentsDPS < output.ImpaleRotationChannelDPS)

		-- with no small explosions or Ice Fragments reaching the target, only the primary explosion Extracts: 2 Impales a throw
		build.configTab.input.impaleRotationSecondaryHitPercent = 0
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local primaryOnly = build.calcsTab.mainOutput
		-- (2 x its chance to Hit)
		local extracted = primaryOnly.ImpaleRotationFragmentsPerUse
		assert.is_true(extracted > 0 and extracted <= 2.001)
		assert.are.equals(0, primaryOnly.ImpaleRotationFragmentsDPS)

		-- Excision: every Hit Extracts one more
		build.skillsTab:PasteSocketGroup("Freezing Trap 20/0  1\nExcision 1/0  1")
		freezingGroup.enabled = false
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(extracted * 1.5, build.calcsTab.mainOutput.ImpaleRotationFragmentsPerUse, 0.001)

		-- Cluster Trap on its own has no rotation: its Hits can Impale, so they never Extract
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel == "Cluster Trap" then
				build.mainSocketGroup = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		assert.is_nil(build.calcsTab.mainOutput.ImpaleRotationDPS)
	end)

	-- Any skill that Hits and cannot Impale Extracts: it is used in the time Cluster Trap leaves, 1 Impale per Hit
	it("calculates an Impale rotation with any skill that cannot Impale", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		selectInfiltrator()
		equipDaggerAndTrap()
		build.skillsTab:PasteSocketGroup("Cluster Trap 20/0  1")
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		assert.is_true(output.ImpaleRotationImpaleDPS > 0)
		assert.is_true(output.ImpaleRotationChannelPercent > 0 and output.ImpaleRotationChannelPercent < 100)
		assert.are.near(output.TotalDPS * output.ImpaleRotationChannelPercent / 100, output.ImpaleRotationChannelDPS, 0.001)
		assert.are.near(output.ImpaleRotationSourceDPS + output.ImpaleRotationImpaleDPS + output.ImpaleRotationChannelDPS, output.ImpaleRotationDPS, 0.001)
		-- one Impale per Hit: no more Impales are Extracted than Fireball Hits
		assert.is_true(output.ImpaleRotationExtractedPercent > 0 and output.ImpaleRotationExtractedPercent <= 100)
	end)

	-- Cluster Trap + Maligaro's Extraction with Target: Maligaro's Workshop (allocated first, so the path to The Grand
	-- Heist runs through it)
	local function workshopRotation()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local spec = selectInfiltrator()
		alloc(spec, "Target: Maligaro's Workshop")
		alloc(spec, "The Grand Heist")
		alloc(spec, "Maligaro's Perfection")
		equipDaggerAndTrap()
		build.skillsTab:PasteSocketGroup("Cluster Trap 20/0  1")
		runCallback("OnFrame")
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel == "Maligaro's Extraction" then
				build.mainSocketGroup = index
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function setConfig(var, value)
		build.configTab.input[var] = value
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("makes Impales Spectral with Target: Maligaro's Workshop: Chaos instead of Physical, plus a 60% explosion", function()
		local output = workshopRotation()
		assert.is_true(build.calcsTab.mainEnv.player.modDB:Flag(nil, "ImpalesAreSpectral"))
		local spectral = output.ImpaleRotationImpaleDPS
		assert.is_true(spectral > 0)
		-- enemy Armour no longer reduces the Impales; enemy Chaos Resistance does
		output = setConfig("enemyArmour", 100000)
		assert.are.near(spectral, output.ImpaleRotationImpaleDPS, 0.001)
		output = setConfig("enemyChaosResist", 50)
		-- the added Chaos and the explosion are both halved (the Neurotoxin bonus shrinks with them)
		assert.are.near(spectral / 2, output.ImpaleRotationImpaleDPS, spectral * 0.001)
	end)

	it("builds Neurotoxin from Extracting Spectral Impales, and applies it by the config", function()
		local output = workshopRotation()
		setConfig("enemyNeurotoxin", "NONE")
		output = build.calcsTab.mainOutput
		local none = output.ImpaleRotationImpaleDPS
		assert.is_true(output.NeurotoxinUptime > 0 and output.NeurotoxinUptime < 100 * 5 / 17)
		assert.are.near(100 / output.NeurotoxinBuildupPerSec, output.NeurotoxinTimeToFull, 0.001)
		assert.are.near(5 / (output.NeurotoxinTimeToFull + 17) * 100, output.NeurotoxinUptime, 0.0001)
		assert.are.equals(0, output.ImpaleRotationNeurotoxinDPS)

		-- Average uptime (the default): a small bonus on the Spectral Impales' Chaos
		output = setConfig("enemyNeurotoxin", nil)
		assert.is_true(output.ImpaleRotationNeurotoxinDPS > 0)
		assert.are.near(none + output.ImpaleRotationNeurotoxinDPS, output.ImpaleRotationImpaleDPS, 0.001)

		-- Always: 20% increased Chaos damage taken and Immobilised, on the added Chaos and the explosion
		output = setConfig("enemyNeurotoxin", "ALWAYS")
		local enemyDB = build.calcsTab.mainEnv.enemyDB
		assert.is_true(enemyDB:Flag(nil, "Condition:Immobilised"))
		assert.are.equals(20, enemyDB:Sum("INC", nil, "ChaosDamageTaken"))
		assert.are.near(none * 1.2, output.ImpaleRotationImpaleDPS, none * 0.001)
	end)

	it("calculates Neurotoxin uptime from the Ailment Threshold", function()
		local calcs = require("Modules.CalcBase")
		local env = { enemyLevel = 1, enemyDB = new("ModDB") }
		local output = { EnemyAilmentThreshold = 1000 }
		-- 50 Chaos damage per second = 5% of the Threshold = 1% Neurotoxin per second: 100s to Immobilise
		calcs.neurotoxin(env, output, nil, 50)
		assert.are.near(1, output.NeurotoxinBuildupPerSec, 1e-9)
		assert.are.near(100, output.NeurotoxinTimeToFull, 1e-9)
		assert.are.near(5 / 117 * 100, output.NeurotoxinUptime, 1e-9)
		calcs.neurotoxin(env, output, nil, 0)
		assert.are.equals(0, output.NeurotoxinUptime)
	end)

	it("applies Stolen Sight only against a Blinded enemy", function()
		local spec = selectInfiltrator()
		alloc(spec, "Stolen Sight")
		assert.are.equals(1, build.calcsTab.mainEnv.player.modDB:More(nil, "Evasion"))
		build.configTab.input.conditionEnemyBlinded = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		-- the path to Stolen Sight takes a "15% increased Blind Effect" passive: 20% * 1.15
		assert.are.equals(1.23, build.calcsTab.mainEnv.player.modDB:More(nil, "Evasion"))
		assert.are.equals(1.23, build.calcsTab.mainEnv.player.modDB:More(nil, "Accuracy"))
		assert.are.equals(34, build.calcsTab.mainEnv.player.modDB:Sum("INC", nil, "CritChance"))
	end)

	it("scales Stolen Sight with the effect of the Blind you inflict", function()
		local spec = selectInfiltrator()
		alloc(spec, "Stolen Sight")
		build.configTab.input.conditionEnemyBlinded = true
		build.configTab.input.customMods = "50% increased Blind Effect"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local modDB = build.calcsTab.mainEnv.player.modDB
		-- 15% from the pathed passive + 50%
		assert.are.equals(1.33, modDB:More(nil, "Evasion"))
		assert.are.equals(1.33, modDB:More(nil, "Accuracy"))
		assert.are.equals(49, modDB:Sum("INC", nil, "CritChance"))
		assert.are.equals(165, build.calcsTab.mainOutput.StolenSightEffect)
		-- The "Effect of Blind (if not maximum)" config caps it, as it does the Blind itself
		build.configTab.input.overrideBuffBlinded = 100
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals(1.2, build.calcsTab.mainEnv.player.modDB:More(nil, "Evasion"))
	end)

	it("grants Scapegoat and Dart Traps", function()
		local spec = selectInfiltrator()
		alloc(spec, "Perfect Crime")
		alloc(spec, "Target: The Lord's Labyrinth")
		assert.is_true(hasActiveSkill("Scapegoat"))
		assert.is_true(hasActiveSkill("Dart Traps"))
	end)

	it("lets The Grand Heist and Cadigan's Forge grant one option at a time", function()
		local spec = selectInfiltrator()
		alloc(spec, "Target: Cadigan's Forge")
		alloc(spec, "Leylines")
		assert.is_true(hasActiveSkill("Leylines"))
		alloc(spec, "Conductive Runes")
		assert.is_true(hasActiveSkill("Conductive Runes"))
		-- the node keeps one variant at a time
		local choiceNode, replacedEffectId = infiltratorNode(spec, "Leylines")
		assert.are_not.equals(replacedEffectId, spec.hashOverrides[choiceNode.id].variantEffectId)
		alloc(spec, "The Grand Heist")
		alloc(spec, "Izaro's Prototype")
		assert.is_true(hasActiveSkill("Izaro's Prototype"))
	end)

	local function activeSkill(name)
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if skill.activeEffect.grantedEffect.name == name then
				return skill
			end
		end
	end

	local function equipBody(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		local item = build.itemsTab.displayItem
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Body Armour"]:SetSelItemId(item.id)
		build.buildFlag = true
		runCallback("OnFrame")
		return item
	end

	it("gives Cadigan's Forge Runic Ward from the body armour's defences", function()
		local spec = selectInfiltrator()
		local body = equipBody("Rarity: RARE\nForge Test\nChain Mail\nQuality: 0\n+200 to Armour\n+109 to Evasion Rating")
		local armourEvasion = body.armourData.Armour + body.armourData.Evasion
		-- the path to Target: Cadigan's Forge takes "increased maximum Runic Ward" passives, so this compares the flat amount
		local function flatWard()
			return build.calcsTab.mainEnv.player.modDB:Sum("BASE", nil, "Ward")
		end
		local wardBefore = flatWard()
		alloc(spec, "Target: Cadigan's Forge")
		assert.are.equals(wardBefore + math.floor(armourEvasion / 5), flatWard())

		local robe = equipBody("Rarity: RARE\nForge Test\nTattered Robe\nQuality: 0\n+72 to maximum Energy Shield")
		local energyShield = robe.armourData.EnergyShield
		assert.is_true(energyShield > 0)
		assert.are.equals(wardBefore + math.floor(energyShield / 5) * 2, flatWard())
	end)

	it("gives Cadigan's Forge's chosen skill no reservation and better Runic Ward cost efficiency", function()
		local spec = selectInfiltrator()
		alloc(spec, "Target: Cadigan's Forge")
		alloc(spec, "Leylines")
		local leylines = activeSkill("Leylines")
		assert.is_true(leylines.skillCfg.skillCond.ChosenSkill)
		assert.are.equals(0, leylines.skillData.spiritReservationFlat)
		alloc(spec, "Conductive Runes")
		local runes = activeSkill("Conductive Runes")
		assert.are.equals(100, runes.skillModList:Sum("INC", runes.skillCfg, "WardCostEfficiency"))
		-- the other choice node's options are not Cadigan's Forge's Chosen Skill
		alloc(spec, "The Grand Heist")
		alloc(spec, "Izaro's Prototype")
		assert.is_nil(activeSkill("Izaro's Prototype").skillCfg.skillCond.ChosenSkill)
		assert.are.equals(0, build.calcsTab.mainEnv.modDB:Sum("INC", activeSkill("Izaro's Prototype").skillCfg, "WardCostEfficiency"))
	end)
end)
