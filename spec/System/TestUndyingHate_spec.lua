describe("UndyingHate", function()
	local UndyingHate = LoadModule("Modules/UndyingHate")

	-- Notables hovered in game, read from recordings (poe2-timeless/data/observed), with each placement's hidden seed
	local recordings = {
		{
			souls = 15473, socket = 46882, seed = "21603",
			notables = {
				[5191] = "Ravenous Mind",
				[30392] = "Confined Exaltation",
				[45244] = "Ravenous Mind",
				[16816] = "Worthy Tithes",
				[8791] = "Ravenous Mind",
				[32799] = "Abyssal Conduit",
				[14343] = "Mystic Brew",
				[29899] = "Ancient Bastion",
				[23244] = "Disciple of Darkness",
				[23736] = "Ravenous Mind",
				[53566] = "Creature of Death",
				[21349] = "Derogatory Gaze",
				[4238] = "I Have Darkvision",
				[14383] = "Resilient Wards",
				[33099] = "Ravenous Mind",
				[59303] = "Unfiltered Brutality",
				[60273] = "Derogatory Gaze",
				[65256] = "Resilient Wards",
				[45329] = "Ambivalent Command",
				[37244] = "Worthy Tithes",
				[36808] = "Ravenous Mind",
			},
		},
		{
			-- the same jewel moved to another socket: the hidden value changes with the socket
			souls = 15473, socket = 60735, seed = "-20616",
			notables = {
				[51606] = "Quickened Corpses",
				[35809] = "Unrestrained Intellect",
				[56776] = "Boneshedder",
				[17854] = "Ravenous Mind",
				[61741] = "Disciple of Darkness",
				[63759] = "Creature of Magic",
				[32655] = "Quickened Corpses",
				[4534] = "Derogatory Gaze",
				[65265] = "Arcane Ascension",
				[1448] = "Unrestrained Intellect",
				[8904] = "Unrestrained Intellect",
				[34908] = "Creature of Death",
				[5802] = "Unreal Potential",
				[62185] = "Hollow Bones",
				[31433] = "Mystic Brew",
				[9968] = "Unreal Potential",
				[7163] = "Creature of Magic",
			},
		},
		{
			souls = 21072, socket = 7960, seed = "2818",
			notables = {
				[8957] = "Expedited Horrors",
				[38965] = "Expedited Horrors",
				[24764] = "Abyssal Conduit",
				[58215] = "Boneshedder",
				[9896] = "Domineering Commands",
				[58183] = "Ravenous Mind",
				[5284] = "Boneshedder",
				[62210] = "Quickened Corpses",
				[33852] = "Abyssal Conduit",
				[14265] = "Boneshedder",
				[27626] = "Mystic Brew",
				[38535] = "Unreal Potential",
				[31925] = "Unrestrained Intellect",
				[58198] = "Deformed Steel",
				[47420] = "Mystic Brew",
				[44005] = "Abyssal Conduit",
				[10295] = "Deformed Steel",
				[2999] = "Confined Exaltation",
				[48925] = "Mystic Brew",
			},
		},
	}

	local function undyingHate(souls, conqueror, extraLines)
		local lines = { "Rarity: UNIQUE", "Undying Hate", "Timeless Jewel", "Radius: Very Large", "Limited to: 1 Historic",
			"Glorifying the defilement of "..souls.." souls in tribute to "..conqueror,
			"Passives in radius are Conquered by the Abyssals", "Historic" }
		for _, line in ipairs(extraLines or { }) do
			table.insert(lines, line)
		end
		local item = new("Item"):Item(table.concat(lines, "\n"))
		item:BuildAndParseRaw()
		return item
	end

	local function socketJewel(socketId, item)
		build.spec:BuildAllDependsAndPaths()
		build.spec:AllocNode(build.spec.nodes[socketId])
		build.itemsTab:AddItem(item, true)
		build.itemsTab.sockets[socketId]:SetSelItemId(item.id)
		build.spec:BuildAllDependsAndPaths()
	end

	-- The recordings, sockets and clock positions below are from the 0.5 tree; 1.0 moved the jewel sockets
	local function newBuild05()
		newBuild()
		build.treeTab.specList[1] = new("PassiveSpec"):PassiveSpec(build, "0_5")
		build.treeTab:SetActiveSpec(1)
	end

	local liveTreeVersion = latestTreeVersion
	before_each(function()
		latestTreeVersion = liveTreeVersion
		newBuild05()
	end)

	teardown(function()
		latestTreeVersion = liveTreeVersion
	end)

	teardown(function()
		-- newBuild() takes care of resetting everything in setup()
	end)

	it("matches the game's RNG", function()
		-- { graph id, seed, 0-based pool index }, from the reference engine's test vectors
		local vectors = {
			{ 60878, 36834, 22 }, { 38537, 15176, 14 }, { 43633, 59271, 17 }, { 58183, 32282, 10 },
			{ 36623, 27103, 5 }, { 50253, 61745, 14 }, { 52669, 30005, 8 }, { 14343, 47766, 20 },
			{ 4238, 28590, 5 }, { 20251, 36960, 6 }, { 18496, 32602, 16 }, { 56112, 34158, 19 },
			{ 58215, 28586, 21 }, { 1104, 45443, 3 }, { 32799, 31144, 9 }, { 52199, 41056, 10 },
			{ 7847, 47557, 2 }, { 51606, 22040, 6 }, { 7395, 11143, 15 }, { 31433, 6077, 26 },
			{ 52191, 39227, 27 }, { 20511, 13167, 16 }, { 22967, 23464, 9 }, { 18157, 51295, 10 },
			{ 45632, 30247, 11 }, { 17254, 41579, 26 }, { 64119, 9709, 0 }, { 28963, 52243, 17 },
			{ 31955, 38938, 0 }, { 33099, 2915, 12 }, { 36808, 30787, 5 }, { 35809, 59036, 2 },
			{ 33216, 30962, 3 }, { 65256, 25051, 17 }, { 51871, 1838, 8 }, { 51394, 60697, 5 },
			{ 43944, 14740, 1 }, { 38535, 38962, 18 }, { 22967, 27961, 17 }, { 64119, 35868, 20 },
			{ 30748, 7913, 20 }, { 14258, 53613, 22 }, { 53921, 10613, 21 }, { 8957, 40988, 28 },
			{ 54998, 16759, 20 }, { 38342, 44208, 4 }, { 7341, 6168, 17 }, { 3188, 10328, 19 },
			{ 28963, 59151, 17 }, { 2335, 39613, 7 }, { 8791, 53251, 26 }, { 33542, 23363, 2 },
			{ 62210, 50000, 27 }, { 30748, 4953, 13 }, { 51871, 46998, 5 }, { 59208, 8728, 0 },
			{ 52392, 42183, 10 }, { 38628, 31444, 26 }, { 28542, 41406, 21 }, { 33542, 17203, 13 },
			{ 17854, 6882, 27 }, { 32721, 50156, 25 }, { 25362, 30214, 4 }, { 16816, 8021, 19 },
			{ 934, 0, 11 }, { 934, 255, 17 }, { 934, 32767, 10 }, { 934, 65535, 22 },
			{ 33216, 1, 3 }, { 33216, 4096, 0 }, { 33216, 32768, 18 }, { 33216, 44920, 7 },
		}
		for _, v in ipairs(vectors) do
			assert.are.equals(v[3] + 1, UndyingHate.notableIndex(v[1], v[2]))
		end
		assert.are.equals(29, #UndyingHate.abyssPool)
		for _, entry in ipairs(UndyingHate.abyssPool) do
			assert.is_not_nil(build.spec.tree.legion.nodeById[entry.id])
		end
		assert.are.equals(44920, UndyingHate.seedFromHidden(-20616))
		assert.are.equals(21603, UndyingHate.seedFromHidden(21603))
	end)

	it("parses the Hidden Seed line", function()
		local mods = modLib.parseMod("Hidden Seed: -20616")
		assert.are.same({ key = "hiddenSeed", value = { seed = 44920 } }, mods[1].value)
		mods = modLib.parseMod("Hidden Seed: 2818 @7960")
		assert.are.same({ key = "hiddenSeed", value = { seed = 2818, socket = 7960 } }, mods[1].value)
		assert.is_nil(modLib.parseMod("Hidden Seed: 65536"))
		assert.is_nil(modLib.parseMod("Hidden Seed: -32769"))

		-- 1-12 is a clock position (jewel socket ids are all far higher), with or without "o'clock"
		mods = modLib.parseMod("Hidden Seed: -20616 @4")
		assert.are.same({ key = "hiddenSeed", value = { seed = 44920, clock = 4 } }, mods[1].value)
		mods = modLib.parseMod("Hidden Seed: 2818 @12")
		assert.are.same({ key = "hiddenSeed", value = { seed = 2818, clock = 12 } }, mods[1].value)
		mods = modLib.parseMod("Hidden Seed: 2818 @1 o'clock")
		assert.are.same({ key = "hiddenSeed", value = { seed = 2818, clock = 1 } }, mods[1].value)
		assert.is_nil(modLib.parseMod("Hidden Seed: 2818 @13 o'clock"))
		assert.is_nil(modLib.parseMod("Hidden Seed: 2818 @7960 o'clock"))
		assert.is_nil(modLib.parseMod("Hidden Seed: 65536 @3"))

		local item = undyingHate(15473, "Kurgal", { "Hidden Seed: 21603 @46882", "Hidden Seed: -20616 @60735", "Hidden Seed: 7" })
		assert.are.same({ [46882] = 21603, [60735] = 44920, any = 7 }, item.jewelData.conqueredBy.hiddenSeeds)
		assert.are.equals(3, item.jewelData.conqueredBy.conqueror.id)
		local reparsed = new("Item"):Item(item:BuildRaw())
		reparsed:BuildAndParseRaw()
		assert.are.same(item.jewelData.conqueredBy.hiddenSeeds, reparsed.jewelData.conqueredBy.hiddenSeeds)

		item = undyingHate(15473, "Kurgal", { "Hidden Seed: 21603 @5", "Hidden Seed: -20616 @4 o'clock", "Hidden Seed: 2818 @7960" })
		assert.are.same({ ["5 o'clock"] = 21603, ["4 o'clock"] = 44920, [7960] = 2818 }, item.jewelData.conqueredBy.hiddenSeeds)
		reparsed = new("Item"):Item(item:BuildRaw())
		reparsed:BuildAndParseRaw()
		assert.are.same(item.jewelData.conqueredBy.hiddenSeeds, reparsed.jewelData.conqueredBy.hiddenSeeds)
	end)

	it("knows each jewel socket's clock position", function()
		local clocks = { [61419] = 12, [21984] = 1, [61834] = 2, [32763] = 3, [60735] = 4, [46882] = 5,
			[54127] = 6, [2491] = 7, [26725] = 8, [55190] = 9, [26196] = 10, [7960] = 11 }
		for socketId, clock in pairs(clocks) do
			assert.are.equals(clock, UndyingHate.socketClock(build.spec.tree.nodes[socketId]))
		end
	end)

	for _, rec in ipairs(recordings) do
		it("reproduces the in-game notables in socket "..rec.socket, function()
			socketJewel(rec.socket, undyingHate(rec.souls, "Kurgal", { "Hidden Seed: "..rec.seed }))
			for nodeId, name in pairs(rec.notables) do
				assert.are.equals(name, build.spec.nodes[nodeId].dn)
			end
		end)
	end

	it("uses the seed given for the jewel's socket", function()
		local lines = { "Hidden Seed: 21603 @46882", "Hidden Seed: -20616 @60735" }
		socketJewel(60735, undyingHate(15473, "Kurgal", lines))
		for nodeId, name in pairs(recordings[2].notables) do
			assert.are.equals(name, build.spec.nodes[nodeId].dn)
		end

		-- no seed for this socket: notables keep their own stats and say why
		newBuild05()
		local treeName = build.spec.tree.nodes[8957].dn
		socketJewel(7960, undyingHate(15473, "Kurgal", lines))
		assert.are.equals(treeName, build.spec.nodes[8957].dn)
		assert.is_truthy(build.spec.nodes[8957].conquestNote[1]:find("46882, 60735", 1, true))

		-- removing the jewel clears the note
		build.itemsTab.sockets[7960]:SetSelItemId(0)
		build.spec:BuildAllDependsAndPaths()
		assert.is_nil(build.spec.nodes[8957].conquestNote)
		assert.is_nil(build.spec.nodes[8957].conqueredBy)
	end)

	it("uses the seed given for the jewel's clock position", function()
		-- 46882 is 5 o'clock, 60735 is 4 o'clock
		socketJewel(46882, undyingHate(15473, "Kurgal", { "Hidden Seed: 21603 @5", "Hidden Seed: -20616 @4 o'clock" }))
		for nodeId, name in pairs(recordings[1].notables) do
			assert.are.equals(name, build.spec.nodes[nodeId].dn)
		end
		newBuild05()
		socketJewel(60735, undyingHate(15473, "Kurgal", { "Hidden Seed: 21603 @5", "Hidden Seed: -20616 @4 o'clock" }))
		for nodeId, name in pairs(recordings[2].notables) do
			assert.are.equals(name, build.spec.nodes[nodeId].dn)
		end

		-- a seed for the socket's node id comes before one for its clock position, which comes before a general one
		newBuild05()
		socketJewel(46882, undyingHate(15473, "Kurgal", { "Hidden Seed: 7", "Hidden Seed: 2818 @5", "Hidden Seed: 21603 @46882" }))
		for nodeId, name in pairs(recordings[1].notables) do
			assert.are.equals(name, build.spec.nodes[nodeId].dn)
		end
		newBuild05()
		socketJewel(60735, undyingHate(15473, "Kurgal", { "Hidden Seed: 7", "Hidden Seed: -20616 @4" }))
		for nodeId, name in pairs(recordings[2].notables) do
			assert.are.equals(name, build.spec.nodes[nodeId].dn)
		end

		-- no seed for this socket (11 o'clock): the note lists where there are seeds and asks for one here by clock position
		newBuild05()
		local treeName = build.spec.tree.nodes[8957].dn
		socketJewel(7960, undyingHate(15473, "Kurgal", { "Hidden Seed: 21603 @5", "Hidden Seed: -20616 @60735", "Hidden Seed: 1 @12" }))
		assert.are.equals(treeName, build.spec.nodes[8957].dn)
		local note = build.spec.nodes[8957].conquestNote
		assert.is_truthy(note[1]:find("set for socket 60735 and 5, 12 o'clock,", 1, true))
		assert.is_truthy(note[2]:find("\"Hidden Seed: <value> @11\"", 1, true))
		assert.is_truthy(note[2]:find("11 o'clock, node 7960", 1, true))
	end)

	-- trimmed from a real GET /character/poe2/<name> response: the raw mod stats carry the hidden value
	local function importedUndyingHate()
		return {
			id = "407a009ba0f303d6b31f4f53aafc6aedf35f5fa5172ba8330f06f21743bc735a",
			name = "Undying Hate",
			typeLine = "Timeless Jewel",
			baseType = "Timeless Jewel",
			frameType = 3,
			ilvl = 83,
			properties = {
				{ name = "Limited to", values = { { "1 Historic", 0 } } },
				{ name = "Radius", values = { { "Very Large", 0 } } },
			},
			explicitMods = {
				{ description = "Glorifying the defilement of 15473 souls in tribute to Kurgal\nPassives in radius are Conquered by the Abyssals\n[UnstableDesecration|Desecration makes this item unstable]" },
				{ description = "[Historic]" },
			},
			mods = {
				explicit = {
					{
						id = "UniqueJewelAlternateTreeInRadiusAbyssal",
						stats = {
							local_unique_jewel_alternate_tree_version = 7,
							local_unique_jewel_alternate_tree_seed = 15473,
							local_unique_jewel_alternate_tree_keystone = 3,
							local_jewel_effect_base_radius = 1500,
							local_is_alternate_tree_jewel = 1,
							local_unique_jewel_alternate_tree_internal_revision = 1,
							local_unique_jewel_break_timeless_jewel_calculators = -20616,
						},
					},
				},
			},
			inventoryId = "PassiveJewels",
			x = 4,
			y = 0,
		}
	end

	it("reads the hidden seed from the character import", function()
		build.spec:BuildAllDependsAndPaths()
		build.spec:AllocNode(build.spec.nodes[60735])
		build.importTab:ImportItem(importedUndyingHate())
		build.spec:BuildAllDependsAndPaths()

		local item = build.itemsTab.items[build.itemsTab.sockets[60735].selItemId]
		assert.are.equals("Hidden Seed: -20616 @60735", item.explicitModLines[#item.explicitModLines].line)
		assert.are.same({ [60735] = 44920 }, item.jewelData.conqueredBy.hiddenSeeds)
		for nodeId, name in pairs(recordings[2].notables) do
			assert.are.equals(name, build.spec.nodes[nodeId].dn)
		end
	end)

	it("keeps the Tribute on conquered attribute passives through character import", function()
		-- a tree reaching socket 60735 and a conquered attribute passive, as the character API lists it
		socketJewel(60735, undyingHate(15473, "Kurgal", { "Hidden Seed: -20616 @60735" }))
		local attrId
		for id, node in pairs(build.spec.nodes) do
			if node.conqueredBy and node.isAttribute and node.path and (not attrId or id < attrId) then
				attrId = id
			end
		end
		build.spec:AllocNode(build.spec.nodes[attrId])
		build.spec:BuildAllDependsAndPaths()
		local hashes = { }
		for id, node in pairs(build.spec.allocNodes) do
			if node.type ~= "ClassStart" and node.type ~= "AscendClassStart" then
				table.insert(hashes, id)
			end
		end
		local className = build.spec.curClassName

		-- import always targets the live tree; this character is a 0.5 one
		latestTreeVersion = "0_5" -- before_each puts it back
		newBuild()
		build.importTab:ImportPassiveTreeAndJewels({
			name = "Test", class = className, league = "Standard", level = 90,
			passives = { hashes = hashes, specialisations = { }, skill_overrides = { [tostring(attrId)] = { name = "Intelligence" } },
				mastery_effects = { }, jewel_data = { }, quest_stats = { } },
			jewels = { importedUndyingHate() },
		})
		local node = build.spec.nodes[attrId]
		assert.are.equals("Intelligence", node.dn)
		assert.are.equals("+3 to Tribute", node.sd[#node.sd])
		runCallback("OnFrame")
		local smalls, attributes = 0, 0
		for _, allocated in pairs(build.spec.allocNodes) do
			if allocated.conqueredBy and allocated.type == "Normal" then
				if allocated.isAttribute then attributes = attributes + 1 else smalls = smalls + 1 end
			end
		end
		assert.is_true(attributes > 0)
		assert.are.equals(5 * smalls + 3 * attributes, build.calcsTab.mainOutput.Tribute)
	end)

	it("credits conquered passives' modifiers to their own node", function()
		socketJewel(60735, undyingHate(15473, "Kurgal", { "Hidden Seed: -20616 @60735" }))
		local small
		for id, node in pairs(build.spec.nodes) do
			if node.conqueredBy and node.type == "Normal" and not node.isAttribute and (not small or id < small) then
				small = id
			end
		end
		-- 34908 becomes Creature of Death, the small passive "+5 to Tribute"
		for _, id in ipairs({ 34908, small }) do
			assert.is_true(#build.spec.nodes[id].modList > 0)
			for _, mod in ipairs(build.spec.nodes[id].modList) do
				assert.are.equals("Tree:"..id, mod.source)
			end
		end
		-- the shared legion nodes keep their own source
		assert.are.equals("Tree:abyss_notable_2", build.spec.tree.legion.nodeById["abyss_notable_2"].modList[1].source)

		newBuild05()
		socketJewel(26725, undyingHate(15473, "Kurgal"))
		assert.are.equals("Sacrifice of Mind", build.spec.nodes[44017].dn)
		for _, mod in ipairs(build.spec.nodes[44017].modList) do
			assert.are.equals("Tree:44017", mod.source)
		end
	end)

	it("recovers Life and Mana on kill per Tribute", function()
		for _, resource in ipairs({ "Life", "Mana" }) do
			local mods = modLib.parseMod("Recover 1% of maximum "..resource.." on Kill per 50 Tribute")
			assert.are.equals(1, #mods)
			assert.are.equals(resource.."OnKill", mods[1].name)
		end
		build.configTab.input.customMods = "+150 to Tribute\n+1000 to maximum Life\n+1000 to maximum Mana\n"
			.."Recover 1% of maximum Life on Kill per 50 Tribute\nRecover 1% of maximum Mana on Kill per 50 Tribute"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local modDB = build.calcsTab.mainEnv.player.modDB
		local output = build.calcsTab.mainOutput
		-- 3% of the pool, rounded up once (not 1% rounded up, then tripled)
		assert.are.equals(math.ceil(output.Life * 0.03), modDB:Sum("BASE", nil, "LifeOnKill"))
		assert.are.equals(math.ceil(output.Mana * 0.03), modDB:Sum("BASE", nil, "ManaOnKill"))
	end)

	it("keeps notables without a seed and still converts the rest", function()
		local treeName = build.spec.tree.nodes[35809].dn
		socketJewel(26725, undyingHate(15473, "Kurgal"))
		-- keystone, "+8 to Strength" small (not an attribute passive in game), "+5 to any Attribute" passive
		assert.are.equals("Sacrifice of Mind", build.spec.nodes[44017].dn)
		assert.are.equals("Tribute", build.spec.nodes[60620].dn)
		assert.are.same({ "+5 to Tribute" }, build.spec.nodes[60620].sd)
		assert.are.equals("+3 to Tribute", build.spec.nodes[4527].sd[#build.spec.nodes[4527].sd])
		assert.are_not.equals("Tribute", build.spec.nodes[4527].dn)

		newBuild05()
		socketJewel(60735, undyingHate(15473, "Kurgal"))
		assert.are.equals(treeName, build.spec.nodes[35809].dn)
		assert.is_not_nil(build.spec.nodes[35809].conquestNote)
	end)

	it("picks Kalguuran notables for Heroic Tragedy", function()
		assert.are.equals(37, #UndyingHate.kalguurPool)
		for _, entry in ipairs(UndyingHate.kalguurPool) do
			assert.is_not_nil(build.spec.tree.legion.nodeById[entry.id])
		end

		local item = new("Item"):Item(table.concat({ "Rarity: UNIQUE", "Heroic Tragedy", "Timeless Jewel", "Radius: Very Large",
			"Limited to: 1 Historic", "Remembrancing 5000 songworthy deeds by the line of Medved",
			"Passives in radius are Conquered by the Kalguur", "Historic", "Hidden Seed: 7", "Hidden Seed: -20616 @4" }, "\n"))
		item:BuildAndParseRaw()
		socketJewel(60735, item) -- 4 o'clock
		for nodeId in pairs(recordings[2].notables) do
			local id = UndyingHate.notableId(nodeId, 44920, "kalguur")
			assert.is_truthy(id:match("^kalguur_notable%d+$"))
			assert.are.equals(build.spec.tree.legion.nodeById[id].dn, build.spec.nodes[nodeId].dn)
		end

		-- the survey tells the jewels apart by tree version
		local found = build.importTab.survey:FindJewels({ jewels = { { name = "Heroic Tragedy", x = 4, mods = { explicit = { { stats = {
			local_unique_jewel_alternate_tree_version = 6,
			local_unique_jewel_alternate_tree_seed = 5000,
			local_unique_jewel_alternate_tree_keystone = 2,
			local_unique_jewel_break_timeless_jewel_calculators = -20616,
		} } } } } } })
		assert.are.same({ jewel = "Heroic Tragedy", souls = 5000, conqueror = "Medved", hidden = -20616, socket = 60735 }, found[1])
	end)

	it("applies Tribute before attributes and counts increased Tribute", function()
		build.configTab.input.customMods = "+50 to Tribute\n20% increased Tribute"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local int = build.calcsTab.mainOutput.Int
		assert.are.equals(60, build.calcsTab.mainOutput.Tribute)

		build.configTab.input.customMods = "+50 to Tribute\n20% increased Tribute\n+2 to Intelligence per 25 Tribute"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		assert.are.equals(int + 4, build.calcsTab.mainOutput.Int)
	end)

	-- 1.0: 60 jewel sockets, several per clock hour, and the twelve 0.5 socket ids put elsewhere on the tree
	describe("on the 1.0 tree", function()
		local savedKnown

		local function tempLog()
			local path = os.tmpname()
			if path:sub(1, 1) == "\\" then
				path = (os.getenv("TEMP") or ".")..path
			end
			os.remove(path)
			return path
		end

		local function fetched(x, souls, hidden)
			return { jewels = { { name = "Undying Hate", x = x, mods = { explicit = { { stats = {
				local_unique_jewel_alternate_tree_version = 7,
				local_unique_jewel_alternate_tree_seed = souls,
				local_unique_jewel_alternate_tree_keystone = 3,
				local_unique_jewel_break_timeless_jewel_calculators = hidden,
			} } } } } } }
		end

		before_each(function()
			newBuild()
			assert.are.equals("1_0", build.spec.treeVersion)
			-- keep the user folder's known values and survey log out of the tests
			savedKnown = main.undyingHateKnown
			main.undyingHateKnown = { byTree = { }, counts = { } }
		end)

		after_each(function()
			main.undyingHateKnown = savedKnown
		end)

		it("names every jewel socket apart", function()
			local survey = new("UndyingHateSurvey"):UndyingHateSurvey(build.latestTree, tempLog())
			assert.are.equals(60, #survey.sockets)
			local codes, names = { }, { }
			for index, socket in ipairs(survey.sockets) do
				assert.are.equals(index, socket.index)
				assert.is_truthy(socket.code:match("^%d+%l$"))
				assert.is_nil(codes[socket.code])
				codes[socket.code] = true
				assert.is_not_nil(socket.near)
				assert.is_nil(names[socket.near])
				names[socket.near] = true
			end
			-- several sockets share an hour: the letters count out from the centre
			assert.is_false(UndyingHate.clockIsUnique(build.latestTree, 4))
			assert.are.equals("4a", survey.socketById[60735].code)
			assert.are.equals("4f", survey.socketById[46882].code)
			assert.is_truthy(survey.socketById[60735].dist < survey.socketById[46882].dist)
			assert.is_truthy(survey:Where(60735):match("^4a, by .+ %(4 o'clock%)$"))
			-- the special sockets aren't part of the walk
			assert.is_nil(survey.socketById[11184]) -- Zarokh's Gift
			assert.is_nil(survey.socketById[62152]) -- Sinister Jewel Socket
		end)

		it("logs the tree with each survey row and walks the allocated sockets", function()
			local path = tempLog()
			-- a 0.5 row for a socket id that 1.0 kept: it isn't this tree's
			local file = io.open(path, "w")
			file:write("time,character,souls,conqueror,socket,clock,hidden\n2026-10-21T22:24:30Z,Old,15473,Kurgal,60735,4,-20616\n")
			file:close()
			local survey = new("UndyingHateSurvey"):UndyingHateSurvey(build.latestTree, path)
			assert.are.equals(1, #survey.allRows)
			assert.are.equals(0, #survey.rows)
			assert.are.same({ }, survey:LoggedFor("Undying Hate", 15473))

			-- slot x = 4 is socket 60735 on both trees
			local charData = fetched(4, 15473, 1234)
			charData.passives = { hashes = { 60735, 46882, 344 } }
			local status = survey:Record(charData, "New")
			assert.is_truthy(status:find("Logged 15473 souls at 4a, by ", 1, true))
			assert.is_truthy(status:find("hidden 1234", 1, true))
			assert.are.equals(1, #survey.rows)
			assert.are.equals(1234, survey:LoggedFor("Undying Hate", 15473)[60735])
			assert.are.equals(1234, (UndyingHate.knownHidden("Undying Hate", 15473, 60735, "1_0")))
			assert.is_nil(UndyingHate.knownHidden("Undying Hate", 15473, 60735, "0_5"))

			-- next allocated socket in the walk's order, and the round line lists only allocated ones
			assert.are.equals(46882, survey:NextSocket().id)
			assert.are.equals(60735, survey:FirstSocket().id)
			assert.are.equals(colorCodes.POSITIVE.."4a  "..colorCodes.WARNING.."4f  ^711b", survey:RoundLine())
			assert.are.same({ 1, 3 }, { survey:RoundProgress() })
			assert.is_truthy(survey:Record(charData, "New"):find("Still at 4a.", 1, true))

			-- the file keeps both rows, the new one with its tree
			local rows = UndyingHate.readSurveyLog(path)
			assert.are.equals(2, #rows)
			assert.are.equals("0_5", rows[1].tree)
			assert.are.equals("1_0", rows[2].tree)
			assert.are.equals(1234, rows[2].hidden)
			local exported = require("dkjson").decode(survey:ExportJson())
			assert.are.equals("0_5", exported.rows[1].tree)
			assert.are.equals("1_0", exported.rows[2].tree)
			os.remove(path)
		end)

		it("keeps known values to their own tree version", function()
			UndyingHate.addKnown("Undying Hate", 15473, 60735, -20616, "survey", "0_5")
			assert.are.same({ 1, 1 }, { UndyingHate.knownCounts("0_5") })
			assert.are.same({ 0, 0 }, { UndyingHate.knownCounts("1_0") })

			-- on 1.0 the same socket id has no value: the notables stay and say so
			local notableId, treeName
			socketJewel(60735, undyingHate(15473, "Kurgal"))
			for nodeId, node in pairs(build.spec.nodes) do
				if node.type == "Notable" and node.conqueredBySocket == 60735 then
					notableId, treeName = nodeId, build.spec.tree.nodes[nodeId].dn
					break
				end
			end
			assert.is_not_nil(notableId)
			assert.are.equals(treeName, build.spec.nodes[notableId].dn)
			assert.is_truthy(build.spec.nodes[notableId].conquestNote[2]:find("\"Hidden Seed: <value>\"", 1, true))

			-- a value known for 1.0 conquers it
			UndyingHate.addKnown("Undying Hate", 15473, 60735, 1234, "survey", "1_0")
			build.spec:BuildAllDependsAndPaths()
			local picked = build.spec.tree.legion.nodeById[UndyingHate.notableId(notableId, 1234, "abyss")].dn
			assert.are.equals(picked, build.spec.nodes[notableId].dn)
			assert.is_truthy(build.spec.nodes[notableId].conquestNote[1]:find("hidden value here is 1234", 1, true))

			-- and the 0.5 value still serves a 0.5 tree
			newBuild05()
			socketJewel(60735, undyingHate(15473, "Kurgal"))
			for nodeId, name in pairs(recordings[2].notables) do
				assert.are.equals(name, build.spec.nodes[nodeId].dn)
			end
		end)

		it("takes a Hidden Seed by node id, not by a clock position several sockets share", function()
			socketJewel(60735, undyingHate(15473, "Kurgal", { "Hidden Seed: 1234 @4" }))
			local notableId
			for nodeId, node in pairs(build.spec.nodes) do
				if node.type == "Notable" and node.conqueredBySocket == 60735 then
					notableId = nodeId
					break
				end
			end
			assert.are.equals(build.spec.tree.nodes[notableId].dn, build.spec.nodes[notableId].dn)
			local note = build.spec.nodes[notableId].conquestNote
			assert.is_truthy(note[1]:find("set for 4 o'clock,", 1, true))
			assert.is_truthy(note[2]:find("\"Hidden Seed: <value> @60735\"", 1, true))

			newBuild()
			socketJewel(60735, undyingHate(15473, "Kurgal", { "Hidden Seed: 1234 @60735" }))
			local picked = build.spec.tree.legion.nodeById[UndyingHate.notableId(notableId, 1234, "abyss")].dn
			assert.are.equals(picked, build.spec.nodes[notableId].dn)
		end)
	end)
end)
