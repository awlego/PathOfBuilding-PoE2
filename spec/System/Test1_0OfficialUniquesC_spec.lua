-- Official 1.0 patch notes, "Rebalanced Unique item" entries D-V and the trailing unique lines:
-- 1.0 (Preview) variants, their new lines and the unique-granted skill timings
local function findRaw(name)
	for _, list in pairs(data.uniques) do
		for _, text in ipairs(list) do
			if text:match("^" .. name:gsub("%p", "%%%0") .. "\n") then
				return text
			end
		end
	end
end

local function newItem(name, variant)
	local raw = findRaw(name)
	assert.is_not_nil(raw, name)
	local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
	if variant then
		item.variant = variant
		item:BuildAndParseRaw()
	end
	return item
end

local function activeLines(item)
	local lines = { }
	for _, list in ipairs({ item.implicitModLines, item.explicitModLines }) do
		for _, modLine in ipairs(list) do
			if item:CheckModLineVariant(modLine) then
				lines[modLine.line] = modLine
			end
		end
	end
	return lines
end

local function constantStat(skillId, statName, set)
	for _, stat in ipairs(data.skills[skillId].statSets[set or 1].constantStats) do
		if stat[1] == statName then
			return stat[2]
		end
	end
end

local newLines = {
	["Decree of Loyalty"] = { "(100-200)% increased Armour and Energy Shield" },
	["Doryani's Prototype"] = { "-(20-40)% to Lightning Resistance" },
	["Edyrn's Tusks"] = { "Cannot be Heavy Stunned while Sprinting", "Possessed by Spirit of the Boar" },
	["Enfolding Dawn"] = { "+(10-20)% to all Elemental Resistances" },
	["Glowswarm"] = { "Mana Flasks gain (0.3-0.5) charges per Second" },
	["Guiding Palm of the Eye"] = { "50% reduced Spirit" },
	["Guiding Palm of the Heart"] = { "50% reduced Spirit" },
	["Guiding Palm of the Mind"] = { "50% reduced Spirit" },
	["Palm of the Dreamer"] = { "100% reduced Spirit" },
	["Sacred Flame"] = { "50% reduced Spirit" },
	["Irongrasp"] = { "+100 to Strength" },
	["Immaculate Adherence"] = { "50% reduced maximum Divinity per Corrupted Item Equipped" },
	["Legionstride"] = { "20% increased Movement Speed while Sprinting", "100% increased Block chance while Sprinting" },
	["Meginord's Girdle"] = { "+(30-45)% to Cold Resistance", "Gain 10 Glory per second during Life Flask Effect", "Gain (5-30) Rage when a Life Flask ends if you have at least 200 Strength" },
	["Midnight Braid"] = { "+(10-15)% to all Elemental Resistances", "Gain Arcane Surge when you use a Mana Flask", "(30-40)% increased Mana Recovery from Flasks" },
	["Redflare Conduit"] = { "(80-100)% increased Evasion and Energy Shield", "+3 to Maximum Power Charges" },
	["Revered Resin"] = { "Life Flasks gain (0.3-0.5) charges per Second" },
	["Rathpith Globe"] = { "Non-Channelling Spells cost an additional 7% of your maximum Life", "Non-Channelling Skills have 1% increased Spell Critical Hit Chance per 100 maximum Life", "Non-Channelling Skills deal 7% increased Spell Damage per 100 maximum Life" },
	["Reverie"] = { "(60-70)% less Life Flask Recovery" },
	["Ryslatha's Coil"] = { "30% less minimum Physical Attack Damage" },
	["The Adorned"] = { "(13-127)% increased Effect of Jewel Socket Passive Skills\ncontaining Corrupted Magic Jewels" },
	["Belly of the Beast"] = { "Life Recovery from Flasks can Overflow Maximum Life" },
	["The Brass Dome"] = { "-(10-5)% to all Maximum Elemental Resistances" },
	["The Ordained"] = { "(100-150)% increased Physical Damage" },
	["Treefingers"] = { "Ignore Strength Requirement of Main Hand Weapon" },
	["Splinter of Lorrata"] = { "Poison you inflict is Necrotic" },
	["Keeper of the Arc"] = { "Runic Influx:" },
	["The Taming"] = { "Wind Skills which can be boosted by Elemental Ground Surfaces can be boosted by multiple Elemental Ground Surfaces" },
}

describe("Official 1.0 unique rebalances (D-V)", function()
	before_each(function()
		newBuild()
		-- ModCache.lua is regenerated after the 1.0 packages are merged; until then it can hold these lines as unparsed
		for line, cached in pairs(modLib.parseModCache) do
			if not cached[1] then
				modLib.parseModCache[line] = nil
			end
		end
	end)

	for name, lines in pairs(newLines) do
		it(name .. " has the official lines on its 1.0 (Preview) variant", function()
			local item = newItem(name)
			local list = item.variantList or item.versionList
			assert.are.equals("1.0 (Preview)", list[#list])
			local active = activeLines(item)
			for _, text in ipairs(lines) do
				local modLine = active[text]
				assert.is_not_nil(modLine, text)
				assert.is_nil(modLine.extra, text)
			end
		end)
	end

	it("keeps the old values on the older variants and drops the removed lines", function()
		assert.is_not_nil(activeLines(newItem("Decree of Loyalty", 1))["(200-300)% increased Armour and Energy Shield"])
		assert.is_nil(activeLines(newItem("Decree of Loyalty"))["(200-300)% increased Armour and Energy Shield"])
		assert.is_nil(activeLines(newItem("Edyrn's Tusks"))["50% reduced Slowing Potency of Debuffs on You"])
		assert.is_not_nil(activeLines(newItem("Edyrn's Tusks", 2))["50% reduced Slowing Potency of Debuffs on You"])
		assert.is_nil(activeLines(newItem("The Ordained"))["(150-250)% increased Physical Damage"])
		assert.is_nil(activeLines(newItem("Splinter of Lorrata"))["Any number of Poisons from this Weapon can affect a target at the same time"])
		assert.are.equals("Knight Armour", newItem("Irongrasp").baseName)
		assert.are.equals("Vagabond Armour", newItem("Irongrasp", 2).baseName)
		assert.are.equals("Linen Belt", newItem("Midnight Braid").baseName)
	end)

	it("halves the Spirit of the Shrine Sceptres", function()
		assert.are.equals(50, newItem("Sacred Flame").spiritValue)
		assert.are.equals(100, newItem("Sacred Flame", 1).spiritValue)
		assert.are.equals(0, newItem("Palm of the Dreamer").spiritValue)
	end)

	it("models the new Rathpith, Splinter and Reverie lines", function()
		local mods = modLib.parseMod("Non-Channelling Skills deal 7% increased Spell Damage per 100 maximum Life")
		assert.are.equals("Damage", mods[1].name)
		assert.are.equals(7, mods[1].value)
		mods = modLib.parseMod("Poison you inflict is Necrotic")
		assert.are.equals("PoisonCanStack", mods[1].name)
		mods = modLib.parseMod("65% less Life Flask Recovery")
		assert.are.equals("FlaskLifeRecovery", mods[1].name)
		assert.are.equals(-65, mods[1].value)
		mods = modLib.parseMod("Take 40% less Damage from Hits, gradually decreasing to 10% over 10 seconds before increasing back to 40%")
		assert.are.equals(-25, mods[1].value)
	end)

	it("Treefingers ignores the Strength requirement of the main hand weapon", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Torment Club
		]])
		build.itemsTab:AddDisplayItem()
		build.buildFlag = true
		runCallback("OnFrame")
		local before = build.calcsTab.mainOutput["StrRequirementsOnWeapon 1"]
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. findRaw("Treefingers"))
		build.itemsTab:AddDisplayItem()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.is_true((before or 0) > 0)
		assert.are.equals(0, build.calcsTab.mainOutput["StrRequirementsOnWeapon 1"])
	end)

	it("applies the official skill timing changes", function()
		assert.are.equals(650, constantStat("MoltenCrashPlayer", "additional_weapon_base_attack_time_ms"))
		assert.is_nil(constantStat("MoltenCrashPlayer", "total_attack_time_+_ms"))
		assert.are.equals(2500, constantStat("RighteousDescentPlayer", "additional_weapon_base_attack_time_ms"))
		assert.are.equals(1500, constantStat("StarbornOnslaughtPlayer", "additional_weapon_base_attack_time_ms"))
		assert.is_nil(constantStat("NightfallEmbraceTheFallPlayer", "total_attack_time_+_ms"))
		assert.are.equals(1500, data.skills.NightfallEmbraceTheFallPlayer.levels[20].attackTime)
		assert.are.equals(9, data.skills.CoilingBoltsPlayer.levels[20].critChance)
		assert.are.equals(2.4, data.skills.HisFoulEmergencePlayer.castTime)
		assert.is_nil(constantStat("HisFoulEmergencePlayer", "total_cast_time_+_ms"))
	end)

	it("renames the Radiant Grief upgrade base to Runemastered Lace Hood", function()
		assert.is_not_nil(data.itemBases["Runemastered Lace Hood"])
		assert.is_nil(data.itemBases["Runeforged Lace Hood"].implicit)
	end)
end)
