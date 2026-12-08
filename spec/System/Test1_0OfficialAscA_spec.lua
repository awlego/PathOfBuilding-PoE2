-- Official 1.0 patch notes: Warbringer, Smith of Kitava, Titan and Tactician changes (package asc-a)
describe("Test1_0OfficialAscA", function()
	before_each(function()
		newBuild()
	end)

	local function findNode(tree, ascendancy, name)
		for _, node in pairs(tree.nodes) do
			if node.dn == name and node.ascendancyName == ascendancy then
				return node
			end
		end
	end

	local function recalc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
	end

	local function levelStats(skillId, level, quality)
		local grantedEffect = data.skills[skillId]
		return calcLib.buildSkillInstanceStats({ level = level, quality = quality or 0 }, grantedEffect, grantedEffect.statSets[1])
	end

	it("updates the Warbringer, Titan and Tactician nodes in the predicted tree", function()
		local tree = main:LoadTree("1_0")
		local turtle = findNode(tree, "Warbringer", "Turtle Charm")
		assert.are.equals("You take 15% of damage from Blocked Hits", turtle.sd[1])
		assert.are.equals(15, turtle.mods[1].list[1].value)
		local wall = findNode(tree, "Warbringer", "Wooden Wall")
		assert.are.equals(30, wall.mods[1].list[1].value)
		assert.are.equals("TakenFromTotemsBeforeYou", wall.mods[1].list[1].name)
		for _, id in ipairs({ 10072, 25935 }) do
			assert.are.equals("8% increased Block chance", tree.nodes[id].sd[1])
		end
		assert.are.equals("35% Surpassing chance for Slam Skills you use yourself to cause an additional Aftershock", findNode(tree, "Titan", "Earthbreaker").sd[1])
		assert.are.equals("Skills can store up to double their maximum Glory", findNode(tree, "Tactician", "Whoever Pays Best").sd[2])
		-- 0.5 stays as it was
		local old = main:LoadTree("0_5")
		assert.are.equals("6% increased Block chance", old.nodes[10072].sd[1])
	end)

	it("gives Fire Spell on Hit 20-400% increased Damage and 0-30% Energy from quality", function()
		assert.are.equals(20, levelStats("SupportMetaCastFireSpellOnHitPlayer", 1)["damage_+%"])
		assert.are.equals(400, levelStats("SupportMetaCastFireSpellOnHitPlayer", 20)["damage_+%"])
		local base = levelStats("MetaCastFireSpellOnHitPlayer", 20)["energy_generated_+%"]
		assert.are.equals(base + 30, levelStats("MetaCastFireSpellOnHitPlayer", 20, 20)["energy_generated_+%"])
	end)

	it("gives Manifest Weapon minions 50% more damage", function()
		assert.are.equals(50, levelStats("ManifestWeaponPlayer", 1)["active_skill_minion_damage_+%_final"])
	end)

	it("makes Pinned enemies take 20% increased Physical Damage with Ancestral Spirits", function()
		local spec = build.spec
		spec:SelectClass(spec.tree.classNameMap["Warrior"])
		spec:SelectAscendClass(spec.tree.ascendNameMap["Warbringer"].ascendClassId)
		local node = findNode(spec.tree, "Warbringer", "Answered Call")
		spec:AllocNode(spec.nodes[node.id])
		build.configTab.input.conditionEnemyPinned = true
		recalc()
		local enemyDB = build.calcsTab.mainEnv.enemyDB
		assert.are.equals(20, enemyDB:Sum("INC", nil, "PhysicalDamageTaken"))
		build.configTab.input.conditionEnemyPinned = false
		recalc()
		assert.are.equals(0, build.calcsTab.mainEnv.enemyDB:Sum("INC", nil, "PhysicalDamageTaken"))
	end)
end)
