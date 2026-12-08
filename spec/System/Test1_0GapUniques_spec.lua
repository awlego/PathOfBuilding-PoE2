-- 1.0 unique gap-fill (package p13/uniqgap): Winter's Bite, the unique lines that used to be display-only, and the
-- item-granted skills whose tooltips poe2db now shows (Guillotine, Blessing of Lunaris, Geyser, Arctic Tomb)
local function findRaw(name)
	for _, list in pairs(data.uniques) do
		for _, text in ipairs(list) do
			if text:match("^" .. name:gsub("%p", "%%%0") .. "\r?\n") then
				return text
			end
		end
	end
end

-- ModCache.lua is regenerated after the merge; until then drop its stale entries for the lines this package parses
local staleKeys = { "freezes enemies that are on full life", "critical hits are inevitable", "missing armour", "break your armour",
	"divine strikes", "break armour equal to", "overkill", "consume a corpse", "knock back bleeding", "life flask also applies",
	"cannot die while affected", "corrupted blood", "reaper's touch", "fragile regrowth", "divinity", "glory per second",
	"rage when a life flask ends", "as guard for", "spirit of the boar" }
for line in pairs(modLib.parseModCache) do
	for _, key in ipairs(staleKeys) do
		if line:lower():find(key, 1, true) then
			modLib.parseModCache[line] = nil
			break
		end
	end
end

local function parse(line)
	local mods, extra = modLib.parseMod(line)
	assert.is_nil(extra, line)
	return mods
end

describe("Test1_0GapUniques", function()
	before_each(function()
		newBuild()
	end)

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function equip(name, extraLines)
		local raw = findRaw(name)
		assert.is_not_nil(raw, name)
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. raw .. (extraLines or ""))
		build.itemsTab:AddDisplayItem()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function selectSkill(id)
		for index, group in ipairs(build.skillsTab.socketGroupList) do
			for _, gem in ipairs(group.gemList) do
				if gem.gemData and gem.gemData.grantedEffect.id == id or gem.grantedEffect and gem.grantedEffect.id == id then
					build.mainSocketGroup = index
					build.buildFlag = true
					runCallback("OnFrame")
					return group
				end
			end
		end
	end

	it("adds Winter's Bite with its game-data lines", function()
		local raw = findRaw("Winter's Bite")
		assert.is_not_nil(raw)
		local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
		assert.are.equals("Glass Shank", item.baseName)
		for _, modLine in ipairs(item.explicitModLines) do
			assert.is_nil(modLine.extra, modLine.line)
		end
		local freeze = parse("Freezes Enemies that are on Full Life")
		assert.are.equals("EnemyFreezeChance", freeze[1].name)
		assert.are.equals(100, freeze[1].value)
	end)

	it("parses the formerly display-only reworked unique lines", function()
		assert.are.equals("InevitableCriticalHits", parse("Attack Critical Hits are Inevitable")[1].name)
		assert.are.equals(ModFlag.Attack, parse("Attack Critical Hits are Inevitable")[1].flags)
		assert.are.equals("OverkillSplashPercent", parse("Deal 30% of Overkill damage to enemies within 2 metres of the enemy killed")[1].name)
		assert.are.equals("EnemyKnockbackChance", parse("50% chance to Knock Back Bleeding Enemies with Hits")[1].name)
		assert.are.equals("FlasksApplyToMinion", parse("Your Life Flask also applies to your Minions")[1].name)
		assert.are.equals("CullPercent", parse("Lose 1 Reaper's Touch when you Hit a Normal or Magic target to give that Hit Culling Strike and infinite Culling Strike threshold")[1].name)
		assert.are.equals("GuardFromRunicWardOnFlaskEnd", parse("Lose 50% of Current Runic Ward when Effect ends to gain 200% of that amount as Guard for 10 seconds")[1].name)
		assert.are.equals(100, parse("Lose 50% of Current Runic Ward when Effect ends to gain 200% of that amount as Guard for 10 seconds")[1].value)
		assert.are.equals("GloryPerSecond", parse("Gain 10 Glory per second during Life Flask Effect")[1].name)
		assert.are.equals("Condition:CanGainRage", parse("Gain 20 Rage when a Life Flask ends if you have at least 200 Strength")[1].name)
		assert.are.equals("PossessedBySpirit", parse("Possessed by Spirit of the Boar")[1].name)
		for _, line in ipairs({
			"Inflict Corrupted Blood equal to 200% of your maximum Life when you Block",
			"Deal Physical Damage equal to 5% of target's Corrupted Blood when inflicting Parried",
			"Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies",
			"Convert 100% of maximum Energy Shield to maximum Divinity",
			"Skills Cost Divinity instead of Mana or Life",
			"25% chance to gain a Frenzy Charge when you Consume a Corpse",
		}) do
			parse(line)
		end
	end)

	it("turns Briskwrap's periodic Corpse consumption into Flask charges per second", function()
		build.configTab.input.customMods = "Every 3 seconds, Consume a Corpse in your Presence\nGain 3 Life Flask Charges when you Consume a Corpse"
		recalc()
		local env = build.calcsTab.mainEnv
		assert.are.near(1, env.player.modDB:Sum("BASE", nil, "LifeFlaskChargesGenerated"), 0.001)
	end)

	it("recovers Dustbloom's Fragile Regrowth over 4 seconds after being Hit", function()
		build.configTab.input.customMods = "Lose all Fragile Regrowth when Hit to Recover 10% of maximum Life and Mana per Fragile Regrowth over 4 seconds"
		build.configTab.input.multiplierFragileRegrowth = 4
		recalc()
		local before = build.calcsTab.mainOutput.LifeRegenRecovery
		build.configTab.input.conditionBeenHitRecently = true
		recalc()
		local output = build.calcsTab.mainOutput
		-- 4 stacks x 10% over 4 seconds = 10% of maximum Life per second
		assert.are.near(before + output.Life * 0.10, output.LifeRegenRecovery, 0.5)
	end)

	it("gives Aerisvane's Wings Deflection from Armour you Broke on yourself", function()
		build.configTab.input.customMods = "+1000 to Armour\nGain Deflection Rating equal to 100% of missing Armour\nBreak your Armour equal to 1% of Physical Damage you deal with Hits\nYou have Divine Strikes while your Armour is Fully Broken"
		recalc()
		local armour = build.calcsTab.mainOutput.Armour
		local deflection = build.calcsTab.mainOutput.DeflectionRating
		build.configTab.input.ownArmourBrokenPercent = 40
		recalc()
		local output = build.calcsTab.mainOutput
		assert.are.equals(round(armour * 0.4), output.MissingArmour)
		assert.are.equals(armour - output.MissingArmour, output.Armour)
		assert.are.near(deflection + output.MissingArmour, output.DeflectionRating, 1)
		assert.is_nil(build.calcsTab.mainEnv.player.modDB.conditions["DivineStrikes"])
		build.configTab.input.ownArmourBrokenPercent = 100
		recalc()
		assert.are.equals(0, build.calcsTab.mainOutput.Armour)
		assert.is_true(build.calcsTab.mainEnv.player.modDB:Flag(nil, "Condition:DivineStrikes"))
	end)

	it("deals Trampletoe's Overkill share from the killing Hit", function()
		build.skillsTab:PasteSocketGroup("Slot: Weapon 1\nArc 20/0  1\n")
		build.configTab.input.customMods = "Deal 30% of Overkill damage to enemies within 2 metres of the enemy killed"
		build.configTab.input.overkillPercentOfHit = 50
		recalc()
		local output = build.calcsTab.mainOutput
		assert.is_true(output.AverageHit > 0)
		assert.are.near(output.AverageHit * 0.5 * 0.3, output.OverkillSplashDamage, 0.01)
	end)

	it("grants Olroth's Resolve's Guard from Runic Ward", function()
		build.configTab.input.customMods = "+1000 to Runic Ward\nLose 50% of Current Runic Ward when Effect ends to gain 200% of that amount as Guard for 10 seconds"
		recalc()
		local output = build.calcsTab.mainOutput
		assert.is_true(output.Ward > 0)
		assert.are.equals(100, output.sharedGuardAbsorbRate)
		assert.are.near(output.Ward, output.sharedGuardAbsorb, 1)
	end)

	it("makes Hinekora's Sight's Attack Critical Hits Inevitable", function()
		local raw = findRaw("Hinekora's Sight")
		local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
		assert.are.equals("1.0 (Preview)", item.variantList[item.variant])
		local found
		for _, mod in ipairs(item.modList) do
			if mod.name == "InevitableCriticalHits" then
				found = mod
			end
		end
		assert.is_not_nil(found)
		assert.are.equals(ModFlag.Attack, found.flags)
	end)

	it("gives Arctic Tomb 10% more Armour per stage, up to 10", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		equip("Icetomb", "\n+400 to Strength\n+400 to Intelligence")
		assert.is_not_nil(selectSkill("ArcticTombPlayer"))
		recalc()
		local armour = build.calcsTab.mainOutput.Armour
		assert.is_true(armour > 0)
		build.configTab.input.multiplierArcticTombStages = 5
		recalc()
		assert.are.near(armour * 1.5, build.calcsTab.mainOutput.Armour, 1)
		build.configTab.input.multiplierArcticTombStages = 15
		recalc()
		assert.are.near(armour * 2, build.calcsTab.mainOutput.Armour, 1)
	end)

	it("calculates Geyser from Keelhaul at level 19", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		equip("Keelhaul", "\n+400 to Intelligence")
		assert.is_not_nil(selectSkill("GeyserPlayer"))
		local output = build.calcsTab.mainOutput
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("GeyserPlayer", skill.activeEffect.grantedEffect.id)
		assert.are.equals(19, skill.activeEffect.level)
		assert.are.equals(35, output.ColdMinBase)
		assert.are.equals(52, output.ColdMaxBase)
		assert.are.equals(0.15, output.HitTime)
	end)

	it("calculates Blessing of Lunaris's Moonbeam and Buff at level 19", function()
		local skill = data.skills.BlessingOfLunarisPlayer
		assert.is_nil(skill.statSets[1].previewUnknown)
		assert.are.equals("Moonbeam", skill.statSets[2].label)
		assert.are.equals(273, skill.statSets[2].levels[19][1])
		assert.are.equals(409, skill.statSets[2].levels[19][2])
		local buff = skill.statSets[1].baseMods[1]
		assert.are.equals("DamageGainAsCold", buff.name)
		assert.are.equals(51, buff.value)
		assert.are.equals(20, skill.levels[19].cooldown)
	end)

	it("builds Guillotine from its level 13 tooltip", function()
		local skill = data.skills.GuillotinePlayer
		assert.is_nil(skill.statSets[1].previewUnknown)
		assert.are.equals(4.23, skill.levels[13].baseMultiplier)
		assert.are.equals(-50, skill.levels[13].attackSpeedMultiplier)
		assert.are.equals(10, skill.levels[13].cooldown)
		assert.is_true(skill.skillTypes[SkillType.Slam])
	end)
end)
