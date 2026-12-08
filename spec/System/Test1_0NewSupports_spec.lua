-- 1.0 patch notes: every "Added a new (Lineage) Support Gem" line is a selectable support gem
-- (Data/Skills/act_preview.lua and Data/GemsPreview.lua, "1.0 patch notes: new support gems").
describe("Test1_0NewSupports", function()
	before_each(function()
		newBuild()
	end)

	-- The official English names of the 1.0.0 notes (pathofexile2.com/community/post/683)
	local lineage = { "Darktongue's Reproach", "Greatwolf's Bane", "Hyrri's Draw", "Innocence's Ambition", "Lundara's Gale",
		"Meginord's Pride", "Ngamahu's Fire", "Sevira's Devotion", "Sevira's Malice", "Silas' Hunger", "Solerai's Spite",
		"Viridi's Lead" }
	local supports = { "Abundant Remnants I", "Abundant Remnants II", "Amplification", "Ancestral Advantage",
		"Ancestral Inferno", "Armour Implosion", "Atmospheric Mana", "Beguiling Shades", "Blade Eruption", "Blood Reave",
		"Bloodthirst", "Breaking Pin", "Cleaving Stance", "Cold Inhibitor", "Combustion", "Conceal", "Decay",
		"Defensive Stance", "Dismember I", "Dismember II", "Durability II", "Elemental Penetration", "Eroding Sands",
		"Escalating Totems", "Excision", "Explosive Retreat", "Fire Inhibitor", "Font of Anger", "From the Icy Brink",
		"Galvanising Blades I", "Galvanising Blades II", "Glorious Carnage", "Gouge", "Grounding Rod", "Growing Storm",
		"Imminent Doom", "Impaling Blade I", "Impaling Blade II", "Impaling Blade III", "Infernal Empowerment",
		"Infusion Inhibitor", "Lightning Inhibitor", "Lunar Bombardment", "Multitrap", "Open Wound", "Open Wound II",
		"Overchannel", "Overpowering Fury", "Pinned", "Planned Fuse", "Prolonged Electrocution", "Puppet Master I",
		"Puppet Master II", "Quench", "Reprieve", "Resilient Shades I", "Resilient Shades II", "Sandstorm",
		"Searing Flame III", "Sharpened Blades", "Shattering Parry", "Sitting Duck", "Skitterbots", "Spectral Staggershot",
		"Spectral Twinshot", "Splintering Ice", "Unstable Ground", "Vampirism", "Volatile Shades", "Wind Blades" }

	local function findGem(name)
		for _, gem in pairs(data.gems) do
			if gem.name == name then
				return gem
			end
		end
	end

	it("has every new support gem of the patch notes", function()
		for _, list in ipairs({ supports, lineage }) do
			for _, noteName in ipairs(list) do
				local gem = findGem(noteName)
				assert.is_not_nil(gem, noteName)
				assert.is_true(gem.grantedEffect.support, noteName)
				assert.is_falsy(gem.grantedEffect.legacy, noteName)
			end
		end
		for _, name in ipairs(lineage) do
			assert.is_true(findGem(name).grantedEffect.isLineage, name)
		end
	end)

	local function mainOutput(skillLine)
		build.skillsTab:PasteSocketGroup(skillLine)
		runCallback("OnFrame")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function bleedingEnemyWithClub()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nWooden Club\nQuality: 0")
		build.itemsTab:AddDisplayItem()
		build.configTab.input.conditionEnemyBleeding = true
		build.configTab:BuildModList()
		runCallback("OnFrame")
	end

	it("calculates Open Wound against a Bleeding enemy", function()
		bleedingEnemyWithClub()
		local base = mainOutput("Boneshatter 20/0  1")
		local baseDPS = base.TotalDPS
		newBuild()
		bleedingEnemyWithClub()
		local supported = mainOutput("Boneshatter 20/0  1\nOpen Wound II 1/0  1")
		local enemyDB = build.calcsTab.mainEnv.enemyDB
		assert.are.equals(15, enemyDB:Sum("INC", nil, "PhysicalDamageTaken"))
		assert.is_true(supported.TotalDPS > baseDPS)
	end)

	it("calculates Amplification's Shock magnitude", function()
		mainOutput("Spark 20/0  1\nAmplification 1/0  1")
		local mainSkill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals(30, mainSkill.skillModList:Sum("INC", mainSkill.skillCfg, "EnemyShockMagnitude"))
	end)
end)
