--!strict
-- Optional menu assets. They are looked up on disk only (see ProjectInfo.assetFolders);
-- the menu falls back to built-in fonts and blank icons when a file is missing.
--
-- v3 downloaded these from raw.githubusercontent.com/penguin-3/file-manager on
-- every fresh install and aborted loading when a download failed. Those files
-- return 404 as of this audit, so the download step was removed.

return {
    images = {
        "Sunrise.png",
        "Scope.png",
        "Glow.png",
        "Target.png",
        "Globe.png",
    },
    fonts = {
        "Menu-Semibold.ttf",
        "Menu-Bold.ttf",
    },
}
