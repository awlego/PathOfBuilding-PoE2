describe("1.0 support gem changes (Jagged Ground ... Xibaqua's Rending)", function()
	before_each(function()
		newBuild()
	end)

	local function gemByEffect(id)
		for _, gem in pairs(data.gems) do
			if gem.grantedEffectId == id then
				return gem
			end
		end
	end

	local function mainOutput(socketGroup)
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nRazor Quarterstaff")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup(socketGroup)
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("Rapid Attacks II grants 20% increased attack speed", function()
		local base = mainOutput("skillId:MeleeQuarterstaffPlayer Quarterstaff Strike 20/0  1").Speed
		newBuild()
		local supported = mainOutput("skillId:MeleeQuarterstaffPlayer Quarterstaff Strike 20/0  1\nRapid Attacks II 1/0  1").Speed
		assert.is_true(base > 0)
		assert.is_true(math.abs(supported / base - 1.2) < 0.001)
	end)

	it("Supercritical grants 75% increased Critical Damage Bonus", function()
		local base = mainOutput("Spark 20/0  1").CritMultiplier
		newBuild()
		local supported = mainOutput("Spark 20/0  1\nSupercritical 1/0  1").CritMultiplier
		assert.is_true(math.abs((supported - base) - 0.75) < 0.001)
	end)

	it("Heavy Projectiles I makes Projectiles deal 10% more damage", function()
		local base = mainOutput("Spark 20/0  1").AverageHit
		newBuild()
		local supported = mainOutput("Spark 20/0  1\nHeavy Projectiles I 1/0  1").AverageHit
		assert.is_true(math.abs(supported / base - 1.1) < 0.01)
	end)
end)
