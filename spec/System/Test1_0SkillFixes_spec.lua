-- 1.0 patch notes: second-pass fixes to skill, ascendancy and minion changes
describe("1.0 skill fixes", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	local function equip(base)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
	end

	local function selectMainSkill(grantedEffectId)
		rebuild()
		local group = build.skillsTab.socketGroupList[build.mainSocketGroup]
		for index, activeSkill in ipairs(group.displaySkillList) do
			if activeSkill.activeEffect.grantedEffect.id == grantedEffectId then
				group.mainActiveSkill = index
			end
		end
		local out, skill = rebuild()
		assert.are.equals(grantedEffectId, skill.activeEffect.grantedEffect.id)
		return out, skill
	end

	it("makes Infernal Cry's Combust a weapon-based Attack dealing 61-181% of Attack Damage", function()
		local combust = data.skills.InfernalCryCorpseExplosionPlayer
		assert.is_true(combust.skillTypes[SkillType.Attack])
		assert.is_true(combust.statSets[1].baseFlags.attack)
		assert.are.equals(0.61, combust.levels[3].baseMultiplier)
		assert.are.equals(1.81, combust.levels[20].baseMultiplier)
		for _, stat in ipairs(combust.statSets[1].stats) do
			assert.is_nil(stat:match("base_fire_damage"), stat)
		end

		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Infernal Cry 20/0  1")
		local out, skill = selectMainSkill("InfernalCryCorpseExplosionPlayer")
		assert.is_true(bit.band(skill.skillCfg.flags, ModFlag.Attack) ~= 0)
		assert.are.equals(1.81, skill.activeEffect.grantedEffectLevel.baseMultiplier)
		assert.is_true(out.AverageDamage > 0)
	end)

	it("reworks Corrupting Cry II's Corrupted Cry like Corrupting Cry I", function()
		local one = data.skills.TriggeredCorruptingCryPlayer.statSets[1]
		local two = data.skills.TriggeredCorruptingCryTwoPlayer.statSets[1]
		assert.is_true(two.previewUnknown)
		assert.are.equals("corrupting_cry_corrupted_blood_to_inflict", two.stats[1])
		assert.are.equals(21, two.levels[1][1])
		assert.are.equals(1033, two.levels[20][1])
		assert.are.equals(one.levels[20][1], two.levels[20][1])
	end)

	it("gives Stormblast Bolts explosions 30% more damage when detonated by a Detonator skill", function()
		equip("Makeshift Crossbow")
		build.skillsTab:PasteSocketGroup("Stormblast Bolts 20/0  1")
		local gem = build.skillsTab.socketGroupList[1].gemList[1]
		gem.statSet = { StormblastBoltsPlayer = 2 }
		gem.statSetCalcs = { StormblastBoltsPlayer = 2 }
		build.configTab.input.stormblastBoltsDetonator = true
		local _, skill = rebuild()
		assert.are.near(1.3, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
		build.configTab.input.stormblastBoltsDetonator = false
		_, skill = rebuild()
		assert.are.near(1, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
		-- the impact is not an explosion
		gem.statSet = { StormblastBoltsPlayer = 1 }
		gem.statSetCalcs = { StormblastBoltsPlayer = 1 }
		build.configTab.input.stormblastBoltsDetonator = true
		_, skill = rebuild()
		assert.are.near(1, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
	end)

	it("lets Leap supports support Righteous Descent and retires Refutation", function()
		assert.is_true(data.skills.RighteousDescentPlayer.skillTypes[SkillType.Jumping])
		assert.is_true(data.skills.RefutationPlayer.legacy)
	end)

	it("scales only Gas Grenade's Poison cloud radius with gem level", function()
		local sets = data.skills.ToxicGrenadePlayer.statSets
		assert.are.equals(14, sets[2].levels[1][1])
		assert.are.equals(20, sets[2].levels[20][1])
		for _, index in ipairs({ 1, 3 }) do
			assert.are.equals(18, sets[index].levels[1][1])
			assert.are.equals(18, sets[index].levels[20][1])
		end
	end)

	it("stops Exsanguinate inflicting Bleeding", function()
		build.skillsTab:PasteSocketGroup("Exsanguinate 20/0  1")
		local _, skill = rebuild()
		assert.are.equals(0, skill.skillModList:Sum("BASE", skill.skillCfg, "BleedChance"))
		assert.is_falsy(build.calcsTab.mainOutput.BleedDPS and build.calcsTab.mainOutput.BleedDPS > 0)
	end)

	it("Revives Companions after 15 seconds and other Minions on their own timer", function()
		for _, id in ipairs({ "SummonBeastPlayer", "RhoaMountPlayer", "SummonAzmerianWolfPlayer", "SummonMistRavenPlayer" }) do
			for _, stat in ipairs(data.skills[id].statSets[1].constantStats) do
				if stat[1] == "minion_base_resummon_time_ms" then
					assert.are.equals(15000, stat[2], id)
				end
			end
		end

		build.skillsTab:PasteSocketGroup("Wolf Pack 20/0  1")
		local out = rebuild()
		assert.are.near(15, out.MinionRevivalSpeed, 1e-9)

		newBuild()
		build.skillsTab:PasteSocketGroup("Skeletal Warrior 20/0  1")
		out = rebuild()
		assert.are.near(12, out.MinionRevivalSpeed, 1e-9)
	end)

	it("makes Magma Barrier and Fortifying Cry Shield skills", function()
		assert.is_true(data.skills.MagmaBarrierPlayer.skillTypes[SkillType.RequiresShield])
		assert.is_true(data.skills.FortifyingCryPlayer.skillTypes[SkillType.RequiresShield])
		build.skillsTab:PasteSocketGroup("Fortifying Cry 20/0  1")
		local _, skill = rebuild()
		assert.are.equals("This skill requires a Shield", skill.disableReason)
	end)
end)
