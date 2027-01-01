--!nonstrict
-- Entry point shared by every experience (from v3 Loader/Main).
--
-- Removed from v3: SecureLoadUnload/getreg tricks, ProtectionService (anti-dump
-- traps, webhook reporting, "juju" folder deletion and crash on tamper),
-- LPH_* obfuscator shims, the asset download, and the self-kick on error.
--
-- Load order: previous instance unloaded -> local assets -> menu (registers
-- flags) -> core commands -> features -> optional autoload config.
-- Unload runs the same steps in reverse through Lifecycle.

local Lifecycle = require("@Loader/Lifecycle")
local LoggerService = require("@Loader/Services/Logger/LoggerService")
local AssetsService = require("@Loader/Services/Assets/AssetsService")
local EnvironmentService = require("@Loader/Services/Environment/EnvironmentService")
local Menu = require("@Menu/Main")
local FlagService = require("@Menu/Services/Flags/FlagService")
local ConfigService = require("@Menu/Services/Config/ConfigService")
local NotificationService = require("@Menu/Services/Notifications/NotificationService")
local CommandRegistry = require("@Menu/Services/Commands/CommandRegistry")
local CoreCommands = require("@Menu/Services/Commands/CoreCommands")
local ProjectInfo = require("@Shared/Constants/ProjectInfo")
local Maid = require("@Shared/Utils/Maid")
local Env = require("@Shared/Utils/Env")

export type Context = {
    flags: typeof(FlagService),
    commands: CommandRegistry.Registry,
    notify: (text: string, options: any?) -> (),
    configs: typeof(ConfigService),
    maid: Maid.Maid,
    localPlayer: Player,
}

export type Feature = {
    name: string,
    init: (context: Context) -> (),
}

export type Experience = {
    name: string,
    -- Shows a warning (not a kick) when the current game is not listed.
    gameIds: { number }?,
    menuConfig: any,
    features: { Feature },
}

local Loader = {}

local function initFeatures(experience: Experience, registry: CommandRegistry.Registry)
    local localPlayer = Env.service("Players").LocalPlayer

    for _, feature in experience.features do
        -- Each feature gets its own maid so a failed init can be cleaned up alone.
        local maid = Lifecycle.give(Maid.new())

        local context: Context = {
            flags = FlagService,
            commands = registry,
            notify = NotificationService.notify,
            configs = ConfigService,
            maid = maid,
            localPlayer = localPlayer,
        }

        local ok, err = xpcall(feature.init, debug.traceback, context)
        if not ok then
            maid:DoCleaning()
            LoggerService.error(("feature '%s' failed to start:\n%s"):format(feature.name, tostring(err)))
            NotificationService.notify(
                ("%s failed to start (details in the F9 console)"):format(feature.name),
                { kind = "error", duration = 8 }
            )
        end
    end
end

local function reportStartup(experience: Experience, assets: AssetsService.Summary)
    NotificationService.notify(
        ("%s %s loaded. Press ' for commands, %s for the menu."):format(ProjectInfo.name, ProjectInfo.version, FlagService.get("menu_key")),
        {
            kind = "success",
            duration = 6,
        }
    )

    if experience.gameIds and not table.find(experience.gameIds, game.GameId) then
        NotificationService.notify(("This is not %s; game-specific features may do nothing here."):format(experience.name), {
            kind = "warn",
            duration = 8,
        })
    end

    local missing = EnvironmentService.missingFeatures()
    if #missing > 0 then
        LoggerService.warn("unavailable in this executor: " .. table.concat(missing, "; "))
    end

    if assets.fonts == 0 then
        LoggerService.info("custom menu fonts not found; using built-in Gotham")
    end
end

local function autoloadConfig()
    local name = ConfigService.getAutoload()
    if not name then
        return
    end

    local ok, message = ConfigService.load(name)
    NotificationService.notify(message, { kind = ok and "info" or "warn" })
end

function Loader.init(experience: Experience)
    Lifecycle.begin()

    local ok, err = xpcall(function()
        local registry = CommandRegistry.new()

        -- Cleaned last: nothing should touch flags after this runs.
        Lifecycle.give(FlagService.unload)

        local assets = AssetsService.init()

        Menu.init(experience.menuConfig, registry)
        Lifecycle.give(Menu.unload)

        CoreCommands.register(registry, {
            toggleMenu = Menu.toggle,
            setTab = Menu.setTab,
            tabNames = Menu.getTabNames,
            notify = NotificationService.notify,
            unload = Lifecycle.unload,
        })

        initFeatures(experience, registry)
        autoloadConfig()
        reportStartup(experience, assets)
    end, debug.traceback)

    if not ok then
        LoggerService.error("failed to initialize:\n" .. tostring(err))
        Lifecycle.unload()
    end
end

return Loader
