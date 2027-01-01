--!strict
-- Maps element names used in menu configs to component classes
-- (from v3; Button, Input and Label added, the duplicate Toggle entry removed).

local ComponentRegistry = {
    _components = {
        Window = require("@Menu/Services/Builder/Components/Window"),
        TabButton = require("@Menu/Services/Builder/Components/TabButton"),
        SubsectionButton = require("@Menu/Services/Builder/Components/SubsectionButton"),
        Toggle = require("@Menu/Services/Builder/Components/Toggle"),
        Slider = require("@Menu/Services/Builder/Components/Slider"),
        Dropdown = require("@Menu/Services/Builder/Components/Dropdown"),
        Button = require("@Menu/Services/Builder/Components/Button"),
        Input = require("@Menu/Services/Builder/Components/Input"),
        Label = require("@Menu/Services/Builder/Components/Label"),
    } :: { [string]: any },
}

return ComponentRegistry
