--!nonstrict
-- Instance factory (recovered from the v3 bundle, Shared/Utils/Instances).
-- The pseudo-property RandomizedName gives the instance a random name.

local String = require("@Shared/Utils/String")

local Instances = {}

function Instances.createInstance(className: string, properties: { [string]: any }, parent: Instance?): any
    local newInstance = Instance.new(className)

    for property, value in properties do
        if property == "RandomizedName" then
            newInstance.Name = String.randomString(11)
            continue
        end

        newInstance[property] = value
    end

    -- Parent last so the instance is fully configured before it replicates to the tree.
    newInstance.Parent = parent

    return newInstance
end

return Instances
