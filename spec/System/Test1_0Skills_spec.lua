describe("1.0 active skill changes", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	local function equipMace()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
	end

	it("gives Boneshatter 0.45 s of Added Attack Time instead of an attack speed penalty", function()
		equipMace()
		build.skillsTab:PasteSocketGroup("Boneshatter 20/0  1")
		local out, skill = rebuild()
		assert.are.equals(0, skill.skillData.attackSpeedMultiplier)
		local weaponTime = 1 / build.calcsTab.mainEnv.player.weaponData1.AttackRate
		assert.are.near(weaponTime + 0.45, out.Time, 0.0001)

		-- the added time scales with attack speed
		build.configTab.input.customMods = "100% increased Attack Speed"
		out = rebuild()
		assert.are.near((weaponTime + 0.45) / 2, out.Time, 0.0001)
	end)

	it("makes Essence Drain deal 454.8 chaos damage per second at level 20", function()
		build.skillsTab:PasteSocketGroup("Essence Drain 20/0  1")
		local gem = build.skillsTab.socketGroupList[1].gemList[1]
		gem.statSet = { EssenceDrainPlayer = 2 }
		gem.statSetCalcs = { EssenceDrainPlayer = 2 }
		local out = rebuild()
		assert.are.near(454.8, out.ChaosDot, 0.01)
	end)

	it("makes Leylines grant more damage to attacks", function()
		equipMace()
		build.skillsTab:PasteSocketGroup("Boneshatter 20/0  1")
		build.skillsTab:PasteSocketGroup("Leylines 20/0  1")
		build.mainSocketGroup = 1
		local _, skill = rebuild()
		assert.are.equals(1, skill.skillModList:More(skill.skillCfg, "Damage"))
		build.configTab.input.onLeyline = true
		_, skill = rebuild()
		assert.are.near(1.29, skill.skillModList:More(skill.skillCfg, "Damage"), 0.0001)
	end)

	it("averages two half-damage Ancestors into Ancestral Call strikes", function()
		equipMace()
		build.skillsTab:PasteSocketGroup("Boneshatter 20/0  1\nAncestral Call I 1/0  1")
		local out = rebuild()
		-- 2 Ancestors x 50% damage = +100%, once per 5 s Ancestral Call interval
		local uptime = math.min(1 / out.Speed / 5, 1)
		assert.are.near(1 + uptime, out.AvgAncestralCallDamageEffect, 0.0001)
		assert.are.equals(1, out.StrikeTargets)
	end)

	it("applies the 1.0 banner, ballista and Glacial Cascade data", function()
		local defiance = data.skills.DefianceBannerPlayer
		assert.are.equals(10000, defiance.statSets[1].levels[1][1])
		assert.are.equals(10000, defiance.statSets[1].levels[20][1])
		assert.are.equals(0.29, data.skills.ArtilleryBallistaProjectilePlayer.levels[7].baseMultiplier)
		assert.are.equals(0.52, data.skills.ArtilleryBallistaProjectilePlayer.levels[20].baseMultiplier)
		local cascade = data.skills.GlacialCascadePlayer.statSets[2].constantStats
		for _, stat in ipairs(cascade) do
			if stat[1]:match("consume_enemy_freeze_to_gain_damage") then
				assert.are.equals(250, stat[2])
			end
		end
	end)

	it("renames Shockburst Rounds to Galvanic Rounds and keeps the old name importable", function()
		local gemId = data.gemForBaseName["galvanic rounds"]
		assert.is_not_nil(gemId)
		assert.are.equals(gemId, data.gemForBaseName["shockburst rounds"])
		assert.are.equals("Metadata/Items/Gems/SkillGemShockburstRounds", gemId)
		assert.are.equals(data.gemForBaseName["projected mirage"], data.gemForBaseName["mirage archer"])
		assert.are.equals(1.9, data.skills.ShockburstRoundsPlayer.levels[20].baseMultiplier)
	end)
end)
