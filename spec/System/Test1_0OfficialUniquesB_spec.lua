-- Official 1.0 notes, reworked uniques Keelhaul to Zerphi's Serape (package p12/uniq-b): the new calculable lines
describe("1.0 official reworked uniques (Keelhaul to Zerphi's Serape)", function()
	before_each(function()
		newBuild()
		for line, cached in pairs(modLib.parseModCache) do
			if not cached[1] then
				modLib.parseModCache[line] = nil
			end
		end
	end)

	local function findTag(mod, tagType)
		for _, tag in ipairs(mod) do
			if tag.type == tagType then
				return tag
			end
		end
	end

	it("Nebuloch gains 150% of Attack damage as Chaos while an Endurance Charge is available", function()
		local mods = modLib.parseMod("Attacks consume an Endurance Charge to gain 150% of Damage as extra Chaos Damage")
		assert.are.equals("Condition:HaveNebulochCrit", mods[1].name)
		assert.are.equals("DamageGainAsChaos", mods[2].name)
		local tag = findTag(mods[2], "Multiplier")
		assert.are.equals("NebulochCritUptime", tag.var)
		assert.are.near(150, mods[2].value * tag.limit, 0.001)
	end)

	it("The Pandemonius inverts elemental resistances of Frozen enemies", function()
		local mods = modLib.parseMod("Hits against Frozen Enemies treat Monster Elemental Resistance values as inverted")
		assert.are.equals("HitsInvertEleResChance", mods[1].name)
		assert.are.equals(1, mods[1].value)
		assert.are.equals("Frozen", findTag(mods[1], "ActorCondition").var)
	end)

	it("Stone of Lazhwar grants Block per 10% of maximum Mana at full Mana", function()
		local mods = modLib.parseMod("+5% to Block Chance per 10% of maximum Mana you have")
		assert.are.equals("BlockChance", mods[1].name)
		assert.are.equals(50, mods[1].value)
	end)

	it("Xoph's Blood takes non-Fire damage as Fire", function()
		local mods = modLib.parseMod("15% of Non-Fire Damage taken as Fire Damage")
		local names = { }
		for _, mod in ipairs(mods) do
			names[mod.name] = mod.value
		end
		assert.are.same({ PhysicalDamageTakenAsFire = 15, ColdDamageTakenAsFire = 15, LightningDamageTakenAsFire = 15, ChaosDamageTakenAsFire = 15 }, names)
	end)

	it("Zerphi's Serape scales Life Regeneration and degeneration with Souls", function()
		local mods = modLib.parseMod("3% increased Life Regeneration rate per Soul")
		assert.are.equals("LifeRegen", mods[1].name)
		assert.are.equals("SoulEater", findTag(mods[1], "Multiplier").var)
		mods = modLib.parseMod("Lose 1% of maximum Life per second while you have a Soul")
		assert.are.equals("LifeDegenPercent", mods[1].name)
		assert.are.equals("SoulEater", findTag(mods[1], "MultiplierThreshold").var)
	end)

	it("Lifesprig regenerates Life if you've used a Spell Recently", function()
		local mods = modLib.parseMod("8 Life Regeneration per second if you've used a Spell Recently")
		assert.are.equals("LifeRegen", mods[1].name)
		assert.are.equals("CastSpellRecently", findTag(mods[1], "Condition").var)
	end)

	it("Umbilicus Immortalis and Zerphi's Serape switch base on the 1.0 variant", function()
		for name, bases in pairs({ ["Umbilicus Immortalis"] = { "Linen Belt", "Rawhide Belt" }, ["Zerphi's Serape"] = { "Scalper's Jacket", "Torment Jacket" } }) do
			local raw
			for _, list in pairs(data.uniques) do
				for _, text in ipairs(list) do
					if text:match("^" .. name:gsub("%p", "%%%0") .. "\n") then
						raw = text
					end
				end
			end
			local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
			for variant, baseName in ipairs(bases) do
				item.variant = variant
				item:BuildAndParseRaw()
				assert.are.equals(baseName, item.baseName)
			end
		end
	end)
end)
