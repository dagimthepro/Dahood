--!nonstrict
-- Da Hood entry point; darklua bundles this file and everything it requires
-- into build/DaHood.luau.

local Loader = require("@Loader/Main")
local MenuConfig = require("@Experiences/DaHood/Config/MenuConfig")

Loader.init({
    name = "Da Hood",
    gameIds = { 1008451066 },
    menuConfig = MenuConfig,
    features = {
        require("@Experiences/DaHood/Features/CharacterVisuals"),
        require("@Experiences/DaHood/Features/WeaponVisuals"),
        require("@Experiences/DaHood/Features/ShotSound"),
        require("@Experiences/DaHood/Features/DamageNotifier"),
        require("@Experiences/DaHood/Features/WorldVisuals"),
        require("@Experiences/DaHood/Features/Performance"),
        require("@Experiences/DaHood/Features/ServerTools"),
    },
})
