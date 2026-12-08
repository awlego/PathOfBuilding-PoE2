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
	["Keeper of the Arc"] = { "Runic Influx:", "Take 40% less Damage from Hits, gradually decreasing to 10% over 10 seconds before increasing back to 40%", "Take 10% less Damage over Time, gradually increasing to 40% over 10 seconds before decreasing again" },
	["Foxshade"] = { "+(80-120) to Evasion Rating", "20% increased Movement Speed when on Full Life" },
	["Quatl's Molt"] = { "+(17-31)% to Chaos Resistance" },
	["Gloomform"] = { "(100-150)% increased Evasion and Energy Shield", "Evasion Rating is doubled while Sprinting" },
	["The Biting Gale"] = { "While you have an Endurance Charge, all Hits against you are Deflected", "-10% to amount of Damage Prevented by Deflection", "Lose 1 Endurance Charge when you take Damage from a Deflected Hit" },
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
	-- official 1.0 notes (package p12/uniq-b)
	["Keelhaul"] = { "50% reduced Flask Life Recovery rate", "50% reduced Flask Mana Recovery rate", "Life Flasks gain (1-2) charges per Second", "Mana Flasks gain (1-2) charges per Second" },
	["Lifesprig"] = { "(5-10) Life Regeneration per second if you've used a Spell Recently", "After spending 200 Mana, your next Plant Skill will be Overgrown" },
	["Nebuloch"] = { "(40-75)% increased Critical Hit Chance", "Attacks consume an Endurance Charge to gain 150% of Damage as extra Chaos Damage" },
	["Pragmatism"] = { "(200-260)% increased Armour and Evasion", "+17% to Chaos Resistance", "+(1-3) Charm Slots", "Charms cannot be Used", "Grants Wildwood Empowerment Bonuses based on your Charms" },
	["The Pandemonius"] = { "Hits against Frozen Enemies treat Monster Elemental Resistance values as inverted", "+(50-100)% to Cold Resistance" },
	["Powertread"] = { "(15-20)% increased Movement Speed", "20% chance for Remnants to be Power Charge Remnants instead" },
	["Radiant Grief"] = { "+(25-35)% to Fire Resistance", "+(30-50) to maximum Life", "Increases and Reductions to Light Radius also apply to Ignite Magnitude" },
	["Rondel of Fragility"] = { "10% increased Skill Speed", "(12-15)% increased Critical Hit Chance", "(20-30)% increased Damage", "-10% to all Elemental Resistances" },
	["Surefooted Sigil"] = { "+(10-15) to Dexterity", "Skills which Leap into the air grant Agility when you land" },
	["Stone of Lazhwar"] = { "(20-30)% increased Mana Cost Efficiency", "+5% to Block Chance per 10% of maximum Mana you have", "Lose 5% of maximum Mana when you Block" },
	["Trampletoe"] = { "20% increased Movement Speed" },
	["The Dancing Mirage"] = { },
	["Titanrot Cataphract"] = { "Cannot be Light Stunned" },
	["Umbilicus Immortalis"] = { "(30-40)% increased Life Recovery from Flasks", "Undead Minions cannot be Killed", "Undead Minions deal 5% less Damage per 5% of maximum Life they have missing", "Life Flasks gain 0.5 charges per Second" },
	["Windscream"] = { "(15-20)% increased Movement Speed", "Whispers of Doom" },
	["Xoph's Blood"] = { "(10-20)% of Non-Fire Damage taken as Fire Damage", "Avatar of Fire" },
	["Zerphi's Serape"] = { "(210-270)% increased Evasion and Energy Shield", "Life Regeneration can Overflow maximum Life", "(-50-0)% less Life Regeneration Rate", "Lose 1% of maximum Life per second while you have a Soul", "(2-4)% increased Life Regeneration rate per Soul", "Soul Eater" },
	["Ligurium Talisman"] = { },
}

local grants = {
	["Birth of Fury"] = "FlamewalkerPlayer", ["Candlemaker"] = "CandlemakersIncineratePlayer", ["Gloomform"] = "ShadowIllusionPlayer",
	["The Infinite Pursuit"] = "BonespearFieldPlayer", ["Obern's Bastion"] = "BastionOfLightPlayer", ["Quatl's Molt"] = "SerpentBearerPlayer",
	["Thunderstep"] = "ThunderousImpactPlayer", ["Tidebreaker"] = "AnchorDropPlayer", ["Myris Uxor"] = "ExecutionerPlayer",
	["Alpha's Howl"] = "WerewolfPackPlayer", ["Idle Hands"] = "IdleHandsPlayer",
	["Keelhaul"] = "GeyserPlayer", ["Ligurium Talisman"] = "SelfSacrificePlayer", ["Nightscale"] = "SirensScalesPlayer",
	["Powertread"] = "PowerLeylinesPlayer", ["Rondel of Fragility"] = "EmpowerMedallionPlayer", ["The Dancing Mirage"] = "DancingMiragesPlayer",
	["Titanrot Cataphract"] = "StoneWardPlayer", ["The Pandemonius"] = "HeartOfIcePlayer",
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
			if name ~= "The Biting Gale" and name ~= "The Unborn Lich" then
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
		assert.is_nil(activeLines(item)["Runic Influx:"])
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

	it("models the new Biting Gale deflection, Runic Influx and total cast time lines", function()
		local mods = modLib.parseMod("While you have an Endurance Charge, all Hits against you are Deflected")
		assert.are.equals("AllHitsDeflected", mods[1].name)
		mods = modLib.parseMod("Take 40% less Damage from Hits, gradually decreasing to 10% over 10 seconds before increasing back to 40%")
		assert.are.equals("DamageTakenWhenHit", mods[1].name)
		assert.are.equals(-25, mods[1].value)
		mods = modLib.parseMod("Take 10% less Damage over Time, gradually increasing to 40% over 10 seconds before decreasing again")
		assert.are.equals(-25, mods[1].value)
		mods = modLib.parseMod("+0.1 to total Spell Cast Time")
		assert.are.equals("TotalCastTime", mods[1].name)
		assert.are.equals(0.1, mods[1].value)
	end)

	it("Biting Gale always deflects with an Endurance Charge and Valour adds more Armour and Evasion", function()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. findRaw("The Biting Gale"))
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
