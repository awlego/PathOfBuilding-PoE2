-- Knight, the Duelist's ascendancy in the predicted 1.0 tree (spec_1_0.KNIGHT, built by build_1_0_tree.py)
describe("TestKnight", function()
	before_each(function()
		newBuild()
	end)

	local function selectKnight()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Duelist"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Knight"].ascendClassId)
		return spec
	end

	local function knightNode(spec, name)
		for _, node in pairs(spec.nodes) do
			if node.dn == name and node.ascendancyName == "Knight" then
				return node
			end
		end
	end

	local function alloc(spec, name)
		local node = knightNode(spec, name)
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

	it("adds the Duelist on the Mercenary's start, with the Knight", function()
		local tree = main:LoadTree("1_0")
		local duelist = tree.classes[tree.classNameMap["Duelist"]]
		local mercenary = tree.classes[tree.classNameMap["Mercenary"]]
		assert.is_not_nil(duelist)
		assert.are.equals(mercenary.startNodeId, duelist.startNodeId)
		local knight = tree.ascendNameMap["Knight"]
		assert.are.equals("Duelist", knight.class.name)
		assert.is_not_nil(tree:GetAssetByName(knight.ascendClass.background.image))
		-- 0.5 has no Duelist
		assert.is_nil(main:LoadTree("0_5").classNameMap["Duelist"])
	end)

	it("has the 14 nodes from the screenshot plus 7 choice options, all reachable from the start", function()
		local tree = main:LoadTree("1_0")
		local start = tree.nodes[tree.ascendNameMap["Knight"].ascendClass.startNodeId]
		local count, options = 0, 0
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Knight" and node ~= start then
				if node.isMultipleChoiceOption then
					options = options + 1
				else
					count = count + 1
				end
			end
		end
		assert.are.equals(14, count)
		assert.are.equals(7, options)
		local seen, todo = { [start.id] = true }, { start }
		while #todo > 0 do
			local node = table.remove(todo)
			for _, otherId in ipairs(node.linkedId) do
				local other = tree.nodes[otherId]
				if other.ascendancyName == "Knight" and not seen[other.id] then
					seen[other.id] = true
					table.insert(todo, other)
				end
			end
		end
		for _, node in pairs(tree.nodes) do
			if node.ascendancyName == "Knight" then
				assert.is_true(seen[node.id] == true, node.dn)
			end
		end
	end)

	it("parses every line except the mechanics PoB has no model for", function()
		local textOnly = {
			["Skills which require Glory generate 1 Glory every 2 seconds"] = true,
			["Gain 5 Valour every 2 seconds while a Rare or Unique monster is in your Presence"] = true,
			["Gain 5 Valour per 10 Glory consumed"] = true,
			["While affected by Valour, gain a random non-damaging Shrine buff for 20 seconds"] = true,
			["Gain Guard for 4 seconds equal to 25% of Damage Blocked"] = true,
		}
		for _, node in pairs(main:LoadTree("1_0").nodes) do
			if node.ascendancyName == "Knight" then
				for i, line in ipairs(node.sd) do
					local mods = node.mods[i]
					local parsed = mods and not mods.extra and #mods.list > 0
					if line:match("^Grants Skill: ") then
						-- Grants Skill lines resolve to an ExtraSkill mod only when the preview skill exists
						parsed = parsed and mods.list[1].name == "ExtraSkill"
					end
					assert.are.equals(not textOnly[line], parsed and true or false, line)
				end
			end
		end
	end)

	it("applies the small passives", function()
		local spec = selectKnight()
		alloc(spec, "Block")
		alloc(spec, "Armour and Evasion")
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(8, modDB:Sum("INC", nil, "BlockChance"))
		assert.are.equals(15, modDB:Sum("INC", nil, "ArmourAndEvasion"))
	end)

	it("grants Summon Squire, Liberator's Chariot and Honourbound Blade", function()
		local spec = selectKnight()
		assert.is_false(hasActiveSkill("Summon Squire"))
		alloc(spec, "Esteemed Mentor")
		alloc(spec, "Glorious Entrance")
		alloc(spec, "Honourbound")
		assert.is_true(hasActiveSkill("Summon Squire"))
		assert.is_true(hasActiveSkill("Liberator's Chariot"))
		assert.is_true(hasActiveSkill("Honourbound Blade"))
	end)

	it("lets Bannerlord grant one Standard at a time", function()
		local spec = selectKnight()
		alloc(spec, "Bannerlord")
		alloc(spec, "Karui Standard")
		assert.is_true(hasActiveSkill("Karui Standard"))
		alloc(spec, "Vaal Standard")
		assert.is_true(hasActiveSkill("Vaal Standard"))
		assert.is_false(hasActiveSkill("Karui Standard"))
		assert.is_false(knightNode(spec, "Karui Standard").alloc)
	end)

	it("applies the chosen Commanding Crusade option", function()
		local spec = selectKnight()
		alloc(spec, "Commanding Crusade")
		alloc(spec, "Commanding Crusade (option 2)")
		build.configTab.input.conditionSurrounded = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(1.15, modDB:More(nil, "Damage"))
	end)
end)
