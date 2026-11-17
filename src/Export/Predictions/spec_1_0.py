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
]

# New keystones, each in its own group a short way outward from the anchor.
KEYSTONES = [
    {
        "name": "Withering Disintegration",
        "stats": [
            "Withered you inflict also increases Chaos Hit Damage Taken",
            "You deal no Damage over Time",
        ],
        "flavourText": "Chaos will unmake the world, piece by piece.",
        "anchor": 3492,  # Void (chaos, top of the tree)
        "icon_from": 42680,  # Blackflame Covenant
        "evidence": "seen, Day1 2:56:12; Day2 6:07:27 'keystone on the top ... turns your damage over time into one big hit' (said)",
    },
    {
        "name": "Arcane Archery",
        "stats": [
            "You can wield a Wand in your Off Hand while wielding a Bow",
        ],
        "anchor": 60764,  # Feathered Fletching (bows)
        "icon_from": 44017,  # Resolute Technique
        "evidence": "said, Day2 6:05:31 'lets you use a wand in your offhand with a bow ... instead of a quiver'",
    },
    {
        "name": "Embrace the Darkness",
        # The Acolyte of Chayula's 0.5 Darkness notable, which the keynote says moved to the main tree.
        "stats_from": 41076,
        "anchor": 56063,  # Lingering Horror (chaos, near the Monk start)
        "icon_from": 56349,  # Chaos Inoculation
        "evidence": "said, Day1 3:01:49 'the old darkness mechanic the Acolyte had has been completely moved into a keystone on the main passive tree'; Day2 6:06:41",
    },
    {
        "name": "Indomitable Will",
        "stats": [
            "Stun and Ailment Threshold from Energy Shield is instead granted from Mana",
        ],
        "anchor": 3894,  # Eldritch Will (ES stun/ailment threshold)
        "icon_from": 45918,  # Mind Over Matter
        "evidence": "said, Day2 6:07:02 'take your ... stun threshold, ailment threshold nodes that give you from the energy shield and turn that into mana' (name heard as 'Indomitable Will')",
    },
]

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
            "50% less Movement Speed while Sprinting",
            "100% increased Stun Threshold while Sprinting",
        ],
        "evidence": "said, Day2 6:08:30 'you cannot be light-stunned, but your sprint speed halves ... harder to knock you down while sprinting' (replaces 'Cannot Dodge Roll or Sprint')",
    },
}

# Jewel sockets: "before we had 18 sockets on the highways, now there are around 60 sockets all
# embedded into clusters" (said, Day1 2:57:05). The plain 0.5 highway sockets become attribute
# nodes and sockets are spread evenly over notable clusters until the main tree has this many.
TARGET_SOCKETS = 60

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
