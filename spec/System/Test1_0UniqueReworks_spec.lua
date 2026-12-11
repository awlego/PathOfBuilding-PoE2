describe("1.0 unique reworks", function()
	before_each(function()
		newBuild()
	end)

	local function rebuild()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function unique(name, variant)
		for _, list in pairs(data.uniques) do
			for _, raw in pairs(list) do
				if type(raw) == "string" and raw:match("^%s*([^\n]+)") == name then
					local item = new("Item"):Item(raw, "UNIQUE", true)
					if variant then
						item.variant = variant
						item:BuildAndParseRaw()
					end
					return item
				end
			end
		end
	end

	local function findLine(item, text)
		for _, list in ipairs({ item.implicitModLines, item.explicitModLines }) do
			for _, modLine in ipairs(list) do
				if modLine.line:find(text, 1, true) and item:CheckModLineVariant(modLine) then
					return modLine
				end
			end
		end
	end

	local function findMod(modLine, name, modType)
		for _, mod in ipairs(modLine.modList or { }) do
			if mod.name == name and mod.type == modType then
				return mod
			end
		end
	end

	it("keeps the old version of a unique whose base changed as a Pre 1.0.0 variant", function()
		local current = unique("Midnight Braid")
		assert.are.equal("Current", current.variantList[current.variant])
		assert.are.equal("Linen Belt", current.baseName)
		assert.is_not_nil(findLine(current, "Gain Arcane Surge when you use a Mana Flask"))
		assert.is_not_nil(findLine(current, "increased Mana Recovery from Flasks"))
		assert.is_nil(findLine(current, "increased Life Recovery from Flasks"))
		assert.is_not_nil(findLine(current, "Charm Slot"))

		local legacy = unique("Midnight Braid", 1)
		assert.are.equal("Pre 1.0.0", legacy.variantList[legacy.variant])
		assert.are.equal("Rawhide Belt", legacy.baseName)
		assert.is_nil(findLine(legacy, "Gain Arcane Surge when you use a Mana Flask"))
		assert.is_not_nil(findLine(legacy, "increased Life Recovery from Flasks"))
		assert.is_not_nil(findLine(legacy, "Charm Slot"))
	end)

	it("gives Byrnabas its Lightning and Cold versions", function()
		local item = unique("Byrnabas")
		assert.are.same({ "Pre 0.1.1", "Pre 1.0.0", "Lightning", "Cold" }, item.variantList)
		assert.is_not_nil(findLine(item, "Storm Skills have +1 to Limit"))
		assert.is_nil(findLine(item, "Cannot be Shocked"))
	end)

	it("reads Olroth's Resolve's 1.0 Guard as the Runic Ward lost times the amount gained", function()
		local item = unique("Olroth's Resolve")
		local modLine = findLine(item, "of that amount as Guard")
		assert.is_not_nil(modLine)
		assert.is_nil(modLine.extra)
		local limit = findMod(modLine, "GuardAbsorbLimit", "BASE")
		assert.are.equal(100, limit[1].percent)
		assert.are.equal("Ward", limit[1].stat)
	end)

	it("models effects that alternate at half their value", function()
		local item = unique("The Knight-errant")
		local modLine = findLine(item, "Alternating every 5 seconds:")
		assert.is_not_nil(modLine)
		assert.is_nil(modLine.extra)
		assert.are.equal("Alternating every 5 seconds:\n100% increased Armour\n100% increased Evasion Rating", modLine.line)
		assert.are.equal(50, findMod(modLine, "Armour", "INC").value)
		assert.are.equal(50, findMod(modLine, "Evasion", "INC").value)
		-- the two effects are not also applied on their own
		assert.is_nil(findLine(item, "100% increased Evasion Rating") ~= modLine and findLine(item, "100% increased Evasion Rating") or nil)

		local keeper = unique("Keeper of the Arc")
		local influx = findLine(keeper, "Runic Influx")
		assert.are.equal(-25, findMod(influx, "DamageTakenWhenHit", "MORE").value)
		assert.are.equal(-25, findMod(influx, "DamageTaken", "MORE").value)
	end)

	it("lets Nebuloch's 1.0 version gain Chaos Damage by its Endurance Charge uptime", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
		build.configTab.input.customMods = "Damaging Attacks which do not already consume Endurance Charges consume an Endurance Charges if able to Gain 150% of damage as Chaos damage"
		local full = rebuild().MainHand.ChaosHitAverage
		assert.is_true(full > 0)
		build.configTab.input.nebulochCritUptime = 50
		assert.are.near(full / 2, rebuild().MainHand.ChaosHitAverage, 1)
		build.configTab.input.nebulochCritUptime = 0
		assert.are.equal(0, rebuild().MainHand.ChaosHitAverage or 0)
	end)

	it("ignores the Strength requirement of the main hand weapon with Treefingers", function()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nMarauding Mace")
		build.itemsTab:AddDisplayItem()
		assert.are.equal(163, rebuild().ReqStr)
		build.configTab.input.customMods = "Ignore Strength Requirements of main hand Weapon"
		assert.is_true((rebuild().ReqStr or 0) < 163)
	end)

	it("scales Wayfarer by the Waypoints Discovered", function()
		build.configTab.input.customMods = "Wayfarer"
		local base = rebuild()
		local armour, fire = base.Armour, base.FireResistTotal
		assert.is_truthy(build.calcsTab.mainEnv.multipliersUsed["WaypointDiscovered"])
		build.configTab.input.multiplierWaypointDiscovered = 10
		local out = rebuild()
		assert.are.equal(armour + 50, out.Armour)
		assert.are.equal(fire + 10, out.FireResistTotal)
	end)

	it("offers the Packleader and Redblade Ferocity options", function()
		build.configTab.input.customMods = "Packleader\nGain Redblade Ferocity for 8 seconds when your Warcry counts at least 20 Power"
		rebuild()
		assert.is_truthy(build.calcsTab.mainEnv.modsUsed["Condition:HavePackleader"])
		assert.is_truthy(build.calcsTab.mainEnv.conditionsUsed["RedbladeFerocity"])
	end)

	it("grants Executioner's Culling Strike Threshold and Damage against Low Life enemies", function()
		local modList = modLib.parseMod("You have Executioner")
		assert.are.equal("CullPercent", modList[1].name)
		assert.are.equal(100, modList[1].value)
		assert.are.equal("Damage", modList[2].name)
		assert.are.equal("LowLife", modList[2][1].var)
	end)
end)
