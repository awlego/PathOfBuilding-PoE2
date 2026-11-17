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
		local count, seenNew, guessed = 0, 0, 0
		for id, node in pairs(tree.nodes) do
			if node.type == "Socket" and node.dn == "Jewel Socket" and node.group and not node.ascendancyName then
				count = count + 1
				if node.predictionStatus == "new" then
					seenNew = seenNew + 1
				elseif node.predictionStatus == "guess" then
					guessed = guessed + 1
				end
			end
		end
		assert.are.equals(60, count)
		-- sockets the footage shows inside clusters, plus guessed ones outside it
		assert.is_true(seenNew >= 15, seenNew)
		assert.is_true(guessed > 0, guessed)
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

	it("records how each node differs from 0.5", function()
		local tree = main:LoadTree("1_0")
		local counts = { }
		for _, node in pairs(tree.nodes) do
			if node.predictionStatus then
				counts[node.predictionStatus] = (counts[node.predictionStatus] or 0) + 1
			end
		end
		for _, status in ipairs({ "same", "moved", "new", "spoiled", "rule", "guess" }) do
			assert.is_true((counts[status] or 0) > 0, status)
		end
		assert.is_true(#tree.predictionRemoved > 100)
		assert.is_true(#tree.predictionCoverage >= 2)
		-- the bleed cluster close-up: two 0.5 notables now carry the new bleed notables
		assert.are.equals("Practised Hunter", tree.nodes[42714].dn)
		assert.are.equals("Thrill of the Hunt", tree.nodes[22817].dn)
		assert.are.equals("spoiled", findNode(tree, "Excruciation").predictionStatus)
		-- the keystone the Excruciation cluster replaced is no longer there (the footage shows its art on a keystone far away)
		local old = findNode(main:LoadTree("0_5"), "Wildsurge Incantation")
		local moved = findNode(tree, "Wildsurge Incantation")
		assert.are.equals("moved", moved.predictionStatus)
		assert.is_true(math.abs(moved.x - old.x) + math.abs(moved.y - old.y) > 5000)
	end)

	it("keeps every 0.5 keystone and the nodes the game never draws", function()
		local tree, old = main:LoadTree("1_0"), main:LoadTree("0_5")
		-- no keystone is shown missing in the footage: each one is seen in place, seen moved, or outside the views
		for _, node in pairs(old.nodes) do
			if node.type == "Keystone" and node.group and not node.ascendancyName then
				assert.is_not_nil(findNode(tree, node.dn), node.dn)
			end
		end
		for _, ghost in ipairs(tree.predictionRemoved) do
			assert.are_not.equals("keystone", ghost.type, ghost.name)
		end
		-- unconnected 0.5 nodes (Voices' Sinister Jewel Sockets, anoint-only notables) are not in the game's tree view,
		-- so footage cannot remove them
		for id, node in pairs(old.nodes) do
			if node.group and not node.ascendancyName and #node.linkedId == 0 and (node.type == "Socket" or node.type == "Notable") then
				assert.is_not_nil(tree.nodes[id], node.dn)
				assert.are.equals(node.dn, tree.nodes[id].dn)
			end
		end
	end)

	it("applies the tooltips hovered in the Act 5 demo", function()
		local tree, old = main:LoadTree("1_0"), main:LoadTree("0_5")
		-- new notables sit on the nodes the footage shows them on
		assert.are.equals("Prospero's Pact", tree.nodes[27417].dn)
		assert.are.equals("Destructive Apparatus", old.nodes[27417].dn)
		for _, name in ipairs({ "Prospero's Pact", "Specialty Sapper", "Engineering Enigma", "Catalytic Trigger", "Weak Points", "Assassinate", "Careful Planning", "Shadewalk" }) do
			local node = findNode(tree, name)
			assert.is_not_nil(node, name)
			assert.are.equals("Notable", node.type, name)
			assert.are.equals("spoiled", node.predictionStatus, name)
			assert.is_true(#node.linkedId > 0, name .. " is not connected")
			assert.is_nil(findNode(old, name), name)
		end
		-- 0.5 notables whose tooltip changed keep their node
		assert.are.same({ "+1 to Level of all Trap Skills", "+1 to Trap Limit" }, tree.nodes[63659].sd)
		assert.are.same({ "20% reduced Accuracy Rating", "15% increased Area of Effect for Attacks" }, tree.nodes[39911].sd)
		assert.are.same({ "15% increased Stun Buildup", "25% increased Attack Damage" }, findNode(tree, "Concussive Attack").sd)
		-- a tooltip that matches 0.5 confirms the node without marking it as changed
		local resonance = findNode(tree, "Resonance")
		assert.are.equals("Keystone", resonance.type)
		assert.are.equals("same", resonance.predictionStatus)
		assert.is_not_nil(resonance.predictionNote:match("Act 5 demo"))
		-- a tooltip that was read keeps its Critical Hit Chance line; the removal rule is only for nodes nobody has seen
		assert.are.equals("10% increased Critical Hit Chance against targets that are on Low Life", findNode(tree, "Assassinate").sd[1])
		for _, name in ipairs({ "Clever Construction", "Engineering Enigma", "Weak Points", "Careful Planning", "Shadewalk", "Frantic Reach", "Dizzying Sweep" }) do
			local ok, line = parsesCleanly(findNode(tree, name))
			assert.is_true(ok, name .. ": " .. tostring(line))
		end
	end)

	it("follows the later build on the 0.5 highway sockets", function()
		local tree, old = main:LoadTree("1_0"), main:LoadTree("0_5")
		local function nodeAt(x, y)
			for _, node in pairs(tree.nodes) do
				if node.group and not node.ascendancyName and node.type ~= "OnlyImage" and node.type ~= "Mastery"
					and math.abs(node.x - x) + math.abs(node.y - y) < 60 then
					return node
				end
			end
		end
		-- north-east: a socket in the keynote, an attribute node in the Act 5 demo (the later build), which wins;
		-- north and north-north-east: attribute nodes in the demo
		for _, id in ipairs({ 61834, 61419, 21984 }) do
			assert.are.equals("Socket", old.nodes[id].type)
			local node = nodeAt(old.nodes[id].x, old.nodes[id].y)
			assert.is_not_nil(node, id)
			assert.is_true(node.isAttribute, id)
		end
		-- west and south-west are only in the keynote, as sockets: kept as shown
		for _, id in ipairs({ 55190, 26725 }) do
			assert.are.equals("Socket", tree.nodes[id].type)
			assert.are.equals("same", tree.nodes[id].predictionStatus)
		end
		-- the three that no footage shows are predicted to be attribute nodes
		for _, id in ipairs({ 26196, 7960, 46882 }) do
			assert.is_true(tree.nodes[id].isAttribute, id)
			assert.are.equals("rule", tree.nodes[id].predictionStatus)
			assert.is_true(#tree.nodes[id].linkedId > 0)
		end
	end)

	it("Weak Points and Assassinate apply under their conditions", function()
		runCallback("OnFrame")
		local trapLimit = build.calcsTab.mainEnv.player.modDB:Sum("BASE", nil, "ActiveTrapLimit")
		build.configTab.input.customMods = "20% increased Damage if your Hits have Extracted Impale in the past 8 seconds\n10% increased Critical Hit Chance against targets that are on Low Life\n+1 to Trap Limit"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local modDB = build.calcsTab.mainEnv.player.modDB
		local before = modDB:Sum("INC", nil, "Damage")
		local critBefore = modDB:Sum("INC", nil, "CritChance")
		assert.are.equals(trapLimit + 1, modDB:Sum("BASE", nil, "ActiveTrapLimit"))

		build.configTab.input.conditionExtractedImpaleInPast8Sec = true
		build.configTab.input.conditionEnemyLowLife = true
		build.configTab:BuildModList()
		runCallback("OnFrame")
		modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(before + 20, modDB:Sum("INC", nil, "Damage"))
		assert.are.equals(critBefore + 10, modDB:Sum("INC", nil, "CritChance"))
	end)

	it("keeps the tree connected", function()
		local function reachable(tree)
			local seen, todo = { }, { }
			for _, node in pairs(tree.nodes) do
				if node.type == "ClassStart" then
					seen[node.id] = true
					table.insert(todo, node)
				end
			end
			while #todo > 0 do
				local node = table.remove(todo)
				for _, otherId in ipairs(node.linkedId) do
					local other = tree.nodes[otherId]
					if other and not seen[other.id] and not other.ascendancyName then
						seen[other.id] = true
						table.insert(todo, other)
					end
				end
			end
			return seen
		end
		local tree, old = main:LoadTree("1_0"), main:LoadTree("0_5")
		local seen, oldSeen = reachable(tree), reachable(old)
		local lost, total = 0, 0
		for id, node in pairs(tree.nodes) do
			if node.group and not node.ascendancyName and node.type ~= "OnlyImage" and node.type ~= "Mastery" and not node.isProxy then
				total = total + 1
				-- nodes that are unconnected on purpose in 0.5 (e.g. Sinister Jewel Sockets) are not counted
				if not seen[id] and not (old.nodes[id] and not oldSeen[id]) then
					lost = lost + 1
				end
			end
		end
		assert.is_true(lost <= 5, lost .. " of " .. total .. " nodes cannot be reached")
	end)

	it("draws the change overlay and every socket radius", function()
		local viewer = build.treeTab.viewer
		viewer.showPredictionDiff = true
		viewer.showAllSocketRadii = true
		viewer:Draw(build, { x = 0, y = 0, width = 1600, height = 1000 }, { })
		local socket
		for id in pairs(build.spec.tree.sockets) do
			local node = build.spec.nodes[id]
			if node and not node.ascendancyName and node.nodesInRadius then
				socket = node
				break
			end
		end
		local tooltip = new("Tooltip"):Tooltip()
		viewer:AddNodeName(tooltip, socket, build)
		local found = false
		for _, line in ipairs(tooltip.lines) do
			if line.text and line.text:match("radius") then
				found = true
			end
		end
		assert.is_true(found)
	end)
end)
