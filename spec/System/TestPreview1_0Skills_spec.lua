-- The 1.0.0 patch notes' "Added a new Skill" list (Data/Skills/act_preview.lua + Data/GemsPreview.lua, section
-- "1.0 patch notes: new active skills"). Every listed name must be a selectable gem that computes without error.
describe("TestPreview1_0Skills", function()
	before_each(function()
		newBuild()
	end)

	-- The notes' names are translations. These are gems under GGG's English name (see act_preview.lua for the reasoning).
	local translated = {
		["Blade of Thunder"] = "Blade Conduit",
		["Blade Blast"] = "Blade Plunge",
		["Blind Fury"] = "Blood Rage",
		["Bloodsoaked Blade"] = "Bloodied Blade",
		["Echoing Strike"] = "Echoing Strikes",
		["Scavenge"] = "Scrap Collector",
		["Smoke Cloak"] = "Shroud",
	}
	local listed = {
		"Arcane Parry", "Blade of Thunder", "Blade of Night", "Blade Blast", "Blade Vortex", "Blind Fury", "Bloodsoaked Blade",
		"Charged Slash", "Cloak of Darkness", "Cluster Trap", "Cobra Lash", "Concussive Trap", "Contingency Plan", "Cyclone",
		"Detonate", "Duplicity", "Earthrend", "Echoing Strike", "Eclipse", "Electrocution Trap", "Engage", "Ethereal Knives",
		"Exsanguinate", "Fire Trap", "Freezing Trap", "Gladiator's Prowess", "Grim Bargain", "Haemorrhage", "Intimidate",
		"Lacerate", "Molten Forge", "Null Trap", "Perforate", "Pestilent Volley", "Poison Trap", "Rain of Steel", "Rending Dash",
		"Sand Scour", "Sand Surge", "Scavenge", "Seething Metal", "Shadow Assault", "Shadow Extraction", "Shock and Awe",
		"Smoke Cloak", "Slicing Winds", "Soul Extraction", "Viper Strike", "Whirling Blades", "Whispers of the Damned", "Worldcutter",
	}

	local function gemByName(name)
		for _, gem in pairs(data.gems) do
			if gem.name == name then
				return gem
			end
		end
	end

	it("has a gem for every new skill in the patch notes", function()
		assert.are.equals(51, #listed)
		for _, name in ipairs(listed) do
			local gem = gemByName(translated[name] or name)
			assert.is_not_nil(gem, name)
			assert.is_not_nil(data.skills[gem.grantedEffectId], name)
		end
	end)

	it("computes every new skill without error", function()
		for _, name in ipairs(listed) do
			local gem = gemByName(translated[name] or name)
			newBuild()
			build.skillsTab:PasteSocketGroup(gem.name .. " 13/0  1")
			runCallback("OnFrame")
			build.mainSocketGroup = #build.skillsTab.socketGroupList
			build.buildFlag = true
			runCallback("OnFrame")
			assert.is_not_nil(build.calcsTab.mainOutput, name)
			assert.is_not_nil(build.calcsTab.mainEnv.player.mainSkill, name)
		end
	end)

	it("reproduces the new tooltips", function()
		-- Rain of Steel, level 13: Cost 41 Mana, Attack Speed 50% of base, Attack Damage 282%
		local rain = data.skills.RainOfSteelPlayer.levels[13]
		assert.are.equals(2.82, rain.baseMultiplier)
		assert.are.equals(41, rain.cost.Mana)
		assert.are.equals(-50, rain.attackSpeedMultiplier)
		assert.are.equals(52, rain.levelRequirement)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemRainOfSteel"].reqStr)
		-- Spirit gems
		assert.are.equals(30, data.skills.ArcaneParryPlayer.levels[13].spiritReservationFlat)
		assert.are.equals(30, data.skills.SeethingMetalPlayer.levels[13].spiritReservationFlat)
		assert.are.equals(60, data.skills.CloakOfDarknessPlayer.levels[14].spiritReservationFlat)
		assert.are.equals(30, data.skills.ScrapCollectorPlayer.levels[12].spiritReservationFlat)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemCloakOfDarkness"].reqInt)
		assert.are.equals(50, data.gems["Metadata/Items/Gems/SkillGemArcaneParry"].reqStr)
	end)

	it("calculates Rain of Steel with a sword and reserves Spirit for the new buffs", function()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: NORMAL\nShortsword\nShortsword")
		build.itemsTab:AddDisplayItem()
		runCallback("OnFrame")
		build.skillsTab:PasteSocketGroup("Rain of Steel 13/0  1")
		runCallback("OnFrame")
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.skillsTab:PasteSocketGroup("Cloak of Darkness 14/0  1")
		runCallback("OnFrame")
		build.buildFlag = true
		runCallback("OnFrame")
		local output = build.calcsTab.mainOutput
		assert.is_true(output.AverageDamage > 0)
		assert.are.equals(60, output.SpiritReserved)
	end)

	it("disables the parts with no numbers, with a Preview reason", function()
		for _, name in ipairs({ "Lacerate", "Cobra Lash", "Gladiator's Prowess", "Sand Surge", "Shock and Awe" }) do
			newBuild()
			-- Lacerate needs a Sword or Axe
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nShortsword\nQuality: 0")
			build.itemsTab:AddDisplayItem()
			runCallback("OnFrame")
			build.skillsTab:PasteSocketGroup(name .. " 13/0  1")
			runCallback("OnFrame")
			build.mainSocketGroup = #build.skillsTab.socketGroupList
			build.buildFlag = true
			runCallback("OnFrame")
			local mainSkill = build.calcsTab.mainEnv.player.mainSkill
			assert.is_truthy(mainSkill.disableReason and mainSkill.disableReason:match("^Preview:"), name .. ": " .. tostring(mainSkill.disableReason))
		end
	end)
end)
