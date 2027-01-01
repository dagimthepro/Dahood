--!nonstrict
-- Builds the menu and its shared services (from v3 Menu/Main).
--
-- Changed from v3: the ScreenGui parent falls back from gethui() to CoreGui to
-- PlayerGui; the menu key is a flag ("menu_key") instead of a hard-coded
-- LeftAlt; notifications and the command bar live in the same ScreenGui; and
-- Menu.unload tears everything down (v3 only destroyed the ScreenGui).

local MainWindow = require("@Menu/Windows/MainWindow/MainWindow")
local KeybindService = require("@Menu/Services/Keybinds/KeybindService")
local ThemeService = require("@Menu/Services/Theme/ThemeService")
local HudService = require("@Menu/Services/Hud/HudService")
local DropdownFrame = require("@Menu/Services/Builder/Components/Shared/DropdownFrame")
local NotificationService = require("@Menu/Services/Notifications/NotificationService")
local FlagService = require("@Menu/Services/Flags/FlagService")
local CommandBar = require("@Menu/Services/Commands/CommandBar")
local ProjectInfo = require("@Shared/Constants/ProjectInfo")
local Instances = require("@Shared/Utils/Instances")
local Animation = require("@Shared/Utils/Animation")
local Camera = require("@Shared/Utils/Camera")
local Env = require("@Shared/Utils/Env")

export type MenuConfig = {
    subTitle: string?,
    tabs: { any },
}

local Menu = {
    -- Keys offered for opening the menu (menu_key flag).
    MENU_KEYS = { "RightShift", "LeftAlt", "Insert", "End", "Home", "Delete", "F1", "F2" },
    _screenGui = nil :: ScreenGui?,
    _mainWindow = nil :: any,
    _menuBind = nil :: any,
}

function Menu.init(menuConfig: MenuConfig, commandRegistry: any)
    Camera.init()
    ThemeService.init()

    local screenGui = Instances.createInstance("ScreenGui", {
        RandomizedName = true,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ScreenInsets = Enum.ScreenInsets.None,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100,
    }, Env.guiParent())

    Menu._screenGui = screenGui

    HudService.init({ screenGui = screenGui })
    KeybindService.init()
    DropdownFrame.init(screenGui)
    NotificationService.init(screenGui)

    -- Settings owned by the menu itself.
    FlagService.register("menu_key", { kind = "option", options = Menu.MENU_KEYS }, "RightShift")
    FlagService.register("notifications_enabled", { kind = "boolean" }, true)

    Menu._mainWindow = MainWindow.init({
        windowTitle = ProjectInfo.windowTitle,
        subTitle = menuConfig.subTitle,
        tabs = menuConfig.tabs,
    })

    HudService.addHudObject("MainWindow", Menu._mainWindow)

    local menuBind = KeybindService.createInternalBind({
        name = "ToggleMenu",
        keyCode = Enum.KeyCode[FlagService.get("menu_key")],
    })
    Menu._menuBind = menuBind

    menuBind._onTriggered:Connect(HudService.toggleHud)

    FlagService.onChanged("menu_key", function(keyName)
        KeybindService.setKeyCode(menuBind, Enum.KeyCode[keyName])
    end)

    FlagService.onChanged("notifications_enabled", NotificationService.setEnabled)
    NotificationService.setEnabled(FlagService.get("notifications_enabled"))

    CommandBar.init(screenGui, commandRegistry)

    HudService.openHud()
end

function Menu.isOpen(): boolean
    return HudService._isOpen
end

function Menu.toggle()
    HudService.toggleHud()
end

function Menu.setTab(tabName: string): (boolean, string?)
    local window = Menu._mainWindow
    if not window then
        return false, "the menu is not loaded"
    end

    -- Tab names are matched without regard to case ("menu world").
    local wanted = string.lower(tabName)
    for _, name in window:GetTabNames() do
        if string.lower(name) == wanted then
            HudService.openHud()
            window:SetSelectedTab(name)
            return true, nil
        end
    end

    return false, "no tab named '" .. tostring(tabName) .. "'"
end

function Menu.getTabNames(): { string }
    return Menu._mainWindow and Menu._mainWindow:GetTabNames() or {}
end

function Menu.unload()
    CommandBar.unload()
    DropdownFrame.unload()
    HudService.unload()
    NotificationService.unload()

    if Menu._menuBind then
        KeybindService.removeBind(Menu._menuBind)
        Menu._menuBind = nil
    end

    KeybindService.unload()
    Animation.cancelAll()
    ThemeService.unload()
    Camera.unload()

    if Menu._screenGui then
        Menu._screenGui:Destroy()
        Menu._screenGui = nil
    end

    Menu._mainWindow = nil
end

return Menu
