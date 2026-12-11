describe("Radiant Grief (1.0 preview)", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild(customMods)
		build.configTab.input.customMods = customMods
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	local function igniteMagnitudeInc(env)
		return env.player.mainSkill.skillModList:Sum("INC", { keywordFlags = KeywordFlag.Ignite }, "AilmentMagnitude")
	end

	it("parses the Light Radius to Ignite Magnitude line", function()
		local mods, extra = modLib.parseMod("Increases and Reductions to Light Radius also apply to Ignite Magnitude")
		assert.is_nil(extra)
		assert.are.equals("LightRadiusAppliesToIgniteMagnitude", mods[1].name)
	end)

	it("applies increases and reductions to Light Radius to Ignite Magnitude", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		local _, env = rebuild("30% increased Light Radius\n10% reduced Light Radius")
		local base = igniteMagnitudeInc(env)
		local baseDPS = build.calcsTab.mainOutput.IgniteDPS
		local _, env2 = rebuild("30% increased Light Radius\n10% reduced Light Radius\nIncreases and Reductions to Light Radius also apply to Ignite Magnitude")
		assert.are.equals(base + 20, igniteMagnitudeInc(env2))
		assert.is_true(baseDPS > 0)
		assert.is_true(build.calcsTab.mainOutput.IgniteDPS > baseDPS)
	end)

	it("the 1.0 variant grants Radiance, which is listed but not calculated", function()
		build.characterLevel = 90
		build.characterLevelAutoMode = false
		local raw
		for _, text in ipairs(data.uniques.helmet) do
			if text:match("^Radiant Grief") then
				raw = text
			end
		end
		assert.is_not_nil(raw)
		local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
		assert.are.equals("1.0 (Preview)", item.variantList[#item.variantList])
		assert.are.equals(#item.variantList, item.variant)
		local grants
		for _, mod in ipairs(item.modList) do
			if mod.name == "ExtraSkill" then
				grants = mod.value
			end
		end
		assert.is_not_nil(grants)
		assert.are.equals("RadiancePlayer", grants.skillId)
		assert.are.equals(19, grants.level)
		local flag = false
		for _, mod in ipairs(item.modList) do
			if mod.name == "LightRadiusAppliesToIgniteMagnitude" then
				flag = true
			end
		end
		assert.is_true(flag)

		build.itemsTab:CreateDisplayItemFromRaw("Rarity: UNIQUE\n" .. raw)
		build.itemsTab:AddDisplayItem()
		build.buildFlag = true
		runCallback("OnFrame")
		local found
		for _, activeSkill in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if activeSkill.activeEffect.grantedEffect.id == "RadiancePlayer" then
				found = activeSkill
			end
		end
		assert.is_not_nil(found)
		assert.is_truthy(found.disableReason:match("^Preview"))
	end)
end)
