--!nonstrict
-- Remembers the original value of every property it changes so the change can
-- be undone exactly. Features use it so turning a toggle off (or unloading)
-- leaves the game as it was.

local PropertyRestorer = {}
PropertyRestorer.__index = PropertyRestorer

export type PropertyRestorer = typeof(setmetatable(
    {} :: {
        -- instance -> property -> original value (weak keys: destroyed instances can be collected)
        _originals: { [Instance]: { [string]: any } },
    },
    PropertyRestorer
))

function PropertyRestorer.new(): PropertyRestorer
    return setmetatable({
        _originals = setmetatable({}, { __mode = "k" }),
    }, PropertyRestorer)
end

function PropertyRestorer.set(self: PropertyRestorer, instance: Instance, property: string, value: any)
    local originals = self._originals[instance]
    if not originals then
        originals = {}
        self._originals[instance] = originals
    end

    if originals[property] == nil then
        originals[property] = (instance :: any)[property]
    end

    (instance :: any)[property] = value
end

function PropertyRestorer.original(self: PropertyRestorer, instance: Instance, property: string): any
    local originals = self._originals[instance]
    if originals and originals[property] ~= nil then
        return originals[property]
    end

    return (instance :: any)[property]
end

-- Records a new original without touching the instance; used when the game
-- itself changes a property that is being overridden.
function PropertyRestorer.setOriginal(self: PropertyRestorer, instance: Instance, property: string, value: any)
    local originals = self._originals[instance]
    if originals and originals[property] ~= nil then
        originals[property] = value
    end
end

function PropertyRestorer.isChanged(self: PropertyRestorer, instance: Instance, property: string): boolean
    local originals = self._originals[instance]
    return originals ~= nil and originals[property] ~= nil
end

function PropertyRestorer.restoreProperty(self: PropertyRestorer, instance: Instance, property: string)
    local originals = self._originals[instance]
    if not originals or originals[property] == nil then
        return
    end

    local value = originals[property]
    originals[property] = nil

    if next(originals) == nil then
        self._originals[instance] = nil
    end

    pcall(function()
        (instance :: any)[property] = value
    end)
end

function PropertyRestorer.restoreInstance(self: PropertyRestorer, instance: Instance)
    local originals = self._originals[instance]
    if not originals then
        return
    end

    self._originals[instance] = nil

    for property, value in originals do
        pcall(function()
            (instance :: any)[property] = value
        end)
    end
end

function PropertyRestorer.restoreAll(self: PropertyRestorer)
    for instance in self._originals do
        self:restoreInstance(instance)
    end
end

PropertyRestorer.Destroy = PropertyRestorer.restoreAll

return PropertyRestorer
