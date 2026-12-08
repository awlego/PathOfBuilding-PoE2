-- 1.0 patch notes, support gems J-Z: second-pass fixes (package p11/fixjz)
describe("Test1_0SupportsJZFix", function()
	before_each(function()
		newBuild()
	end)

	local function addGroup(skillLine)
		build.skillsTab:PasteSocketGroup(skillLine)
		runCallback("OnFrame")
	end

	local function equipQuarterstaff()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nRazor Quarterstaff")
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
	end

	local function mainGroup(skillLine)
		addGroup(skillLine)
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainEnv
	end

	local function setConfig(values)
		for var, value in pairs(values) do
			build.configTab.input[var] = value
		end
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function hasType(list, skillType)
		for _, value in ipairs(list) do
			if value == skillType then
				return true
			end
		end
		return false
	end

	local function constant(skill, stat)
		for _, entry in ipairs(data.skills[skill].statSets[1].constantStats) do
			if entry[1] == stat then
				return entry[2]
			end
		end
	end

	it("Muster gives Undead Minions 7% more damage per Reviving Undead Minion type", function()
		addGroup("Skeletal Frost Mage 20/0  1")
		local env = mainGroup("Skeletal Sniper 20/0  1\nMuster 1/0  1")
		assert.is_not_nil(env.minion)
		assert.are.equals(2, env.player.modDB.multipliers["PersistentUndeadMinionTypes"])
		assert.is_true(math.abs(env.minion.modDB:More(nil, "Damage") - 1.14) < 0.0001)
	end)

	it("Muster does nothing for non-Undead Minions", function()
		addGroup("Skeletal Sniper 20/0  1")
		local env = mainGroup("Summon Infernal Hound 20/0  1\nMuster 1/0  1")
		assert.is_not_nil(env.minion)
		assert.are.equals(1, env.minion.modDB:More(nil, "Damage"))
	end)

	it("Volcanic Eruption scales from 20% to 62% with the supported skill's level", function()
		local eruption = data.skills.TriggeredVolcanicEruptionPlayer
		local levels = eruption.statSets[1].levels
		assert.are.equals(0.20, levels[1].baseMultiplier)
		assert.are.equals(0.62, levels[20].baseMultiplier)
		for level = 2, 40 do
			assert.is_true(levels[level].baseMultiplier >= levels[level - 1].baseMultiplier, level)
			assert.is_not_nil(eruption.levels[level], level)
		end
		assert.is_nil(constant("TriggeredVolcanicEruptionPlayer", "active_skill_has_%_standard_scaling_attack_damage"))
	end)

	it("Mana Flare only supports skills you use yourself; Tireless skips indeterminate Empowerment", function()
		local flare = data.skills.SupportManaFlarePlayer or data.skills.SupportManaFlare
		for _, skillType in ipairs({ SkillType.SkillGrantedBySupport, SkillType.UsedByProxy, SkillType.Triggered, SkillType.Persistent }) do
			assert.is_true(hasType(flare.excludeSkillTypes, skillType))
		end
		assert.is_true(hasType(data.skills.SupportTirelessPlayer.excludeSkillTypes, SkillType.IndeterminateEmpowermentAmount))
	end)

	-- 15% more * 135% effect = 20.25%; PoB's buff-effect scaling rounds the buffed value down to 20%
	it("Mysticism II's 35% increased effect only scales the Mysticism buff", function()
		setConfig({ conditionFullEnergyShield = true })
		local one = mainGroup("Archmage 20/0  1\nMysticism I 1/0  1").player.modDB:More({ flags = ModFlag.Spell }, "Damage")
		newBuild()
		setConfig({ conditionFullEnergyShield = true })
		local two = mainGroup("Archmage 20/0  1\nMysticism II 1/0  1").player.modDB:More({ flags = ModFlag.Spell }, "Damage")
		assert.is_true(math.abs(one - 1.15) < 0.0001, one)
		assert.is_true(math.abs(two - 1.20) < 0.0001, two)
	end)

	it("Practical Magic I grants 15% more Spell Damage after a Heavy Stun", function()
		local spell = { flags = ModFlag.Spell }
		equipQuarterstaff()
		local env = mainGroup("Quarterstaff Strike 20/0  1\nPractical Magic I 1/0  1")
		assert.are.equals(1, env.player.modDB:More(spell, "Damage"))
		setConfig({ practicalMagicHeavyStunRecently = true })
		env = build.calcsTab.mainEnv
		assert.is_true(math.abs(env.player.modDB:More(spell, "Damage") - 1.15) < 0.0001)
	end)

	it("Thrill of the Kill I/II grant 25% of all damage as Lightning, not only Attacks", function()
		local spell = { flags = ModFlag.Spell }
		for _, gem in ipairs({ "Thrill of the Kill I", "Thrill of the Kill II" }) do
			newBuild()
			local env = mainGroup("Spark 20/0  1\n" .. gem .. " 1/0  1")
			assert.are.equals(0, env.player.mainSkill.skillModList:Sum("BASE", spell, "DamageGainAsLightning"), gem)
			setConfig({ thrillOfTheKillIIBuffActive = true })
			env = build.calcsTab.mainEnv
			assert.are.equals(25, env.player.mainSkill.skillModList:Sum("BASE", spell, "DamageGainAsLightning"), gem)
		end
	end)

	it("Mark for Death keeps the Armour Broken config reachable", function()
		mainGroup("Sniper's Mark 20/0  1\nMark for Death 1/0  1")
		assert.is_true(build.calcsTab.mainEnv.player.modDB:Flag(nil, "Condition:CanArmourBreak"))
	end)
end)
