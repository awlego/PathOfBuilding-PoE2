-- Official 1.0.0 patch notes, Item Changes (spell gem level affixes, socketables, Aldur's Legacy runes)
describe("Test1_0OfficialItemsA", function()
	before_each(function()
		newBuild()
	end)

	local function maxRollableLevel(base, pattern)
		local best = 0
		for _, mod in pairs(data.itemMods.Item) do
			local line = mod[1]
			if type(line) == "string" and line:match(pattern) then
				for i, key in ipairs(mod.weightKey or { }) do
					if key == base and mod.weightVal[i] > 0 then
						assert.are.equals("Prefix", mod.type)
						local high = tonumber(line:match("%-(%d+)%) to Level") or line:match("^%+(%d+) to Level"))
						best = math.max(best, high)
					end
				end
			end
		end
		return best
	end

	it("caps spell gem level affixes on staves, wands and foci and makes them prefixes", function()
		assert.are.equals(4, maxRollableLevel("staff", "to Level of all Spell Skills$"))
		assert.are.equals(5, maxRollableLevel("staff", "to Level of all Fire Spell Skills$"))
		assert.are.equals(3, maxRollableLevel("wand", "to Level of all Spell Skills$"))
		assert.are.equals(4, maxRollableLevel("wand", "to Level of all Cold Spell Skills$"))
		assert.are.equals(1, maxRollableLevel("focus", "to Level of all Spell Skills$"))
		-- amulets keep their suffix tiers
		assert.are.equals("Suffix", data.itemMods.Item.GlobalSpellGemsLevel3.type)
	end)

	it("applies the official rune and idol values", function()
		local runes = data.itemMods.Runes
		assert.are.equals("20% of Damage taken from Hits bypasses Energy Shield if Energy Shield is below half", runes["Legacy of The Unleashed"]["body armour"][1])
		assert.are.equals("66% reduced Slowing Potency of Debuffs on You", runes["Legacy of Wanderlust"].boots[1])
		assert.are.equals("Use a Random Charm when you Deflect a Hit", runes["Legacy of Elevore"].helmet[1])
		assert.are.equals("+10 to Strength", runes["Legacy of Spiteful Floret"].talisman.bonded[1])
		assert.are.equals("60% less Mana Regeneration Rate", runes["Warding Rune of Equinox"].caster[1])
		assert.are.equals("Flasks gain 0.3 charges per Second", runes["Idol of Maxarius"].sceptre[1])
		assert.are.equals("Poisons you inflict deal Damage 10% slower", runes["Idol of Thruldana"].weapon[2])
		assert.are.equals(1, runes["Soul Core of Quipolatl"].weapon.limit)
		assert.is_true(runes["Legacy of Hoghunt"]["two hand mace"].isSocketBound)
		assert.is_true(runes["Astrid's Creativity"].armour.isSocketBound)
		assert.is_not_nil(runes["Legacy of Eyes of the Runefather"])
		assert.is_nil(runes["Legacy of the Runefather's Eye"])
		assert.is_not_nil(runes["Rune of Liberation"])
	end)

	it("parses slower poison damage", function()
		local modList = modLib.parseMod("Poisons you inflict deal Damage 10% slower")
		assert.are.equals("PoisonSlower", modList[1].name)
		assert.are.equals(10, modList[1].value)
	end)

	it("keeps Aldur's Legacy runes out of their own unique and out of tattoo slots", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			Rarity: UNIQUE
			Hoghunt
			Felled Greatclub
			Sockets: S
			Implicits: 0
		]])
		local item = build.itemsTab.displayItem
		local names = { }
		for _, rune in ipairs(build.itemsTab:GetValidRunesForItem(item)) do
			names[rune.name] = true
		end
		assert.is_nil(names["Legacy of Hoghunt"])
		assert.is_true(names["Legacy of Brain Rattler"])
	end)
end)
