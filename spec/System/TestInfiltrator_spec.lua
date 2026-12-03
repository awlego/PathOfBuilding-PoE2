-- Infiltrator, the Shadow's ascendancy in the predicted 1.0 tree (spec_1_0.INFILTRATOR, built by build_1_0_tree.py)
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
		for _, node in pairs(spec.nodes) do
			if node.dn == name and node.ascendancyName == "Infiltrator" then
				return node
			end
		end
	end

	local function alloc(spec, name)
		local node = infiltratorNode(spec, name)
		assert.is_not_nil(node, name)
		spec:AllocNode(node)
		build.buildFlag = true
		runCallback("OnFrame")
		return node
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
				if node.isMultipleChoiceOption then
					options = options + 1
				else
					count = count + 1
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
			["Impales inflicted are Spectral"] = true,
			["Chaos area damage dealt when Extracting Impales inflicts Neurotoxin"] = true,
			["Trigger Dart Traps when one of your Hazards detonate"] = true,
			["+1 to maximum Runic Ward per 5 Armour and Evasion on Equipped Body Armour"] = true,
			["+2 to maximum Runic Ward per 5 Energy Shield on Equipped Body Armour"] = true,
			["Chosen Skill has 100% increased Runic Ward Cost Efficiency and no Reservation"] = true,
			["Grants Item: Maligaro's Perfection"] = true,
			["20% of Damage from Hits is taken from your nearest Shade's Life before you"] = true,
		}
		for _, node in pairs(main:LoadTree("1_0").nodes) do
			if node.ascendancyName == "Infiltrator" then
				for i, line in ipairs(node.sd) do
					local mods = node.mods[i]
					local parsed = mods and not mods.extra and #mods.list > 0
					if line:match("^Grants Skill: ") then
						parsed = parsed and mods.list[1].name == "ExtraSkill"
					end
					assert.are.equals(not textOnly[line], parsed and true or false, line)
				end
			end
		end
	end)

	it("applies Stolen Sight only against a Blinded enemy", function()
		local spec = selectInfiltrator()
		alloc(spec, "Stolen Sight")
		assert.are.equals(1, build.calcsTab.mainEnv.player.modDB:More(nil, "Evasion"))
		build.configTab.input.conditionEnemyBlinded = true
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
		assert.is_false(infiltratorNode(spec, "Leylines").alloc)
		alloc(spec, "The Grand Heist")
		alloc(spec, "Izaro's Prototype")
		assert.is_true(hasActiveSkill("Izaro's Prototype"))
	end)
end)
