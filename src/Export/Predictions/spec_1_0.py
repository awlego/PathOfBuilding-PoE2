"""Evidence-backed predictions for the PoE2 1.0 passive tree.

Entries cite the ExileCon 2026 livestream (poe2extractor repo, extractions/passive_tree_exilecon/) or, for TOOLTIPS,
Gingerhair's Act 5 demo video (extractions/act5_demo_gingerhair/).
  seen = read off an on-screen tooltip (exact text)
  said = from the transcript only (wording is our guess)

Placement is a guess: the videos show these nodes in close-up but not where they sit on the
whole tree, so each one is attached to the 0.5 notable whose theme matches best ("anchor").
"""

# New notables, attached to an existing notable in the same theme.
NOTABLES = [
    {
        "name": "Excruciation",
        "stats": [
            "30% increased Damage with Hits against Pinned Enemies",
            "Impales inflicted on targets Pinned by you have 50% increased Magnitude",
        ],
        "anchor": 60083,  # Pin and Run
        "evidence": "seen, Day1 2:56:02",
    },
    {
        "name": "Thrill of the Hunt",
        "stats": [
            "Recover 3% of maximum Life on Killing a Bleeding Enemy",
            "Gain 3 Rage when you kill a Bleeding Enemy",
        ],
        "anchor": 54990,  # Bloodletting
        "evidence": "seen, Day1 2:56:06",
    },
    {
        "name": "Practised Hunter",
        "stats": [
            "30% increased Damage if you've killed a Bleeding Enemy Recently",
        ],
        "anchor": 54990,  # Bloodletting; shown in the same cluster as Thrill of the Hunt
        "evidence": "seen, Day1 2:56:10",
    },
    {
        "name": "Tawhoa's Overgrowth",
        "stats": [
            "Your Melee Totems can be Overgrown",
            "Skills used by Overgrown Totems have:",
            "Fissures Branch an additional time",
            "Strikes deal Splash Damage",
            "Slams have 20% chance to cause an additional Aftershock",
        ],
        "anchor": 26339,  # Ancestral Artifice
        "evidence": "seen, Day1 2:56:16",
    },
    {
        "name": "Cataclysm",
        "stats": [
            "Your Molten Fissures Aftershock every 4 seconds",
        ],
        "anchor": 20251,  # Splitting Ground
        "evidence": "seen, Day1 2:56:21",
    },
    {
        "name": "Spring Forest",
        "stats": [
            "Mana Flasks gain 0.25 charges per Second",
            "Overgrow allied Plants in your Presence when you use a Flask",
        ],
        "anchor": 15114,  # Boundless Growth
        "evidence": "seen, Day1 2:56:28",
    },
    {
        "name": "Shattering Claws",
        "stats": [
            "Ice Fragments have a 20% chance to Detonate a second time",
        ],
        "anchor": 48658,  # Shattering
        "evidence": "seen, Day1 2:56:33",
    },
    {
        # The 1.0 patch notes change "Hardy Traveller" (0.5 Hale Traveller: 20% increased Life Recovery from Flasks, Life Flasks
        # gain 0.1 charges per Second) to 0.25 charges per second and 25% increased Life Flask Charges gained, so it still exists
        # in 1.0. The footage shows a small passive at its 0.5 spot, so it moved somewhere unseen: placed beside Staunching.
        "name": "Hale Traveller",
        "stats": [
            "25% increased Life Flask Charges gained",
            "Life Flasks gain 0.25 charges per Second",
        ],
        "anchor": 37408,  # Staunching (Life Flask charges)
        "evidence": "said, 1.0 patch notes (Hardy Traveller)",
        "note": "Changed by the 1.0 patch notes (%s) but not seen on the tree",
    },
    {
        # The official 1.0 notes fix its cast speed ("Fixed a bug causing the Casting Cascade and Effervescent Notable Passive
        # Skills to not grant increased cast speed"), so it exists in 1.0, but the footage shows nothing at its 0.5 spot
        "name": "Effervescent",
        "stats": [
            "4% increased Cast Speed for each different Spell you've Cast in the last eight seconds",
        ],
        "anchor": 33093,  # its own 0.5 spot
        "evidence": "official 1.0 patch notes, Passive Skill Tree bug fixes",
        "note": "Named in the %s but not found on the predicted tree; its 0.5 stats",
    },
]

# New keystones, each in its own group a short way outward from the anchor.
# The official 1.0 patch notes (pathofexile2.com/community/post/683, "Passive Skill Tree Changes") name six new keystones and
# say where each sits; their stat text below is the notes' wording, which wins over the footage and the talks.
# Where the footage shows a keystone at the stated spot, the keystone takes it (claim_near); see KEYSTONE_SWAPS and
# KEYSTONE_RELOCATE for the 0.5 keystones that had been put on those spots by their art.
OFFICIAL_NOTES = "official 1.0 patch notes"
KEYSTONES = [
    {
        # the name read off the keynote close-up; the translated notes called it Withering Collapse
        "name": "Withering Disintegration",
        "stats": [
            "Withered you inflict also increases Chaos Hit Damage Taken",
            "You deal no Damage over Time",
        ],
        "flavourText": "Chaos will unmake the world, piece by piece.",
        "anchor": 3492,  # Void (chaos, top of the tree)
        "icon_from": 42680,  # Blackflame Covenant
        "evidence": "official 1.0 patch notes ('to the north-east of the Witch/Sorceress starting location'); seen, Day1 2:56:12",
    },
    {
        "name": "Emergency Aid",
        "stats": [
            "Your Companions use your Life Flasks when reaching Low Life",
        ],
        "anchor": 25100,  # Oasis (flasks)
        # "to the south-east of the Duelist/Mercenary starting location": one of the two keystones there whose art matches no
        # 0.5 keystone (the footage pass took this one for Oasis by eye, likely, not certain; see KEYSTONE_RELOCATE)
        "claim_near": (5038, 6030),
        "icon_from": 25100,
        "evidence": "official 1.0 patch notes ('to the south-east of the Duelist/Mercenary starting location')",
    },
    {
        "name": "Trarthan Ingenuity",
        "stats": [
            "You can use Grenade Skills with any Main Hand Martial Weapon",
            "Grenade Skills require consuming 10 Mana Flask Charges",
        ],
        "anchor": 14226,  # Dance with Death's 0.5 spot
        # also "to the south-east of the Duelist/Mercenary starting location": the other keystone there whose art matches no 0.5
        # keystone. It is where Dance with Death sat in 0.5 (taken for it by position), but the notes move Dance with Death
        # to the Duelist area
        "claim_near": (9088, 6375),
        "icon_from": 32349,  # Giant's Blood (wield a weapon type anywhere)
        "evidence": "official 1.0 patch notes ('to the south-east of the Duelist/Mercenary starting location')",
    },
    {
        "name": "Arcane Archery",
        "stats": [
            "You can equip a Wand while wielding a Bow",
            "50% reduced bonuses gained from Equipped Wand",
        ],
        "anchor": 49363,
        # "to the east of the Ranger/Huntress starting location": the only keystone east of that start other than Heartstopper
        # (in its 0.5 place). The footage pass took it for Wildsurge Incantation by eye (likely, not certain; art matcher
        # rank 8); Wildsurge moves (see KEYSTONE_SWAPS)
        "claim_near": (5842, 1011),
        "icon_from": 61942,  # Lord of the Wilds (equip one weapon while wielding another)
        "evidence": "official 1.0 patch notes ('to the east of the Ranger/Huntress starting location'); said, ExileCon Day2 6:05:31",
    },
    {
        "name": "Embrace the Night",
        # The Acolyte of Chayula's 0.5 Darkness notable (41076) moved to the main tree with Darkness renamed Nightguard
        "stats": [
            "You have no Spirit",
            "Base Maximum Nightguard is 100",
            "+10 to Maximum Nightguard per Level",
            "Damage taken is Reserved from Nightguard before being taken from Life or Energy Shield",
            "Nightguard Reservation lasts for 5 seconds",
        ],
        "anchor": 56063,  # Lingering Horror (chaos, near the Monk start)
        # the new keystone with a purple-black eye icon (Act 5 demo G 0:00:13-0:00:37, poe2db screenshot), north-east of the
        # Shadow/Monk start as the notes say
        "claim_near": (9133, -5552),
        "icon_from": 56349,  # Chaos Inoculation
        "evidence": "official 1.0 patch notes ('to the north-east of the Shadow/Monk starting location'); said, Day1 3:01:49 'the old darkness mechanic the Acolyte had has been completely moved into a keystone on the main passive tree'",
    },
    {
        "name": "Indomitable Will",
        "stats": [
            "Modifiers which add a percentage of maximum Energy Shield to your Stun or Ailment Threshold add a percentage of maximum Mana to your Stun or Ailment Threshold instead",
        ],
        "anchor": 3894,  # Eldritch Will (ES stun/ailment threshold)
        # the new keystone 2100 units from Eldritch Will, blue-white art (Day1 2:56:02 close-up, poe2db screenshot), north-west
        # of the Witch/Sorceress start as the notes say
        "claim_near": (-2559, -7738),
        "icon_from": 45918,  # Mind Over Matter
        "evidence": "official 1.0 patch notes ('to the north-west of the Witch/Sorceress starting location'); said, Day2 6:07:02",
    },
]

# Keystones trade places before the spec keystones are placed: (0.5 keystone, position of the unidentified new keystone it
# moves to, reason). Node ids stay, so builds that allocated the 0.5 keystone keep it.
KEYSTONE_SWAPS = [
    (49363, (-5046, -6057),
     "The footage pass put Wildsurge Incantation on the keystone east of the Ranger start (5842, 1011) by eye (likely, not certain),"
     " but the official 1.0 notes put the new Arcane Archery keystone there. The notes do not remove Wildsurge Incantation, so it"
     " takes the one new keystone nothing identifies, north-west of the Witch start and 1600 units from its 0.5 spot (where a"
     " new Pin cluster now sits). A guess"),
]

# 0.5 keystones the footage pass put on a spot the official notes give to a new keystone, with no unidentified keystone left
# for them: an "Unknown Keystone" takes their footage spot (for the spec keystone to claim), and they move to a free spot near
# `near` (x, y), linked to the nearest passive. The spot is a guess; the footage shows no keystone there.
KEYSTONE_RELOCATE = [
    (25100, (3733, 5789),
     "The footage pass put Oasis on the keystone at (5038, 6030) by eye (likely, not certain), but the official 1.0 notes put two new"
     " keystones (Emergency Aid, Trarthan Ingenuity) south-east of the Duelist start, where only two keystones match no 0.5 art. The"
     " notes do not remove Oasis: placed by guess near its 0.5 spot, where the footage shows no keystone"),
    (14226, (900, 6300),
     "The official 1.0 notes rework Dance with Death and move it to the Duelist area; its 0.5 spot (east of the Ranger start) holds a"
     " keystone whose art does not match it, taken for Trarthan Ingenuity. Placed by guess in the Duelist area, where the footage"
     " shows no keystone"),
]

# Stats set by the user on new footage nodes whose stats are otherwise a guess copied from look-alike art.
# footage key (footage_1_0.json) -> stats. The art guess gave two new notables (g14#211, g14#217) the stats of
# Shattered Crystal (60% reduced Ice Crystal Life); one of the pair is the opposite option instead.
NODE_STAT_OVERRIDES = {
    "g14#211": ["200% increased Ice Crystal Life"],
}

# Tooltips hovered on the tree in Gingerhair's Act 5 demo video (poe2extractor extractions/act5_demo_gingerhair/;
# "G" times are video time). The node each one sits on comes from the footage (footage_1_0.json), so nothing here is
# placed by guesswork. kind: keystone / notable / small / attribute.
TOOLTIPS = [
    {
        "name": "Resonance",
        "kind": "keystone",
        "stats": [
            "Gain Power Charges instead of Frenzy Charges",
            "Gain Frenzy Charges instead of Endurance Charges",
            "Gain Endurance Charges instead of Power Charges",
        ],
        "evidence": "seen, Act 5 demo G 0:00:13",
    },
    {
        "name": "Attribute",
        "kind": "attribute",
        "stats": [
            "+5 to any Attribute",
        ],
        "evidence": "seen, Act 5 demo G 0:00:14",
    },
    {
        "name": "Frantic Reach",
        "kind": "notable",
        "stats": [
            "20% reduced Accuracy Rating",
            "15% increased Area of Effect for Attacks",
        ],
        "evidence": "seen, Act 5 demo G 0:00:18",
    },
    {
        "name": "Spectral Ward",
        "kind": "notable",
        "stats": [
            "+1 to Maximum Energy Shield per 12 Item Evasion on Equipped Body Armour",
        ],
        "evidence": "seen, Act 5 demo G 0:00:20",
    },
    {
        "name": "Chaos Damage",
        "kind": "small",
        "stats": [
            "13% increased Chaos Damage",
        ],
        "evidence": "seen, Act 5 demo G 0:00:20",
    },
    {
        "name": "Shadow Dancing",
        "kind": "notable",
        "stats": [
            "40% faster start of Energy Shield Recharge if you've been Stunned Recently",
            "40% increased Evasion Rating if you have been Hit Recently",
        ],
        "evidence": "seen, Act 5 demo G 0:00:21",
    },
    {
        "name": "Trap Damage",
        "kind": "small",
        "stats": [
            "12% increased Trap Damage",
        ],
        "evidence": "seen, Act 5 demo G 0:00:22",
    },
    {
        "name": "Clever Construction",
        "kind": "notable",
        "stats": [
            "+1 to Level of all Trap Skills",
            "+1 to Trap Limit",
        ],
        "evidence": "seen, Act 5 demo G 0:00:22",
    },
    {
        "name": "Prospero's Pact",
        "kind": "notable",
        "stats": [
            "Traps Triggered by breaking Stealth grant bonuses to the skills they Trigger based on order Triggered:",
            "First Trap: 11% chance for Damage with Hits to be Lucky",
            "Second Trap: 33% chance for Damage with Hits to be Lucky",
            "Third Trap: 66% chance for Damage with Hits to be Lucky",
        ],
        "evidence": "seen, Act 5 demo G 0:00:24",
    },
    {
        "name": "Devastating Devices",
        "kind": "notable",
        "stats": [
            "Traps Triggered by breaking Stealth gain bonuses based on order Triggered:",
            "First Trap: +10% Surpassing chance to Rearm",
            "Second Trap: +20% Surpassing chance to Rearm",
            "Third Trap: +40% Surpassing chance to Rearm",
        ],
        "evidence": "seen, Act 5 demo G 0:00:25",
    },
    {
        "name": "Embracing Frost",
        "kind": "notable",
        "stats": [
            "+1% to Maximum Cold Resistance",
            "+10% to Cold Resistance",
        ],
        "evidence": "seen, Act 5 demo G 0:00:25",
    },
    {
        "name": "Dizzying Sweep",
        "kind": "notable",
        "stats": [
            "20% increased Attack Area Damage",
            "10% increased Area of Effect for Attacks",
        ],
        "evidence": "seen, Act 5 demo G 0:00:26",
    },
    {
        "name": "Tenfold Attacks",
        "kind": "notable",
        "stats": [
            "4% increased Attack Speed",
            "6% increased Attack Speed if you've been Hit Recently",
            "+10 to Strength",
        ],
        "evidence": "seen, Act 5 demo G 0:00:28",
    },
    {
        "name": "Killer Instinct",
        "kind": "notable",
        "stats": [
            "40% increased Attack Damage while on Full Life",
            "60% increased Attack Damage while on Low Life",
        ],
        "evidence": "seen, Act 5 demo G 0:00:29",
    },
    {
        "name": "Specialty Sapper",
        "kind": "notable",
        "stats": [
            "Electrocute you inflict with Hazards can be Consumed an additional time",
            "Freeze you inflict with Hazards can be Consumed an additional time",
            "Traps have 10% Surpassing Chance to Rearm",
        ],
        "evidence": "seen, Act 5 demo G 0:00:29",
    },
    {
        "name": "Engineering Enigma",
        "kind": "notable",
        "stats": [
            "Skills which Throw Traps have +1 Cooldown Use",
        ],
        "evidence": "seen, Act 5 demo G 0:00:30",
    },
    {
        "name": "Catalytic Trigger",
        "kind": "notable",
        "stats": [
            "10% chance per Ailment on Enemies you kill to gain a Cooldown use of your Traps",
        ],
        "evidence": "seen, Act 5 demo G 0:00:31",
    },
    {
        "name": "Shimmering",
        "kind": "notable",
        "stats": [
            "10% faster start of Energy Shield Recharge",
            "20% increased Evasion Rating if you haven't been Hit Recently",
            "3% increased Movement Speed while you have Energy Shield",
        ],
        "evidence": "seen, Act 5 demo G 0:00:32",
    },
    {
        "name": "Immaterial",
        "kind": "notable",
        "stats": [
            "50% increased Evasion Rating if Energy Shield Recharge has started in the past 2 seconds",
            "30% increased Evasion Rating while you have Energy Shield",
        ],
        "evidence": "seen, Act 5 demo G 0:00:32",
    },
    {
        "name": "Stun Buildup",
        "kind": "small",
        "stats": [
            "15% increased Stun Buildup",
        ],
        "evidence": "seen, Act 5 demo G 0:00:32",
    },
    {
        "name": "Concussive Attack",
        "kind": "notable",
        "stats": [
            "15% increased Stun Buildup",
            "25% increased Attack Damage",
        ],
        "evidence": "seen, Act 5 demo G 0:00:33",
    },
    {
        "name": "Attack Damage",
        "kind": "small",
        "stats": [
            "10% increased Attack Damage",
        ],
        "evidence": "seen, Act 5 demo G 0:00:33",
    },
    {
        "name": "Weak Points",
        "kind": "notable",
        "stats": [
            "20% increased Damage if your Hits have Extracted Impale in the past 8 seconds",
            "20% increased Damage if you've inflicted a Damaging Ailment in the past 8 seconds",
            "10% increased Duration of Damaging Ailments on Enemies",
        ],
        "evidence": "seen, Act 5 demo G 0:00:33",
    },
    {
        "name": "Assassinate",
        "kind": "notable",
        "stats": [
            "10% increased Critical Hit Chance against targets that are on Low Life",
            "20% increased Critical Damage Bonus",
            "Recover 10 Mana when you Kill an Enemy with a Critical Hit",
        ],
        "evidence": "seen, Act 5 demo G 0:00:34",
    },
    {
        "name": "Careful Planning",
        "kind": "notable",
        "stats": [
            "5% increased Skill Speed",
            "15% increased Cooldown Recovery Rate",
        ],
        "evidence": "seen, Act 5 demo G 0:00:34",
    },
    {
        "name": "Life on Kill",
        "kind": "small",
        "stats": [
            "Gain 3 Life per enemy killed",
        ],
        "evidence": "seen, Act 5 demo G 0:00:34",
    },
    {
        "name": "Mindful Awareness",
        "kind": "notable",
        "stats": [
            "24% increased Evasion Rating",
            "24% increased maximum Energy Shield",
        ],
        "evidence": "seen, Act 5 demo G 0:00:34",
    },
    {
        "name": "Shadewalk",
        "kind": "notable",
        "stats": [
            "4% increased Movement Speed",
            "15% increased Mana Regeneration Rate",
            "+5 to Dexterity and Intelligence",
        ],
        "evidence": "seen, Act 5 demo G 0:00:35",
    },
    {
        "name": "Impale Magnitude",
        "kind": "small",
        "stats": [
            "12% increased Impale Magnitude",
        ],
        "evidence": "seen, Act 5 demo G 0:00:36",
    },
]

# Existing keystones that were reworked.
REWORKS = {
    14540: {  # Unwavering Stance
        "stats": [
            "Cannot be Light Stunned",
            "Hits you take while Sprinting build up 35% Heavy Stun instead of Heavily Stunning",
            "Sprint bonus is halved",
        ],
        "evidence": "official 1.0 patch notes (the three quoted lines; replaces 'Cannot Dodge Roll or Sprint')",
    },
    55048: {  # Pain Attunement
        "stats": [
            "Deal 20% more Damage for 8 seconds when you are Hit by an Enemy when on Low Life",
            "Hits against you have 50% more Critical Damage Bonus",
        ],
        "evidence": "official 1.0 patch notes (the two quoted lines; replaces 30% less/more Critical Damage Bonus on Full/Low Life)",
    },
    14226: {  # Dance with Death (moved to the Duelist area: KEYSTONE_RELOCATE)
        "stats": [
            "Hits with Parry Heavily Stun Enemies unless you have Danced with Death",
            "Gain Danced with Death when you Heavily Stun with Parry for 2 seconds per Monster Power",
            "Hits taken while using Parry Heavily Stun you, unless you started using Parry in the past 0.5 seconds",
            "Using Parry causes 20% Heavy Stun buildup on you",
        ],
        "evidence": "official 1.0 patch notes (the four quoted lines; replaces 25% more Skill Speed with an empty Off Hand)",
    },
}

# ---------------------------------------------------------------------------------------------------------------------------
# The 1.0.0 patch notes, "Passive Skill Tree Changes" (poe2db.tw/us/Version_1.0.0, its translation of the Tencent notes; names
# new in 1.0 may differ from GGG's English). They are the latest and most authoritative source, so they apply after the
# footage and tooltips, to every main-tree node, except to nodes whose 1.0 text was read off a tooltip (spoiled, spec
# NOTABLES/KEYSTONES/TOOLTIPS), which already show the 1.0 values.
PATCH_NOTES = "1.0 patch notes"

# Notables the notes name. Keys are the 0.5 English names; the notes' (translated) names are in "notes". A notable the footage
# pass copied from one of these ("Unknown Notable (Wellspring?)") changes the same way.
#   "stats": the full new stat list, or "replace": {old line: new line or None (removed)} plus optional "add": [lines]
NOTABLE_CHANGES = {
    "Acceleration": {"notes": "Quickening", "replace": {"10% increased Skill Speed": "6% increased Skill Speed"}},
    "Arcane Alchemy": {"notes": "Arcane Alchemy", "replace": {"Mana Flasks gain 0.1 charges per Second": "Mana Flasks gain 0.25 charges per Second"}},
    "Arcane Mixtures": {"notes": "Arcane Mixtures", "replace": {
        "10% increased Cast Speed if you've used a Mana Flask Recently": "10% increased Cast Speed if you've used a Mana Flask in the past 8 seconds",
        "Mana Flasks gain 0.1 charges per Second": "Mana Flasks gain 0.25 charges per Second"}},  # the flask-charge rule
    "Battle Fever": {"notes": "Battle Fervour", "replace": {"5% increased Skill Speed": "4% increased Skill Speed"}},
    # "Companions a 10% chance to Poison on Hit was 40%, and grants 16% increased Magnitude of Poison": the 16% matches the
    # 0.5 Skill Effect Duration line, so that line is read as the one that changed
    "Bond of the Viper": {"notes": "Viper's Pact", "stats": ["Companions have a 10% chance to Poison on Hit", "16% increased Magnitude of Poison you inflict"]},
    "Dominion": {"notes": "Dominion", "replace": {"50% reduced effect of Archon Buffs on you": "65% less effect of Archon Buffs on you"}},
    "Electrotherapy": {"notes": "Electrotherapy", "replace": {"5% increased Skill Speed": None}, "add": ["20% increased Electrocute Duration"]},
    "Flare": {"notes": "Flashfire", "stats": ["Gain 15% of Damage as Extra Fire Damage if you've consumed an Endurance Charge in the past 8 seconds"]},
    "The Frenzied Bear": {"notes": "Ursine Fury", "replace": {
        "30% increased Damage if you've consumed a Frenzy Charge Recently": "25% increased Damage if you've consumed a Frenzy Charge in the past 8 seconds",
        "10% increased Skill Speed if you've consumed a Frenzy Charge Recently": "5% increased Skill Speed if you've consumed a Frenzy Charge in the past 8 seconds"}},
    # the notes say "25% increased Life Flask Charges gained was 20%"; in the 0.5 data the 20% line is Life Recovery from Flasks.
    # The footage pass found no Hale Traveller (its 0.5 spot is a small passive now); NOTABLES places it by guess
    "Hale Traveller": {"notes": "Hardy Traveller", "stats": ["25% increased Life Flask Charges gained", "Life Flasks gain 0.25 charges per Second"]},
    "Heavy Drinker": {"notes": "Deep Gulps", "stats": ["30% increased Life Recovery from Flasks",
                                                     "Life Flasks used on you grant Guard equal to 8% of the Flask's Life Recovery for 4 seconds"]},
    # the notes say "6% increased Skill Speed was 8%"; the 0.5 data has 8% increased Attack Speed. The notes' wording wins
    "Honed Instincts": {"notes": "Honed Instincts", "replace": {"8% increased Projectile Speed": "10% increased Projectile Speed",
                                                               "8% increased Attack Speed": "6% increased Skill Speed"}},
    "Lightning Quick": {"notes": "Lightning Quick", "replace": {"8% increased Attack and Cast Speed with Lightning Skills": "6% increased Attack and Cast Speed with Lightning Skills"}},
    "Overwhelm": {"notes": "Overwhelm", "replace": {"5% reduced Attack Speed": None,
                                                   "40% increased Damage with Two Handed Weapons": "25% increased Damage with Two Handed Weapons"}},
    "Refills": {"notes": "Bottled", "replace": {"Life Flasks gain 0.15 charges per Second": "Life Flasks gain 0.33 charges per Second"}},
    # which 0.5 banner notable is "Rallying Stand" is a guess from the name (Rallying Icon, the other one, is gone from the footage)
    "Reinforced Rallying": {"notes": "Rallying Stand", "stats": ["Remove all Damaging Ailments from you when you place a Banner",
                                                          "Banner Skills have 15% increased Aura Magnitudes"]},
    # which 0.5 notable is "Invigorating Vitality" is a guess (the flask-themed Reinvigoration); it "now also grants" these
    "Reinvigoration": {"notes": "Invigorating Vitality", "add": ["5% increased Skill Speed", "20% increased Flask Effect Duration"]},
    "Return to Nature": {"notes": "Return to Nature", "stats": ["25% increased Damage if you've Killed Recently",
                                                               "20% increased Skill Effect Duration for Plant Skills"]},
    "Spirit of the Wolf": {"notes": "Spirit Of The Wolf", "replace": {"8% increased Skill Speed while Shapeshifted": "6% increased Skill Speed while Shapeshifted"}},
    # official notes: "All sources of Slam Aftershock chance are now Surpassing"
    "Split the Earth": {"notes": "Rending Earth", "stats": ["20% Surpassing chance for Mace Slam Skills you use yourself to cause an additional Aftershock"]},
    # official 1.0 notes (both)
    "Growing Peril": {"notes": "Growing Peril", "stats": ["1% increased Chaos Damage over Time per Capped Chaos Resistance"]},
    # "description updated to clarify that it requires more support gems of one colour than any other"; PoB already counts it so
    "Crystallised Immunities": {"notes": "Crystal Immunities", "stats": [
        "Immune to Chill if more of your Socketed Support Gems are Blue than any other colour",
        "Immune to Ignite if more of your Socketed Support Gems are Red than any other colour",
        "Immune to Shock if more of your Socketed Support Gems are Green than any other colour"]},
    "Staunching": {"notes": "Staunching", "replace": {"Life Flasks gain 0.1 charges per Second": "Life Flasks gain 0.25 charges per Second"}},
    "Swift Claw": {"notes": "Swift Claw", "replace": {"10% increased Skill Speed while Shapeshifted": "8% increased Skill Speed while Shapeshifted"}},
    "Symbol of Defiance": {"notes": "Symbol of Defiance", "stats": ["Recover 8% of maximum Life and 8% of maximum Mana when you place a Banner"]},
    "Wellspring": {"notes": "Wellspring", "stats": ["40% increased Mana Recovery from Flasks", "30% of Mana Recovery from Flasks also applies to Life"]},
}

# Rules over every other main-tree line. kinds: node kinds the rule touches. A line matching "match" becomes "to" (a regex
# template, or a function of the match), or is removed when "to" is None. A node a removal leaves with no stats takes the
# "stand_in" line for its kind: the notes say what was removed but not what replaced it, so a stand-in is the plainest 0.5
# line of the same theme, and its value is a guess.
#
# Not rules: "Passive Skills that previously granted bonuses during Flask Effect now instead grant bonuses for a fixed
# duration" gives no duration, so FLASK_EFFECT_NOTE only annotates those nodes; the "+1 maximum charge" notables "now instead
# have increased values for the other stats" without numbers, so those stats stay as they were.
_FLASK_PER_SEC = {"0.1": "0.25", "0.15": "0.33"}  # "approximately 2.5 times ... mostly 0.25 was 0.1"; Bottled 0.15 -> 0.33


def _scale(factor):
    def to(m):
        return "%d%s" % (round(int(m.group(1)) * factor), m.group(2))
    return to


STAT_RULES = [
    {"kinds": ("small",), "match": r"^3(% of (?:Physical |Elemental )?Damage taken Recouped as .+)$", "to": r"4\1",
     "note": "Small Passives that grant Recoup now provide 4% (was 3%)"},
    # the official notes say "Mana Flask Recovery Rate Passive Skills" (the translated notes: Small Passives), so notables too
    {"kinds": ("small", "notable"), "match": r"^(\d+)(% increased Mana Recovery from Flasks)$", "to": _scale(2.5),
     "note": "Mana Flask Recovery Rate Passive Skills are now ~2.5 times their value, mostly 25% (was 10%)"},
    {"kinds": ("small", "notable"), "match": r"^(\d+)(% increased Life Recovery from Flasks(?: used when on Low Life)?)$", "to": _scale(2),
     "note": "Passive Skills that increase Life Recovery from Flasks are now ~2 times their value, mostly 20% (was 10%)"},
    # both of the above apply; the smaller (Life) factor is used
    {"kinds": ("small", "notable"), "match": r"^(\d+)(% increased Life and Mana Recovery from Flasks)$", "to": _scale(2),
     "note": "Life and Mana Flask Recovery passives are now ~2 times (Life) to ~2.5 times (Mana) their value; 2 times is used"},
    {"kinds": ("small", "notable"), "match": r"^(Life|Mana) Flasks gain (0\.15?) charges per Second$",
     "to": lambda m: "%s Flasks gain %s charges per Second" % (m.group(1), _FLASK_PER_SEC[m.group(2)]),
     "note": "Passive Skills that grant Flask Charges per second are now ~2.5 times their value, mostly 0.25 (was 0.1)"},
    {"kinds": ("small", "notable"), "match": r"chance to (Blind|Daze)\b", "to": None,
     "stand_in": {"Blind": {"small": "15% increased Damage with Hits against Blinded Enemies", "notable": "30% increased Damage with Hits against Blinded Enemies"},
                  "Daze": {"small": "15% increased Damage against Dazed Enemies", "notable": "30% increased Damage against Dazed Enemies"}},
     "note": "Chance to Blind and chance to Daze were removed from the tree, 'replaced with damage or other modifiers related to Blind, Daze and Stun'"},
    {"kinds": ("small", "notable"), "match": r"chance to Impale\b", "to": None,
     "stand_in": {"small": "12% increased Impale Magnitude", "notable": "30% increased Impale Magnitude"},
     "note": "Chance to Impale was removed from the tree"},
    # sources = lines that inflict Armour Break ("Break Armour on/equal to ...", "Break N% of Armour on <event>");
    # "Break X% increased Armour" (more break from what already breaks) stays
    {"kinds": ("small", "notable"), "match": r"\bBreak (?:Armour (?:on|equal to)|\d+% of Armour on)\b", "to": None,
     "stand_in": {"small": "20% increased Damage against Enemies with Fully Broken Armour", "notable": "30% increased Damage against Enemies with Fully Broken Armour"},
     "note": "Sources of Armour Break were removed from the tree"},
    # official notes: Blind is removed as a source, not only chance to Blind (Bastion of Light, Unsight)
    {"kinds": ("small", "notable"), "match": r"^Blind Enemies\b|\bare Blinded$", "to": None,
     "stand_in": {"small": "15% increased Damage with Hits against Blinded Enemies", "notable": "30% increased Damage with Hits against Blinded Enemies"},
     "note": "Sources of Blind were removed from the tree (official 1.0 notes)"},
    # official notes: "Removed sources of Bleeding and Poison from the Passive Skill Tree ... This includes sources of Incision"
    {"kinds": ("small", "notable"), "match": r"chance to inflict Bleeding\b|\bapply Incision$", "to": None,
     "stand_in": {"small": "10% increased Magnitude of Bleeding you inflict", "notable": "25% increased Magnitude of Bleeding you inflict"},
     "note": "Sources of Bleeding and Incision were removed from the tree (official 1.0 notes)"},
    # official notes: "All sources of Slam Aftershock chance are now Surpassing, and the amount of these stats available has been
    # increased" (by how much is not given, so the values stay)
    {"kinds": ("small", "notable"), "match": r"^(\d+)% chance (for .*to cause an additional Aftershock)$", "to": r"\1% Surpassing chance \2",
     "note": "Slam Aftershock chance is now Surpassing (official 1.0 notes; the increase in value is not given)"},
    {"kinds": ("small", "notable"), "match": r"^(?!Companions).*chance to Poison\b", "to": None,
     "stand_in": {"small": "10% increased Magnitude of Poison you inflict", "notable": "25% increased Magnitude of Poison you inflict"},
     "note": "The Passive Skill Tree no longer grants chance to Poison (Player Changes)"},
    {"kinds": ("notable",), "match": r"^\+1 to Maximum (Endurance|Frenzy|Power) Charges$", "to": None,
     "note": "Sources of maximum Endurance/Frenzy/Power Charges were removed; notables that granted +1 'now have increased values for"
             " the other stats they are paired with' (by how much is not given, so those stay as in 0.5)"},
    {"kinds": ("notable",), "match": r"^\+2 to Maximum (Endurance|Frenzy|Power) Charges$", "to": r"+1 to Maximum \1 Charges",
     "note": "Notables that granted +2 to maximum of a type of Charge now grant +1"},
    {"kinds": ("small", "notable"), "match": r"^(\d+% increased (?:Critical Damage Bonus|Armour)) if you've consumed an? (Power|Endurance) Charge Recently$",
     "to": lambda m: "%s if you've consumed %s %s Charge in the past 8 seconds" % (m.group(1), "an" if m.group(2) == "Endurance" else "a", m.group(2)),
     "note": "Critical Damage Bonus / Armour if you've consumed a Power / Endurance Charge now apply 'in the past 8 seconds' (was Recently)"},
    {"kinds": ("small",), "match": r"^3% increased Fire Damage per Endurance Charge consumed Recently$",
     "to": "18% increased Fire Damage if you've consumed an Endurance Charge in the past 8 seconds",
     "note": "The Small Passives around Flashfire (0.5 Flare) now grant 18% increased Fire Damage if you've consumed an Endurance Charge in the past 8 seconds"},
    {"kinds": ("small",), "match": r"^Companions have 6% increased Attack Speed$", "to": "Companions have 3% increased Attack Speed", "with": r"^\d+% increased Attack Speed$",
     "note": "Small Passives that grant both Attack Speed and Companion Attack Speed now grant 3% increased Attack Speed to Companions (was 6%)"},
    {"kinds": ("small",), "match": r"^Companions have 10% increased Attack Speed$", "to": "Companions have 5% increased Attack Speed",
     "note": "Small Passives that grant Companion Attack Speed now grant 5% (was 10%)"},
    {"kinds": ("small",), "match": r"^10% increased Damage with Spears$", "to": "12% increased Damage with Spears",
     "note": "Small Passives that grant Spear Damage now grant 12% (was 10%)"},
    {"kinds": ("small",), "match": r"^7% increased Chaos Damage$", "to": "13% increased Chaos Damage",
     "note": "Small Passives that increase Chaos Damage now grant 13% (was 7%)"},
]

# "The first two Small Passives at the Monk start now grant 10% increased Attack Damage was 4% increased Skill Speed"
MONK_START_SMALLS = {"start": "Monk", "from": "4% increased Skill Speed", "to": "10% increased Attack Damage", "count": 2}

# Lines that were bonuses "during Flask Effect" and are now bonuses for a fixed (unstated) duration after using a Flask
FLASK_EFFECT_MATCH = r"during (?:any |Effect of any )(?:Life |Mana )?Flask(?: Effect)?"
FLASK_EFFECT_NOTE = ("Bonuses 'during Flask Effect' now last a fixed duration after using a Flask instead (the duration is not"
                     " given; PoB still treats it as while a Flask is active)")

# Jewel sockets: "before we had 18 sockets on the highways, now there are around 60 sockets all
# embedded into clusters" (said, Day1 2:57:05); the official 1.0 notes: "Jewel Sockets no longer appear on the main attribute
# highways ... There are now 63 Jewel Sockets throughout the Passive Skill Tree, appearing behind Notables". The plain 0.5
# highway sockets become attribute nodes; sockets the footage missed are added behind notables until the main tree has this many.
TARGET_SOCKETS = 63

# The 12 highway sockets of 0.5. The keynote shows four of them as attribute nodes and three still as sockets. The Act 5
# demo shows three: all attribute nodes, and one of them (north-east) is a socket in the keynote. So the demo is the later
# build, and in it every highway socket on screen is an attribute node. Sockets that footage shows stay as shown (the two
# the keynote alone shows remain sockets, with a note). For the three that no footage shows:
#   "attribute"  they become attribute nodes (status "rule")
#   "keep"       they stay sockets, as in 0.5
HIGHWAY_SOCKETS_UNSEEN = "attribute"

# Item bases of the two weapon classes the Shadow brings (build_1_0_bases.py turns these into Data/Bases/predicted.lua).
# Only these tooltips are known; every other dagger and trap number in PoB is an estimate built around them.
# weapon = (physical min, physical max, critical hit chance %, attacks per second)
SEEN_BASES = {
    "Medallion Trap": {
        "level": 54,
        "weapon": (28, 47, 10, 1.7),
        "req": {"dex": 53, "int": 53},
        "implicit": ["Grants Skill: Shrapnel Trap"],
        "evidence": "seen, Act 5 demo G 0:02:00 (unidentified on the ground: Trap, Physical Damage 28-47, Critical Hit Chance 10.00%, "
                    "Attacks per Second 1.70, Requires 53 Dex 53 Int, Grants Skill: Shrapnel Trap) and G 0:00:01 (rare: Requires Level 54)",
    },
    "Bladed Trap": {
        "level": 26,
        "weapon": (16, 25, 14, 1.75),
        "req": {"dex": 28, "int": 28},
        "implicit": ["Grants Skill: Shrapnel Trap"],
        "evidence": "seen, Day2 0:42:50 design talk slide (Trap, Physical Damage 16-25, Critical Hit Chance 14.00%, Attacks per Second 1.75, "
                    "Requires Level 26, 28 Dex, 28 Int, Grants Skill: Shrapnel Trap). The slide also says traps are two handed ranged weapons",
    },
    "Phantom Kris": {
        "level": 49,
        "weapon": (14, 43, 15, 1.75),
        "req": {"dex": 57, "int": 40},
        "implicit": ["+1 to Shade Limit"],
        "evidence": "seen, Day1 6:32:07 (Razor-sharp Phantom Kris of Infusion: Dagger, Physical Damage 34-78 with Adds 20 to 35, "
                    "Critical Hit Chance 15.00%, Attacks per Second 1.75, Requires Level 49, 57 Dex, 40 Int, +1 to Shade Limit)",
    },
}
# The 0.5 game data lists 13 trap bases by name only, in what reads as a level order (Clay ... Refined). Their levels are a
# guess: the usual 13-step ladder of a weapon class, with the Bladed Trap (6th) and the Medallion Trap (11th) on the levels
# their tooltips show. Those two differ in crit and speed (14% / 1.75 and 10% / 1.70), so the real bases vary; the
# estimates for the other eleven use the Medallion Trap's 10% and 1.70.
TRAP_LADDER_LEVELS = [1, 6, 11, 16, 21, 26, 33, 39, 45, 50, 54, 59, 65]

# "Crit chance is gone from the tree" (said, Day2 6:10:20; you can still reach ~60% crit from gear).
REMOVE_CRIT_CHANCE = True

# Knight, the Duelist's first ascendancy (the second, Master at Arms, comes later). The Duelist shares the Mercenary's
# start (DUELIST, ['Duelist', 'Mercenary'] in 0.5) and gets no class art of its own.
# Source: vaal.tools/release-1-0/knight, which collects ExileCon 2026 Day 1 close-ups (2:27:40-2:30:17, 5:34:56-5:35:01)
# and an r/PathOfExile2 post of the full tree from a Chinese world tour client (1y47o00; "translated" entries below
# are its English translation, wording unconfirmed; poe2db.tw names Bound by Oath "Oathsworn").
# px = node centre in vaal.tools' 1220x1220 screenshot of the tree (knight-ascendancy-tree.webp), which becomes the
# ascendancy background; the screenshot spans 3000 tree units, like the 1500x1500 ascendancy art drawn at scale 2.
KNIGHT = {
    "class": {"name": "Duelist", "integerId": 4, "base_str": 11, "base_dex": 11, "base_int": 7},  # integerId: PoE1's, a guess
    "ascendancy": {"id": "Knight", "internalId": "Duelist1", "art": "KnightAscendancy.png"},
    # Mirror of the Disciple of Varashta's spot, between the Mercenary ascendancies and the Ritualist
    "centre": (6319.0, 14194.0),
    "image_px": 1220,
    "art_px": 1000,  # side of the PNG made from the screenshot (make_ascendancy_art.py)
    "frame": (610, 610, 600),  # the round frame in the screenshot: centre x, centre y, outer radius
    "frame_art": "Tactician",  # node frames
    "start_px": (607, 1112),
    "first_id": 62052,  # a free run in 0.5 and the predicted tree; fixed so saved builds keep their nodes
    "nodes": [
        # key, name, kind, px, stats, icon, evidence
        ("glory1", "Glory Generation", "small", (185, 838), ["Skills which require Glory generate 1 Glory every 2 seconds"],
         "Tactician/TacticianNode", "seen, Day1 2:30:16"),
        ("chariot", "Glorious Entrance", "notable", (185, 630), ["Grants Skill: Liberator's Chariot"],
         "Tactician/TacticianAlliesGainAttack", "seen, Day1 2:30:17"),
        ("glory2", "Glory Generation", "small", (233, 513), ["Skills which require Glory generate 1 Glory every 2 seconds"],
         "Tactician/TacticianNode", "seen, world tour post"),
        ("crusade", "Commanding Crusade", "choice", (233, 395), [],
         "Amazon/AmazonSpeedBloodlustedEnemy", "seen, world tour post (translated)"),
        ("bannerdur", "Banner Duration", "small", (291, 837), ["Banner Skills have 25% increased Duration"],
         "Tactician/TacticianNode", "seen, Day1 2:29:16"),
        ("bannerlord", "Bannerlord", "choice", (291, 633), [],
         "Tactician/TacticianMultipleBanners", "seen, Day1 2:29:17"),
        ("armour", "Armour and Evasion", "small", (390, 748), ["15% increased Armour and Evasion Rating"],
         "Tactician/TacticianNode", "seen, Day1 2:29:15"),
        ("honour", "Honourbound", "notable", (389, 328), [
            "Grants Skill: Honourbound Blade",
            "Gain 5 Valour every 2 seconds while a Rare or Unique monster is in your Presence",
            "Gain 5 Valour per 10 Glory consumed"],
         "Warbringer/WarbringerBlockChance", "seen, Day1 2:29:46"),
        ("empowered", "Empowered Attack Damage", "small", (546, 243), ["Empowered Attacks deal 20% increased Damage"],
         "Tactician/TacticianNode", "seen, world tour post (translated)"),
        ("oath", "Bound by Oath", "notable", (697, 157), ["While affected by Valour, gain a random non-damaging Shrine buff for 20 seconds"],
         "Shaman/ShamanPickEleDmg", "seen, world tour post (translated)"),
        ("companion", "Companion Damage", "small", (483, 796), ["Companions deal 15% increased Damage"],
         "Tactician/TacticianNode", "seen, Day1 5:34:56"),
        ("mentor", "Esteemed Mentor", "notable", (566, 754), ["Grants Skill: Summon Squire"],
         "Wildspeaker/WildspeakerCompanionDmgWeapon", "seen, Day1 2:27:40"),
        ("bastion", "Righteous Bastion", "notable", (654, 752), ["Gain Guard for 4 seconds equal to 25% of Damage Blocked"],
         "Warbringer/WarbringerCanBlockAllDamageShieldNotRaised", "seen, Day1 5:34:57"),
        ("block", "Block", "small", (736, 796), ["8% increased Block chance"],
         "Tactician/TacticianNode", "seen, Day1 5:35:01"),
    ],
    # Lines as drawn in the screenshot ("start" = the ascendancy start)
    "links": [
        ("start", "glory1"), ("glory1", "chariot"), ("chariot", "glory2"), ("glory2", "crusade"), ("glory2", "bannerlord"),
        ("start", "bannerdur"), ("bannerdur", "bannerlord"),
        ("start", "armour"), ("armour", "honour"), ("honour", "empowered"), ("empowered", "oath"),
        ("start", "companion"), ("companion", "mentor"),
        ("start", "block"), ("block", "bastion"),
    ],
    # "Select one option to allocate". Options sit in a fan beside their parent (they are not drawn in the screenshot):
    # (parent, fan direction in degrees, 0 = right, clockwise; [(name, stats)])
    "choices": [
        ("bannerlord", 0, [
            ("Maraketh Standard", ["Grants Skill: Maraketh Standard"]),
            ("Karui Standard", ["Grants Skill: Karui Standard"]),
            ("Vaal Standard", ["Grants Skill: Vaal Standard"]),
            ("Ezomyte Standard", ["Grants Skill: Ezomyte Standard"]),
            ("Kalguuran Standard", ["Grants Skill: Kalguuran Standard"]),
        ]),
        ("crusade", 180, [
            ("Commanding Crusade (option 1)", ["15% more Damage while a Rare or Unique enemy is in your Presence",
                                               "15% less Damage taken while Surrounded"]),
            ("Commanding Crusade (option 2)", ["15% more Damage while Surrounded",
                                               "15% less Damage taken while a Rare or Unique enemy is in your Presence"]),
        ]),
    ],
    "choice_radius_px": 70,
}


# The official 1.0 patch notes (pathofexile2.com/community/post/683, OFFICIAL_NOTES below) show each Shadow ascendancy
# tree twice, at 3840x2160 with different cyan callouts. make_ascendancy_art.py merges the two (the second is the first
# moved by "shift") to drop the callouts, and cuts the "image_px" square centred on the frame at "centre" (first
# screenshot's px). At 1078 px that square spans 3000 tree units, the scale of the earlier vaal.tools still of the
# Infiltrator (its node spots fit the official ones to within 2 px after a 0.899 scale).
SHADOW_NOTES = "official 1.0 patch notes (pathofexile2.com/community/post/683)"

# Infiltrator, a Shadow ascendancy. The Shadow shares the Monk's start (['Shadow', 'Monk'] in 0.5) and gets no class art.
# Source: the official 1.0 patch notes' Infiltrator_Part1/Part2.png; earlier vaal.tools/release-1-0/infiltrator, from
# the official reveal video. px = node centre in the merged 1078x1078 image (Hough circles on the merged screenshot).
# The small passives still have no revealed stats.
INFILTRATOR = {
    "class": {"name": "Shadow", "integerId": 3, "base_str": 7, "base_dex": 11, "base_int": 11},  # integerId: free id, a guess; Monk's attributes
    "ascendancy": {"id": "Infiltrator", "internalId": "Shadow1", "art": "InfiltratorAscendancy.png"},
    # Mirror of the Infernalist's spot, between the Disciple of Varashta and the Martial Artist
    "centre": (9132.2814156951, -12569.507033218),
    "screenshots": {"files": ("Infiltrator_Part1.png", "Infiltrator_Part2.png"), "shift": (-134, 208), "centre": (2065, 940)},
    "image_px": 1078,
    "art_px": 1000,
    "frame": (539, 539, 526),
    "frame_art": "Pathfinder",
    "start_px": (932.5, 309.5),
    "first_id": 180,  # a free run in 0.5 and the predicted tree, below the ids the builder hands out
    "nodes": [
        # key, name, kind, px, stats, icon, evidence
        ("s_top1", "Small Passive (not revealed)", "small", (705.5, 136.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("n_top", "Stolen Sight", "notable", (539.5, 94.5), [
            "Enemies Blinded by you have 30% reduced Critical Hit Chance",
            "You have Stolen Sight while a Blinded enemy is in your Presence"],
         "DeadEye/DeadeyeMoreAccuracy", "seen, " + SHADOW_NOTES),
        ("s_top2", "Small Passive (not revealed)", "small", (381.5, 127.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("n_left", "Perfect Crime", "notable", (282.5, 184.5), [
            "Grants Skill: Scapegoat",
            "20% of Damage from Hits is taken from your nearest Shade's Life before you"],
         "DeadEye/DeadeyeLingeringMirage", "seen, " + SHADOW_NOTES),
        ("s_mid", "Small Passive (not revealed)", "small", (633.5, 182.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("n_mid", "Leave No Trace", "notable", (469.5, 184.5), [
            "Non-Persistent Area Fire Skills are Detonators",
            "Skills detonated by Detonators deal 20% more Damage"],
         "Infernalist/ScorchTheEarth", "seen, " + SHADOW_NOTES + "; new (the reveal video did not show it)"),
        ("s_right", "Small Passive (not revealed)", "small", (797.5, 290.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("n_right", "Expert Planning", "notable", (797.5, 376.5), [
            "30% increased Cooldown Recovery Rate",
            "Non-Instant Skills have +1 Cooldown Use"],
         "Invoker/InvokerGrantsMeditate", "seen, " + SHADOW_NOTES),
        ("s_maligaro", "Small Passive (not revealed)", "small", (763.5, 729.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("maligaro", "Target: Maligaro's Workshop", "notable", (661.5, 823.5), [
            "Impales inflicted are Spectral",
            "Chaos area damage dealt when Extracting Impales inflicts Neurotoxin"],
         "PathFinder/PathfinderBrewConcoctionPoison", "seen, " + SHADOW_NOTES),
        ("s_maligaro2", "Small Passive (not revealed)", "small", (510.5, 899.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("s_labyrinth", "Small Passive (not revealed)", "small", (837.5, 771.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("labyrinth", "Target: The Lord's Labyrinth", "notable", (733.5, 865.5), [
            "Grants Skill: Dart Traps",
            "Trigger Dart Traps when one of your Hazards detonate"],
         "DeadEye/DeadeyeGrantsTwoAdditionalProjectiles", "seen, " + SHADOW_NOTES),
        ("s_labyrinth2", "Small Passive (not revealed)", "small", (584.5, 941.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("s_cadigan", "Small Passive (not revealed)", "small", (910.5, 813.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("cadigan", "Target: Cadigan's Forge", "choice", (809.5, 907.5), [
            "+1 to maximum Runic Ward per 5 Armour and Evasion on Equipped Body Armour",
            "+2 to maximum Runic Ward per 5 Energy Shield on Equipped Body Armour",
            "Chosen Skill has 100% increased Runic Ward Cost Efficiency and no Reservation"],
         "MartialArtist/MartialArtistExtraRunes", "seen, " + SHADOW_NOTES),
        ("s_cadigan2", "Small Passive (not revealed)", "small", (657.5, 984.5), [], "PathFinder/PathfinderNode", "position seen, stats not revealed"),
        ("heist", "The Grand Heist", "choice", (186.5, 732.5), [], "PathFinder/PathfinderMultichoicePath", "seen, " + SHADOW_NOTES),
    ],
    # Lines as drawn in the screenshots ("start" = the ascendancy start)
    "links": [
        ("start", "s_top1"), ("s_top1", "n_top"), ("n_top", "s_top2"), ("s_top2", "n_left"),
        ("start", "s_mid"), ("s_mid", "n_mid"),
        ("start", "s_right"), ("s_right", "n_right"),
        ("start", "s_maligaro"), ("s_maligaro", "maligaro"), ("maligaro", "s_maligaro2"), ("s_maligaro2", "heist"),
        ("start", "s_labyrinth"), ("s_labyrinth", "labyrinth"), ("labyrinth", "s_labyrinth2"), ("s_labyrinth2", "heist"),
        ("start", "s_cadigan"), ("s_cadigan", "cadigan"), ("cadigan", "s_cadigan2"), ("s_cadigan2", "heist"),
    ],
    "choices": [
        ("heist", 180, [
            ("Maligaro's Perfection", ["Grants Item: Maligaro's Perfection"]),
            ("Izaro's Prototype", ["Grants Skill: Izaro's Prototype"]),
            ("Cadigan's Masterwork", ["Grants Skill: Cadigan's Masterwork"]),
        ]),
        ("cadigan", 60, [
            ("Leylines", ["Grants Skill: Leylines"]),
            ("Remnants of Kalguur", ["Grants Skill: Remnants of Kalguur"]),
            ("Conductive Runes", ["Grants Skill: Conductive Runes"]),
            ("Fragments of the Past", ["Grants Skill: Fragments of the Past"]),
        ]),
    ],
    "choice_radius_px": 63,
}

# Assassin, the Shadow's other ascendancy (added to the Shadow class the Infiltrator creates).
# Source: the official 1.0 patch notes' Assassin_Tree_Part1/Part2.png: every node's place and link, the notables'
# tooltips and the three granted skills' level 18 tooltips. The small passives have no revealed stats. Two empty
# sockets under Prospero's Blade are its Prospero's Coin slots (not modelled: no coin has been shown).
# Veil of Night and Elusive Shade are the two options of one choice node: its gear-shaped frame shows the chosen
# option's number, as on the Infiltrator's choice nodes, and Elusive Shade is drawn as option 2 beside the tree. The
# choice node's own name was not shown.
ASSASSIN = {
    "class": "Shadow",  # added by INFILTRATOR
    "ascendancy": {"id": "Assassin", "internalId": "Shadow2", "art": "AssassinAscendancy.png"},
    # Mirror of the Deadeye's spot across the x axis, in the free slot between the Acolyte of Chayula (the Monk's last
    # ascendancy) and the Deadeye: the Shadow's two ascendancies flank the Monk's three
    "centre": (15451.736075332, -1623.2446432539),
    "screenshots": {"files": ("Assassin_Tree_Part1.png", "Assassin_Tree_Part2.png"), "shift": (115, -179), "centre": (1803, 1081)},
    "image_px": 1078,
    "art_px": 1000,
    "frame": (539, 539, 526),
    "frame_art": "Deadeye",
    "start_px": (933, 310),
    "first_id": 379,  # a free run (379-418) in 0.5 and the predicted tree; fixed so saved builds keep their nodes
    "nodes": [
        # key, name, kind, px, stats, icon, evidence
        ("s_venom", "Small Passive (not revealed)", "small", (799.5, 164.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("venom", "Lethal Venom", "notable", (680.5, 118.5), [
            "Poisons you inflict deal Damage 30% faster",
            "Cannot inflict non-Necrotic Poison on targets already inflicted with non-Necrotic Poison",
            "Non-Necrotic Poison you inflict has 20% chance to be re-inflicted as Necrotic Poison after expiring, with an unscalable duration of 20 seconds"],
         "PathFinder/PathfinderEnemiesMultiplePoisons", "seen, " + SHADOW_NOTES),
        ("s_reaper", "Small Passive (not revealed)", "small", (828.5, 242.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("reaper", "Reaper's Touch", "notable", (552.5, 228.5), [
            "Gain 1 Reaper's Touch per Power of slain Rare or Unique Enemies",
            "15% more Damage against Unique enemies"],
         "Witchhunter/WitchunterCullingStrike", "seen, " + SHADOW_NOTES),
        ("s_soul", "Small Passive (not revealed)", "small", (577.5, 84.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("soul", "Soul Collector", "notable", (371.5, 117.5), ["Gain 1 Killstreak per Power of slain enemies"],
         "Lich/LichCursedEnemiesExplodeChaos", "seen, " + SHADOW_NOTES),
        ("s_prospero", "Small Passive (not revealed)", "small", (759.5, 347.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("prospero", "Prospero's Blade", "notable", (613.5, 394.5), [
            "Unlocks: Soul Contracts",
            "Unique Bosses drop Prospero's Coins when slain",
            "You can equip up to 2 Prospero's Coins"],
         "Titan/TitanAdditionalInventory", "seen, " + SHADOW_NOTES),
        ("s_blood", "Small Passive (not revealed)", "small", (790.5, 439.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("blood", "First Blood", "notable", (688.5, 561.5), ["Grants Skill: Bloodstalker"],
         "Amazon/AmazonRareUniqueBloodlusted", "seen, " + SHADOW_NOTES),
        ("s_mark", "Small Passive (not revealed)", "small", (818.5, 505.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("mark", "Marked for Death", "notable", (733.5, 651.5), ["Grants Skill: Assassin's Mark"],
         "DeadEye/DeadeyeMarkEnemiesSpread", "seen, " + SHADOW_NOTES),
        ("s_veil", "Small Passive (not revealed)", "small", (888.5, 496.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("veil", "Veil of Night or Elusive Shade", "choice", (832.5, 643.5), [],
         "AcolyteofChayula/AcolyteOfChayulaDarknessProtectsLonger",
         "seen, " + SHADOW_NOTES + ": a choice node whose options are Veil of Night (1) and Elusive Shade (2); its own name was not shown"),
        ("s_fortune1", "Small Passive (not revealed)", "small", (645.5, 720.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("s_fortune2", "Small Passive (not revealed)", "small", (718.5, 763.5), [], "DeadEye/DeadeyeNode", "position seen, stats not revealed"),
        ("fortune", "Dark Fortune", "notable", (618.5, 850.5), [
            "Regenerate 3 Darkness per second",
            "Darkness Remnants you create also grant 5 Shadowcloak"],
         "AcolyteofChayula/AcolyteOfChayulaReplaceSpiritWithDarkness", "seen, " + SHADOW_NOTES),
    ],
    "links": [
        ("start", "s_venom"), ("s_venom", "venom"),
        ("start", "s_reaper"), ("s_reaper", "reaper"), ("reaper", "s_soul"), ("s_soul", "soul"),
        ("start", "s_prospero"), ("s_prospero", "prospero"),
        ("start", "s_blood"), ("s_blood", "blood"), ("blood", "s_fortune1"), ("s_fortune1", "fortune"),
        ("start", "s_mark"), ("s_mark", "mark"),
        ("start", "s_veil"), ("s_veil", "veil"), ("veil", "s_fortune2"), ("s_fortune2", "fortune"),
    ],
    "choices": [
        ("veil", 0, [
            ("Veil of Night", ["Grants Skill: Into the Shadows", "Deflected Hits do not break Stealth"]),
            ("Elusive Shade", ["Grants Skill: Into the Shadows", "Deflect all Hits while in Stealth"]),
        ]),
    ],
    "choice_radius_px": 63,
}


# Infernalist (Witch) rework: the 0.5 ascendancy, changed in place. Source: vaal.tools/release-1-0/infernalist
# ("Preliminary"), from Apollo Play (0:18-0:31, Portuguese client), Gingerhair's Infernalist video (3:01, 6:21), Hax's
# Infernalist video (8:00) and DEADRABB1T's Act 5 video (7:00-7:11).
# btn = vaal.tools' node button (left %, top %, width %) over the 1500x1500 Infernalist art, which is the same art PoB
# draws: the 15 nodes that kept their place fit "tree offset = 36.63 x (centre % - 50)" from the ascendancy centre to
# within 5 tree units. Nodes whose fitted spot is within KEEP_UNITS of their 0.5 spot keep their 0.5 orbit placement.
INFERNALIST = {
    "ascendancy": "Infernalist",
    "scale": 36.63,  # tree units per % of the art
    "offset": (-0.66, 2.41),  # tree units, from the fit
    "keep_units": 10,
    "first_id": 206,  # a free run in 0.5 and the predicted tree, after the Infiltrator's; fixed so saved builds keep their nodes
    # key: (0.5 id or None for a new node, btn, status, changes, evidence)
    # changes: name/stats/kind ("small", "notable", "choice")/icon (under Art/2DArt/SkillIcons/passives/Infernalist/)
    "nodes": {
        "start": ("32699", (48.600, 12.137, 2.850), "same", {}, "start"),
        "crit": ("24135", (57.521, 12.981, 3.617), "same", {}, "0.5.5 node, same place"),
        "covenant": (None, (65.138, 15.448, 5.700), "new", {
            "name": "Infernal Covenant", "kind": "choice", "icon": "ScorchTheEarth"},
            "new for 1.0, Apollo Play 0:18; it takes Grinning Immolation's place"),
        "life_af": ("7793", (27.490, 18.331, 3.617), "same", {}, "0.5.5 node, same place"),
        "spell1": ("64379", (40.571, 19.384, 3.617), "same", {}, "0.5.5 node, same place"),
        "flamm": ("63484", (45.085, 22.015, 3.617), "moved", {}, "0.5.5 node, moved"),
        "mana": ("23880", (51.072, 22.102, 3.617), "moved", {}, "0.5.5 node, moved; now leads to Vassal of K'Tash"),
        "minion": ("39470", (55.862, 19.384, 3.617), "same", {}, "0.5.5 node, same place; now leads to Pyromantic Pact"),
        "demonic": ("25239", (32.638, 21.434, 5.481), "same", {}, "0.5.5 node, same place"),
        # 1.0 patch notes: Bringer of Flame is removed, Loyal Hellhound stays and Loyal Pack requires it. The slot vaal.tools
        # showed here (with Bringer of Flame's art) is taken to be Loyal Hellhound's, the one before Loyal Pack.
        "hellhound": ("17754", (38.902, 25.205, 5.481), "guess", {
            "name": "Loyal Hellhound"},
            "1.0 patch notes keep Loyal Hellhound (no longer a Companion) and remove Bringer of Flame; put in Bringer of Flame's slot, before Loyal Pack"),
        "pyromantic": ("13174", (61.932, 21.521, 5.481), "spoiled", {
            "stats": ["Grants Skill: Pyromantic Pact", "Gain 5% of Damage as Extra Fire Damage"], "icon": "Fireblood"},
            "changed for 1.0, Apollo Play 0:28; moved to Loyal Hellhound's place"),
        "vassal": (None, (55.115, 25.380, 5.481), "new", {
            "name": "Vassal of K'Tash", "kind": "notable", "stats": ["Grants Skill: Summon Demon Magus"], "icon": "InfernalistInfernalHeat"},
            "new for 1.0, Apollo Play 0:30; it takes the 0.5 Pyromantic Pact's place"),
        "spell2": ("63894", (33.478, 30.259, 3.617), "same", {}, "0.5.5 node, same place"),
        "s_middle": (None, (39.834, 33.942, 3.617), "new", {
            "name": "Small Passive (not revealed)", "kind": "small", "icon": "InfernalistNode"},
            "position seen, stats not revealed; the link from Loyal Hellhound (Bringer of Flame's slot) is a guess"),
        "altered": ("18348", (21.676, 32.134, 5.481), "spoiled", {
            "stats": ["15% of Physical Damage taken as Fire Damage", "20% of Lightning Damage taken as Fire Damage", "20% of Cold Damage taken as Fire Damage"]},
            "0.5.5 node, same place; 1.0 patch notes: 15% of Physical Damage taken as Fire (was 20% as Chaos)"),
        "darkness": ("61267", (27.296, 35.466, 5.481), "same", {}, "0.5.5 node, same place"),
        # The only unrevealed notable slot; Loyal Pack ("position unconfirmed") is the one revealed notable without a place.
        # A new node (id 212, after the Covenant options) behind Loyal Hellhound: "Loyal Hellhound must be allocated first".
        "loyal": (None, (34.112, 39.325, 5.481), "guess", {
            "name": "Loyal Pack", "kind": "notable", "stats": ["Summon 2 additional Infernal Hounds"], "icon": "InfernalFamiliar", "id": 212},
            "tooltip, DEADRABB1T 7:11; 1.0 patch notes: requires Loyal Hellhound; its position is unconfirmed: put in the one unrevealed notable slot"),
        "life_gaze": ("19482", (12.015, 46.221, 3.617), "same", {}, "0.5.5 node, same place"),
        "life_will": ("8854", (18.739, 47.799, 3.617), "same", {}, "0.5.5 node, same place"),
        "life_hand": ("46016", (25.187, 47.799, 3.617), "same", {}, "0.5.5 node, same place"),
        "gaze": ("36564", (13.294, 59.322, 5.481), "spoiled", {
            "stats": ["Reserves 33% of Life", "+1 to Maximum Mana per 6 Maximum Life"]},
            "changed for 1.0 (25% to 33% Life reserved), DEADRABB1T 7:00, Gingerhair 3:01"),
        "will": ("46644", (21.676, 61.602, 5.481), "spoiled", {
            "stats": ["Reserves 33% of Life", "+1 to Maximum Spirit per 25 Maximum Life"]},
            "changed for 1.0 (25% to 33% Life reserved), DEADRABB1T 7:02, Gingerhair 3:01"),
        "hand": ("24039", (29.875, 51.516, 5.481), "spoiled", {
            "stats": ["Reserves 33% of Life", "+1 to Maximum Energy Shield per 8 Maximum Life"]},
            "changed for 1.0 (25% to 33% Life reserved), DEADRABB1T 7:05, Gingerhair 3:01"),
    },
    # 0.5 nodes gone from the 1.0 layout
    "removed": {
        "34419": "Grinning Immolation: not in the 1.0 layout (Infernal Covenant has its place)",
        "10694": "Seething Body: not in the 1.0 layout",
        "770": "Mana small before Seething Body: not in the 1.0 layout",
        "18158": "Bringer of Flame: removed in the 1.0 patch notes (Loyal Hellhound takes its slot)",
    },
    # vaal.tools names each small passive's art after the notable it leads to (covenant-path, magus-path, fire-path,
    # left-path, upper-left-path, middle-left-path, middle-path, gaze/will/hand-path); the flammability small's art is
    # "mana-path", taken to be a naming slip: it sits on the 0.5 Flammability -> Bringer of Flame line.
    "links": [
        ("start", "crit"), ("crit", "covenant"),
        ("start", "life_af"), ("life_af", "altered"),
        ("altered", "life_gaze"), ("life_gaze", "gaze"), ("altered", "life_will"), ("life_will", "will"),
        ("altered", "life_hand"), ("life_hand", "hand"),
        ("start", "spell1"), ("spell1", "demonic"), ("demonic", "spell2"), ("spell2", "darkness"),
        ("start", "flamm"), ("flamm", "hellhound"), ("hellhound", "s_middle"), ("s_middle", "loyal"),
        ("start", "mana"), ("mana", "vassal"),
        ("start", "minion"), ("minion", "pyromantic"),
    ],
    # (parent, fan direction in degrees (0 = right, clockwise), [(name, stats)]); options are not drawn on vaal.tools
    "choices": [
        ("covenant", -60, [
            ("Covenant of Beidat", ["Grants Skill: Covenant of Beidat"]),
            ("Covenant of Ghorr", ["Grants Skill: Covenant of Ghorr"]),
            ("Covenant of K'Tash", ["Grants Skill: Covenant of K'Tash"]),
        ]),
    ],
    "choice_radius": 170,  # tree units
}

# 1.0 patch notes (poe2db.tw/us/Version_1.0.0, translated from the Tencent notes) for 0.5 ascendancies with no revealed
# 1.0 layout: applied by build_1_0_tree.patch_ascendancy. Names follow the English 0.5 tree where the translation differs
# (Tide of Blood = Sanguine Tides, Primal Sting = First Sting). New nodes have fixed ids (212 is Loyal Pack, above) and
# guessed spots next to the nodes the notes tie them to.
# keys: stats {id: (stats, evidence)}, removed {id: reason}, unlink/links [(a, b)] (ids or "new" keys),
# move {id: ((anchor, dx, dy), evidence)}, new {key: {id, name, kind, at: (anchor[, dx, dy]), stats, icon, evidence}}
# (an anchor that is removed or moved means its 0.5 spot), choices [(parent, fan direction (0 = right, clockwise),
# radius, [(id, name, stats)])].
PATCH_NOTES = "1.0 patch notes"
# The official English 1.0.0 notes (pathofexile2.com/community/post/683), which give GGG's names
OFFICIAL_NOTES = "official 1.0 patch notes"
ASCENDANCY_PATCHES = [
    {"ascendancy": "Oracle", "source": PATCH_NOTES, "stats": {
        "30904": (["Hit damage is taken from Mana before Life if your current Mana is higher than your current Life", "15% less maximum Life",
                   "15% less maximum Mana", "Skills used by Totems have 50% increased Cost Efficiency"],
                  "Harmony Within now also grants 50% increased Cost Efficiency to Skills used by Totems"),
        "55135": (["Inevitable Critical Hits", "Inevitable Critical Hits have 50% less Critical Damage Bonus for each time you failed to Critically Hit"],
                  "Inevitable Critical Hits have 50% less Critical Damage Bonus for each failed roll (was 30%)"),
        # Hidden path notable revealed by The Unseen Path ("Primal Sting" in the translated notes)
        "6088": (["50% chance to Poison on Hit against Enemies that are not Poisoned",
                  "30% increased Magnitude of Poison you inflict on targets that are not Poisoned"],
                 "50% chance to Poison non-Poisoned enemies (was 30%), 30% increased Magnitude against them (was 80%); its spot is 0.5's"),
    }},
    {"ascendancy": "Tactician", "source": PATCH_NOTES, "stats": {
        "10371": (["Banners gain 5 Glory per second", "Skills can store up to double their maximum Glory"],
                  "Whoever Pays Best: Skills can store up to double their maximum Glory; no Banner limit is now standard behaviour"),
    }},
    {"ascendancy": "Warbringer", "source": PATCH_NOTES, "stats": {
        "52068": (["You take 15% of damage from Blocked Hits", "Maximum Block chance is 75%"],
                  "Turtle Charm: you take 15% of damage from Blocked Hits (was 20%)"),
        "40915": (["30% of Damage from Hits is taken from your nearest Totem's Life before you"],
                  "Wooden Wall: 30% of Damage from Hits taken from your nearest Totem's Life (was 20%)"),
        "10072": (["8% increased Block chance"], "small Block Chance passives are now 8% (was 6%)"),
        "25935": (["8% increased Block chance"], "small Block Chance passives are now 8% (was 6%)"),
    }},
    {"ascendancy": "Titan", "source": PATCH_NOTES, "stats": {
        "42275": (["35% Surpassing chance for Slam Skills you use yourself to cause an additional Aftershock"],
                  "Earthbreaker: 35% Surpassing chance for an additional Aftershock (was 25% chance)"),
    }},
    {"ascendancy": "Blood Mage", "source": OFFICIAL_NOTES,
     "stats": {
         "26282": (["Grants Skill: Exsanguinate"], "Blood Barbs reworked: grants Exsanguinate"),
         "65518": (["Grants Skill: Blood Reservoir"], "Sanguine Tides reworked: grants Blood Reservoir; now requires Vitality Siphon"),
     },
     "removed": {"52703": "Gore Spike: removed in the 1.0 patch notes (Dominion of Blood takes its slot, a guess)"},
     # Sanguine Tides now requires Vitality Siphon: it and the Life Flasks small before it move below Vitality Siphon
     "unlink": [("8415", "47442")],
     "move": {
         "47442": (("23416", 0, 200), "Life Flasks small moved with Sanguine Tides, to sit between it and Vitality Siphon"),
         "65518": (("23416", 0, 400), "Sanguine Tides now requires Vitality Siphon: moved below it"),
     },
     "new": {
         "dominion": {"id": 213, "name": "Dominion of Blood", "kind": "notable", "at": ("52703",), "stats": ["Grants Skill: Dominate"],
                      "icon": "Bloodmage/BloodMageCurseInfiniteDuration",
                      "evidence": "new in the 1.0 patch notes; put in the removed Gore Spike's slot"},
     },
     "links": [("23416", "47442"), ("48551", "dominion")],
     },
    {"ascendancy": "Acolyte of Chayula", "source": OFFICIAL_NOTES,
     "stats": {
         "59759": (["+10% to Maximum Chaos Resistance", "Chaos Resistance is doubled", "20% of Physical Damage taken as Chaos Damage"],
                   "Chayula's Gift now also takes 20% of Physical Damage as Chaos Damage"),
     },
     "removed": {"18826": "Inner Turmoil: removed in the 1.0 patch notes (Order of the Keepers takes its slot, a guess)"},
     # Unravelling now requires Waking Dream: it moves beside Waking Dream and Shared Teachings takes its old slot
     "unlink": [("47344", "3781")],
     "move": {"3781": (("50098", -400, 77), "Unravelling now requires Waking Dream: moved beside it")},
     "new": {
         "guardians": {"id": 214, "name": "Order of the Keepers", "kind": "notable", "at": ("18826",), "stats": ["Grants Skill: Keeper of the Flame"],
                       "icon": "AcolyteofChayula/AcolyteOfChayulaSpecialNode",
                       "evidence": "new in the 1.0 patch notes; put in the removed Inner Turmoil's slot"},
         "teachings": {"id": 215, "name": "Shared Teachings", "kind": "notable", "at": ("3781",), "stats": ["Grants Skill: Dreamer's Path"],
                       "icon": "AcolyteofChayula/AcolyteOfChayulaBreachWalk",
                       "evidence": "new in the 1.0 patch notes; put in Unravelling's old slot, behind Order of the Keepers"},
     },
     "links": [("17923", "guardians"), ("guardians", "47344"), ("47344", "teachings"), ("50098", "3781")],
     "choices": [("3781", 180, 170, [
         (216, "Unravelling", ["Grants Unravelling"]),
         (217, "Unravelling: Freeze", ["Chaos Damage from Hits also Contributes to Freeze Buildup"]),
         (218, "Unravelling: Ignite", ["Chaos Damage from Hits also Contributes to Flammability and Ignite Magnitudes"]),
         (219, "Unravelling: Shock", ["Chaos Damage from Hits also Contributes to Shock Chance"]),
     ])],
     },
    # Official 1.0 notes for ascendancies the translated notes did not change. Extra key: names {id: (name, evidence)}
    {"ascendancy": "Deadeye", "source": OFFICIAL_NOTES, "stats": {
        "30": (["Gain Tailwind on Skill use"], "Gathering Winds no longer mentions losing all Tailwind when Hit (the default behaviour of Tailwind)"),
    }},
    {"ascendancy": "Pathfinder", "source": OFFICIAL_NOTES, "stats": {
        "61991": (["Cannot be Heavy Stunned while Sprinting", "40% less Movement Speed Penalty from using Skills while moving"],
                  "Running Assault: 40% less Movement Speed Penalty from using Skills while moving (was 30%)"),
        "40": (["60% of Evasion Rating also grants Elemental Damage reduction"], "Sustainable Practices: 60% (was 50%)"),
    }},
    {"ascendancy": "Spirit Walker", "source": OFFICIAL_NOTES, "names": {
        "765": ("The M\u00f3rrigan's Balance", "renamed from The Catha's Balance: the two aspects of the Goddess were mixed up"),
        "27773": ("The Catha's Guidance", "renamed from The M\u00f3rrigan's Guidance: the two aspects of the Goddess were mixed up"),
    }},
    {"ascendancy": "Lich", "source": OFFICIAL_NOTES, "stats": {
        "2516": (["Spells which do not already consume Power Charges consume a Power Charge if able to deal 40% more Damage"],
                 "Price of Power now says it does not affect Spells that already consume Power Charges (not a functional change)"),
    }},
    {"ascendancy": "Disciple of Varashta", "source": OFFICIAL_NOTES,
     "stats": {"64591": (["Grants Skill: Ruzhan's Gambit"], "Ruzhan's Trap and its Skill are renamed Ruzhan's Gambit")},
     "names": {"64591": ("Ruzhan's Gambit", "renamed from Ruzhan's Trap")},
     },
    {"ascendancy": "Invoker", "source": OFFICIAL_NOTES, "stats": {
        "23587": (["Gain 15% of Damage as Extra Cold Damage", "On Freezing Enemies create Chilled Ground"], "I am the Blizzard...: 15% (was 10%)"),
        "7621": (["Gain 15% of Damage as Extra Lightning Damage", "25% chance on Shocking Enemies to created Shocked Ground"],
                 "I am the Thunder...: 15% (was 10%)"),
        "65173": (["Physical Damage Reduction from Armour is based on your combined Armour and Evasion Rating", "25% less Evasion Rating"],
                  "...and Protect me from Harm: 25% less Evasion Rating (was 35%)"),
    }},
]
