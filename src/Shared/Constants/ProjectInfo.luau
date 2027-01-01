--!strict
-- Project identity and on-disk layout. Everything the project writes stays
-- under rootFolder in the executor workspace.

return {
    name = "Juju Local",
    version = "1.0.0",
    windowTitle = "Juju",
    rootFolder = "JujuLocal",
    configFolder = "JujuLocal/Configs",
    autoloadFile = "JujuLocal/autoload.txt",
    -- Searched in order for optional menu fonts and icons. The second entry is
    -- where the original v3 build kept them; it is only read, never written.
    assetFolders = { "JujuLocal/Assets", "Juju/Assets" },
    -- Key in getgenv() holding { unload = fn } for the running instance.
    globalKey = "__JUJU_LOCAL",
}
