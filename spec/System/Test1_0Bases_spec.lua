describe("1.0 weapon base changes", function()
	local function names(mods)
		local out = {}
		for _, m in ipairs(mods or {}) do out[#out + 1] = m.name end
		return table.concat(out, ",")
	end

	it("applies the attack speed, crit and reload changes", function()
		assert.are.equals(1.6, data.itemBases["Winged Spear"].weapon.AttackRateBase)
		assert.are.equals(1.55, data.itemBases["War Spear"].weapon.AttackRateBase)
		assert.are.equals(7.5, data.itemBases["Akoyan Spear"].weapon.CritChanceBase)
		assert.are.equals(1.55, data.itemBases["Akoyan Spear"].weapon.AttackRateBase)
		assert.are.equals(1.2, data.itemBases["Felled Greatclub"].weapon.AttackRateBase)
		assert.are.equals(1.0, data.itemBases["Massive Greathammer"].weapon.AttackRateBase)
		assert.are.equals(13, data.itemBases["Gothic Quarterstaff"].weapon.CritChanceBase)
		assert.are.equals(1.3, data.itemBases["Gothic Quarterstaff"].weapon.AttackRateBase)
		assert.are.equals(8.5, data.itemBases["Piercing Crossbow"].weapon.CritChanceBase)
		assert.are.equals(0.8, data.itemBases["Dyad Crossbow"].weapon.ReloadTimeBase)
		assert.are.equals(1.0, data.itemBases["Bleak Crossbow"].weapon.ReloadTimeBase)
		assert.are.equals(1.1, data.itemBases["Twin Crossbow"].weapon.ReloadTimeBase)
		assert.are.equals(0.5, data.itemBases["Runemastered Dyad Crossbow"].weapon.ReloadTimeBase)
		assert.are.equals(10, data.itemBases["Runemastered Dyad Crossbow"].weapon.CritChanceBase)
		assert.are.equals(61, data.itemBases["Wyrm Quarterstaff"].req.level)
		assert.are.equals(58, data.itemBases["Sanctified Staff"].req.level)
	end)

	it("scales two-handed base damage to 1.3x one-handed", function()
		-- Wrapped Quarterstaff was 7-12 physical
		assert.are.equals(7, data.itemBases["Wrapped Quarterstaff"].weapon.PhysicalMin)
		assert.are.equals(11, data.itemBases["Wrapped Quarterstaff"].weapon.PhysicalMax)
	end)

	it("Blackfire Crossbow deals fire damage and has an Ignite magnitude implicit", function()
		local base = data.itemBases["Blackfire Crossbow"]
		assert.are.equals(6, base.weapon.FireMin)
		assert.are.equals(36, base.weapon.FireMax)
		assert.is_nil(base.weapon.PhysicalMin)
		assert.are.equals("(30-40)% increased Magnitude of Ignite", base.implicit)
	end)

	it("round shields grant Parry", function()
		assert.are.equals("Grants Skill: Parry", data.itemBases["Hardwood Targe"].implicit)
		assert.are.equals("Grants Skill: Raise Shield", data.itemBases["Splintered Tower Shield"].implicit)
	end)

	it("parses the new implicit lines", function()
		local mods, extra = modLib.parseMod("Rain Skills fire 1 additional Projectile")
		assert.is_nil(extra)
		assert.are.equals("ProjectileCount", names(mods))
		mods, extra = modLib.parseMod("Bolts Pierce 1 additional target")
		assert.is_nil(extra)
		assert.are.equals("PierceCount", names(mods))
		mods, extra = modLib.parseMod("25% increased Melee Strike Range with this weapon")
		assert.is_nil(extra)
		assert.is_truthy(names(mods):find("MeleeWeaponRange", 1, true))
		mods, extra = modLib.parseMod("15% increased Cooldown Recovery Rate for Grenade Skills")
		assert.is_nil(extra)
		assert.are.equals("CooldownRecovery", names(mods))
		mods, extra = modLib.parseMod("30% increased Magnitude of Ignite")
		assert.is_nil(extra)
		assert.are.equals("AilmentMagnitude", names(mods))
	end)

	it("every changed implicit parses completely", function()
		for _, name in ipairs({ "Spiked Club", "Plated Mace", "Brigand Mace", "Marauding Mace", "Morning Star",
			"Dyad Crossbow", "Construct Crossbow", "Piercing Crossbow", "Blackfire Crossbow", "Trarthan Cannon" }) do
			local base = data.itemBases[name]
			for line in base.implicit:gmatch("[^\n]+") do
				if not line:match("^Grants Skill") then
					local mods, extra = modLib.parseMod((line:gsub("%((%d+)%-(%d+)%)", "%1")))
					assert.is_nil(extra, name .. ": " .. line)
				end
			end
		end
	end)
end)
