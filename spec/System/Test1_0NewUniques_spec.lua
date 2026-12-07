describe("1.0 new uniques", function()
	-- Uniques added for the 1.0 patch notes from poe2db "Deferred" pages and vaal.tools tooltips. Each must load
	-- (its base exists) and every mod line must parse, except the mechanics PoB cannot model, listed here.
	local names = {
		sword = { "Elysium", "Benevolence", "Bluetongue", "Redbeak", "Oro's Sacrifice", "Agnar", "Hiltless" },
		bow = { "Windripper" },
		body = { "The Leviathan", "The Wanderer" },
		belt = { "Siegebreaker", "Molten Tenet" },
		helmet = { "Abyssus" },
		boots = { "Kaom's Roots" },
		staff = { "Ako's Answer", "The Watcher in the Dark" },
		sceptre = { "Hand of Weeping Black" },
		spear = { "Riptide" },
		wand = { "Ashcaller" },
	}
	-- Lines whose mechanic has no PoB support yet, per item. They stay as display-only text.
	local expectedUnsupported = {
		["Elysium"] = { ["Gain Sand-Ingrained after using a Skill from Ready Stance"] = true },
		["Benevolence"] = { ["Rallies for 11% of Weapon Damage"] = true },
		["Oro's Sacrifice"] = {
			["Gain 4% of Damage as extra Fire Damage per Sacrificial Flame"] = true,
			["Gain 1 Frenzy Charge every 1 second while at maximum Sacrificial Flame"] = true,
		},
		["Hiltless"] = {
			["You are Blood-Soaked"] = true,
			["Skills that consume Blood-Soaked deal 4 to 8 added Physical Damage per 10 Blood Loss you have"] = true,
			["Take Physical Damage equal to 8% of your maximum Life when you use an Attack"] = true,
			["Physical Damage taken this way causes Blood Loss"] = true,
		},
		["Windripper"] = {
			["Hits with this Weapon Penetrate infinite Lightning Resistance of Shocked monsters"] = true,
			["Hits with this Weapon Penetrate infinite Cold Resistance of Chilled monsters"] = true,
		},
		["The Leviathan"] = {
			["Gain 1 Leviathan Scale every 4 seconds"] = true,
			["Gain 3 Leviathan Scales for each Endurance Charge you consume"] = true,
		},
		-- Parsed as display-only since ModParser was extended, but Data/ModCache.lua still caches it as unsupported until it is
		-- regenerated.
		["The Wanderer"] = { ["You cannot increase the Rarity of Items found"] = true },
		["Siegebreaker"] = {
			["-1.5 seconds to Minion Revival timer when you cast Bunkerbuster"] = true,
		},
		["Kaom's Roots"] = {
			["Gain 1 Crushing Pressure every 0.25 seconds while stationary, up to a maximum of 10"] = true,
			["Consume 1 Crushing Pressure to Trigger Mountain's Wake every 0.20 seconds while moving"] = true,
		},
		["Ako's Answer"] = {
			["Strike Skills which create Bells are Ancestrally Boosted"] = true,
			["Skills which create Bells have +2 to Limit"] = true,
			["Bells you create are Immune to Elemental Ailments"] = true,
			["Hits with this Weapon do not count towards the number of Hits Bells take to destroy"] = true,
		},
		["The Watcher in the Dark"] = {
			["Minions explode on death, dealing 11% of their maximum Life as Physical Damage to enemies within 2 metres"] = true,
		},
		["Hand of Weeping Black"] = {
			["Has No Spirit"] = true,
			["Raise Zombie does not Consume a Corpse or Power Charge"] = true,
			["Take Physical Damage equal to 20% of your maximum Life plus maximum Energy Shield when you Raise a Zombie"] = true,
			["Raised Zombies are always empowered"] = true,
			["Raised Zombies have infinite Duration"] = true,
		},
		["Riptide"] = { ["246% increased Freeze Buildup inflicted on Parried targets"] = true },
		["Ashcaller"] = {
			["The next 3 Fire Spells you cast after gaining a Fire Infusion are Ancestrally Boosted"] = true,
			["Ancestral Boost has 20% increased effect on your skills per summoned Spirit of Ngamahu"] = true,
			["+1 to maximum Fire Infusions"] = true,
		},
	}

	local function find(list, name)
		for _, text in ipairs(list) do
			if text:match("^" .. name:gsub("%p", "%%%0") .. "\r?\n") then
				return text
			end
		end
	end

	for slot, list in pairs(names) do
		for _, name in ipairs(list) do
			it("loads " .. name .. " with no unexpected unsupported lines", function()
				local raw = find(data.uniques[slot], name)
				assert.is_not_nil(raw, name .. " missing from data.uniques." .. slot)
				local item = new("Item"):Item("Rarity: UNIQUE\n" .. raw)
				assert.is_not_nil(item.base, name .. " has an unknown base")
				local unexpected, unused = { }, { }
				for line in pairs(expectedUnsupported[name] or { }) do
					unused[line] = true
				end
				for _, group in ipairs({ item.implicitModLines, item.explicitModLines }) do
					for _, modLine in ipairs(group) do
						if modLine.extra then
							if (expectedUnsupported[name] or { })[modLine.line] then
								unused[modLine.line] = nil
							else
								table.insert(unexpected, modLine.line)
							end
						end
					end
				end
				assert.are.same({ }, unexpected)
				-- every listed line must really be unsupported, so the list cannot go stale
				assert.are.same({ }, unused)
			end)
		end
	end

	it("scales the Every Rage also grants lines with Rage", function()
		for _, line in ipairs({
			"Every Rage also grants 2 to 3 Added Physical Damage to Melee Attacks",
			"Every Rage also grants 1% increased Damage Taken",
			"Every Rage also grants 1 Life gained per enemy killed",
		}) do
			local mods, extra = modLib.parseMod(line)
			assert.is_nil(extra)
			assert.is_true(#mods >= 1)
			for _, mod in ipairs(mods) do
				assert.are.equals("Multiplier", mod[1].type)
				assert.are.equals("Rage", mod[1].var)
			end
		end
	end)
	it("treats the new unique extra-damage lines as conditional on the enemy", function()
		local mods = modLib.parseMod("Gain 25% of Damage as Extra Cold Damage against Frozen targets")
		assert.are.equals("DamageGainAsCold", mods[1].name)
		assert.are.equals("Frozen", mods[1][1].var)
		mods = modLib.parseMod("You have no Lightning Resistance")
		assert.are.equals("OVERRIDE", mods[1].type)
	end)
end)
