-- 1.0 patch notes, Support Gem changes (Accelerated Growth .. Innervate)
describe("Test1_0SupportsAI", function()
	before_each(function()
		newBuild()
	end)

	local function mainSkill()
		return build.calcsTab.mainEnv.player.mainSkill
	end

	local function paste(text)
		if text:match("^Quarterstaff") then
			build.itemsTab:CreateDisplayItemFromRaw([[
				New Item
				Razor Quarterstaff
				Quality: 0
			]])
			build.itemsTab:AddDisplayItem()
			runCallback("OnFrame")
		end
		build.skillsTab:PasteSocketGroup(text)
		build.mainSocketGroup = 1
		runCallback("OnFrame")
	end

	local hitSpellCfg = { flags = bit.bor(ModFlag.Hit, ModFlag.Spell) }
	local hitAttackCfg = { flags = bit.bor(ModFlag.Hit, ModFlag.Attack, ModFlag.Melee) }

	it("Controlled Destruction grants 30% more Spell Hit damage", function()
		paste("Fireball 20/0  1")
		local base = mainSkill().skillModList:More(hitSpellCfg, "Damage")
		newBuild()
		paste("Fireball 20/0  1\nControlled Destruction 1/0  1")
		local supported = mainSkill().skillModList:More(hitSpellCfg, "Damage")
		assert.are.near(1.30, supported / base, 1e-6)
	end)

	it("Brutality I gains 25% as extra Physical and deals 50% less Elemental damage", function()
		paste("Quarterstaff Strike 20/0  1\nBrutality I 1/0  1")
		local skillModList = mainSkill().skillModList
		assert.are.equals(25, skillModList:Sum("BASE", hitAttackCfg, "DamageGainAsPhysical"))
		assert.are.near(0.5, skillModList:More(hitAttackCfg, "ElementalDamage"), 1e-6)
		assert.is_falsy(skillModList:Flag(hitAttackCfg, "DealNoFire"))
	end)

	it("Combo Finisher I grants 40% more damage and requires 5 Combo", function()
		paste("Quarterstaff Strike 20/0  1")
		local base = mainSkill().skillModList:More(hitAttackCfg, "Damage")
		newBuild()
		paste("Quarterstaff Strike 20/0  1\nCombo Finisher I 1/0  1")
		local supported = mainSkill().skillModList:More(hitAttackCfg, "Damage")
		assert.are.near(1.40, supported / base, 1e-6)
		local combo
		for _, stat in ipairs(data.skills.SupportComboFinisherPlayer.statSets[1].constantStats) do
			if stat[1] == "support_combo_finisher_required_number_of_combo_stacks" then
				combo = stat[2]
			end
		end
		assert.are.equals(5, combo)
	end)

	it("Ignite I-III have the new Flammability and faster Ignite values", function()
		local function stats(id)
			local out = { }
			for _, stat in ipairs(data.skills[id].statSets[1].constantStats) do
				out[stat[1]] = stat[2]
			end
			return out
		end
		local i1, i2, i3 = stats("SupportIgnitePlayer"), stats("SupportIgnitePlayerTwo"), stats("SupportIgnitePlayerThree")
		assert.are.equals(30, i1["support_ignition_chance_to_ignite_+%_final"])
		assert.are.equals(20, i1["faster_burn_%"])
		assert.are.equals(40, i2["support_ignition_chance_to_ignite_+%_final"])
		assert.are.equals(25, i2["faster_burn_%"])
		assert.are.equals(50, i3["support_ignition_chance_to_ignite_+%_final"])
		assert.are.equals(30, i3["faster_burn_%"])
	end)

	it("support-triggered attacks use the new per-level damage endpoints", function()
		assert.are.equals(0.75, data.skills.ArmourExplosionPlayer.levels[1].baseMultiplier)
		assert.are.equals(3.65, data.skills.ArmourExplosionPlayer.levels[20].baseMultiplier)
		assert.are.equals(4.38, data.skills.TriggeredDeadlyResolvePlayer.levels[20].baseMultiplier)
		assert.are.equals(0.5, data.skills.TriggeredBrambleslamPlayer.levels[1].baseMultiplier)
		assert.are.equals(1.09, data.skills.TriggeredCraterPlayer.levels[20].baseMultiplier)
		assert.are.equals(2.34, data.skills.TriggeredCaltropsPlayer.levels[20].baseMultiplier)
	end)

	it("Armour Explosion and Crater take the supported skill's level", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			New Item
			Warpick
		]])
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
		paste("Boneshatter 15/0  1\nArmour Explosion 1/0  1\nCrater 1/0  1")
		local found = { }
		for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			found[skill.activeEffect.grantedEffect.id] = skill.activeEffect
		end
		assert.are.equals(15, found.ArmourExplosionPlayer.level)
		assert.are.equals(data.skills.ArmourExplosionPlayer.levels[15].baseMultiplier, found.ArmourExplosionPlayer.grantedEffectLevel.baseMultiplier)
		assert.are.equals(15, found.TriggeredCraterPlayer.level)
	end)

	it("renames gems and hides gems that can no longer be obtained", function()
		assert.are.equals("Ambush", data.gems["Metadata/Items/Gems/SkillGemBlindSupport"].name)
		assert.are.equals("Brute Force", data.gems["Metadata/Items/Gems/SkillGemBrutalitySupportThree"].name)
		assert.are.equals("Malignant Growth", data.gems["Metadata/Items/Gems/SkillGemExplosiveGrowthSupportTwo"].name)
		assert.is_true(data.skills.SupportColdPenetrationPlayer.legacy)
		assert.is_true(data.skills.SupportBleedPlayer.legacy)
		assert.is_nil(data.skills.SupportInfernalLegionPlayerThree.legacy)
	end)
end)
