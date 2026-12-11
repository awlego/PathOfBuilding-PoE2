-- Path of Building
--
-- Module: Global
-- Global constants
--

colorCodes = {
	NORMAL = "^xC8C8C8",
	MAGIC = "^x8888FF",
	RARE = "^xFFFF77",
	UNIQUE = "^xAF6025",
	RELIC = "^x60C060",
	GEM = "^x74CABF",
	GEMINFO = "^x6F9A98",
	PROPHECY = "^xB54BFF",
	CURRENCY = "^xAA9E82",
	CRAFTED = "^xB8DAF1",
	ENCHANTED = "^xB8DAF1",
	CUSTOM = "^x5CF0BB",
	SOURCE = "^x88FFFF",
	UNSUPPORTED = "^xF05050",
	DISABLED = "^x7F7F7F",
	WARNING = "^xFF9922",
	TIP = "^x80A080",
	FIRE = "^xB97123",
	COLD = "^x3F6DB3",
	LIGHTNING = "^xADAA47",
	CHAOS = "^xD02090",
	POSITIVE = "^x33FF77",
	NEGATIVE = "^xDD0022",
	HIGHLIGHT ="^xFF0000",
	OFFENCE = "^xE07030",
	DEFENCE = "^x8080E0",
	SCION = "^xFFF0F0",
	MARAUDER = "^xE05030",
	WARRIOR = "^xE05030",
	RANGER = "^x70FF70",
	HUNTRESS = "^x70FF70",
	WITCH = "^x7070FF",
	SORCERESS = "^x7070FF",
	DUELIST = "^xE0E070",
	MERCENARY = "^xE0E070",
	TEMPLAR = "^xC040FF",
	DRUID = "^xC040FF",
	SHADOW = "^x30C0D0",
	MONK = "^x30C0D0",
	MAINHAND = "^x50FF50",
	MAINHANDBG = "^x071907",
	OFFHAND = "^xB7B7FF",
	OFFHANDBG = "^x070719",
	SHAPER = "^x55BBFF",
	ELDER = "^xAA77CC",
	FRACTURED = "^xA29160",
	MUTATED = "^xAE2E3B",
	ADJUDICATOR = "^xE9F831",
	BASILISK = "^x00CB3A",
	CRUSADER = "^x2946FC",
	EYRIE = "^xAAB7B8",
	CLEANSING = "^xF24141",
	TANGLE = "^x038C8C",
	CHILLBG = "^x151e26",
	FREEZEBG = "^x0c262b",
	SHOCKBG = "^x191732",
	SCORCHBG = "^x270b00",
	BRITTLEBG = "^x00122b",
	SAPBG = "^x261500",
	SCOURGE = "^xFF6E25",
	CRUCIBLE = "^xFFA500",
	GEMDESCRIPTION = "^xBAAD85",
	SPLITPERSONALITY = "^xFFD62A",
	VESTIGIAL = "^xCBA5F1",
	INTANGIBILITY = "^x9BF4BD",
	MEMORY = "^xBFE2FA",
	SPIRIT = "^xF5D076",
}
colorCodes.STRENGTH = colorCodes.MARAUDER
colorCodes.DEXTERITY = colorCodes.RANGER
colorCodes.INTELLIGENCE = colorCodes.WITCH

colorCodes.LIFE = colorCodes.MARAUDER
colorCodes.MANA = colorCodes.WITCH
colorCodes.ES = colorCodes.SOURCE
colorCodes.WARD = colorCodes.RARE
colorCodes.ARMOUR = colorCodes.NORMAL
colorCodes.EVASION = colorCodes.POSITIVE
colorCodes.RAGE = colorCodes.WARNING
colorCodes.PHYS = colorCodes.NORMAL
colorCodes.DESECRATED = colorCodes.RELIC

defaultColorCodes = copyTable(colorCodes)
function updateColorCode(code, color)
 	if colorCodes[code] then
		colorCodes[code] = color:gsub("^0", "^")
		if code == "HIGHLIGHT" then
			rgbColor = hexToRGB(color)
		end
	end
end

function hexToRGB(hex)
	hex = hex:gsub("%^x", "") -- Remove "^x" prefix
	hex = hex:gsub("0x", "") -- Remove "0x" prefix
	hex = hex:gsub("#", "") -- Remove '#' if present
	if #hex ~= 6 then
		return nil
	end
	local r = (tonumber(hex:sub(1, 2), 16)) / 255
	local g = (tonumber(hex:sub(3, 4), 16)) / 255
	local b = (tonumber(hex:sub(5, 6), 16)) / 255
	return {r, g, b}
end

function colorCodeToMarkupColour(code)
	code = code:gsub("%^x", "")
	local r = tonumber(code:sub(1, 2), 16)
	local g = tonumber(code:sub(3, 4), 16)
	local b = tonumber(code:sub(5, 6), 16)
	return string.format("<rgb(%d, %d, %d)>", r, g, b)
end
-- NOTE: the LuaJIT bitwise operations we have are not 64-bit for Lua numbers, which are doubles
-- (53-bit) so we need to implement them ourselves. We also cannot effectively use FFI `uint64_t` as
-- they would be boxed.
local HIGH_MASK_53 = 0x1FFFFF
-- Combining two 53-bit halves is done in an odd way as we have to do it while avoiding breaking
-- LuaJIT traces and pointless allocations. This code is often called in very hot loops.
local bit_band, bit_bor, bit_bxor = bit.band, bit.bor, bit.bxor
local m_floor = math.floor

local function or2(a, b)
	-- Split into high and low 32-bit parts and perform OR operation on both parts
	local high = bit_bor(m_floor(a / 0x100000000), m_floor(b / 0x100000000))
	local low = bit_bor(a % 0x100000000, b % 0x100000000)
	-- Combine the results
	return bit_band(high, HIGH_MASK_53) * 0x100000000 + low
end

local function and2(a, b)
	-- Split into high and low 32-bit parts and perform AND operation on both parts
	local high = bit_band(m_floor(a / 0x100000000), m_floor(b / 0x100000000))
	local low = bit_band(a % 0x100000000, b % 0x100000000)
	-- Combine the results
	return bit_band(high, HIGH_MASK_53) * 0x100000000 + low
end

local function xor2(a, b)
	-- Split into high and low 32-bit parts and perform XOR operation on both parts
	local high = bit_bxor(m_floor(a / 0x100000000), m_floor(b / 0x100000000))
	local low = bit_bxor(a % 0x100000000, b % 0x100000000)
	-- Combine the results
	return bit_band(high, HIGH_MASK_53) * 0x100000000 + low
end

function OR64(a, b, c, d, e, f, g, h)
	if b == nil then return a or 0 end
	local r = or2(a, b)
	if c == nil then return r end
	r = or2(r, c)
	if d == nil then return r end
	r = or2(r, d)
	if e == nil then return r end
	r = or2(r, e)
	if f == nil then return r end
	r = or2(r, f)
	if g == nil then return r end
	r = or2(r, g)
	if h == nil then return r end
	return or2(r, h)
end

function AND64(a, b, c, d, e, f, g, h)
	if b == nil then return a or 0 end
	local r = and2(a, b)
	if c == nil then return r end
	r = and2(r, c)
	if d == nil then return r end
	r = and2(r, d)
	if e == nil then return r end
	r = and2(r, e)
	if f == nil then return r end
	r = and2(r, f)
	if g == nil then return r end
	r = and2(r, g)
	if h == nil then return r end
	return and2(r, h)
end

function XOR64(a, b, c, d, e, f, g, h)
	if b == nil then return a or 0 end
	local r = xor2(a, b)
	if c == nil then return r end
	r = xor2(r, c)
	if d == nil then return r end
	r = xor2(r, d)
	if e == nil then return r end
	r = xor2(r, e)
	if f == nil then return r end
	r = xor2(r, f)
	if g == nil then return r end
	r = xor2(r, g)
	if h == nil then return r end
	return xor2(r, h)
end

function NOT64(a)
    -- Split into high and low 32-bit parts
    local ah = math.floor(a / 0x100000000)
    local al = a % 0x100000000

    -- Perform NOT operation on both parts
    local high = bit.bnot(ah)
    local low = bit.bnot(al)

    -- Convert negative numbers to their unsigned equivalents
    if high < 0 then high = high + 0x100000000 end
    if low < 0 then low = low + 0x100000000 end

    -- Use bit operations to combine the results
    -- This avoids potential floating-point precision issues
    return bit.band(high, HIGH_MASK_53) * 0x100000000 + low
end

function strHex64(value)
    -- Split into high and low 32-bit parts
    local high = math.floor(value / 0x100000000)
    local low = value % 0x100000000

    -- Stringify as two 8-digit hex values
    return string.format("0x%08X%08X", high, low)
end

ModFlag = { }
-- Damage modes
ModFlag.Attack =	 0x0000000000000001
ModFlag.Spell =		 0x0000000000000002
ModFlag.Hit =		 0x0000000000000004
ModFlag.Dot =		 0x0000000000000008
ModFlag.Cast =		 0x0000000000000010
ModFlag.Thorns =	 0x0000000000000020
-- Damage sources
ModFlag.Melee =		 0x0000000000000100
ModFlag.Area =		 0x0000000000000200
ModFlag.Projectile = 0x0000000000000400
ModFlag.SourceMask = 0x0000000000000600
ModFlag.Ailment =	 0x0000000000000800
ModFlag.MeleeHit =	 0x0000000000001000
ModFlag.Weapon =	 0x0000000000002000
-- Weapon types
ModFlag.Axe =		 0x0000000000010000
ModFlag.Bow =		 0x0000000000020000
ModFlag.Claw =		 0x0000000000040000
ModFlag.Dagger =	 0x0000000000080000
ModFlag.Mace =		 0x0000000000100000
ModFlag.Staff =		 0x0000000000200000
ModFlag.Sword =		 0x0000000000400000
ModFlag.Wand =		 0x0000000000800000
ModFlag.Unarmed =	 0x0000000001000000
ModFlag.Fishing =	 0x0000000002000000
ModFlag.Crossbow =	 0x0000000004000000
ModFlag.Flail =		 0x0000000008000000
ModFlag.Spear =		 0x0000000010000000
ModFlag.Warstaff =	 0x0000000020000000
ModFlag.Talisman =	 0x0000000040000000
-- Weapon classes
ModFlag.WeaponMelee =0x0000000100000000
ModFlag.WeaponRanged=0x0000000200000000
ModFlag.Weapon1H =	 0x0000000400000000
ModFlag.Weapon2H =	 0x0000000800000000
ModFlag.TrapTool =	 0x0000000080000000 -- 1.0 trap weapons
ModFlag.WeaponMask = 0x0000000FDFFF0000

KeywordFlag = { }
-- Skill keywords
KeywordFlag.Aura =		0x00000001
KeywordFlag.Curse =		0x00000002
KeywordFlag.Warcry =	0x00000004
KeywordFlag.Movement =	0x00000008
KeywordFlag.Physical =	0x00000010
KeywordFlag.Fire =		0x00000020
KeywordFlag.Cold =		0x00000040
KeywordFlag.Lightning =	0x00000080
KeywordFlag.Chaos =		0x00000100
KeywordFlag.Vaal =		0x00000200
KeywordFlag.Bow =		0x00000400
KeywordFlag.Arrow =		0x00000800
-- Skill types
KeywordFlag.Trap =		0x00001000
KeywordFlag.Mine =		0x00002000
KeywordFlag.Totem =		0x00004000
KeywordFlag.Minion =	0x00008000
KeywordFlag.Attack =	0x00010000
KeywordFlag.Spell =		0x00020000
KeywordFlag.Hit =		0x00040000
KeywordFlag.Ailment =	0x00080000
KeywordFlag.Brand =		0x00100000
-- Other effects
KeywordFlag.Poison =	0x00200000
KeywordFlag.Bleed =		0x00400000
KeywordFlag.Ignite =	0x00800000
-- Damage over Time types
KeywordFlag.PhysicalDot=0x01000000
KeywordFlag.LightningDot=0x02000000
KeywordFlag.ColdDot =	0x04000000
KeywordFlag.FireDot =	0x08000000
KeywordFlag.ChaosDot =	0x10000000
---The default behavior for KeywordFlags is to match *any* of the specified flags.
---Including the "MatchAll" flag when creating a mod will cause *all* flags to be matched rather than any.
KeywordFlag.MatchAll =	0x40000000

-- Helper function to compare KeywordFlags
local band = AND64
local bnot = NOT64
local MatchAllMask = bnot(KeywordFlag.MatchAll)


---@param keywordFlags number The KeywordFlags to be compared to.
---@param modKeywordFlags number The KeywordFlags stored in the mod.
---@return boolean Whether the KeywordFlags in the mod are satisfied.
function MatchKeywordFlags(keywordFlags, modKeywordFlags)
	-- Cache lookup
	local matchAll = band(modKeywordFlags, KeywordFlag.MatchAll) ~= 0
	local modMasked = band(modKeywordFlags, MatchAllMask)
	local keywordMasked = band(keywordFlags, MatchAllMask)

	local matches
	if matchAll then
		matches = band(keywordMasked, modMasked) == modMasked
	else
		matches = (modMasked == 0) or (band(keywordMasked, modMasked) ~= 0)
	end
	-- row[modKeywordFlags] = matches -- Add to cache
	return matches
end

-- Active skill types, used in ActiveSkills.dat and GrantedEffects.dat
-- Names taken from ActiveSkillType.dat
SkillType = {
	Attack = 1,
	Spell = 2,
	Projectile = 3, -- Specifically skills which fire projectiles
	DualWieldOnly = 4, -- Attack requires dual wielding, only used on Dual Strike
	Buff = 5,
	Minion = 6,
	Hit = 7, -- Skill hits (was Damage before 1.0, when attacks did not carry it)
	Area = 8,
	Duration = 9,
	ShieldSkill = 10,
	ProjectileSpeed = 11,
	HasReservation = 12,
	Totemable = 13, -- Skill can be turned into a totem
	ElementalStatus = 14, -- Causes elemental status effects, but doesn't hit (used on Herald of Ash to allow Elemental Proliferation to apply)
	MinionsCanExplode = 15,
	Chains = 16,
	Melee = 17,
	Strike = 18,
	Multicastable = 19, -- Spell can repeat via Spell Echo
	TotemCastsAlone = 20,
	CausesBurning = 21, -- Deals burning damage
	SummonsTotem = 22,
	TotemCastsWhenNotDetached = 23,
	Physical = 24,
	Fire = 25,
	Cold = 26,
	Lightning = 27,
	Triggerable = 28,
	TriggersOtherSkill = 29,
	TriggeredByTrap = 30,
	ThrowsTrap = 31,
	Movement = 32,
	DamageOverTime = 33,
	Triggered = 34,
	Vaal = 35,
	Aura = 36,
	CanTargetUnusableCorpse = 37, -- Doesn't appear to be used at all
	RangedAttack = 38,
	Chaos = 39,
	FixedSpeedProjectile = 40, -- Not used by any skill
	ThresholdJewelArea = 41, -- Allows Burning Arrow and Vigilant Strike to be supported by Inc AoE and Conc Effect
	ThresholdJewelProjectile = 42,
	ThresholdJewelDuration = 43, -- Allows Burning Arrow to be supported by Inc/Less Duration and Rapid Decay
	ThresholdJewelRangedAttack = 44,
	Channel = 45,
	DegenOnlySpellDamage = 46, -- Allows Contagion, Blight and Scorching Ray to be supported by Controlled Destruction
	InbuiltTrigger = 47, -- Skill granted by item that is automatically triggered, prevents trigger gems and trap/mine/totem from applying
	Golem = 48,
	Herald = 49,
	AuraAffectsEnemies = 50, -- Used by Death Aura, added by Blasphemy
	NoRuthless = 51,
	ThresholdJewelSpellDamage = 52,
	Cascadable = 53, -- Spell can cascade via Spell Cascade
	ProjectilesFromUser = 54, -- Skill can be supported by Volley
	MirageArcherCanUse = 55, -- Skill can be supported by Mirage Archer
	ProjectileSpiral = 56, -- Excludes Volley from Vaal Fireball and Vaal Spark
	SingleMainProjectile = 57, -- Excludes Volley from Spectral Shield Throw
	MinionsPersistWhenSkillRemoved = 58, -- Excludes Summon Phantasm on Kill from Manifest Dancing Dervish
	ProjectileNumber = 59, -- Allows LMP/GMP on Rain of Arrows and Toxic Rain
	Warcry = 60, -- Warcry
	Instant = 61, -- Instant cast skill
	Brand = 62,
	TargetsDestructibleCorpses = 63, -- Consumes corpses on use
	NonHitChill = 64,
	ChillingArea = 65,
	AppliesCurse = 66,
	Barrageable = 67,
	AuraDuration = 68,
	AreaSpell = 69,
	OR = 70,
	AND = 71,
	NOT = 72,
	AppliesMaim = 73,
	CreatesMinion = 74,
	Guard = 75,
	Travel = 76,
	Blink = 77,
	CanHaveBlessing = 78,
	ProjectilesNotFromUser = 79,
	AttackInPlace = 80,
	AttackInPlaceIsDefault = 81,
	Nova = 82,
	InstantNoRepeatWhenHeld = 83,
	InstantShiftAttackForLeftMouse = 84,
	AuraNotOnCaster = 85,
	Banner = 86,
	Rain = 87,
	Cooldown = 88,
	ThresholdJewelChaining = 89,
	Slam = 90,
	NonRepeatable = 91, -- Blood and Sand + Flesh and Stone
	UsedByTotem = 92,
	Steel = 93,
	Hex = 94,
	Mark = 95,
	Aegis = 96,
	Orb = 97,
	KillNoDamageModifiers = 98,
	RandomElement = 99, -- means elements cannot repeat
	Arcane = 100, -- means it is reliant on amount of mana spent
	FixedCastTime = 101,
	RequiresOffHandNotWeapon = 102,
	Link = 103,
	Blessing = 104,
	DynamicCooldown = 105,
	Microtransaction = 106,
	OwnerCannotUse = 107,
	ProjectilesNumberModifiersNotApplied = 108,
	TotemsAreBallistae = 109,
	SkillGrantedBySupport = 110,
	CrossbowSkill = 111,
	CrossbowAmmoSkill = 112,
	UseGlobalStats = 113,
	OngoingSkill = 114,
	UsableWhileShapeshifted = 115,
	Meta = 116,
	Bear = 117,
	Wolf = 118,
	Invokable = 119,
	CreatesSkeletonMinion = 120,
	CreatesUndeadMinion = 121,
	CreatesDemonMinion = 122,
	CommandsMinions = 123,
	ReservesManually = 124,
	ConsumesCharges = 125,
	SupportedByHourglass = 126,
	SupportedByBreachlordsAmalgam = 127,
	ConsumesFullyBrokenArmour = 128,
	SkillConsumesFreeze = 129,
	SkillConsumesIgnite = 130,
	SkillConsumesShock = 131,
	Wall = 132,
	Persistent = 133,
	UsableWhileMoving = 134,
	CanBecomeArrowRain = 135,
	MultipleReservation = 136,
	SupportedByElementalDischarge = 137,
	Limit = 138,
	Singlular = 139,
	GeneratesCharges = 140,
	EmpowersOtherSkill = 141,
	PerformsFinalStrike = 142,
	PerfectTiming = 143,
	Sustained = 144,
	ComboStacking = 145,
	SupportedByComboFinisher = 146,
	Offering = 147,
	Retaliation = 148,
	Shapeshift = 149,
	Invocation = 150,
	Grenade = 151,
	NoDualWield = 152,
	Jumping = 153,
	CannotChain = 154,
	CreatesGroundRune = 155,
	CreatesFissure = 156,
	NonWeaponAttack = 157,
	CreatesGroundEffect = 158,
	SupportedByComboMastery = 159,
	IceCrystal = 160,
	SkillConsumesPowerChargesOnUse = 161,
	SkillConsumesFrenzyChargesOnUse = 162,
	SkillConsumesEnduranceChargesOnUse = 163,
	SupportedByFerocity = 164,
	SupportedByPotential = 165,
	ProjectileNoCollision = 166,
	SupportedByExcise = 167,
	SupportedByExpanse = 168,
	SupportedByExecrate = 169,
	IsBlasphemy = 170,
	PersistentShowsCastTime = 171,
	GeneratesEnergy = 172,
	GeneratesRemnants = 173,
	CommandableMinion = 174,
	Bow = 175,
	AffectsPresence = 176,
	GainsStages = 177,
	HasSeals = 178,
	SupportedByExpand = 179,
	SupportedByUnleash = 180,
	SupportedBySalvo = 181,
	Spear = 182,
	GroundTargetedProjectile = 183,
	SupportedByFusillade = 184,
	HasUsageCondition = 185,
	SupportedByMobileAssault = 186,
	UsableWhileMounted = 187,
	Companion = 188,
	ConsumesInstillment = 189,
	CanCancelActions = 190,
	SupportedByUnmoving = 191,
	SupportedByCleanse = 192,
	Hazard = 193,
	SupportedByRally = 194,
	SupportedByFlamepierce = 195,
	SupportedByStormchain = 196,
	SupportedByFreezefork = 197,
	Palm = 198,
	CannotSpiritStrike = 199,
	SkillConsumesBleeding = 200,
	SkillConsumesPoison = 201,
	TargetsDestructibleRareCorpses = 202,
	SupportedByAncestralAid = 203,
	MinionsAreUndamagable = 204,
	GeneratesInfusion = 205,
	SkillConsumesParried = 206,
	DetonatesAfterTime = 207,
	NoAttackOrCastTime = 208,
	CreatesCompanion = 209,
	CannotTerrainChain = 210,
	SupportedByTumult = 211,
	RequiresCharges = 212,
	CannotConsumeCharges = 213,
	ConsumesRage = 214,
	NonDamageArmourBreak = 215,
	Necrotic = 216,
	Nature = 217,
	NoAttackInPlace = 218,
	DodgeReplacement = 219,
	SupportedByDurationThree = 220,
	ToggleSpawnedObjectTargetable_DefaultOn = 221,
	ToggleSpawnedObjectTargetable_DefaultOff = 222,
	ReserveInAllSets = 223,
	Unleashable = 224,
	CannotCreateJaggedGround = 225,
	SingleLevelSkill = 226,
	SupportedByZarokh = 227,
	ObjectDurability = 228,
	Detonator = 229,
	UnlimitedTotems = 230,
	SupportedByHaemoCrystals = 231,
	SupportedByFlamePillar = 232,
	CanCreateStoneElementals = 233,
	RemnantCannotBeShared = 234,
	GamepadDoNotForceSkillAtLocation = 235,
	GamepadDeflectable = 236,
	GamepadForceAllowInteraction = 237,
	Wyvern = 238,
	Plant = 239,
	Wind = 240,
	SupportedByHayoxi = 241,
	Storm = 242,
	DisableUpdateActionLocationAfterRelease = 243,
	InteractsWithElementalGround = 244,
	SupportedByNovaProjectiles = 245,
	UsedByProxy = 246,
	SupportedByEchoingCry = 247,
	RequiresBothHands = 248,
	SpecialAncestralBoost = 249,
	Runic = 250,
	AppliesCoating = 251,
	ConsumesCoating = 252,
	ReadiedSkill = 253,
	RequiresReadiedStance = 254,
	ActiveBlock = 255,
	EntersReadiedStance = 256,
	ReadiedStance = 257,
	SupportedByVruunsInevitablity = 258,
	SupportedByTulsAvalanche = 259,
	IndeterminateEmpowermentAmount = 260,
	GamepadDoNotChannelSkillAtLocation = 261,
	AffectedByCooldownRate = 262,
	AffectedByMinionDuration = 263,
	UsedByClone = 264,
	SupportedByAncestralWarriorTotem = 265,
	SupportedBySpellTotem = 266,
	SupportedByBallistaTotem = 267,
	SupportedByMortarTotem = 268,
	SupportedByFeralInvocation = 269,
	SupportedByDarkInvocation = 270,
	SupportedByMirageArcher = 271,
	SupportedByMirageDeadeye = 272,
	SupportedByHollowForm = 273,
	SupportedByAnimusSplinters = 274,
	HasNoCost = 275,
	SupportedByBattershout = 276,
	SupportedByRuneforgedBlades = 277,
	SupportedByExploitWeakness = 278,
	SupportedByDrainedAilment = 279,
	SkillConsumesDazed = 280,
	SupportedByDazzle = 281,
	SupportedByFrostfire = 282,
	SupportedByBitingFrost = 283,
	SupportedByJaggedGround = 284,
	SupportedByAbidingHex = 285,
	SupportedByFrenziedRiposte = 286,
	SupportedByCreepingChill = 287,
	SupportedByDemonMagus = 288,
	CannotHaveCooldown = 289,
	CannotHaveUsageCondition = 290,
	OnlyGrantedFromOffhand = 291,
	CreatesSandDisk = 292,
	KillingBlowsSliceEnemies = 293,
	AppliesWindBlades = 294,
	AppliesParried = 295,
	AppliesDecay = 296,
	CanGainGlory = 297,
	CreatesBuriedBlades = 298,
	BuriedBlade = 299,
	Fragment = 300,
	IceFragment = 301,
	OverchannelSkill = 302,
	GrantsStealth = 303,
	DoesNotBreakStealth = 304,
	TicksCooldownInStealth = 305,
	Bone = 306,
	ChannelSkillCanRequeue = 307,
	CreatesShades = 308,
	CreatesPackCompanion = 309,
	UsedByDemonShade = 310,
	SupportedByMeginordLineage = 311,
	SupportedByArmourImplosion = 312,
	NotUsedByDuplicants = 313,
	SupportedByDeadRinger = 314,
	SupportedBySoleraisSpite = 315,
	SupportedByBrutusBrain = 316,
	ConsumesInfusion = 317,
	CreatesGasCloud = 318,
	IsTempestBell = 319,
	Merging = 320,
	-- Removed from ActiveSkillType.dat in 1.0; kept so remaining references resolve to a type no skill has
	RemoteMined = 1001,
	Mineable = 1002,
	ReservationBecomesCost = 1003,
	Stance = 1004,
}

-- build reverse lookup
SkillTypeName = {}
for k, v in pairs(SkillType) do
  SkillTypeName[v] = k
end

GlobalCache = {
	cachedData = { MAIN = {}, CALCS = {}, CALCULATOR = {}, CACHE = {}, },
}

GlobalGemAssignments = { }
