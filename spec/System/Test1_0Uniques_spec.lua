-- The 1.0 patch notes' "Unique Item Changes": every reworked unique has a final "1.0 (Preview)" variant.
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
	return item, raw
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

-- Every line the 1.0 notes add (or change) must parse; granted skills must resolve to the preview skills.
local newLines = {
	["Ab Aeterno"] = { "30% increased Movement Speed" },
	["Birth of Fury"] = { "You cannot be inflicted with Flammability", "25% of Armour also applies to Fire Damage", "+(40-60) to Armour" },
	["The Infinite Pursuit"] = { "(10-20)% increased Critical Hit Chance for Hazards", "50% increased Critical Damage Bonus for Hazards", "15% increased Movement Speed" },
	["The Knight-errant"] = { "You gain 1 Valour per metre you move", "Valour replaces Rage, and each point grants 1% more Armour and Evasion, up to a maximum of 40% more", "Alternating every 5 seconds:", "+(30-50) to Stun Threshold and Ailment Threshold" },
	["Thunderstep"] = { "(80-100)% increased Evasion Rating", "+(10-15) to Dexterity", "(15-25)% increased Movement Speed" },
	["Candlemaker"] = { "(30-50)% increased Fire Damage" },
	["Doedre's Tenure"] = { "+0.1 to total Spell Cast Time" },
	["Empire's Grasp"] = { "Knocking Back enemies with Fully Broken Armour inflicts Sundered Armour" },
	["Killjoy"] = { "(70-100)% increased Evasion and Energy Shield", "+(60-90) to maximum Life", "Gain (25-35) Life per enemy killed" },
	["Nightscale"] = { "(30-40)% increased Critical Hit Chance" },
	["Blood Price"] = { "Attacks gain Added Physical Damage equal to (25-33)% of their Life Cost", "You have Blood Magic", "+(180-220) to maximum Life" },
	["Corona of the Red Sun"] = { "(5-15)% of Physical Attack Damage against Ignited Enemies Leeched as Life", "Life Leech recovers based on your Fire damage as well as Physical damage" },
	["Keeper of the Arc"] = { "Runic Surge:", "Take 40% less Damage from Hits, gradually decreasing to 10% over a duration before increasing back to 40%", "Take 10% less Damage over Time, gradually increasing to 40% over 10 seconds before decreasing again" },
	["Foxshade"] = { "+(80-120) to Evasion Rating", "20% increased Movement Speed when on Full Life" },
	["Quatl's Molt"] = { "+(17-31)% to Chaos Resistance" },
	["Gloomform"] = { "(100-150)% increased Evasion and Energy Shield", "Evasion Rating is doubled while Sprinting" },
	["Biting Gale"] = { "While you have an Endurance Charge, all Hits against you are Deflected", "10% reduced amount of Damage prevented by Deflection", "Lose 1 Endurance Charge when you take Damage from a Deflected Hit" },
	["Coward's Legacy"] = { "5% increased Movement Speed", "You are Cursed with Despair", "You are always considered to be on Low Life" },
	["Headhunter"] = { "+(10-20) to Strength", "+(10-20) to Dexterity" },
	["Blackflame"] = { "Withered you inflict also increases Fire Hit Damage taken by Enemies" },
	["Icefang Orbit"] = { "(25-35)% increased Magnitude of Poison you inflict" },
	["Seed of Cataclysm"] = { "(25-40)% increased Critical Hit Chance for Spells" },
	["The Taming"] = { "Wind Skills have (25-50)% chance to count as being Empowered by Ignited Ground", "Wind Skills have (25-50)% chance to count as being Empowered by Chilled Ground" },
	["Venopuncture"] = { "Bleeding Enemies you kill with Hits Shatter" },
	["The Ordained"] = { "+(3-7)% to Critical Hit Chance" },
	["Tangletongue"] = { "+(4-6)% to Critical Hit Chance" },
	["The Sentry"] = { "Ignites you inflict deal Damage 10% faster for each Ignite you've inflicted Recently, up to a maximum of 200% faster", "+(20-30)% to Fire Resistance" },
	["Tidebreaker"] = { "(140-180)% increased Physical Damage" },
	["Redemption"] = { "Gain 1 Explosive Rhythm every (1-2) times you use a Grenade Skill" },
	["Runeseeker's Call"] = { "100% increased effect of Socketed Runes" },
	["The Unborn Lich"] = { "(40-50)% increased Pin buildup" },
	["Myris Uxor"] = { },
	["Obern's Bastion"] = { },
	["Edyrn's Tusks"] = { },
	-- the notes' "Polar Eye", "Ezomyr's Glory" and "The Wasted Hours"
	["Alpha's Howl"] = { "+60 to Spirit", "Packleader" },
	["Ezomyte Peak"] = { "+(100-160) to Stun Threshold", "(15-25)% increased Area of Effect" },
	["Idle Hands"] = { "12% increased Skill Speed while on Full Mana" },
}

local grants = {
	["Birth of Fury"] = "FlamewalkerPlayer", ["Candlemaker"] = "CandlemakersIncineratePlayer", ["Gloomform"] = "ShadowIllusionPlayer",
	["The Infinite Pursuit"] = "BoneSpearThicketPlayer", ["Obern's Bastion"] = "BastionOfLightPlayer", ["Quatl's Molt"] = "VenomousSerpentPlayer",
	["Thunderstep"] = "ThunderousImpactPlayer", ["Tidebreaker"] = "PlummetingAnchorPlayer", ["Myris Uxor"] = "ExecutionerPlayer",
	["Alpha's Howl"] = "WerewolfPackPlayer", ["Idle Hands"] = "IdleHandsPlayer",
}

describe("1.0 unique changes (preview)", function()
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
		it(name .. " parses its new lines on the 1.0 (Preview) variant", function()
			local item = newItem(name)
			if name ~= "Biting Gale" and name ~= "The Unborn Lich" then
				assert.are.equals("1.0 (Preview)", item.variantList[#item.variantList])
				assert.are.equals(#item.variantList, item.variant)
			end
			local active = activeLines(item)
			for _, text in ipairs(lines) do
				local modLine = active[text]
				assert.is_not_nil(modLine, text)
				assert.is_nil(modLine.extra, text)
			end
		end)
	end

	for name, skillId in pairs(grants) do
		it(name .. " grants " .. skillId, function()
			local item = newItem(name)
			local found
			for _, mod in ipairs(item.modList or item.slotModList[1]) do
				if mod.name == "ExtraSkill" and mod.value.skillId == skillId then
					found = mod.value
				end
			end
			assert.is_not_nil(found)
			assert.is_not_nil(data.skills[skillId])
			assert.is_true(data.skills[skillId].fromItem)
		end)
	end

	it("keeps the 0.5 numbers on the older variants", function()
		local item = newItem("Ab Aeterno", 3)
		assert.is_not_nil(activeLines(item)["(15-30)% increased Movement Speed"])
		assert.is_nil(activeLines(item)["30% increased Movement Speed"])
		item = newItem("Foxshade", 1)
		assert.is_not_nil(activeLines(item)["+(50-70) to Evasion Rating"])
		item = newItem("Birth of Fury", 2)
		assert.is_not_nil(activeLines(item)["Drop Ignited Ground while moving, which lasts 8 seconds and Ignites as though dealing Fire Damage equal to 10% of your maximum Life"])
		assert.is_nil(activeLines(item)["You cannot be inflicted with Flammability"])
		item = newItem("Keeper of the Arc", 3)
		assert.is_not_nil(activeLines(item)["Take 40% less Damage over time"])
		assert.is_nil(activeLines(item)["Runic Surge:"])
	end)

	it("drops the lines the notes removed from the 1.0 variant", function()
		assert.is_nil(activeLines(newItem("Edyrn's Tusks"))["50% chance to inflict Bleeding on Hit"])
		assert.is_nil(activeLines(newItem("Empire's Grasp"))["(10-20)% increased Global Physical Damage"])
		assert.is_nil(activeLines(newItem("Venopuncture"))["(10-20)% chance to inflict Bleeding on Hit"])
		assert.is_nil(activeLines(newItem("Myris Uxor"))["100% increased Culling Strike Threshold"])
		assert.is_nil(activeLines(newItem("The Knight-errant"))["Iron Reflexes"])
		assert.is_nil(activeLines(newItem("Idle Hands"))["25% increased Attack Speed while on Full Mana"])
		assert.is_nil(activeLines(newItem("Alpha's Howl"))["+100 to Spirit"])
		assert.is_nil(activeLines(newItem("Ezomyte Peak"))["(10-20)% increased Area of Effect"])
	end)

	it("models the new Biting Gale deflection, Runic Surge and total cast time lines", function()
		local mods = modLib.parseMod("While you have an Endurance Charge, all Hits against you are Deflected")
		assert.are.equals("AllHitsDeflected", mods[1].name)
		mods = modLib.parseMod("Take 40% less Damage from Hits, gradually decreasing to 10% over a duration before increasing back to 40%")
		assert.are.equals("DamageTakenWhenHit", mods[1].name)
		assert.are.equals(-25, mods[1].value)
		mods = modLib.parseMod("Take 10% less Damage over Time, gradually increasing to 40% over 10 seconds before decreasing again")
		assert.are.equals(-25, mods[1].value)
		mods = modLib.parseMod("+0.1 to total Spell Cast Time")
		assert.are.equals("TotalCastTime", mods[1].name)
		assert.are.equals(0.1, mods[1].value)
	end)

	it("Biting Gale always deflects with an Endurance Charge and Valour adds more Armour and Evasion", function()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. findRaw("Biting Gale"))
		build.itemsTab:AddDisplayItem()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. findRaw("The Knight-errant"))
		build.itemsTab:AddDisplayItem()
		build.configTab.input.useEnduranceCharges = true
		build.configTab.input.multiplierValour = 20
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local output, env = build.calcsTab.mainOutput, build.calcsTab.mainEnv
		assert.are.equals(100, output.DeflectChance)
		assert.are.near(1.2, env.player.modDB:More(nil, "Armour"), 0.001)
		assert.are.near(1.2, env.player.modDB:More(nil, "Evasion"), 0.001)
	end)
	it("Blood Price pays Attack costs with Life and adds that cost as Physical Damage", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Ironhead Spear
			Adds 2 to 4 Physical Damage
		]])
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Twister 20/0  1")
		local groupIndex = #build.skillsTab.socketGroupList
		build.mainSocketGroup = groupIndex
		build.calcsTab.input.skill_number = groupIndex
		build.buildFlag = true
		runCallback("OnFrame")
		local before = build.calcsTab.mainOutput.MainHand.PhysicalMinBase
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. findRaw("Blood Price"))
		build.itemsTab:AddDisplayItem()
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		assert.is_true(output.LifeHasCost)
		assert.is_true(output.LifeCost > 0)
		-- 33% of the Life Cost, scaled by the skill's damage effectiveness like any other added damage
		assert.is_true(output.MainHand.PhysicalMinBase >= before + math.floor(output.LifeCost * 0.33))
	end)

	it("Myris Uxor's Executioner buff carries the Culling Strike Threshold", function()
		assert.are.equals("CullPercent", data.skills.ExecutionerPlayer.statSets[1].baseMods[1].name)
		assert.are.equals(100, data.skills.ExecutionerPlayer.statSets[1].baseMods[1].value)
	end)
end)
