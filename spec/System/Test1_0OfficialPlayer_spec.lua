-- Official 1.0 patch notes: Player Changes (Spirit buffs, Opening Blows, Necrotic Poison)
describe("1.0 official player changes", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	local function slamWithMods(mods)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nPlated Mace")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rolling Slam 20/0  1")
		build.configTab.input.customMods = mods
		return rebuild()
	end

	it("parses every Spirit buff stat line", function()
		for spirit, lines in pairs(data.possessionSpiritStats) do
			for _, line in ipairs(lines) do
				local mods, extra = modLib.parseMod(line)
				assert.is_nil(extra, spirit .. ": " .. line)
				assert.is_true(mods ~= nil and #mods > 0, spirit .. ": " .. line)
			end
		end
	end)

	it("applies the Spirit an item possesses you with", function()
		local mods = modLib.parseMod("Possessed by Spirit of the Boar")
		assert.are.equals("PossessedBySpirit", mods[1].name)
		assert.are.equals("boar", mods[1].value)
		local _, env = slamWithMods("Possessed by Spirit of the Boar")
		assert.are.equals(-8, env.modDB:Sum("INC", nil, "DamageTaken"))
		assert.are.equals(20, env.modDB:Sum("BASE", nil, "DamageGainAsPhysical"))
	end)

	it("applies the Spirit chosen in the config once", function()
		local _, env = slamWithMods("Possessed by Spirit of the Cat")
		local evasion = env.modDB:Sum("INC", nil, "Evasion")
		assert.are.equals(60, evasion)
		build.configTab.input.buffPossessedBySpirit = "cat"
		_, env = rebuild()
		assert.are.equals(60, env.modDB:Sum("INC", nil, "Evasion"))
	end)

	it("gives Spirit of the Stag +3% to maximum Elemental Resistances", function()
		local _, env = slamWithMods("")
		local before = env.modDB:Sum("BASE", nil, "FireResistMax", "ElementalResistMax")
		build.configTab.input.buffPossessedBySpirit = "stag"
		_, env = rebuild()
		assert.are.equals(before + 3, env.modDB:Sum("BASE", nil, "FireResistMax", "ElementalResistMax"))
	end)

	it("scales Opening Blow modifiers only with the Opening Blow or Full Life config", function()
		local _, env = slamWithMods("Opening Blows deal 50% more Damage")
		local base = env.player.mainSkill.skillModList:More(env.player.mainSkill.skillCfg, "Damage")
		build.configTab.input.conditionEnemyOpeningBlow = true
		_, env = rebuild()
		local opening = env.player.mainSkill.skillModList:More(env.player.mainSkill.skillCfg, "Damage")
		assert.are.near(base * 1.5, opening, 0.0001)
		build.configTab.input.conditionEnemyOpeningBlow = false
		build.configTab.input.conditionEnemyFullLife = true
		_, env = rebuild()
		assert.are.near(opening, env.player.mainSkill.skillModList:More(env.player.mainSkill.skillCfg, "Damage"), 0.0001)
	end)

	it("lets Necrotic Poison ignore the Poison limit", function()
		local mods = modLib.parseMod("Poison you inflict is Necrotic")
		local names = { }
		for _, mod in ipairs(mods) do
			names[mod.name] = mod
		end
		assert.is_not_nil(names.PoisonCanStack)
		assert.is_not_nil(names.NecroticPoison)
		assert.are.equals("OVERRIDE", names.PoisonStacks.type)
		local _, extra = modLib.parseMod("Poisons inflicted with this Weapon are Necrotic")
		assert.is_nil(extra)
	end)
end)
