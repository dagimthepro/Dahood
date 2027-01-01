--!nonstrict
-- Commands that belong to the framework rather than to a game: help, menu,
-- flag access, configs and unload. Experiences add their own commands.

local FlagService = require("@Menu/Services/Flags/FlagService")
local FlagValidator = require("@Menu/Services/Flags/FlagValidator")
local ConfigService = require("@Menu/Services/Config/ConfigService")

local CoreCommands = {}

export type Hooks = {
    toggleMenu: () -> (),
    setTab: (string) -> (boolean, string?),
    tabNames: () -> { string },
    notify: (string, any?) -> (),
    unload: () -> (),
}

local function describeFlag(flag: string): string
    local meta = FlagService.meta(flag)
    local value = FlagValidator.format(FlagService.get(flag))

    if not meta then
        return flag
    end

    local detail = meta.kind
    if meta.kind == "number" then
        detail = ("%s..%s"):format(tostring(meta.min or "?"), tostring(meta.max or "?"))
    elseif meta.kind == "option" or meta.kind == "options" then
        detail = table.concat(meta.options or {}, "/")
    end

    return ("%s = %s (%s)"):format(flag, value, detail)
end

function CoreCommands.register(registry: any, hooks: Hooks)
    registry:register({
        name = "help",
        aliases = { "?", "commands" },
        description = "list commands, or show how to use one",
        args = { { name = "command", kind = "string", optional = true } },
        run = function(args)
            if args.command then
                local definition = registry:find(args.command)
                if not definition then
                    error("unknown command '" .. args.command .. "'")
                end

                local aliases = definition.aliases
                        and #definition.aliases > 0
                        and (" (aliases: " .. table.concat(definition.aliases, ", ") .. ")")
                    or ""
                return registry:usage(definition) .. " - " .. definition.description .. aliases
            end

            local names = {}
            for _, definition in registry:list() do
                table.insert(names, definition.name)
            end

            return "commands: " .. table.concat(names, ", ") .. "  (help <command> for details)"
        end,
    })

    registry:register({
        name = "menu",
        description = "show or hide the menu, or open a tab",
        args = { { name = "tab", kind = "rest", optional = true } },
        run = function(args)
            if args.tab then
                local ok, err = hooks.setTab(args.tab)
                if not ok then
                    error((err or "unknown tab") .. "; tabs: " .. table.concat(hooks.tabNames(), ", "))
                end

                return "opened tab " .. args.tab
            end

            hooks.toggleMenu()
            return "menu toggled"
        end,
    })

    registry:register({
        name = "flags",
        description = "list settings, optionally filtered by name",
        args = { { name = "filter", kind = "string", optional = true } },
        run = function(args)
            local filter = args.filter and string.lower(args.filter)
            local lines = {}

            for _, flag in FlagService.list() do
                if not filter or string.find(flag, filter, 1, true) then
                    table.insert(lines, describeFlag(flag))
                end
            end

            if #lines == 0 then
                return "no settings match"
            end

            -- The full list goes to the developer console (F9); the toast stays short.
            print("[flags]\n" .. table.concat(lines, "\n"))

            local shown = math.min(#lines, 10)
            local text = table.concat(lines, "\n", 1, shown)
            if #lines > shown then
                text ..= ("\n... %d more, full list in the F9 console (or 'flags <filter>')"):format(#lines - shown)
            end

            return text
        end,
    })

    registry:register({
        name = "get",
        description = "show a setting's value",
        args = { { name = "flag", kind = "string" } },
        run = function(args)
            if not FlagService.exists(args.flag) then
                error("unknown setting '" .. args.flag .. "' (try 'flags')")
            end

            return describeFlag(args.flag)
        end,
    })

    registry:register({
        name = "set",
        description = "change a setting (lists take comma-separated values)",
        args = { { name = "flag", kind = "string" }, { name = "value", kind = "rest" } },
        run = function(args)
            local meta = FlagService.meta(args.flag)
            if not meta then
                error("unknown setting '" .. args.flag .. "' (try 'flags')")
            end

            local ok, value = FlagValidator.parse(meta, args.value)
            if not ok then
                error(args.flag .. ": " .. tostring(value))
            end

            local setOk, err = FlagService.set(args.flag, value, "command")
            if not setOk then
                error(err)
            end

            return describeFlag(args.flag)
        end,
    })

    registry:register({
        name = "toggle",
        aliases = { "t" },
        description = "flip an on/off setting",
        args = { { name = "flag", kind = "string" } },
        run = function(args)
            local meta = FlagService.meta(args.flag)
            if not meta then
                error("unknown setting '" .. args.flag .. "' (try 'flags')")
            end

            if meta.kind ~= "boolean" then
                error(args.flag .. " is not an on/off setting")
            end

            FlagService.set(args.flag, not FlagService.get(args.flag), "command")
            return describeFlag(args.flag)
        end,
    })

    registry:register({
        name = "reset",
        description = "restore one setting, or all of them, to the default",
        args = { { name = "flag", kind = "string" } },
        run = function(args)
            if string.lower(args.flag) == "all" then
                for _, flag in FlagService.list() do
                    FlagService.reset(flag, "command")
                end

                return "all settings reset"
            end

            local ok, err = FlagService.reset(args.flag, "command")
            if not ok then
                error(err)
            end

            return describeFlag(args.flag)
        end,
    })

    registry:register({
        name = "config",
        aliases = { "cfg" },
        description = "save, load, delete or list configs; autoload a config at startup",
        args = {
            { name = "action", kind = "choice", choices = { "save", "load", "delete", "list", "autoload" } },
            { name = "name", kind = "rest", optional = true },
        },
        run = function(args)
            local action = args.action

            if action == "list" then
                local names, err = ConfigService.list()
                if not names then
                    error(err)
                end

                local autoload = ConfigService.getAutoload()
                local suffix = autoload and (" (autoload: " .. autoload .. ")") or ""
                return (#names > 0 and ("configs: " .. table.concat(names, ", ")) or "no configs saved") .. suffix
            end

            if action == "autoload" then
                local name = args.name
                if name == nil or string.lower(name) == "off" then
                    local ok, message = ConfigService.setAutoload(nil)
                    if not ok then
                        error(message)
                    end
                    return message
                end

                local ok, message = ConfigService.setAutoload(name)
                if not ok then
                    error(message)
                end
                return message
            end

            if not args.name then
                error("usage: config " .. action .. " <name>")
            end

            local handler = action == "save" and ConfigService.save or action == "load" and ConfigService.load or ConfigService.delete
            local ok, message = handler(args.name)
            if not ok then
                error(message)
            end

            return message
        end,
    })

    registry:register({
        name = "notify",
        description = "show a test notification",
        args = { { name = "text", kind = "rest" } },
        run = function(args)
            hooks.notify(args.text)
            return "ok"
        end,
    })

    registry:register({
        name = "unload",
        aliases = { "exit" },
        description = "remove the menu and undo every change this script made",
        run = function()
            -- Defer so the command bar finishes its own callback first.
            task.defer(hooks.unload)
            return "unloading"
        end,
    })
end

return CoreCommands
