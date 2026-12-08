-- Official 1.0 patch notes, "Passive Skill Tree Changes": keystone and notable lines that PoB calculates
describe("Test1_0OfficialTree", function()
	before_each(function()
		newBuild()
	end)

	-- ModCache still holds the 0.5 parse of some lines until it is regenerated
	local function setMods(text)
		for line in text:gmatch("[^\n]+") do
			modLib.parseModCache[line] = nil
		end
		build.configTab.input.customMods = text
		build.configTab:BuildModList()
		runCallback("OnFrame")
	end

	local function equip(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
	end

	it("Pain Attunement: more Damage after a Hit on Low Life, and more Critical Damage Bonus for enemy Hits", function()
		build.configTab.input.enemyCritChance = 20
		setMods("Deal 20% more Damage for 8 seconds when you are Hit by an Enemy when on Low Life")
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(1, modDB:More(nil, "Damage"))
		local critEffect = build.calcsTab.mainOutput.EnemyCritEffect

		build.configTab.input.conditionHitOnLowLifePast8Seconds = true
		setMods("Deal 20% more Damage for 8 seconds when you are Hit by an Enemy when on Low Life\nHits against you have 50% more Critical Damage Bonus")
		assert.are.near(1.2, build.calcsTab.mainEnv.player.modDB:More(nil, "Damage"), 0.0001)
		-- EnemyCritEffect = 1 + chance * bonus: the bonus part is 50% larger
		assert.are.near((critEffect - 1) * 1.5, build.calcsTab.mainOutput.EnemyCritEffect - 1, 0.0001)
	end)

	it("Arcane Archery halves the bonuses of an equipped Wand", function()
		equip("Rarity: RARE\nTest Wand\nBone Wand\n+40 to maximum Mana")
		local withWand = build.calcsTab.mainOutput.Mana
		-- the bonus scaling reads the passive tree's mods, so allocate the keystone itself
		for id, node in pairs(build.spec.nodes) do
			if node.dn == "Arcane Archery" and not node.ascendancyName then
				node.alloc = true
				build.spec.allocNodes[id] = node
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local reduced = build.calcsTab.mainOutput.Mana
		assert.is_true(reduced < withWand, reduced .. " vs " .. withWand)
		assert.are.near(20, withWand - reduced, 1)
	end)

	it("Trarthan Ingenuity lets Grenade Skills use any Main Hand Martial Weapon", function()
		equip("Rarity: NORMAL\nWooden Club")
		build.skillsTab:PasteSocketGroup("Explosive Grenade 1/0  1")
		-- the mace adds its own default attack group; pick the grenade's
		for i, group in ipairs(build.skillsTab.socketGroupList) do
			if group.displayLabel == "Explosive Grenade" or (group.gemList[1] and group.gemList[1].nameSpec == "Explosive Grenade") then
				build.mainSocketGroup = i
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		local function grenade()
			return build.calcsTab.mainEnv.player.mainSkill
		end
		assert.are.equals("Explosive Grenade", grenade().activeEffect.grantedEffect.name)
		assert.is_not_nil(grenade().disableReason)
		setMods("You can use Grenade Skills with any Main Hand Martial Weapon")
		assert.is_nil(grenade().disableReason)
		assert.is_true(build.calcsTab.mainOutput.TotalDPS > 0 or build.calcsTab.mainOutput.AverageHit > 0)
	end)

	it("Casting Cascade and Effervescent grant cast speed per different Spell cast", function()
		build.configTab.input.multiplierDifferentSpellsCastPast8Seconds = 3
		setMods("6% increased Cast Speed for each different Spell you've Cast in the last eight seconds")
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(18, modDB:Sum("INC", { flags = ModFlag.Cast }, "Speed"))
		assert.are.equals(0, modDB:Sum("INC", { flags = ModFlag.Attack }, "Speed"))
	end)

	it("Growing Peril scales with capped Chaos Resistance", function()
		setMods("+30% to Chaos Resistance\n1% increased Chaos Damage over Time per Capped Chaos Resistance")
		local output = build.calcsTab.mainOutput
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.are.equals(output.ChaosResist, modDB:Sum("INC", { keywordFlags = KeywordFlag.ChaosDot }, "ChaosDamage"))
		assert.is_true(output.ChaosResist > 0)
	end)

	it("Indomitable Will (official wording) grants Energy Shield thresholds from Mana", function()
		setMods("+1000 to maximum Mana\nGain additional Stun Threshold equal to 50% of maximum Energy Shield")
		local before = build.calcsTab.mainOutput.StunThreshold
		local mana = build.calcsTab.mainOutput.Mana
		setMods("+1000 to maximum Mana\nGain additional Stun Threshold equal to 50% of maximum Energy Shield\n"
			.. "Modifiers which add a percentage of maximum Energy Shield to your Stun or Ailment Threshold add a percentage of maximum Mana to your Stun or Ailment Threshold instead")
		assert.are.near(before + mana * 0.5, build.calcsTab.mainOutput.StunThreshold, 1)
	end)

	it("Crystallised Immunities (clarified wording) needs more supports of one colour than any other", function()
		local mods = modLib.parseMod("Immune to Chill if more of your Socketed Support Gems are Blue than any other colour")
		assert.are.equals("ChillImmune", mods[1].name)
		assert.are.equals("MajorityBlueSocketedSupports", mods[1][1].var)
	end)
end)
