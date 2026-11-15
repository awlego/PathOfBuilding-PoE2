-- Predicted 1.0 passive tree (TreeData/1_0, built by src/Export/Predictions/build_1_0_tree.py)
describe("TestPredictedTree", function()
	before_each(function()
		newBuild()
	end)

	local function findNode(tree, name)
		for _, node in pairs(tree.nodes) do
			if node.dn == name and node.group and not node.ascendancyName then
				return node
			end
		end
	end

	local function parsesCleanly(node)
		for i in ipairs(node.sd) do
			local mods = node.mods[i]
			if not mods or mods.extra then
				return false, node.sd[i]
			end
		end
		return true
	end

	it("is the latest tree and loads with the 0_5 images", function()
		assert.are.equals("1_0", latestTreeVersion)
		local tree = main:LoadTree("1_0")
		assert.is_true(next(tree.nodes) ~= nil)
		assert.are.equals("0_5", treeVersions["1_0"].assetsFrom)
	end)

	it("adds the notables and keystones from the ExileCon footage, linked into the tree", function()
		local tree = main:LoadTree("1_0")
		local expected = {
			{ "Excruciation", "Notable" }, { "Thrill of the Hunt", "Notable" }, { "Practised Hunter", "Notable" },
			{ "Tawhoa's Overgrowth", "Notable" }, { "Cataclysm", "Notable" }, { "Spring Forest", "Notable" },
			{ "Shattering Claws", "Notable" }, { "Withering Disintegration", "Keystone" }, { "Arcane Archery", "Keystone" },
			{ "Embrace the Darkness", "Keystone" }, { "Indomitable Will", "Keystone" },
		}
		for _, entry in ipairs(expected) do
			local node = findNode(tree, entry[1])
			assert.is_not_nil(node, entry[1])
			assert.are.equals(entry[2], node.type, entry[1])
			assert.is_true(#node.linkedId > 0, entry[1] .. " is not connected")
		end
		assert.is_nil(findNode(main:LoadTree("0_5"), "Excruciation"))
	end)

	it("parses the modelled lines of the new nodes", function()
		local tree = main:LoadTree("1_0")
		for _, name in ipairs({ "Excruciation", "Thrill of the Hunt", "Practised Hunter", "Withering Disintegration", "Arcane Archery", "Indomitable Will", "Unwavering Stance" }) do
			local ok, line = parsesCleanly(findNode(tree, name))
			assert.is_true(ok, name .. ": " .. tostring(line))
		end
	end)

	it("moves the jewel sockets into clusters", function()
		local tree = main:LoadTree("1_0")
		local old = main:LoadTree("0_5")
		local count = 0
		for id, node in pairs(tree.nodes) do
			if node.type == "Socket" and node.group and not node.ascendancyName then
				count = count + 1
				local oldNode = old.nodes[id]
				-- every socket is either new or one of the special 0.5 sockets
				assert.is_true(oldNode.type ~= "Socket" or oldNode.dn ~= "Jewel Socket", "highway socket " .. id .. " kept")
			end
		end
		assert.are.equals(60, count)
	end)

	it("has no Critical Hit Chance on small passives", function()
		local tree = main:LoadTree("1_0")
		for _, node in pairs(tree.nodes) do
			if node.type == "Normal" and node.group and not node.ascendancyName then
				for _, line in ipairs(node.sd) do
					assert.is_nil(line:match("increased Critical Hit Chance"), node.dn .. ": " .. line)
				end
			end
		end
	end)

	it("Unwavering Stance no longer stops dodge roll", function()
		local stats = findNode(main:LoadTree("1_0"), "Unwavering Stance").sd
		assert.are.equals("Cannot be Light Stunned", stats[1])
		for _, line in ipairs(stats) do
			assert.is_nil(line:match("Cannot Dodge Roll"))
		end
	end)

	it("Indomitable Will grants Energy Shield thresholds from Mana", function()
		build.configTab.input.customMods = "+1000 to maximum Mana\nGain additional Stun Threshold equal to 50% of maximum Energy Shield"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local before = build.calcsTab.mainOutput.StunThreshold
		local mana = build.calcsTab.mainOutput.Mana

		build.configTab.input.customMods = build.configTab.input.customMods .. "\nStun and Ailment Threshold from Energy Shield is instead granted from Mana"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.are.near(before + mana * 0.5, build.calcsTab.mainOutput.StunThreshold, 1)
	end)

	it("Withering Disintegration removes damage over time", function()
		build.configTab.input.customMods = "You deal no Damage over Time"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local more = build.calcsTab.mainEnv.player.modDB:More({ flags = ModFlag.Dot }, "Damage")
		assert.are.equals(0, more)
		assert.are.equals(1, build.calcsTab.mainEnv.player.modDB:More({ flags = ModFlag.Hit }, "Damage"))
	end)

	it("Arcane Archery allows a wand in the off hand with a bow", function()
		local bow = new("Item"):Item("Rarity: NORMAL\nShortbow")
		local wand = new("Item"):Item("Rarity: NORMAL\nBone Wand")
		build.itemsTab:AddItem(bow, true)
		build.itemsTab:AddItem(wand, true)
		build.itemsTab.slots["Weapon 1"]:SetSelItemId(bow.id)
		local itemSet = build.itemsTab.activeItemSet
		assert.is_false(build.itemsTab:IsItemValidForSlot(wand, "Weapon 2", itemSet, { arcaneArchery = false }))
		assert.is_true(build.itemsTab:IsItemValidForSlot(wand, "Weapon 2", itemSet, { arcaneArchery = true }))
	end)
end)
