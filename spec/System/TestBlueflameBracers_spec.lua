describe("Blueflame Bracers (1.0 preview)", function()
	before_each(function()
		newBuild()
	end)

	it("parses the cold-contributes-to-ignite line without removing chill", function()
		local mods, extra = modLib.parseMod("Cold Damage from Hits also Contributes to Flammability and Ignite Magnitudes")
		assert.is_nil(extra)
		assert.are.equals(1, #mods)
		assert.are.equals("ColdCanIgnite", mods[1].name)
	end)

	it("the 1.0 variant has the new mods and grants Frostflame, which hits twice per second", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local raw
		for _, text in ipairs(data.uniques.gloves) do
			if text:match("^Blueflame Bracers") then
				raw = text
			end
		end
		assert.is_not_nil(raw)
		local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
		assert.are.equals("1.0 (Preview)", item.variantList[#item.variantList])
		assert.are.equals(#item.variantList, item.variant)
		-- (120-160)% increased Armour and Energy Shield (official 1.0 notes) at its default mid roll of 140%
		assert.are.equals(118, item.armourData.Armour)
		assert.are.equals(36, item.armourData.EnergyShield)
		local grants, canIgnite, intel
		for _, mod in ipairs(item.modList) do
			if mod.name == "ExtraSkill" then
				grants = mod.value
			elseif mod.name == "ColdCanIgnite" then
				canIgnite = true
			elseif mod.name == "Int" then
				intel = true
			end
		end
		assert.is_not_nil(grants)
		assert.are.equals("FrostflamePlayer", grants.skillId)
		assert.are.equals(19, grants.level)
		assert.is_true(canIgnite)
		assert.is_nil(intel)

		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. raw)
		build.itemsTab:AddDisplayItem()
		build.buildFlag = true
		runCallback("OnFrame")
		build.mainSocketGroup = 1
		build.buildFlag = true
		runCallback("OnFrame")
		local output, env = build.calcsTab.mainOutput, build.calcsTab.mainEnv
		local skill = env.player.mainSkill
		assert.are.equals("FrostflamePlayer", skill.activeEffect.grantedEffect.id)
		assert.is_nil(skill.disableReason)
		assert.are.equals(70, output.ColdMinBase)
		assert.are.equals(105, output.ColdMaxBase)
		assert.are.equals(0.5, output.HitTime)
		assert.are.near(output.AverageDamage * 2, output.TotalDPS, 0.01)
	end)
end)
