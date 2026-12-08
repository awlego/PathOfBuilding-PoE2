-- Official 1.0 patch notes, round 2 (package mech): calc mechanics the first pass left display-only
-- Aftershocks, Gas Cloud Necrotic Poison, Decay, Volt, Easy Target, Mysticism, Rip, Guard, Enemy Power
describe("Test1_0GapMech", function()
	before_each(function()
		newBuild()
	end)

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function equipItem(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
	end

	local function mainSkillFor(skillLine)
		build.skillsTab:PasteSocketGroup(skillLine)
		runCallback("OnFrame")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainEnv.player.mainSkill
	end

	local function parse(line)
		-- the committed ModCache predates these parser lines; the coordinator regenerates it after merging
		modLib.parseModCache[line] = nil
		local mods, extra = modLib.parseMod(line)
		return mods, extra
	end

	local mace = "Rarity: RARE\nTest Mace\nWarpick\nQuality: 0\nLevelReq: 1\nImplicits: 0\n"

	describe("Aftershocks", function()
		it("parses Surpassing Aftershock chance lines into AftershockChance", function()
			for line, value in pairs({
				["35% Surpassing chance for Slam Skills you use yourself to cause an additional Aftershock"] = 35,
				["25% chance for Slam Skills you use yourself to cause an additional Aftershock"] = 25,
				["5% Surpassing chance for Slam Skills to cause an additional Aftershock"] = 5,
				["20% Surpassing chance for Mace Slam Skills you use yourself to cause an additional Aftershock"] = 20,
				["15% Surpassing chance for Shapeshift Slam Skills you use yourself to cause an additional Aftershock"] = 15,
				["Slam Skills you use yourself cause an additional Aftershock"] = 100,
				["Empowered Slams have 25% chance to cause an Aftershock"] = 25,
			}) do
				local mods, extra = parse(line)
				assert.is_nil(extra, line)
				assert.are.equals("AftershockChance", mods[1].name, line)
				assert.are.equals(value, mods[1].value, line)
			end
			local mods = parse("20% Surpassing chance for Mace Slam Skills you use yourself to cause an additional Aftershock")
			assert.are.equals("UsingMace", mods[1][2].var)
		end)

		it("adds expected Aftershock hits to a Slam's DPS", function()
			equipItem(mace)
			mainSkillFor("Rolling Slam 20/0  1\nAftershock I 1/0  1")
			local support = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[2]
			support.enabled = false
			recalc()
			local base = build.calcsTab.mainOutput.TotalDPS
			assert.is_nil(build.calcsTab.mainOutput.AftershocksPerUse)
			support.enabled = true
			recalc()
			local out = build.calcsTab.mainOutput
			assert.are.equals(25, out.AftershockChance)
			assert.are.near(0.25, out.AftershocksPerUse, 1e-9)
			assert.are.near(base * 1.25, out.TotalDPS, base * 1e-6)
		end)

		it("gives Tectonic Slams one sure Aftershock with 35% less damage", function()
			equipItem(mace)
			mainSkillFor("Rolling Slam 20/0  1\nTectonic Slams 1/0  1")
			local out = build.calcsTab.mainOutput
			assert.are.near(1, out.AftershocksPerUse, 1e-9)
			assert.are.near(1.65, out.AftershockDpsMultiplier, 1e-9)
		end)

		it("makes Aftershock chance Surpassing and adds the Jade Hulk's Warcry", function()
			equipItem(mace)
			mainSkillFor("Rolling Slam 20/0  1\nAftershock II 1/0  1")
			build.configTab.input.customMods = "Slam Skills you use yourself cause an additional Aftershock\n35% Surpassing chance for Slam Skills you use yourself to cause an additional Aftershock"
			modLib.parseModCache["Slam Skills you use yourself cause an additional Aftershock"] = nil
			modLib.parseModCache["35% Surpassing chance for Slam Skills you use yourself to cause an additional Aftershock"] = nil
			recalc()
			-- 35 (Aftershock II) + 100 (Hrimnor's Hymn) + 35 (Earthbreaker) = 170%: one sure Aftershock and a 70% chance of another
			assert.are.near(1.7, build.calcsTab.mainOutput.AftershocksPerUse, 1e-9)
			build.configTab.input.ancestralJadeHulkWarcry = true
			recalc()
			assert.are.near(1.95, build.calcsTab.mainOutput.AftershocksPerUse, 1e-9)
		end)

		it("does not give Aftershocks to Slams that are not Slams you use yourself", function()
			equipItem(mace)
			mainSkillFor("Boneshatter 20/0  1\nAftershock I 1/0  1")
			assert.is_nil(build.calcsTab.mainOutput.AftershocksPerUse)
		end)

		it("lets Falling Thunder's Slam cause Aftershocks, but not its Projectiles", function()
			equipItem("Rarity: RARE\nTest Staff\nLong Quarterstaff\nQuality: 0\nLevelReq: 1\nImplicits: 0\n")
			mainSkillFor("Falling Thunder 20/0  1\nAftershock I 1/0  1")
			assert.are.near(0.25, build.calcsTab.mainOutput.AftershocksPerUse, 1e-9)
			local gem = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
			gem.statSet = { FallingThunderPlayer = 2 }
			gem.statSetCalcs = { FallingThunderPlayer = 2 }
			recalc()
			assert.is_nil(build.calcsTab.mainOutput.AftershocksPerUse)
		end)

		it("gives Molten Fissure skills 70% less Aftershock damage", function()
			assert.are.equals(70, data.misc.MoltenFissureAftershockDamageLess)
		end)

		it("parses every-third-Slam Aftershocks as Aftershocks per use", function()
			local mods = parse("Every Third Slam skill that doesn't create Fissures which you use yourself causes 3 additional Aftershocks ahead and to each side of the initial area")
			assert.are.equals("AftershockCount", mods[1].name)
			assert.are.near(1, mods[1].value, 1e-9)
		end)
	end)

	describe("Gas Clouds", function()
		it("keep a single Necrotic Poison on the target even when Poisons can stack", function()
			equipItem("Rarity: RARE\nTest Bow\nShortbow\nQuality: 0\nLevelReq: 1\nImplicits: 0\n")
			mainSkillFor("Gas Arrow 20/0  1")
			local gem = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
			gem.statSet = { GasArrowPlayer = 2 }
			gem.statSetCalcs = { GasArrowPlayer = 2 }
			recalc()
			local single = build.calcsTab.mainOutput.PoisonDPS
			assert.is_true(single > 0)
			assert.is_true(build.calcsTab.mainEnv.player.mainSkill.skillData.gasCloudPoison)
			build.configTab.input.customMods = "Poisons you inflict are Necrotic"
			recalc()
			assert.are.near(single, build.calcsTab.mainOutput.PoisonDPS, single * 1e-6)
		end)

		it("mark every Gas Cloud", function()
			assert.is_true(data.skills.ToxicGrenadePlayer.statSets[2].baseMods ~= nil)
			for _, id in ipairs({ "PoisonTrapPlayer" }) do
				local found = false
				for _, m in ipairs(data.skills[id].statSets[1].baseMods) do
					found = found or (m.name == "SkillData" and m.value.key == "gasCloudPoison")
				end
				assert.is_true(found, id)
			end
		end)
	end)

	describe("Decay", function()
		it("lets Soul Extraction consume Decay only on a Decaying enemy", function()
			local skill = mainSkillFor("Soul Extraction 20/0  1")
			local gem = build.skillsTab.socketGroupList[build.mainSocketGroup].gemList[1]
			gem.statSet = { SoulExtractionPlayer = 2 }
			gem.statSetCalcs = { SoulExtractionPlayer = 2 }
			recalc()
			assert.is_truthy(build.calcsTab.mainEnv.player.mainSkill.disableReason)
			build.configTab.input.conditionEnemyDecaying = true
			recalc()
			assert.is_nil(build.calcsTab.mainEnv.player.mainSkill.disableReason)
			assert.is_true(build.calcsTab.mainEnv.enemy.modDB:Flag(nil, "Condition:Decaying"))
		end)
	end)

	describe("Supports", function()
		local bow = "Rarity: RARE\nTest Bow\nShortbow\nQuality: 0\nLevelReq: 1\nImplicits: 0\n"

		it("gives Volt 10% gained as Lightning per 10 Voltaic Charge and a Chain per 40", function()
			equipItem(bow)
			local skill = mainSkillFor("Lightning Arrow 20/0  1\nVolt 1/0  1")
			assert.are.equals(40, skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsLightning"))
			local chains = skill.skillModList:Sum("BASE", skill.skillCfg, "ChainCountMax")
			build.configTab.input.voltVoltaicCharge = 20
			recalc()
			skill = build.calcsTab.mainEnv.player.mainSkill
			assert.are.equals(20, skill.skillModList:Sum("BASE", skill.skillCfg, "DamageGainAsLightning"))
			assert.are.equals(chains - 1, skill.skillModList:Sum("BASE", skill.skillCfg, "ChainCountMax"))
		end)

		it("gives Spectral Volley 20% less damage from Spectral Projectiles", function()
			equipItem(bow)
			local skill = mainSkillFor("Lightning Arrow 20/0  1\nSpectral Volley 1/0  1")
			assert.are.near(1, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
			build.configTab.input.spectralVolleySpectralProjectiles = true
			recalc()
			skill = build.calcsTab.mainEnv.player.mainSkill
			assert.are.near(0.8, skill.skillModList:More(skill.skillCfg, "Damage"), 1e-9)
		end)

		it("gives Rip 10% increased Life Regeneration rate per Blood Remnant, up to 100%", function()
			equipItem(mace)
			mainSkillFor("Rolling Slam 20/0  1\nRip 1/0  1")
			build.configTab.input.ripBloodRemnantBuffs = 3
			recalc()
			assert.are.equals(30, build.calcsTab.mainEnv.player.modDB:Sum("INC", nil, "LifeRegen"))
			build.configTab.input.ripBloodRemnantBuffs = 15
			recalc()
			assert.are.equals(100, build.calcsTab.mainEnv.player.modDB:Sum("INC", nil, "LifeRegen"))
		end)

		it("makes Easy Target enemies take 15% increased Projectile Attack Hit damage from Punch Through", function()
			equipItem(mace)
			mainSkillFor("Rolling Slam 20/0  1\nPunch Through 1/0  1")
			local enemyDB = build.calcsTab.mainEnv.enemy.modDB
			local projCfg = { flags = bit.bor(ModFlag.Attack, ModFlag.Projectile, ModFlag.Hit) }
			assert.are.equals(0, enemyDB:Sum("INC", projCfg, "DamageTaken"))
			build.configTab.input.conditionEnemyEasyTarget = true
			recalc()
			enemyDB = build.calcsTab.mainEnv.enemy.modDB
			assert.are.equals(15, enemyDB:Sum("INC", projCfg, "DamageTaken"))
			assert.are.equals(0, enemyDB:Sum("INC", { flags = bit.bor(ModFlag.Attack, ModFlag.Melee, ModFlag.Hit) }, "DamageTaken"))
		end)

		it("converts Mana costs to Energy Shield costs under Mysticism", function()
			mainSkillFor("Arctic Armour 20/0  1\nMysticism I 1/0  1")
			mainSkillFor("Spark 20/0  1")
			local manaCost = build.calcsTab.mainOutput.ManaCost
			assert.is_true(manaCost > 0)
			build.configTab.input.conditionFullEnergyShield = true
			recalc()
			assert.is_falsy(build.calcsTab.mainOutput.ManaHasCost)
			assert.are.equals(manaCost, build.calcsTab.mainOutput.ESCost)
		end)
	end)

	describe("Dual wielding", function()
		it("makes an attack triggered by a weapon's Hits use only that weapon", function()
			build.characterLevel = 90
			build.characterLevelAutoMode = false
			equipItem("Rarity: RARE\nMain Mace\nWarpick\nQuality: 0\nLevelReq: 1\nImplicits: 0\nTrigger Level 20 Rolling Slam on Hit with this weapon\n+400 to Strength\n")
			equipItem(mace)
			recalc()
			local slam, strike
			for _, skill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
				local flags = skill.activeEffect.statSet.skillFlags
				if skill.activeEffect.grantedEffect.name == "Rolling Slam" then
					slam = flags
				elseif skill.activeEffect.grantedEffect.name == "Mace Strike" then
					strike = flags
				end
			end
			assert.is_true(slam.weapon1Attack)
			assert.is_nil(slam.weapon2Attack)
			-- the default attack still alternates both weapons
			assert.is_true(strike.bothWeaponAttack)
		end)
	end)

	describe("Configuration", function()
		it("adds Guard as a 100% absorb pool", function()
			build.configTab.input.buffGuard = 500
			recalc()
			assert.are.equals(500, build.calcsTab.mainOutput.sharedGuardAbsorb)
			assert.are.equals(100, build.calcsTab.mainOutput.sharedGuardAbsorbRate)
		end)

		it("does not cap Surpassing Rearm chance at 100%", function()
			equipItem("Rarity: RARE\nTest Spear\nHunting Spear\nQuality: 0\nLevelReq: 1\nImplicits: 0\n")
			mainSkillFor("Caltrops 20/0  1\nRearm I 1/0  1")
			build.configTab.input.customMods = "Hazards have 100% chance to rearm after they are triggered"
			recalc()
			assert.are.equals(125, build.calcsTab.mainOutput.HazardRearmChance)
		end)

		it("overrides enemy Power", function()
			build.configTab.input.enemyPower = 7
			recalc()
			assert.are.equals(7, build.calcsTab.mainEnv.player.modDB:GetMultiplier("EnemyPower"))
		end)

	end)
end)
