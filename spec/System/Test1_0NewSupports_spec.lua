-- 1.0 patch notes: every "Added a new (Lineage) Support Gem" line is a selectable support gem
-- (Data/Skills/act_preview.lua and Data/GemsPreview.lua, "1.0 patch notes: new support gems").
describe("Test1_0NewSupports", function()
	before_each(function()
		newBuild()
	end)

	-- Patch note name (poe2db translation) -> PoB gem name, where English footage showed the gem under another name
	local renamed = {
		["Amplify"] = "Amplification",
		["Bloodvigour"] = "Bloodlust",
		["Concealment"] = "Conceal",
		["From the Frozen Edge"] = "From the Icy Brink",
		["Galvanic Blades I"] = "Galvanising Blades",
		["Galvanic Blades II"] = "Galvanising Blades II",
		["Glorious Slaughter"] = "Glorious Carnage",
		["Lightning Rod"] = "Lightning Rod Pillar",
		["Impaling Blades I"] = "Impaling Blade I",
		["Impaling Blades II"] = "Impaling Blade II",
		["Impaling Blades III"] = "Impaling Blade III",
		["Open Wounds"] = "Open Wound",
		["Open Wounds II"] = "Open Wound II",
		["Overloaded Channelling"] = "Overchannel",
		["Resilient Shroud I"] = "Resilient Shades I",
		["Resilient Shroud II"] = "Resilient Shades II",
		["Volatile Shroud"] = "Volatile Shades",
		["Windblade"] = "Wind Blades",
	}
	local lineage = { "Blacktongue's Lesson", "Wolfbane", "Siri's Lure", "Innocence's Ambition", "Lanra's Hurricane",
		"Meginord's Hubris", "Ngamahu's Flame", "Sevira's Devotion", "Sevira's Malice", "Shiras' Thirst", "Sorei's Wrath",
		"Verdant Lure" }
	local supports = { "Abundant Remnants I", "Abundant Remnants II", "Amplify", "Ancestral Advantage", "Ancestral Inferno",
		"Armour Implosion", "Atmospheric Mana", "Blade Burst", "Blood Harvest", "Bloodvigour", "Breaking Pin",
		"Cleaving Stance", "Cold Inhibitor", "Combust", "Concealment", "Corrode", "Defensive Stance", "Dismember I",
		"Dismember II", "Durability II", "Elemental Penetration", "Eroding Sands", "Enhanced Totems", "Excise",
		"Explosive Retreat", "Fire Inhibitor", "Font of Rage", "From the Frozen Edge", "Galvanic Blades I",
		"Galvanic Blades II", "Glorious Slaughter", "Gouge", "Lightning Rod", "Swelling Storm", "Impending Doom",
		"Impaling Blades I", "Impaling Blades II", "Impaling Blades III", "Infernal Empowerment", "Infusion Inhibitor",
		"Lightning Inhibitor", "Lunar Barrage", "Multitrap", "Open Wounds", "Open Wounds II", "Overloaded Channelling",
		"Paramount Fury", "Pin", "Preset Fuse", "Prolonged Electrocution", "Puppet Master I", "Puppet Master II", "Quench",
		"Rescue", "Resilient Shroud I", "Resilient Shroud II", "Sandstorm", "Searing Flame III", "Sharpened Blade",
		"Shattering Parry", "Easy Target", "Spectral Fusillade", "Spectral Twinshot", "Splintering Ice",
		"Staggering Ground", "Vampirism", "Volatile Shroud", "Windblade" }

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
				local gem = findGem(renamed[noteName] or noteName)
				-- Pin I is renamed Pin by the support changes; either name will do here
				if noteName == "Pin" then
					gem = gem or findGem("Pin I")
				end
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
