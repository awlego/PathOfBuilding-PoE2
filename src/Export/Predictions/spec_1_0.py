"""Evidence-backed predictions for the PoE2 1.0 passive tree.

Every entry cites the ExileCon 2026 livestream (poe2extractor repo, extractions/passive_tree_exilecon/).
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

# "Crit chance is gone from the tree" (said, Day2 6:10:20; you can still reach ~60% crit from gear).
REMOVE_CRIT_CHANCE = True
