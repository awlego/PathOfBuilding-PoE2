-- Hand-built preview sword skills (Data/Skills/act_preview.lua + Data/GemsPreview.lua).
-- Level 13 values must reproduce the Gamescom Duelist demo tooltips.
local gemTooltip = require("Classes.GemTooltip")

describe("TestPreviewSwordSkills", function()
	before_each(function()
		newBuild()
	end)

	local function equip(raw)
		build.itemsTab:CreateDisplayItemFromRaw(raw)
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
	end

	local function mainSkillWithStatSet(skillLine, grantedEffectId, statSetIndex)
		build.skillsTab:PasteSocketGroup(skillLine)
		runCallback("OnFrame")
		local group = build.skillsTab.socketGroupList[#build.skillsTab.socketGroupList]
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		if statSetIndex then
			group.gemList[1].statSet = { [grantedEffectId] = statSetIndex }
			-- Stance-only stat sets need the matching stance configured
			local requireCondition = data.skills[grantedEffectId].statSets[statSetIndex].requireCondition
			build.configTab.input.bloodSandStance = ({ SandStance = "SAND", BloodStance = "BLOOD", ReadyStance = "READY" })[requireCondition] or "NONE"
			build.configTab.input.swordEnemyParried = requireCondition == "EnemyParried"
			build.configTab:BuildModList()
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("reproduces the level 13 tooltip numbers", function()
		local expected = {
			EngagePlayer = { baseMultiplier = 1.44, mana = 38 },
			HaemorrhagePlayer = { baseMultiplier = 0.89, mana = 17, attackSpeedMultiplier = 25 },
			RendingDashPlayer = { baseMultiplier = 1.41, mana = 44, attackSpeedMultiplier = -10, cooldown = 4.5 },
			ChargedSlashPlayer = { baseMultiplier = 1.33, mana = 18, attackSpeedMultiplier = 15 },
			EarthrendPlayer = { baseMultiplier = 0.66, mana = 19, attackSpeedMultiplier = 10 },
			BladeConduitPlayer = { baseMultiplier = 2.88, mana = 54, attackSpeedMultiplier = -35, cooldown = 6 },
			CyclonePlayer = { baseMultiplier = 0.78, attackSpeedMultiplier = 230 },
		}
		for skillId, values in pairs(expected) do
			local level = data.skills[skillId].levels[13]
			assert.are.equals(52, level.levelRequirement)
			assert.are.equals(values.baseMultiplier, level.baseMultiplier)
			assert.are.equals(values.mana, level.cost.Mana)
			assert.are.equals(values.attackSpeedMultiplier, level.attackSpeedMultiplier)
			assert.are.equals(values.cooldown, level.cooldown)
		end
		assert.are.equals(1500, data.skills.CyclonePlayer.levels[13].cost.ManaPerMinute)
		assert.are.equals(2.49, data.skills.EngagePlayer.statSets[2].levels[13].baseMultiplier)
		assert.are.equals(0.55, data.skills.CyclonePlayer.statSets[2].levels[13].baseMultiplier)
		-- Level 1 of the default attack is 100%, like every other default attack
		assert.are.equals(1, data.skills.MeleeOneHandSwordPlayer.levels[1].baseMultiplier)
		assert.are.equals("CyclonePlayer", data.gems["Metadata/Items/Gems/SkillGemCyclone"].grantedEffectId)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemCyclone"].reqStr)
	end)

	it("grants Sword Slash as the default attack for swords", function()
		assert.are.equals("Sword Slash", data.characterMeleeSkills["One Hand Sword"]["Unarmed"][1].name)
		assert.are.equals("Sword Slash", data.characterMeleeSkills["Two Hand Sword"]["Unarmed"][1].name)
		assert.are.equals("MeleeSwordSwordPlayer", data.characterMeleeSkills["One Hand Sword"]["One Hand Sword"][1].grantedEffectId)
	end)

	it("converts 75% of Charged Slash physical damage to lightning", function()
		equip("New Item\nShortsword\nQuality: 0")
		local output = mainSkillWithStatSet("Charged Slash 13/0  1")
		assert.is_true(output.MainHand.LightningHitAverage > 0)
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(75, mainSkill.skillModList:Sum("BASE", mainSkill.skillCfg, "SkillPhysicalDamageConvertToLightning"))
		assert.are.near(4.25, mainSkill.skillModList:More(mainSkill.skillCfg, "EnemyShockChance"), 0.0001)
	end)

	it("converts all of Blade Conduit's physical damage to lightning", function()
		equip("New Item\nShortsword\nQuality: 0")
		local output = mainSkillWithStatSet("Blade Conduit 13/0  1")
		assert.is_true(output.MainHand.LightningHitAverage > 0)
		assert.are.equals(0, output.MainHand.PhysicalHitAverage)
	end)

	it("hits every 0.15s with Cyclone sand disks", function()
		equip("New Item\nIron Greatsword\nQuality: 0")
		local output = mainSkillWithStatSet("Cyclone 13/0  1", "CyclonePlayer", 2)
		assert.are.near(0.15, output.HitTime, 0.0001)
	end)

	it("sends Cyclone blood waves every 0.62s, scaled by attack speed modifiers", function()
		equip("New Item\nIron Greatsword\nQuality: 0")
		local output = mainSkillWithStatSet("Cyclone 13/0  1", "CyclonePlayer", 3)
		assert.are.near(3.1 / 5, output.HitTime, 0.001)
		assert.are.equals(100, output.MainHand.BleedChanceOnHit)
		assert.is_true(output.BleedDPS > 0)

		build.configTab.input.customMods = "50% increased attack speed"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.near(3.1 / 5 / 1.5, build.calcsTab.mainOutput.HitTime, 0.001)
	end)

	it("puts you in no stance by default and sets stance conditions from config", function()
		equip("New Item\nShortsword\nQuality: 0")
		mainSkillWithStatSet("Engage 13/0  1")
		local modDB = build.calcsTab.mainEnv.player.modDB
		assert.is_falsy(modDB:Flag(nil, "Condition:BloodStance"))
		assert.is_falsy(modDB:Flag(nil, "Condition:ReadyStance"))

		build.configTab.input.bloodSandStance = "BLOOD"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		modDB = build.calcsTab.mainEnv.player.modDB
		assert.is_true(modDB:Flag(nil, "Condition:BloodStance"))
		assert.is_true(modDB:Flag(nil, "Condition:ReadyStance"))
		assert.is_falsy(modDB:Flag(nil, "Condition:SandStance"))
	end)

	it("requires dual swords or a two hand sword for Cyclone", function()
		equip("New Item\nShortsword\nQuality: 0")
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nSplintered Tower Shield\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.itemsTab.slots["Weapon 2"]:SetSelItemId(build.itemsTab.items[2].id)
		mainSkillWithStatSet("Cyclone 13/0  1", "CyclonePlayer", 1)
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Requires dual wielding or a Two Handed weapon", mainSkill.disableReason)
		-- Other sword skills still work with a shield
		mainSkillWithStatSet("Charged Slash 13/0  1")
		assert.is_nil(build.calcsTab.mainEnv.player.mainSkill.disableReason)
	end)

	it("only allows the Sand Disk and Blood Wave stat sets in their stance", function()
		equip("New Item\nIron Greatsword\nQuality: 0")
		mainSkillWithStatSet("Cyclone 13/0  1", "CyclonePlayer", 2)
		assert.is_nil(build.calcsTab.mainEnv.player.mainSkill.disableReason)
		build.configTab.input.bloodSandStance = "BLOOD"
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Sand Stance required (set it in the Configuration tab)", mainSkill.disableReason)
	end)

	it("adds Blood Loss damage to Rending Dash and Herald of Blood", function()
		equip("New Item\nShortsword\nQuality: 0")
		build.configTab.input.enemyBloodLoss = 1000
		build.configTab:BuildModList()
		local output = mainSkillWithStatSet("Rending Dash 13/0  1")
		-- Cooldown skills are shown as DPS, so the consumed Blood Loss is per second of cooldown-limited use
		assert.are.near(700 * output.Speed, output.BloodLossDamage, 0.001)
		assert.are.near(output.TotalDPS + output.BloodLossDamage, output.CombinedDPS, 0.01)

		-- Herald of Blood's explosion: 15% of Blood Loss at level 13
		local heraldId = "HeraldOfBloodPlayer"
		local output = mainSkillWithStatSet("Herald of Blood 13/0  1", heraldId, 2)
		assert.are.near(150, output.BloodLossDamage, 0.001)
	end)

	it("explodes Engage and Bleeds with Bloodied Blade only against Parried enemies", function()
		equip("New Item\nShortsword\nQuality: 0")
		mainSkillWithStatSet("Engage 13/0  1", "EngagePlayer", 2)
		assert.is_nil(build.calcsTab.mainEnv.player.mainSkill.disableReason)
		build.configTab.input.swordEnemyParried = false
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals("A Parried enemy required (set it in the Configuration tab)", build.calcsTab.mainEnv.player.mainSkill.disableReason)

		local output = mainSkillWithStatSet("Bloodied Blade 13/0  1")
		assert.are.equals(0, output.MainHand.BleedChanceOnHit or 0)
		build.configTab.input.swordEnemyParried = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.are.equals(100, build.calcsTab.mainOutput.MainHand.BleedChanceOnHit)
		assert.are.equals(48, data.skills.BloodiedBladePlayer.levels[13].cost.Mana)
	end)

	it("treats the enemy as Shocked on Blade Conduit's Shocked Ground", function()
		equip("New Item\nShortsword\nQuality: 0")
		mainSkillWithStatSet("Blade Conduit 13/0  1")
		build.configTab.input.swordEnemyOnShockedGround = true
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local enemyDB = build.calcsTab.mainEnv.enemyDB
		assert.is_true(enemyDB:Flag(nil, "Condition:Shocked"))
		assert.is_true(enemyDB:Flag(nil, "Condition:OnShockedGround"))
	end)

	it("reports Haemorrhage's Ruptured Bleeding as 200% of its Physical Hit damage", function()
		equip("New Item\nShortsword\nQuality: 0")
		build.configTab.input.customMods = "100% chance to inflict Bleeding on Hit"
		build.configTab:BuildModList()
		local output = mainSkillWithStatSet("Haemorrhage 13/0  1")
		assert.is_true(output.BleedDamage > 0)
		local expected = math.min(output.MainHand.PhysicalHitAverage * 2, output.BleedDamage)
		assert.are.near(expected, output.RupturedBleeding, 0.001)
		-- No Bleeding, nothing to Rupture
		build.configTab.input.customMods = ""
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		assert.is_nil(build.calcsTab.mainOutput.RupturedBleeding)
	end)

	it("lists parts the demo showed without numbers but refuses to calculate them", function()
		equip("New Item\nShortsword\nQuality: 0")
		mainSkillWithStatSet("Charged Slash 13/0  1", "ChargedSlashPlayer", 2)
		assert.are.equals("Preview: Readied Spin (Ready Stance) numbers were not shown yet, so it can't be calculated", build.calcsTab.mainEnv.player.mainSkill.disableReason)
		mainSkillWithStatSet("Perforate 13/0  1")
		assert.are.equals("Preview: Perforate numbers were not shown yet, so it can't be calculated", build.calcsTab.mainEnv.player.mainSkill.disableReason)
		assert.are.equals("Readied Spin (Ready Stance)", data.skills.ChargedSlashPlayer.statSets[2].label)
		assert.are.equals(3, #data.skills.EarthrendPlayer.statSets)
		assert.are.equals(3, #data.skills.HaemorrhagePlayer.statSets)
		assert.are.equals(2, #data.skills.MeleeOneHandSwordPlayer.statSets)
		assert.are.equals("Activated Wind Blades", data.skills.RendingDashPlayer.statSets[2].label)
		assert.are.equals(50, data.skills.RendingDashPlayer.statSets[2].baseMods[1].value)
		assert.are.equals("SwordParryPlayer", data.gems["Metadata/Items/Gems/SkillGemSwordParry"].grantedEffectId)
	end)

	it("renders gem tooltips for every preview gem", function()
		for gemId, gem in pairs(LoadModule("Data/GemsPreview")) do
			local tooltip = new("Tooltip"):Tooltip()
			gemTooltip.AddGemTooltip(tooltip, build, { gemData = data.gems[gemId], level = 13, quality = 20 })
			local text = { }
			for _, line in ipairs(tooltip.lines) do
				table.insert(text, line.text or "")
			end
			assert.is_truthy(table.concat(text, " "):find(gem.name, 1, true), gemId)
		end
	end)

	it("calculates every preview skill and stat set with one hand, two hand and dual swords", function()
		local loadouts = {
			{ "New Item\nShortsword\nQuality: 0" },
			{ "New Item\nIron Greatsword\nQuality: 0" },
			{ "New Item\nShortsword\nQuality: 0", "New Item\nShortsword\nQuality: 0" },
		}
		local gems = { "Engage", "Sword Parry", "Bloodied Blade", "Perforate", "World Cutter", "Cyclone", "Haemorrhage", "Rending Dash", "Charged Slash", "Earthrend", "Blade Conduit" }
		for _, loadout in ipairs(loadouts) do
			newBuild()
			for slotIndex, raw in ipairs(loadout) do
				build.itemsTab:CreateDisplayItemFromRaw(raw)
				build.itemsTab:AddDisplayItem()
				build.itemsTab.slots["Weapon " .. slotIndex]:SetSelItemId(build.itemsTab.items[slotIndex].id)
			end
			runCallback("OnFrame")
			for _, gemName in ipairs(gems) do
				local gemData = data.gems[data.gemForBaseName[gemName:lower()]]
				for statSetIndex in ipairs(gemData.grantedEffect.statSets) do
					local output = mainSkillWithStatSet(gemName .. " 20/0  1", gemData.grantedEffectId, statSetIndex)
					local label = gemName .. " #" .. statSetIndex .. " with " .. #loadout .. " weapon(s) " .. loadout[1]
					if gemData.grantedEffect.statSets[statSetIndex].previewUnknown then
						assert.is_truthy(build.calcsTab.mainEnv.player.mainSkill.disableReason:find("^Preview: "), label)
					elseif gemName == "Cyclone" and #loadout == 1 and loadout[1]:find("Shortsword") then
						assert.is_not_nil(build.calcsTab.mainEnv.player.mainSkill.disableReason, label)
					else
						assert.is_nil(build.calcsTab.mainEnv.player.mainSkill.disableReason, label)
						assert.is_true(output.TotalDPS > 0 or output.AverageDamage > 0, label)
					end
				end
			end
			-- The default attack follows the equipped swords
			local defaultGroup = build.skillsTab.socketGroupList[1]
			assert.are.equals("Default Attack", defaultGroup.source)
			assert.are.equals("Sword Slash", defaultGroup.gemList[1].gemData.name)
		end
	end)
end)
