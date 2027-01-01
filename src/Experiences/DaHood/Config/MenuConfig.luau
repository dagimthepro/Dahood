--!nonstrict
-- Menu layout for Da Hood. Every element with a `flag` is a setting that the
-- command bar (set/get/toggle), configs and features share.
--
-- Element types: Toggle, Slider, Dropdown, Input, Button, Label.

local CharacterVisuals = require("@Experiences/DaHood/Features/CharacterVisuals")
local WeaponVisuals = require("@Experiences/DaHood/Features/WeaponVisuals")
local ShotSound = require("@Experiences/DaHood/Features/ShotSound")
local ServerSelection = require("@Experiences/DaHood/Features/ServerSelection")
local ServerTools = require("@Experiences/DaHood/Features/ServerTools")
local ConfigService = require("@Menu/Services/Config/ConfigService")
local FlagService = require("@Menu/Services/Flags/FlagService")
local NotificationService = require("@Menu/Services/Notifications/NotificationService")
local Lifecycle = require("@Loader/Lifecycle")
local Menu = require("@Menu/Main")

local function toggle(title: string, flag: string, defaultValue: boolean?)
    return { element = "Toggle", title = title, elementProperties = { flag = flag, defaultValue = defaultValue == true } }
end

local function slider(title: string, flag: string, minimum: number, maximum: number, defaultValue: number, extra: { [string]: any }?)
    local properties = { flag = flag, minimumValue = minimum, maximumValue = maximum, defaultValue = defaultValue }
    for key, value in extra or {} do
        properties[key] = value
    end

    return { element = "Slider", title = title, elementProperties = properties }
end

local function dropdown(title: string, flag: string, options: { string }, defaultValue: string)
    return {
        element = "Dropdown",
        title = title,
        elementProperties = { flag = flag, options = options, defaultValue = defaultValue, maximumSelected = 1 },
    }
end

local function button(title: string, callback: () -> ())
    return { element = "Button", title = title, elementProperties = { callback = callback } }
end

local function label(text: string)
    return { element = "Label", title = text, elementProperties = { text = text } }
end

-- Config buttons report through notifications; the name comes from the
-- "config_name" input.
local function configAction(action: (string) -> (boolean, string))
    return function()
        local ok, message = action(FlagService.get("config_name"))
        NotificationService.notify(message, { kind = ok and "success" or "error" })
    end
end

local function listConfigs()
    local names, err = ConfigService.list()
    if not names then
        NotificationService.notify(err or "could not list configs", { kind = "error" })
        return
    end

    NotificationService.notify(#names > 0 and ("configs: " .. table.concat(names, ", ")) or "no configs saved")
end

local HUE = { valueSuffix = "°" }
local PERCENT = { valueSuffix = "%" }

return {
    subTitle = "Da Hood · local",
    tabs = {
        {
            title = "Visuals",
            image = "Sunrise",
            sections = {
                {
                    title = "Character",
                    side = "left",
                    subsections = {
                        {
                            title = "Material",
                            elements = {
                                toggle("Override material", "char_material_enabled"),
                                dropdown("Material", "char_material", CharacterVisuals.MATERIALS, "ForceField"),
                                slider("Hue", "char_hue", 0, 360, 0, HUE),
                                slider("Saturation", "char_saturation", 0, 100, 0, PERCENT),
                                toggle("Headless (local)", "char_headless"),
                            },
                        },
                        {
                            title = "Highlight",
                            elements = {
                                toggle("Outline", "char_highlight"),
                                slider("Hue", "char_highlight_hue", 0, 360, 270, HUE),
                                slider("Fill transparency", "char_highlight_fill", 0, 100, 75, PERCENT),
                            },
                        },
                    },
                },
                {
                    title = "Weapons",
                    side = "right",
                    subsections = {
                        {
                            title = "Skins",
                            elements = {
                                toggle("Skin changer", "weapon_skin_enabled"),
                                dropdown("Skin", "weapon_skin", WeaponVisuals.skinNames(), "Inferno"),
                            },
                        },
                        {
                            title = "Material",
                            elements = {
                                toggle("Override material", "weapon_material_enabled"),
                                dropdown("Material", "weapon_material", WeaponVisuals.MATERIALS, "ForceField"),
                                slider("Hue", "weapon_hue", 0, 360, 0, HUE),
                                slider("Saturation", "weapon_saturation", 0, 100, 0, PERCENT),
                            },
                        },
                    },
                },
                {
                    title = "Audio",
                    side = "right",
                    subsections = {
                        {
                            title = "Shot sound",
                            elements = {
                                toggle("Custom shot sound", "shot_sound_enabled"),
                                dropdown("Sound", "shot_sound", ShotSound.SOUND_NAMES, "Hitmarker"),
                                slider("Volume", "shot_sound_volume", 0, 100, 50, PERCENT),
                                toggle("Mute gun's own sounds", "shot_sound_mute_game", true),
                            },
                        },
                    },
                },
            },
        },
        {
            title = "World",
            image = "Globe",
            sections = {
                {
                    title = "Lighting",
                    side = "left",
                    subsections = {
                        {
                            title = "Time",
                            elements = {
                                toggle("Fixed time of day", "world_time_enabled"),
                                slider("Hour", "world_time", 0, 24, 14, { rounding = 1 }),
                            },
                        },
                        {
                            title = "Ambient",
                            elements = {
                                toggle("Override ambient", "world_ambient_enabled"),
                                slider("Hue", "world_ambient_hue", 0, 360, 210, HUE),
                                slider("Saturation", "world_ambient_saturation", 0, 100, 20, PERCENT),
                                slider("Brightness", "world_ambient_brightness", 0, 100, 60, PERCENT),
                            },
                        },
                        {
                            title = "Other",
                            elements = {
                                toggle("No shadows", "world_no_shadows"),
                                toggle("No fog", "world_no_fog"),
                            },
                        },
                    },
                },
                {
                    title = "Effects",
                    side = "right",
                    subsections = {
                        {
                            title = "Color",
                            elements = {
                                toggle("Color correction", "world_color_enabled"),
                                slider("Saturation", "world_saturation", -100, 100, 0),
                                slider("Contrast", "world_contrast", -100, 100, 0),
                                slider("Brightness", "world_brightness", -50, 50, 0),
                            },
                        },
                        {
                            title = "Atmosphere",
                            elements = {
                                toggle("Atmosphere", "world_atmosphere_enabled"),
                                slider("Density", "world_atmosphere_density", 0, 100, 30, PERCENT),
                                slider("Haze", "world_atmosphere_haze", 0, 100, 0),
                            },
                        },
                    },
                },
            },
        },
        {
            title = "Utility",
            image = "Target",
            sections = {
                {
                    title = "Server",
                    side = "left",
                    subsections = {
                        {
                            title = "Server",
                            elements = {
                                button("Rejoin server", ServerTools.onRejoinPressed),
                                button("Server hop", ServerTools.onHopPressed),
                                dropdown("Prefer", "hop_preference", ServerSelection.PREFERENCES, "Most players"),
                                slider("Min players", "hop_min_players", 0, 100, 0),
                                slider("Max players", "hop_max_players", 0, 100, 100),
                                button("Copy join script", ServerTools.onCopyJoinScriptPressed),
                            },
                        },
                    },
                },
                {
                    title = "Client",
                    side = "right",
                    subsections = {
                        {
                            title = "Info",
                            elements = {
                                toggle("Damage notifications", "damage_notifier"),
                            },
                        },
                        {
                            title = "Performance",
                            elements = {
                                toggle("FPS cap", "fps_cap_enabled"),
                                slider("Max FPS", "fps_cap", 15, 360, 144),
                                toggle("Disable 3D rendering", "render_disabled"),
                            },
                        },
                    },
                },
            },
        },
        {
            title = "Settings",
            image = "Scope",
            sections = {
                {
                    title = "Configs",
                    side = "left",
                    subsections = {
                        {
                            title = "Configs",
                            elements = {
                                {
                                    element = "Input",
                                    title = "Name",
                                    elementProperties = {
                                        flag = "config_name",
                                        placeholder = "config name",
                                        defaultValue = "default",
                                        maxLength = 40,
                                    },
                                },
                                button("Save", configAction(ConfigService.save)),
                                button("Load", configAction(ConfigService.load)),
                                button("Delete", configAction(ConfigService.delete)),
                                button("List configs", listConfigs),
                                button("Load this config at startup", configAction(ConfigService.setAutoload)),
                                button("Disable autoload", function()
                                    local ok, message = ConfigService.setAutoload(nil)
                                    NotificationService.notify(message, { kind = ok and "success" or "error" })
                                end),
                            },
                        },
                    },
                },
                {
                    title = "Menu",
                    side = "right",
                    subsections = {
                        {
                            title = "Menu",
                            elements = {
                                dropdown("Menu key", "menu_key", Menu.MENU_KEYS, "RightShift"),
                                toggle("Notifications", "notifications_enabled", true),
                                label("Press ' (apostrophe) to open the command bar. Type help for the command list."),
                                button("Unload", function()
                                    task.defer(Lifecycle.unload)
                                end),
                            },
                        },
                    },
                },
            },
        },
    },
}
