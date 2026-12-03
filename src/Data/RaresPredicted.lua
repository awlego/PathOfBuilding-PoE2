-- Rare templates for the predicted 1.0 weapon bases (Data/Bases/predicted.lua), which the generated Data/Rares.lua cannot have.
-- Appended to data.rares by Modules/Data.lua. They mirror the generated bow templates: the same affix tiers (all of them roll
-- on trap bases, which share the bow affix pool), with +4 to Level of all Trap Skill Gems in place of +4 to Projectile Skills.
-- The base is the endgame-tier trap, itself an estimate (placeholder name "Expert Refined Trap").
-- The dagger templates mirror the generated spear templates (the other one-handed melee class, same affix pool) on the
-- endgame-tier daggers, also estimates (placeholder names "Expert Cinquedea" and "Expert Phantom Kris"). The 0.5 data has
-- dagger lines in Export/Bases/Rares.txt commented out, as daggers did not drop then.
return {
-- Traps
[[
+4 Physical Trap
Expert Refined Trap
Crafted: true
Prefix: LocalIncreasedPhysicalDamagePercent5
Prefix: LocalIncreasedPhysicalDamagePercentAndAccuracyRating5
Prefix: LocalAddedPhysicalDamage6
Suffix: LocalIncreasedAttackSpeed2
Suffix: LocalCriticalStrikeChance3
Suffix: GlobalTrapSkillGemLevelWeapon4
]],[[
+4 Elemental Trap
Expert Refined Trap
Crafted: true
Prefix: LocalAddedFireDamage8
Prefix: LocalAddedColdDamage8
Prefix: LocalAddedLightningDamage8
Suffix: LocalIncreasedAttackSpeed2
Suffix: LocalCriticalStrikeChance3
Suffix: GlobalTrapSkillGemLevelWeapon4
]],[[
+4 Trap Damage Trap
Expert Refined Trap
Crafted: true
Prefix: TrapDamageOnWeapon6
Prefix: TrapDamageAndManaOnWeapon5
Prefix: LocalAddedPhysicalDamage6
Suffix: TrapCriticalStrikeChance5
Suffix: TrapCriticalStrikeMultiplier5
Suffix: GlobalTrapSkillGemLevelWeapon4
]],
-- Daggers
[[
+4 Physical Dagger
Expert Cinquedea
Crafted: true
Prefix: LocalIncreasedPhysicalDamagePercent5
Prefix: LocalIncreasedPhysicalDamagePercentAndAccuracyRating5
Prefix: LocalAddedPhysicalDamage6
Suffix: LocalIncreasedAttackSpeed3
Suffix: LocalCriticalStrikeChance3
Suffix: GlobalMeleeSkillGemLevelWeapon4
]],[[
+4 Elemental Dagger
Expert Cinquedea
Crafted: true
Prefix: LocalAddedFireDamage8
Prefix: LocalAddedColdDamage8
Prefix: LocalAddedLightningDamage8
Suffix: LocalIncreasedAttackSpeed3
Suffix: LocalCriticalStrikeChance3
Suffix: GlobalMeleeSkillGemLevelWeapon4
]],[[
Critical Dagger
Expert Phantom Kris
Crafted: true
Prefix: LocalIncreasedPhysicalDamagePercent5
Prefix: LocalIncreasedPhysicalDamagePercentAndAccuracyRating5
Prefix: LocalAddedPhysicalDamage6
Suffix: LocalIncreasedAttackSpeed3
Suffix: LocalCriticalStrikeChance3
Suffix: LocalCriticalMultiplier3
]],
}
