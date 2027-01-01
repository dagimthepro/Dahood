--!strict
-- Sound ids for the local shot sound, copied from getgenv().hitsounds in
-- deobfuscated (15). The duplicate "Lazer Beam" entry (same id as "Lazer") and
-- "None" were dropped. Each id was loaded as a Sound in Da Hood (place version
-- 3338, 2026-12-31): all of these loaded; "Neverlose" (7216848832) did not and
-- was removed. Roblox can still make more of them private later.

return {
    order = {
        "Hitmarker",
        "Call of Duty",
        "Bubble",
        "Pop",
        "OSU",
        "Bameware",
        "skeet",
        "Rust",
        "Lazer",
        "Error",
        "Bow Hit",
        "Bow",
        "TF2 Hitsound",
        "TF2 Critical",
    },
    ids = {
        ["Hitmarker"] = "rbxassetid://160432334",
        ["Call of Duty"] = "rbxassetid://5952120301",
        ["Bubble"] = "rbxassetid://6534947588",
        ["Pop"] = "rbxassetid://198598793",
        ["OSU"] = "rbxassetid://7147454322",
        ["Bameware"] = "rbxassetid://3124331820",
        ["skeet"] = "rbxassetid://4817809188",
        ["Rust"] = "rbxassetid://5043539486",
        ["Lazer"] = "rbxassetid://130791043",
        ["Error"] = "rbxassetid://160715357",
        ["Bow Hit"] = "rbxassetid://1053296915",
        ["Bow"] = "rbxassetid://3442683707",
        ["TF2 Hitsound"] = "rbxassetid://3455144981",
        ["TF2 Critical"] = "rbxassetid://296102734",
    },
}
