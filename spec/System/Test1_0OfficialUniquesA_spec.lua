-- The official English 1.0 notes, reworked uniques Aerisvane's Wings to Infernoclasp (package p12/uniq-a).
-- Every reworked unique has its 1.0 stats on a final "1.0 (Preview)" variant.
local function findRaw(name)
	for _, list in pairs(data.uniques) do
		for _, text in ipairs(list) do
			if text:match("^" .. name:gsub("%p", "%%%0") .. "\r?\n") then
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

-- name = { variant label, lines that must parse, lines that stay display-only (unsupported), lines that must be gone }
local items = {
	["Aerisvane's Wings"] = {
		parsed = { "(80-120)% increased Armour and Evasion", "(8-14)% increased Attack Speed", "(80-100)% increased Armour Break Duration" },
		unsupported = { "Gain Deflection Rating equal to 100% of missing Armour", "Break your Armour equal to 1% of Physical Damage you deal with Hits",
			"You have Divine Strikes while your Armour is Fully Broken", "Hits against you Break Armour equal to (40-60)% of Physical Damage" },
		gone = { "+(20-30) to Intelligence", "Decimating Strike", "(50-70)% increased Armour and Evasion" },
	},
	["Apron of Emiran"] = {
		parsed = { "(100-150)% increased Evasion and Energy Shield", "+(50-60) to maximum Life", "Bleeding you inflict is Aggravated" },
		skill = "GuillotinePlayer",
	},
	["Ashrend"] = { parsed = { "+(30-40)% to Fire Resistance", "+(10-20) to Strength" }, skill = "OakswornFlamePlayer" },
	["Beetlebite"] = {
		parsed = { "(15-20)% increased Movement Speed", "Adds (5-7) to (10-14) Physical Damage to Attacks" },
		unsupported = { "50% chance to Knock Back Bleeding Enemies with Hits" },
		gone = { "100% increased Thorns damage", "(20-30)% increased Movement Speed" },
		skill = "BeetleSwarmPlayer",
	},
	["Bloodbarrier"] = {
		unsupported = { "Inflict Corrupted Blood equal to 200% of your maximum Life when you Block",
			"Deal Physical Damage equal to 5% of target's Corrupted Blood when inflicting Parried" },
		gone = { "Inflict Corrupted Blood for 5 seconds on Block, dealing 50% of" },
	},
	["Blueflame Bracers"] = {
		parsed = { "(120-160)% increased Armour and Energy Shield", "+(20-30)% to Fire Resistance", "+(20-30)% to Cold Resistance" },
		gone = { "+20 to maximum Energy Shield" },
		skill = "FrostflamePlayer",
	},
	["Briskwrap"] = {
		parsed = { "(60-100)% increased Evasion Rating", "Gain Deflection Rating equal to (20-30)% of Evasion Rating" },
		unsupported = { "Every 3 seconds, Consume a Corpse in your Presence", "Gain (1-3) Life Flask Charges when you Consume a Corpse",
			"Gain (1-3) Mana Flask Charges when you Consume a Corpse", "25% chance to gain a Frenzy Charge when you Consume a Corpse" },
		gone = { "(40-60)% increased Flask Life Recovery rate" },
	},
	["Candlemaker"] = { parsed = { "(30-50)% increased Fire Damage" }, skill = "CandlemakersIncineratePlayer" },
	["Deathblow"] = {
		parsed = { "Culling Strike" },
		unsupported = { "Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies", "Maximum 100 Reaper's Touch" },
	},
	["Dustbloom"] = {
		parsed = { "(10-50)% increased Recoup Speed", "(10-50)% increased Life and Mana Regeneration Rate", "(10-50)% increased Flask Recovery rate",
			"(10-50)% increased Energy Shield Recharge Rate", "(100-150)% increased Evasion Rating" },
		unsupported = { "Lose all Fragile Regrowth when Hit to Recover 10% of maximum Life and Mana per Fragile Regrowth over 4 seconds" },
		gone = { "0.5% of maximum Life Regenerated per second per Fragile Regrowth" },
	},
	["The Everlasting Gaze"] = { parsed = { "(4-6) Life Regeneration per second", "Zealot's Oath" }, skill = "BlessingOfLunarisPlayer" },
	["Forgotten Warden"] = { parsed = { "(150-200)% increased Evasion and Energy Shield" }, gone = { "(200-300)% increased Evasion and Energy Shield" } },
	["Gloomform"] = {
		parsed = { "Enemies in your Presence are Blinded", "(100-150)% increased Evasion and Energy Shield" },
		gone = { "You have a Smoke Cloud around you while stationary" },
		skill = "ShadowIllusionPlayer",
	},
	["Hinekora's Sight"] = {
		parsed = { "+(500-1000) to Accuracy Rating", "+(500-1000) to Evasion Rating" },
		unsupported = { "Attack Critical Hits are Inevitable" },
		gone = { "Grants Skill: Level (1-20) Future-Past" },
	},
	["Icetomb"] = {
		parsed = { "(120-160)% increased Armour and Energy Shield", "+(60-100) to maximum Mana", "+75% to Cold Resistance" },
		gone = { "Gain Cold Thorns Damage equal to (10-18)% of your maximum Mana" },
		skill = "ArcticTombPlayer",
	},
	["Igniferis"] = {
		unsupported = { "Every 4 seconds, Recover 4 Life for every 0.5 Life Recovery per second from Regeneration" },
		gone = { "Every 4 seconds, Recover 1 Life for every 0.2 Life Recovery per second from Regeneration" },
		skill = "WarmthPlayer",
	},
	["Molten Tenet"] = {
		parsed = { "+(10-20) to Strength", "+(25-50)% to Fire Resistance", "(25-50)% of Armour also applies to Fire Damage", "Gain 10% of Physical Damage as Extra Fire Damage" },
	},
}

describe("1.0 official reworked uniques (Aerisvane's Wings to Infernoclasp)", function()
	before_each(function()
		newBuild()
		-- ModCache.lua is regenerated after the 1.0 packages are merged; until then it can hold stale parses of these lines
		for line in pairs(modLib.parseModCache) do
			modLib.parseModCache[line] = nil
		end
	end)

	for name, spec in pairs(items) do
		it(name .. " has the official lines on its 1.0 (Preview) variant", function()
			local item = newItem(name)
			if name ~= "Molten Tenet" then
				assert.are.equals("1.0 (Preview)", item.variantList[#item.variantList])
				assert.are.equals(#item.variantList, item.variant)
			end
			local active = activeLines(item)
			for _, text in ipairs(spec.parsed or { }) do
				assert.is_not_nil(active[text], text)
				assert.is_nil(active[text].extra, text)
			end
			for _, text in ipairs(spec.unsupported or { }) do
				assert.is_not_nil(active[text], text)
			end
			for _, text in ipairs(spec.gone or { }) do
				assert.is_nil(active[text], text)
			end
			if spec.skill then
				local found
				for _, mod in ipairs(item.modList or item.slotModList[1]) do
					if mod.name == "ExtraSkill" and mod.value.skillId == spec.skill then
						found = true
					end
				end
				assert.is_true(found, spec.skill)
				assert.is_true(data.skills[spec.skill].fromItem)
			end
		end)
	end

	it("Byrnabas has Lightning and Cold 1.0 variants granting Storm Caster", function()
		local item = newItem("Byrnabas")
		assert.are.equals("1.0 (Preview): Cold", item.variantList[#item.variantList])
		local cold = activeLines(item)
		assert.is_not_nil(cold["+(30-40)% to Cold Resistance"])
		assert.is_nil(cold["+(30-40)% to Lightning Resistance"])
		assert.is_nil(cold["Storm Skills have +1 to Limit"].extra)
		item = newItem("Byrnabas", #item.variantList - 1)
		local lightning = activeLines(item)
		assert.is_not_nil(lightning["+(30-40)% to Lightning Resistance"])
		assert.is_nil(lightning["+(30-40)% to Cold Resistance"])
		local found
		for _, mod in ipairs(item.modList or item.slotModList[1]) do
			if mod.name == "ExtraSkill" and mod.value.skillId == "StormCasterPlayer" then
				found = true
			end
		end
		assert.is_true(found)
	end)

	it("Beetlebite's 1.0 variant uses the Threaded Shoes base", function()
		assert.are.equals("Threaded Shoes", newItem("Beetlebite").baseName)
		assert.are.equals("Velour Shoes", newItem("Beetlebite", 1).baseName)
	end)

	it("keeps the 0.5 lines on the older variants", function()
		assert.is_not_nil(activeLines(newItem("Aerisvane's Wings", 1))["Decimating Strike"])
		assert.is_not_nil(activeLines(newItem("Icetomb", 1))["Gain Cold Thorns Damage equal to (10-18)% of your maximum Mana"])
		assert.is_not_nil(activeLines(newItem("Gloomform", 2))["You have a Smoke Cloud around you while stationary"])
		assert.is_not_nil(activeLines(newItem("Hinekora's Sight", 1))["Grants Skill: Level (1-20) Future-Past"])
	end)

	it("parses Recoup Speed into RecoupSpeed", function()
		local mods = modLib.parseMod("30% increased Recoup Speed")
		assert.are.equals("RecoupSpeed", mods[1].name)
		assert.are.equals(30, mods[1].value)
	end)
end)
