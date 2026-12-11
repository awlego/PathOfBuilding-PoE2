-- 1.0 core mechanics, checked against the client's keyword text and skill data
describe("1.0 core mechanics", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	local function equip(base)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
	end

	it("makes Sundered Armour an additional increase to Physical Hit damage taken on Fully Broken Armour", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Sunder 20/0  1")
		build.configTab.input.conditionEnemyArmourBroken = true
		local _, env = rebuild()
		local cfg = { flags = ModFlag.Hit }
		assert.are.equals(25, env.enemyDB:Sum("INC", cfg, "PhysicalDamageTaken"))
		-- Sundered Armour needs Fully Broken Armour
		build.configTab.input.conditionEnemyArmourBroken = false
		build.configTab.input.conditionEnemySunderedArmour = true
		_, env = rebuild()
		assert.are.equals(0, env.enemyDB:Sum("INC", cfg, "PhysicalDamageTaken"))
		build.configTab.input.conditionEnemyArmourBroken = true
		_, env = rebuild()
		assert.are.equals(50, env.enemyDB:Sum("INC", cfg, "PhysicalDamageTaken"))
		-- modifiers to Fully Broken Armour also apply to Sundered Armour
		build.configTab.input.customMods = "50% increased effect of Fully Broken Armour"
		_, env = rebuild()
		assert.are.equals(75, env.enemyDB:Sum("INC", cfg, "PhysicalDamageTaken"))
	end)

	it("makes Withered increase Damage over Time taken, and Chaos Hit damage with Withering Disintegration", function()
		build.skillsTab:PasteSocketGroup("Essence Drain 20/0  1\nWithering Touch 1/0  1")
		build.configTab.input.multiplierWitheredStackCount = 10
		local _, env = rebuild()
		assert.is_true(env.enemyDB:Sum("INC", nil, "DamageTakenOverTime") >= 50)
		assert.are.equals(0, env.enemyDB:Sum("INC", { flags = ModFlag.Hit }, "ChaosDamageTaken"))
		build.configTab.input.customMods = "Withered you inflict also increases Chaos Hit Damage Taken"
		_, env = rebuild()
		assert.is_true(env.enemyDB:Sum("INC", { flags = ModFlag.Hit }, "ChaosDamageTaken") >= 50)
	end)

	it("lowers Resistances by 30% with default Exposure, less on Rare and Unique enemies", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.configTab.input.enemyIsBoss = "None"
		build.configTab.input.customMods = "Nearby Enemies have Fire Exposure"
		local _, env = rebuild()
		assert.are.equals(-30, env.enemyDB:Sum("BASE", nil, "FireResist"))
		build.configTab.input.conditionEnemyRareOrUnique = true
		_, env = rebuild()
		assert.are.equals(-21, env.enemyDB:Sum("BASE", nil, "FireResist"))
		build.configTab.input.enemyIsBoss = "Boss"
		local _, bossEnv = rebuild()
		build.configTab.input.customMods = ""
		_, env = rebuild()
		assert.are.equals(-15, bossEnv.enemyDB:Sum("BASE", nil, "FireResist") - env.enemyDB:Sum("BASE", nil, "FireResist"))
	end)

	it("doubles Life loss while the enemy has Corrupted Blood, except for Hits that inflict it", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Rolling Slam 20/0  1")
		build.configTab.input.enemyIsBoss = "None"
		local base = rebuild().TotalDPS
		build.configTab.input.enemyCorruptedBloodPercent = 50
		assert.is_true(math.abs(rebuild().TotalDPS / base - 2) < 0.001)
		build.configTab.input.enemyCorruptedBloodPercent = 20
		assert.is_true(math.abs(rebuild().TotalDPS / base - 1.25) < 0.001)
		-- capped at half the enemy's maximum Life
		build.configTab.input.enemyCorruptedBloodPercent = 90
		assert.is_true(math.abs(rebuild().TotalDPS / base - 2) < 0.001)
		-- Hits that inflict Corrupted Blood cannot also remove it
		build.configTab.input.customMods = "Hits Inflict Corrupted Blood equal to 25% of Damage"
		assert.is_true(math.abs(rebuild().TotalDPS / base - 1) < 0.001)
	end)

	it("adds Soul Rend's extra damage over time while it removes Decay from the enemy", function()
		build.skillsTab:PasteSocketGroup("Soulrend 20/0  1")
		build.skillsTab.socketGroupList[1].gemList[1].statSet = { SoulrendPlayer = 2 }
		build.configTab.input.enemyIsBoss = "None"
		local output = rebuild()
		local base = output.ChaosDot
		assert.is_true(base > 0)
		build.configTab.input.conditionEnemyDecaying = true
		output = rebuild()
		-- level 20: 6064 per minute, +60639 per minute against a target with Decay
		assert.is_true(math.abs(output.ChaosDot / base - (6064 + 60639) / 6064) < 0.01)
	end)

	it("Echoes Ancestrally Boosted Strikes twice at 50% less damage", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Armour Breaker 20/0  1")
		build.configTab.input.enemyIsBoss = "None"
		local base = rebuild().TotalDPS
		build.skillsTab.socketGroupList = { }
		build.skillsTab:PasteSocketGroup("Armour Breaker 20/0  1\nAhuana's Aid 1/0  1")
		local output = rebuild()
		-- always boosted: two Echoes add 100% of the Strike's damage, and the support has 50% less damage
		assert.are.equals(100, output.AncestralCallUptimeRatio)
		assert.is_true(math.abs(output.TotalDPS / base - 1) < 0.01)
	end)

	it("gives other Ancestrally Boosted skills 30% more damage and 25% increased area", function()
		local modDB = build.calcsTab.mainEnv.modDB
		local slam = { skillTypes = { [SkillType.Slam] = true } }
		local strike = { skillTypes = { [SkillType.Strike] = true } }
		local conditional = { skillTypes = { [SkillType.Strike] = true, [SkillType.HasUsageCondition] = true } }
		build.configTab.input.customMods = "Slam Skills you use yourself are Ancestrally Boosted"
		rebuild()
		modDB = build.calcsTab.mainEnv.modDB
		modDB.conditions["AncestrallyBoosted"] = true
		assert.are.equals(30, modDB:Sum("BASE", slam, "AncestralBoostMoreDamage"))
		assert.are.equals(25, modDB:Sum("INC", slam, "AncestralBoostAreaOfEffect"))
		assert.are.equals(100, modDB:Sum("BASE", strike, "AncestralBoostMoreDamage"))
		assert.are.equals(0, modDB:Sum("INC", strike, "AncestralBoostAreaOfEffect"))
		-- skills with a usage condition cannot be Echoed
		assert.are.equals(0, modDB:Sum("BASE", conditional, "AncestralBoostMoreDamage"))
	end)

	it("gives Poison 2% more effect per Festering Wound, up to 20", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.configTab.input.customMods = "10% chance to Impale Enemies on Hit"
		local _, env = rebuild()
		local cfg = { keywordFlags = KeywordFlag.Poison }
		local before = env.player.modDB:More(cfg, "AilmentMagnitude")
		build.configTab.input.multiplierFesteringWounds = 30
		_, env = rebuild()
		assert.are.near(before * 1.4, env.player.modDB:More(cfg, "AilmentMagnitude"), 0.0001)
	end)

	it("scales Volt with the Voltaic Charge expended", function()
		equip("Shortbow")
		build.skillsTab:PasteSocketGroup("Lightning Arrow 20/0  1\nVolt 1/0  1")
		local _, env = rebuild()
		local skill = env.player.mainSkill
		-- 40 Charge at most: 10% of Damage gained as Lightning per 10 Charge, 1 Chain per 40 Charge
		assert.are.equals(40, skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsLightning"))
		local chains = skill.skillModList:Sum("BASE", skill.skillCfg, "ChainCountMax")
		build.configTab.input.voltVoltaicCharge = 20
		_, env = rebuild()
		skill = env.player.mainSkill
		assert.are.equals(20, skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsLightning"))
		assert.are.equals(chains - 1, skill.skillModList:Sum("BASE", skill.skillCfg, "ChainCountMax"))
	end)

	it("deals less damage with Spectral Projectiles", function()
		local function more()
			local _, env = rebuild()
			local skill = env.player.mainSkill
			return skill.skillModList:More(skill.skillCfg, "Damage")
		end
		equip("Shortbow")
		build.skillsTab:PasteSocketGroup("Lightning Arrow 20/0  1")
		local plain = more()
		newBuild()
		equip("Shortbow")
		build.skillsTab:PasteSocketGroup("Lightning Arrow 20/0  1\nSpectral Volley 1/0  1")
		assert.are.near(plain, more(), 0.0001)
		build.configTab.input.spectralVolleySpectralProjectiles = true
		assert.are.near(plain * 0.8, more(), 0.0001)
		-- Spectral Twinshot deals 30% less with every Projectile
		newBuild()
		equip("Shortbow")
		build.skillsTab:PasteSocketGroup("Lightning Arrow 20/0  1\nSpectral Twinshot 1/0  1")
		assert.are.near(plain * 0.7, more(), 0.0001)
		build.configTab.input.spectralVolleySpectralProjectiles = true
		assert.are.near(plain * 0.7, more(), 0.0001)
	end)

	it("grants Life Regeneration rate per Blood Remnant collected with Rip", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Armour Breaker 20/0  1\nRip 1/0  1")
		local _, env = rebuild()
		local before = env.player.modDB:Sum("INC", nil, "LifeRegen")
		build.configTab.input.ripBloodRemnantBuffs = 3
		_, env = rebuild()
		assert.are.equals(before + 30, env.player.modDB:Sum("INC", nil, "LifeRegen"))
		build.configTab.input.ripBloodRemnantBuffs = 30
		_, env = rebuild()
		assert.are.equals(before + 100, env.player.modDB:Sum("INC", nil, "LifeRegen"))
	end)

	it("makes an Easy Target take increased Projectile Attack Hit damage", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Armour Breaker 20/0  1\nPunch Through 1/0  1")
		local projectileAttack = { flags = bit.bor(ModFlag.Attack, ModFlag.Projectile, ModFlag.Hit) }
		local _, env = rebuild()
		assert.are.equals(0, env.enemyDB:Sum("INC", projectileAttack, "DamageTaken"))
		build.configTab.input.conditionEnemyEasyTarget = true
		_, env = rebuild()
		assert.are.equals(15, env.enemyDB:Sum("INC", projectileAttack, "DamageTaken"))
		assert.are.equals(0, env.enemyDB:Sum("INC", { flags = bit.bor(ModFlag.Attack, ModFlag.Melee, ModFlag.Hit) }, "DamageTaken"))
	end)

	it("makes enemies Pinned with Sitting Duck take increased Physical damage", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Armour Breaker 20/0  1\nSitting Duck 1/0  1")
		local _, env = rebuild()
		assert.are.equals(0, env.enemyDB:Sum("INC", nil, "PhysicalDamageTaken"))
		build.configTab.input.conditionEnemyPinned = true
		_, env = rebuild()
		assert.are.equals(20, env.enemyDB:Sum("INC", nil, "PhysicalDamageTaken"))
	end)

	it("grants Mysticism on full Energy Shield: more Spell damage and Mana costs Converted to Energy Shield costs", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		build.skillsTab:PasteSocketGroup("Arctic Armour 20/0  1\nMysticism II 1/0  1")
		build.mainSocketGroup = 1
		local output, env = rebuild()
		local spell = { flags = ModFlag.Spell }
		local moreBefore = env.player.modDB:More(spell, "Damage")
		local manaCost = output.ManaCost
		assert.is_true(manaCost > 0)
		assert.are.equals(0, output.ESCost or 0)
		build.configTab.input.conditionFullEnergyShield = true
		output, env = rebuild()
		-- 15% more Spell Damage with 35% increased effect, rounded down
		assert.are.near(moreBefore * 1.2, env.player.modDB:More(spell, "Damage"), 0.0001)
		assert.are.equals(0, output.ManaCost)
		assert.are.equals(manaCost, output.ESCost)
	end)

	it("makes Shades Echo an Ambushing Melee Attack for 50% less damage, up to the Shade Limit", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Armour Breaker 20/0  1")
		build.skillsTab:PasteSocketGroup("Shroud 20/0  1")
		build.mainSocketGroup = 1
		local base = rebuild().TotalDPS
		build.configTab.input.shadesEchoingAmbush = 2
		assert.are.near(base * 2, rebuild().TotalDPS, base * 0.0001)
		build.configTab.input.shadesEchoingAmbush = 9
		assert.are.near(base * 2.5, rebuild().TotalDPS, base * 0.0001)
		build.configTab.input.customMods = "+1 to Shade Limit\n20% increased damage with Shades"
		assert.are.near(base * (1 + 4 * 0.5 * 1.2), rebuild().TotalDPS, base * 0.0001)
	end)

	it("applies Mana Flask recovery to Life with Wellspring's line", function()
		local mods = modLib.parseMod("30% of Mana Recovery from Flasks also applies to Life")
		assert.are.equals("ManaFlaskRecoveryAppliesToLife", mods[1].name)
		assert.are.equals(30, mods[1].value)
	end)

	it("grants Guard equal to Runic Ward with Olroth's Resolve", function()
		local mods, extra = modLib.parseMod("Gain Guard equal to Current Runic Ward for 10 seconds when Effect ends")
		assert.is_nil(extra)
		assert.are.equals("GuardAbsorbRate", mods[1].name)
		assert.are.equals("GuardAbsorbLimit", mods[2].name)
		assert.are.equals("Ward", mods[2][1].stat)
	end)

	it("caps the use speed of skills with a Minimum Use Time", function()
		equip("Plated Mace")
		build.skillsTab:PasteSocketGroup("Leap Slam 20/0  1")
		build.configTab.input.customMods = "1000% increased Attack Speed"
		local output = rebuild()
		assert.is_true(output.Speed <= 1 / 0.65 + 0.001)
	end)
end)
