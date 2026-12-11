-- Cadigan's Epiphany, the 1.0 gloves rune that destroys the item's augment sockets to create a Jewel Socket
describe("TestCadigansEpiphany", function()
	before_each(function()
		newBuild()
	end)

	local function equipGloves(runes)
		local raw = "Rarity: RARE\nEpiphany Test\nStocky Mitts\nQuality: 0\nSockets: S S"
		for _, rune in ipairs(runes) do
			raw = raw .. "\nRune: " .. rune
		end
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		local item = build.itemsTab.displayItem
		item:UpdateRunes()
		item:BuildAndParseRaw()
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Gloves"]:SetSelItemId(item.id)
		-- what choosing the gloves in the slot's dropdown does: show the jewel sockets they have
		build.itemsTab:PopulateSlots()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.itemsTab.items[item.id]
	end

	local function socketJewel(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		local jewel = build.itemsTab.displayItem
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Gloves Jewel Socket 1"]:SetSelItemId(jewel.id)
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local jewelRaw = "Rarity: MAGIC\nRuby\n+40 to maximum Life"

	it("gives the gloves a Jewel Socket whose jewel applies", function()
		local plain = equipGloves({ "Desert Rune", "None" })
		assert.are.equals(0, plain:GetJewelSocketCount())
		assert.is_false(build.itemsTab.slots["Gloves Jewel Socket 1"]:IsShown())

		local gloves = equipGloves({ "Cadigan's Epiphany", "None" })
		assert.are.equals(1, gloves:GetJewelSocketCount())
		assert.is_true(build.itemsTab.slots["Gloves Jewel Socket 1"]:IsShown())
		assert.is_false(build.itemsTab.slots["Gloves Jewel Socket 2"]:IsShown())
		local life = build.calcsTab.mainEnv.player.modDB:Sum("BASE", nil, "Life")
		socketJewel(jewelRaw)
		assert.are.equals(life + 40, build.calcsTab.mainEnv.player.modDB:Sum("BASE", nil, "Life"))
	end)

	it("drops the other augments' modifiers", function()
		local gloves = equipGloves({ "Desert Rune", "Cadigan's Epiphany" })
		assert.are.equals(1, #gloves.runeModLines)
		assert.are.equals("Destroys all Augment Sockets on the item to create a Jewel Socket", gloves.runeModLines[1].line)
		-- the line parses, so it is not shown as unsupported
		assert.are.equals("AugmentSocketsToJewelSocket", gloves.runeModLines[1].modList[1].name)
		assert.is_nil(gloves.runeModLines[1].extra)
	end)

	it("keeps the Jewel Socket after a save and reload of the gloves", function()
		local gloves = equipGloves({ "Cadigan's Epiphany", "None" })
		local reloaded = new("Item"):Item(gloves:BuildRaw())
		assert.are.equals(1, reloaded:GetJewelSocketCount())
		assert.are.equals(0, reloaded.jewelSocketCount)
	end)
end)
