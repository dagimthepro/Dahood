local __DARKLUA_BUNDLE_MODULES={cache={}}do do local function __modImpl()













































































































































































































































return {
    name = "Juju Local",
    version = "1.0.0",
    windowTitle = "Juju",
    rootFolder = "JujuLocal",
    configFolder = "JujuLocal/Configs",
    autoloadFile = "JujuLocal/autoload.txt",
    
    
    assetFolders = { "JujuLocal/Assets", "Juju/Assets" },
    
    globalKey = "__JUJU_LOCAL",
}
end function __DARKLUA_BUNDLE_MODULES.a()local v=__DARKLUA_BUNDLE_MODULES.cache.a if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a=v end return v.c end end do local function __modImpl()








local coroutineRunning = coroutine.running
local taskCancel = task.cancel
local taskDefer = task.defer

local Maid = {}
Maid.__index = Maid











function Maid.new()    
return setmetatable({
        _tasks = {},
        _named = {},
    }, Maid)
end

function Maid.is(value)    
return type(value) == "table" and getmetatable(value) == Maid
end

local function cleanTask(task)
    local basicType = type(task)

    if basicType == "function" then
        task()
    elseif basicType == "thread" then
        if coroutineRunning() ~= task then
            local cancelled = pcall(taskCancel, task)
            if not cancelled then
                taskDefer(taskCancel, task)
            end
        end
    elseif typeof(task) == "Instance" then
        task:Destroy()
    elseif typeof(task) == "RBXScriptConnection" then
        task:Disconnect()
    elseif basicType == "table" then
        if type(task.Disconnect) == "function" then
            task:Disconnect()
        elseif type(task.DoCleaning) == "function" then
            task:DoCleaning()
        elseif type(task.Destroy) == "function" then
            task:Destroy()
        end
    end
end

Maid.cleanTask = cleanTask

function Maid.GiveTask(self, task)    
if task ~= nil then
        local tasks = self._tasks
        tasks[#tasks + 1] = task
    end

    return task
end

Maid.Add = Maid.GiveTask


function Maid.Set(self, name, task)
    local previous = self._named[name]
    if previous == task then
        return
    end

    self._named[name] = task

    if previous ~= nil then
        cleanTask(previous)
    end
end

function Maid.DoCleaning(self)
    local tasks = self._tasks

    while #tasks > 0 do
        local task = table.remove(tasks)
        local ok, err = pcall(cleanTask, task)
        if not ok then
            warn("[Maid] cleanup task failed: " .. tostring(err))
        end
    end

    local named = self._named
    local name, task = next(named)

    while name ~= nil do
        named[name] = nil
        local ok, err = pcall(cleanTask, task)
        if not ok then
            warn("[Maid] cleanup task failed: " .. tostring(err))
        end
        name, task = next(named)
    end
end

Maid.Destroy = Maid.DoCleaning

return Maid
end function __DARKLUA_BUNDLE_MODULES.b()local v=__DARKLUA_BUNDLE_MODULES.cache.b if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b=v end return v.c end end do local function __modImpl()







local Env = {}


local executorCloneRef = cloneref
local executorGetHui = gethui
local executorGetGenv = getgenv
local executorWriteFile = writefile
local executorReadFile = readfile
local executorIsFile = isfile
local executorIsFolder = isfolder
local executorMakeFolder = makefolder
local executorListFiles = listfiles
local executorDelFile = delfile
local executorSetClipboard = setclipboard or toclipboard
local executorSetFpsCap = setfpscap
local executorGetFpsCap = getfpscap
local executorGetCustomAsset = getcustomasset

function Env.cloneref(instance)    
if executorCloneRef then
        local ok, result = pcall(executorCloneRef, instance)
        if ok and result ~= nil then
            return result
        end
    end

    return instance
end

local serviceCache= {}

function Env.service(name)    
local cached = serviceCache[name]
    if cached then
        return cached
    end

    local service = Env.cloneref(game:GetService(name))
    serviceCache[name] = service

    return service
end



function Env.globalTable()    
if executorGetGenv then
        local ok, result = pcall(executorGetGenv)
        if ok and type(result) == "table" then
            return result
        end
    end

    return _G
end

local function canParentTo(container)    
local probe = Instance.new("Folder")
    local ok = pcall(function()
        probe.Parent = container
    end)
    probe:Destroy()

    return ok
end



function Env.guiParent()    
if executorGetHui then
        local ok, result = pcall(executorGetHui)
        if ok and typeof(result) == "Instance" then
            return Env.cloneref(result)
        end
    end

    local okCore, coreGui = pcall(function()
        return Env.service("CoreGui")
    end)

    if okCore and coreGui and canParentTo(coreGui) then
        return coreGui
    end

    local localPlayer = Env.service("Players").LocalPlayer
    return localPlayer:WaitForChild("PlayerGui")
end



Env.fileSystem = {
    available = executorWriteFile ~= nil
        and executorReadFile ~= nil
        and executorIsFile ~= nil
        and executorIsFolder ~= nil
        and executorMakeFolder ~= nil,
    canList = executorListFiles ~= nil,
    canDelete = executorDelFile ~= nil,
}

function Env.isFile(path)    
if not executorIsFile then
        return false
    end

    local ok, result = pcall(executorIsFile, path)
    return ok and result == true
end

function Env.isFolder(path)    
if not executorIsFolder then
        return false
    end

    local ok, result = pcall(executorIsFolder, path)
    return ok and result == true
end

function Env.makeFolder(path)    
if not executorMakeFolder then
        return false
    end

    if Env.isFolder(path) then
        return true
    end

    return (pcall(executorMakeFolder, path))
end


function Env.makeFolderPath(path)    
local current = ""

    for segment in string.gmatch(path, "[^/]+") do
        current = current == "" and segment or current .. "/" .. segment

        if not Env.makeFolder(current) then
            return false
        end
    end

    return true
end

function Env.readFile(path)    
if not executorReadFile then
        return nil, "readfile is not available in this executor"
    end

    local ok, result = pcall(executorReadFile, path)
    if not ok or type(result) ~= "string" then
        return nil, "could not read " .. path
    end

    return result, nil
end

function Env.writeFile(path, content)    
if not executorWriteFile then
        return false, "writefile is not available in this executor"
    end

    local ok, err = pcall(executorWriteFile, path, content)
    if not ok then
        return false, "could not write " .. path .. ": " .. tostring(err)
    end

    return true, nil
end

function Env.deleteFile(path)    
if not executorDelFile then
        return false, "delfile is not available in this executor"
    end

    local ok, err = pcall(executorDelFile, path)
    if not ok then
        return false, "could not delete " .. path .. ": " .. tostring(err)
    end

    return true, nil
end

function Env.listFiles(path)    
if not executorListFiles then
        return nil, "listfiles is not available in this executor"
    end

    local ok, result = pcall(executorListFiles, path)
    if not ok or type(result) ~= "table" then
        return nil, "could not list " .. path
    end

    return result, nil
end



function Env.setClipboard(text)    
if not executorSetClipboard then
        return false
    end

    return (pcall(executorSetClipboard, text))
end

function Env.setFpsCap(fps)    
if not executorSetFpsCap then
        return false
    end

    return (pcall(executorSetFpsCap, fps))
end


function Env.getFpsCap()    
if not executorGetFpsCap then
        return nil
    end

    local ok, result = pcall(executorGetFpsCap)
    if ok and type(result) == "number" then
        return result
    end

    return nil
end



function Env.httpGet(url)    
local ok, result = pcall(function()
        return (game ):HttpGet(url)
    end)

    if not ok then
        return nil, tostring(result)
    end

    if type(result) ~= "string" then
        return nil, "empty response"
    end

    return result, nil
end

function Env.getCustomAsset(path)    
if not executorGetCustomAsset then
        return nil
    end

    local ok, result = pcall(executorGetCustomAsset, path)
    if ok and type(result) == "string" and result ~= "" then
        return result
    end

    return nil
end


function Env.capabilities()    
return {
        cloneref = executorCloneRef ~= nil,
        gethui = executorGetHui ~= nil,
        getgenv = executorGetGenv ~= nil,
        fileSystem = Env.fileSystem.available,
        listFiles = Env.fileSystem.canList,
        deleteFiles = Env.fileSystem.canDelete,
        clipboard = executorSetClipboard ~= nil,
        fpsCap = executorSetFpsCap ~= nil,
        fpsCapRead = executorGetFpsCap ~= nil,
        customAssets = executorGetCustomAsset ~= nil,
    }
end

return Env
end function __DARKLUA_BUNDLE_MODULES.c()local v=__DARKLUA_BUNDLE_MODULES.cache.c if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.c=v end return v.c end end do local function __modImpl()






local ProjectInfo = __DARKLUA_BUNDLE_MODULES.a()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local Lifecycle = {
    _maid = Maid.new(),
    _state = "idle" ,
}

local function unloadPrevious()
    local registry = Env.globalTable()
    local previous = registry[ProjectInfo.globalKey]

    if type(previous) == "table" and type(previous.unload) == "function" then
        local ok, err = pcall(previous.unload)
        if not ok then
            warn("[" .. ProjectInfo.name .. "] previous instance failed to unload: " .. tostring(err))
        end
    end
end

function Lifecycle.begin()
    unloadPrevious()

    Env.globalTable()[ProjectInfo.globalKey] = {
        unload = Lifecycle.unload,
        version = ProjectInfo.version,
    }

    Lifecycle._state = "loaded"
end

function Lifecycle.give(task)    
return Lifecycle._maid:GiveTask(task)
end

function Lifecycle.isLoaded()    
return Lifecycle._state == "loaded"
end

function Lifecycle.unload()
    if Lifecycle._state ~= "loaded" then
        return
    end

    Lifecycle._state = "unloading"
    Lifecycle._maid:DoCleaning()

    local registry = Env.globalTable()
    local entry = registry[ProjectInfo.globalKey]
    if type(entry) == "table" and entry.unload == Lifecycle.unload then
        registry[ProjectInfo.globalKey] = nil
    end

    Lifecycle._state = "unloaded"
end

return Lifecycle
end function __DARKLUA_BUNDLE_MODULES.d()local v=__DARKLUA_BUNDLE_MODULES.cache.d if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.d=v end return v.c end end do local function __modImpl()




local ProjectInfo = __DARKLUA_BUNDLE_MODULES.a()

local PREFIX = "[" .. ProjectInfo.name .. "] "

local LoggerService = {}

function LoggerService.info(message)
    print(PREFIX .. message)
end

function LoggerService.warn(message)
    warn(PREFIX .. message)
end

function LoggerService.error(message)
    warn(PREFIX .. "ERROR: " .. message)
end

return LoggerService
end function __DARKLUA_BUNDLE_MODULES.e()local v=__DARKLUA_BUNDLE_MODULES.cache.e if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.e=v end return v.c end end do local function __modImpl()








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
end function __DARKLUA_BUNDLE_MODULES.f()local v=__DARKLUA_BUNDLE_MODULES.cache.f if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.f=v end return v.c end end do local function __modImpl()




local Env = __DARKLUA_BUNDLE_MODULES.c()

local HttpService = Env.service("HttpService")

local AssetsManager = {
    _images = {} ,
    _fonts = {} ,
}

local function baseName(path)    
local fileName = string.match(path, "([^/\\]+)$") or path
    return (string.gsub(fileName, "%.[^%.]+$", ""))
end

local function extension(path)    
return string.lower(string.match(path, "%.([^%.]+)$") or "")
end


local function loadFont(path)    
local fontAsset = Env.getCustomAsset(path)
    if not fontAsset then
        return false
    end

    local familyPath = path .. ".font.json"
    local familyJson = HttpService:JSONEncode({
        name = baseName(path),
        faces = {
            {
                name = "Regular",
                weight = 400,
                style = "normal",
                assetId = fontAsset,
            },
        },
    })

    
    
    local written = Env.writeFile(familyPath, familyJson)
    if not written then
        return false
    end

    local familyAsset = Env.getCustomAsset(familyPath)
    if not familyAsset then
        return false
    end

    local ok, font = pcall(Font.new, familyAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    if not ok then
        return false
    end

    AssetsManager._fonts[baseName(path)] = font
    return true
end

local function loadImage(path)    
local imageAsset = Env.getCustomAsset(path)
    if not imageAsset then
        return false
    end

    AssetsManager._images[baseName(path)] = imageAsset
    return true
end

function AssetsManager.loadFile(path)    
local kind = extension(path)

    if kind == "ttf" or kind == "otf" then
        return loadFont(path)
    elseif kind == "png" or kind == "jpg" or kind == "jpeg" then
        return loadImage(path)
    end

    return false
end

function AssetsManager.getImage(name)    
return AssetsManager._images[name]
end

function AssetsManager.getFont(name)    
return AssetsManager._fonts[name]
end

return AssetsManager
end function __DARKLUA_BUNDLE_MODULES.g()local v=__DARKLUA_BUNDLE_MODULES.cache.g if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.g=v end return v.c end end do local function __modImpl()



local AssetsConfig = __DARKLUA_BUNDLE_MODULES.f()
local AssetsManager = __DARKLUA_BUNDLE_MODULES.g()
local ProjectInfo = __DARKLUA_BUNDLE_MODULES.a()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local AssetsService = {}



local function findFile(subfolder, fileName)    
for _, folder in ProjectInfo.assetFolders do
        local path = folder .. "/" .. subfolder .. "/" .. fileName
        if Env.isFile(path) then
            return path
        end
    end

    return nil
end

function AssetsService.init()    
local summary = { images = 0, fonts = 0, missing = {} }

    if not Env.fileSystem.available then
        return summary
    end

    for _, fileName in AssetsConfig.images do
        local path = findFile("Images", fileName)
        if path and AssetsManager.loadFile(path) then
            summary.images += 1
        else
            table.insert(summary.missing, fileName)
        end
    end

    for _, fileName in AssetsConfig.fonts do
        local path = findFile("Fonts", fileName)
        if path and AssetsManager.loadFile(path) then
            summary.fonts += 1
        else
            table.insert(summary.missing, fileName)
        end
    end

    return summary
end

return AssetsService
end function __DARKLUA_BUNDLE_MODULES.h()local v=__DARKLUA_BUNDLE_MODULES.cache.h if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.h=v end return v.c end end do local function __modImpl()




local Env = __DARKLUA_BUNDLE_MODULES.c()

local EnvironmentService = {}

local OPTIONAL = {
    { key = "fileSystem", label = "configs (writefile/readfile/isfile/makefolder)" },
    { key = "listFiles", label = "config list (listfiles)" },
    { key = "deleteFiles", label = "config delete (delfile)" },
    { key = "clipboard", label = "copy job id (setclipboard)" },
    { key = "fpsCap", label = "FPS cap (setfpscap)" },
    { key = "customAssets", label = "custom menu fonts/icons (getcustomasset)" },
}

function EnvironmentService.missingFeatures()    
local capabilities = Env.capabilities()
    local missing = {}

    for _, entry in OPTIONAL do
        if not capabilities[entry.key] then
            table.insert(missing, entry.label)
        end
    end

    return missing
end

return EnvironmentService
end function __DARKLUA_BUNDLE_MODULES.i()local v=__DARKLUA_BUNDLE_MODULES.cache.i if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.i=v end return v.c end end do local function __modImpl()







local Env = __DARKLUA_BUNDLE_MODULES.c()

local RunService = Env.service("RunService")
local heartbeat = RunService.Heartbeat

local color3New = Color3.new
local udim2New = UDim2.new
local mathClamp = math.clamp
local osClock = os.clock
local mathSin = math.sin
local mathCos = math.cos
local mathSqrt = math.sqrt
local mathPi = math.pi




local Animation = {
    _runningAnimations = {} ,
    _styleCache = {} ,
    _easings = {} ,
}

local runningAnimations = Animation._runningAnimations
local styleCache = Animation._styleCache
local easings = Animation._easings

local function udim2Lerp(start, target, alpha)    
return udim2New(
        start.X.Scale + (target.X.Scale - start.X.Scale) * alpha,
        start.X.Offset + (target.X.Offset - start.X.Offset) * alpha,
        start.Y.Scale + (target.Y.Scale - start.Y.Scale) * alpha,
        start.Y.Offset + (target.Y.Offset - start.Y.Offset) * alpha
    )
end

local function color3Lerp(start, target, alpha)    
return color3New(start.R + (target.R - start.R) * alpha, start.G + (target.G - start.G) * alpha, start.B + (target.B - start.B) * alpha)
end

local function defaultLerp(start, target, alpha)    
return start + (target - start) * alpha
end

local function getLerpFunction(value)
    local valueType = typeof(value)

    if valueType == "UDim2" then
        return udim2Lerp
    elseif valueType == "Color3" then
        return color3Lerp
    elseif valueType == "number" or valueType == "Vector2" or valueType == "Vector3" then
        return defaultLerp
    end

    return nil
end

function Animation.createStyle(name, easing, duration)
    local easingFunction = easings[easing]
    assert(easingFunction, "unknown easing '" .. tostring(easing) .. "'")

    styleCache[name] = {
        easing = easingFunction,
        duration = duration,
    }
end

local function stopProperty(instance, property)
    local running = runningAnimations[instance]
    if not running then
        return
    end

    local connection = running[property]
    if connection then
        connection:Disconnect()
        running[property] = nil
    end

    if next(running) == nil then
        runningAnimations[instance] = nil
    end
end

function Animation.cancel(instance)
    local running = runningAnimations[instance]
    if not running then
        return
    end

    for _, connection in running do
        connection:Disconnect()
    end

    runningAnimations[instance] = nil
end

function Animation.cancelAll()
    for instance in runningAnimations do
        Animation.cancel(instance)
    end
end

function Animation.runStyle(name, instance, properties, onComplete)
    local styleData = styleCache[name]

    for property in properties do
        stopProperty(instance, property)
    end

    if not styleData or styleData.duration <= 0 then
        for property, value in properties do
            instance[property] = value
        end

        if onComplete then
            onComplete()
        end

        return
    end

    local running = runningAnimations[instance]
    if not running then
        running = {}
        runningAnimations[instance] = running
    end

    local startTick = osClock()
    local easingFunction = styleData.easing
    local duration = styleData.duration
    local remaining = 0

    local function finishOne()
        remaining -= 1

        if remaining == 0 and onComplete then
            onComplete()
        end
    end

    for property, value in properties do
        local lerpFunction = getLerpFunction(value)

        if not lerpFunction then
            
            instance[property] = value
            continue
        end

        remaining += 1

        local startValue = instance[property]
        local connection
        connection = heartbeat:Connect(function()
            local alpha = mathClamp((osClock() - startTick) / duration, 0, 1)
            instance[property] = lerpFunction(startValue, value, easingFunction(alpha))

            if alpha >= 1 then
                stopProperty(instance, property)
                finishOne()
            end
        end)

        running[property] = connection
    end

    if remaining == 0 then
        if next(running) == nil then
            runningAnimations[instance] = nil
        end

        if onComplete then
            onComplete()
        end
    end
end



easings.linear = function(t)
    return t
end

easings.quadIn = function(t)
    return t * t
end

easings.quadOut = function(t)
    return t * (2 - t)
end

easings.quadInOut = function(t)
    if t < 0.5 then
        return 2 * t * t
    end

    return -1 + (4 - 2 * t) * t
end

easings.cubicIn = function(t)
    return t * t * t
end

easings.cubicOut = function(t)
    local f = t - 1
    return f * f * f + 1
end

easings.quartIn = function(t)
    return t * t * t * t
end

easings.quartOut = function(t)
    local f = t - 1
    return 1 - f * f * f * f
end

easings.sineIn = function(t)
    return 1 - mathCos(t * mathPi / 2)
end

easings.sineOut = function(t)
    return mathSin(t * mathPi / 2)
end

easings.expoOut = function(t)
    if t == 1 then
        return 1
    end

    return 1 - 2 ^ (-10 * t)
end

easings.circularOut = function(t)
    return mathSqrt((2 - t) * t)
end

easings.backOut = function(t)
    local s = 1.70158
    local f = 1 - t
    return 1 - (f * f * ((s + 1) * f - s))
end

return Animation
end function __DARKLUA_BUNDLE_MODULES.j()local v=__DARKLUA_BUNDLE_MODULES.cache.j if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.j=v end return v.c end end do local function __modImpl()



local Animation = __DARKLUA_BUNDLE_MODULES.j()

local MenuAnimations = {}

function MenuAnimations.init()
    local createStyle = Animation.createStyle

    createStyle("buttonHover", "quadOut", 0.11)
    createStyle("buttonLeave", "quadOut", 0.07)
    createStyle("buttonActivate", "quartOut", 0.16)
    createStyle("buttonDeactivate", "quadOut", 0.12)
    createStyle("tabSlide", "cubicOut", 0.09)
    createStyle("tabDrop", "backOut", 0.38)
    createStyle("sectionLine", "quartOut", 0.1)
    createStyle("elementSlide", "backOut", 0.28)
    createStyle("sliderSlide", "expoOut", 0.3)
    createStyle("secondaryDrop", "expoOut", 0.2)
    createStyle("notificationIn", "quadOut", 0.22)
    createStyle("notificationOut", "quadOut", 0.18)
    createStyle("commandBarIn", "cubicOut", 0.16)
end

return MenuAnimations
end function __DARKLUA_BUNDLE_MODULES.k()local v=__DARKLUA_BUNDLE_MODULES.cache.k if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.k=v end return v.c end end do local function __modImpl()








local rgb = Color3.fromRGB



local ThemeProperties= {
    
    WindowBorder = { "Color", rgb(30, 30, 35) },
    WindowShadow = { "ImageColor3", rgb(0, 0, 0) },
    WindowBackground = { "BackgroundColor3", rgb(19, 19, 23) },
    WindowTopDivider = { "BackgroundColor3", rgb(30, 30, 36) },
    WindowSubTitle = { "TextColor3", rgb(154, 154, 165) },
    WindowTitle = { "TextColor3", rgb(220, 220, 245) },
    WindowHeaderDivider = { "BackgroundColor3", rgb(70, 70, 78) },
    WindowHeaderBorder = { "BackgroundColor3", rgb(70, 70, 85) },
    WindowHeaderBackground = { "BackgroundColor3", rgb(50, 50, 62) },
    WindowRightHeaderBorder = { "Color", rgb(35, 35, 42) },
    WindowRightHeaderBackground = { "BackgroundColor3", rgb(23, 23, 29) },

    
    TabButtonBackground = { "BackgroundColor3", rgb(50, 50, 62) },
    TabButtonBorder = { "Color", rgb(70, 70, 85) },
    TabButtonImageSelected = { "ImageColor3", rgb(130, 130, 144) },
    TabButtonImageUnselected = { "ImageColor3", rgb(49, 49, 57) },
    TabButtonTextSelected = { "TextColor3", rgb(220, 220, 245) },
    TabButtonTextUnselected = { "TextColor3", rgb(61, 61, 71) },
    TabButtonTextHover = { "TextColor3", rgb(200, 200, 220) },
    TabButtonImageHover = { "ImageColor3", rgb(100, 100, 112) },
    TabButtonSlideBackground = { "BackgroundColor3", rgb(50, 50, 62) },
    TabButtonSlideBorder = { "Color", rgb(70, 70, 85) },

    
    SectionBorder = { "BackgroundColor3", rgb(35, 35, 42) },
    SectionBackground = { "BackgroundColor3", rgb(21, 21, 24) },
    SectionHeaderBackground = { "BackgroundColor3", rgb(26, 26, 31) },
    SectionHeaderTextSelected = { "TextColor3", rgb(194, 194, 207) },
    SectionHeaderTextUnselected = { "TextColor3", rgb(110, 110, 117) },
    SectionHeaderTextHover = { "TextColor3", rgb(150, 150, 160) },
    SectionHeaderLine = { "BackgroundColor3", rgb(168, 168, 180) },
    SectionHeaderImage = { "ImageColor3", rgb(168, 168, 180) },

    
    ElementTextUnselected = { "TextColor3", rgb(80, 80, 85) },
    ElementTextHover = { "TextColor3", rgb(150, 150, 160) },
    ElementTextSelectedHover = { "TextColor3", rgb(166, 166, 188) },
    ElementTextSelected = { "TextColor3", rgb(216, 216, 235) },
    ElementBackgroundSelected = { "BackgroundColor3", rgb(95, 95, 113) },
    ElementBackgroundUnselected = { "BackgroundColor3", rgb(29, 29, 34) },
    ElementBorderUnselected = { "Color", rgb(37, 37, 43) },
    ElementBorderSelected = { "Color", rgb(113, 113, 134) },
    ElementBorderHover = { "Color", rgb(42, 42, 49) },

    
    ToggleCircleSelected = { "BackgroundColor3", rgb(184, 184, 212) },
    ToggleCircleUnselected = { "BackgroundColor3", rgb(59, 59, 68) },
    ToggleCircleBorderSelected = { "Color", rgb(114, 114, 132) },
    ToggleCircleBorderUnselected = { "Color", rgb(43, 43, 50) },

    
    SliderBarFill = { "BackgroundColor3", rgb(95, 95, 113) },
    SliderBarFillBorder = { "Color", rgb(113, 113, 134) },
    SliderCircleHover = { "BackgroundColor3", rgb(121, 121, 144) },
    SliderCircleSelected = { "BackgroundColor3", rgb(184, 184, 212) },
    SliderCircleUnselected = { "BackgroundColor3", rgb(59, 59, 68) },
    SliderCircleBorderSelected = { "Color", rgb(114, 114, 132) },
    SliderCircleBorderUnselected = { "Color", rgb(43, 43, 50) },
    SliderValueBoxBackgroundSelected = { "BackgroundColor3", rgb(95, 95, 113) },
    SliderValueBoxBackgroundUnselected = { "BackgroundColor3", rgb(29, 29, 34) },
    SliderValueBoxBorderSelected = { "Color", rgb(115, 115, 136) },
    SliderValueBoxBorderUnselected = { "Color", rgb(37, 37, 43) },
    SliderValueTextUnselected = { "TextColor3", rgb(69, 69, 81) },
    SliderValueTextSelected = { "TextColor3", rgb(198, 198, 221) },

    
    DropdownBoxTextUnselected = { "TextColor3", rgb(69, 69, 81) },
    DropdownBoxTextSelected = { "TextColor3", rgb(198, 198, 221) },
    DropdownDividerUnselected = { "BackgroundColor3", rgb(37, 37, 43) },
    DropdownDividerSelected = { "BackgroundColor3", rgb(116, 116, 134) },
    DropdownImageUnselected = { "ImageColor3", rgb(59, 59, 68) },
    DropdownImageSelected = { "ImageColor3", rgb(184, 184, 212) },
    DropdownOptionTextSelected = { "TextColor3", rgb(195, 195, 213) },
    DropdownOptionTextUnselected = { "TextColor3", rgb(83, 83, 89) },
    DropdownOptionTextHover = { "TextColor3", rgb(150, 150, 160) },
    DropdownOptionImage = { "ImageColor3", rgb(216, 216, 235) },
    DropdownOptionDivider = { "BackgroundColor3", rgb(54, 54, 63) },
    DropdownOptionBackground = { "BackgroundColor3", rgb(33, 33, 39) },
    DropdownOptionBorder = { "Color", rgb(46, 46, 54) },
    DropdownOptionScrollBar = { "ScrollBarImageColor3", rgb(129, 129, 150) },
    DropdownOptionIndicator = { "BackgroundColor3", rgb(216, 216, 235) },
    DropdownOptionHoverBackground = { "BackgroundColor3", rgb(40, 40, 48) },

    
    ButtonBackground = { "BackgroundColor3", rgb(29, 29, 34) },
    ButtonBorder = { "Color", rgb(37, 37, 43) },
    ButtonBorderHover = { "Color", rgb(113, 113, 134) },
    ButtonText = { "TextColor3", rgb(198, 198, 221) },

    
    InputBackground = { "BackgroundColor3", rgb(29, 29, 34) },
    InputBorder = { "Color", rgb(37, 37, 43) },
    InputBorderFocused = { "Color", rgb(113, 113, 134) },
    InputText = { "TextColor3", rgb(198, 198, 221) },
    InputPlaceholder = { "PlaceholderColor3", rgb(69, 69, 81) },

    
    LabelText = { "TextColor3", rgb(110, 110, 117) },

    
    NotificationBackground = { "BackgroundColor3", rgb(21, 21, 24) },
    NotificationBorder = { "Color", rgb(35, 35, 42) },
    NotificationText = { "TextColor3", rgb(216, 216, 235) },
    NotificationAccentInfo = { "BackgroundColor3", rgb(113, 113, 134) },
    NotificationAccentSuccess = { "BackgroundColor3", rgb(95, 180, 120) },
    NotificationAccentWarn = { "BackgroundColor3", rgb(214, 170, 80) },
    NotificationAccentError = { "BackgroundColor3", rgb(210, 85, 85) },

    
    CommandBarBackground = { "BackgroundColor3", rgb(19, 19, 23) },
    CommandBarBorder = { "Color", rgb(70, 70, 85) },
    CommandBarText = { "TextColor3", rgb(220, 220, 245) },
    CommandBarPrompt = { "TextColor3", rgb(130, 130, 144) },
    CommandBarHint = { "TextColor3", rgb(110, 110, 117) },
    CommandBarPlaceholder = { "PlaceholderColor3", rgb(61, 61, 71) },
}

return ThemeProperties
end function __DARKLUA_BUNDLE_MODULES.l()local v=__DARKLUA_BUNDLE_MODULES.cache.l if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.l=v end return v.c end end do local function __modImpl()







local taskSpawn = task.spawn
local tableClone = table.clone
local tableFind = table.find

local Connection = {}
Connection.__index = Connection










function Connection.new(signal, callback)    
return setmetatable({
        Connected = true,
        _signal = signal,
        _callback = callback,
    }, Connection)
end

function Connection.Disconnect(self)
    if not self.Connected then
        return
    end

    self.Connected = false

    local connections = self._signal._connections
    local index = tableFind(connections, self)

    if index then
        local last = #connections
        connections[index] = connections[last]
        connections[last] = nil
    end
end

Connection.Destroy = Connection.Disconnect

local Signal = {}
Signal.__index = Signal








function Signal.new()    
return setmetatable({
        _connections = {},
    }, Signal)
end

function Signal.Connect(self, callback)    
local connection = Connection.new(self, callback)
    local connections = self._connections
    connections[#connections + 1] = connection

    return connection
end

function Signal.Once(self, callback)    
local connection
    connection = self:Connect(function(...)
        connection:Disconnect()
        callback(...)
    end)

    return connection
end

function Signal.Fire(self, ...)
    for _, connection in tableClone(self._connections) do
        if connection.Connected then
            taskSpawn(connection._callback, ...)
        end
    end
end

function Signal.DisconnectAll(self)
    for _, connection in tableClone(self._connections) do
        connection:Disconnect()
    end
end

Signal.Destroy = Signal.DisconnectAll

return Signal
end function __DARKLUA_BUNDLE_MODULES.m()local v=__DARKLUA_BUNDLE_MODULES.cache.m if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.m=v end return v.c end end do local function __modImpl()












local MenuAnimations = __DARKLUA_BUNDLE_MODULES.k()
local ThemeProperties = __DARKLUA_BUNDLE_MODULES.l()
local Signal = __DARKLUA_BUNDLE_MODULES.m()

local ThemeService = {
    onThemePropertyChanged = Signal.new(),
    _linkedInstances = {} ,
}

local linkedInstances = ThemeService._linkedInstances

for property in ThemeProperties do
    linkedInstances[property] = {}
end

local function getDefinition(themeProperty)
    local definition = ThemeProperties[themeProperty]
    if not definition then
        error("unknown theme property '" .. tostring(themeProperty) .. "'", 3)
    end

    return definition
end

function ThemeService.init()
    MenuAnimations.init()
    return ThemeService
end

function ThemeService.getThemeColor(themeProperty)    
return getDefinition(themeProperty)[2]
end

function ThemeService.getThemeProperty(themeProperty)    
return getDefinition(themeProperty)[1]
end

function ThemeService.getThemePropertyData(themeProperty)
    return getDefinition(themeProperty)
end

function ThemeService.linkInstance(instance, themeProperty, noColorUpdate)
    local definition = getDefinition(themeProperty)

    if not noColorUpdate then
        instance[definition[1] ] = definition[2]
    end

    local list = linkedInstances[themeProperty]
    if not table.find(list, instance) then
        list[#list + 1] = instance
    end
end

function ThemeService.unlinkInstance(instance, themeProperty)
    local list = linkedInstances[themeProperty]
    if not list then
        return
    end

    local index = table.find(list, instance)
    if index then
        local last = #list
        list[index] = list[last]
        list[last] = nil
    end
end

function ThemeService.updateLink(instance, oldThemeProperty, newThemeProperty, noColorUpdate)
    ThemeService.unlinkInstance(instance, oldThemeProperty)
    ThemeService.linkInstance(instance, newThemeProperty, noColorUpdate)
end

function ThemeService.setThemeProperty(themeProperty, value)
    local definition = getDefinition(themeProperty)
    local propertyName = definition[1]
    definition[2] = value

    local list = linkedInstances[themeProperty]
    for index = #list, 1, -1 do
        local instance = list[index]

        if instance.Parent == nil then
            
            list[index] = list[#list]
            list[#list] = nil
            continue
        end

        instance[propertyName] = value
    end

    ThemeService.onThemePropertyChanged:Fire(themeProperty, value)
end

function ThemeService.unload()
    for property in linkedInstances do
        table.clear(linkedInstances[property])
    end

    ThemeService.onThemePropertyChanged:DisconnectAll()
end

return ThemeService
end function __DARKLUA_BUNDLE_MODULES.n()local v=__DARKLUA_BUNDLE_MODULES.cache.n if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.n=v end return v.c end end do local function __modImpl()






local ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
local random = Random.new()

local String = {}

function String.randomString(length)    
local characters = table.create(length)

    for index = 1, length do
        local position = random:NextInteger(1, #ALPHABET)
        characters[index] = string.sub(ALPHABET, position, position)
    end

    return table.concat(characters)
end

function String.trim(text)    
return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

return String
end function __DARKLUA_BUNDLE_MODULES.o()local v=__DARKLUA_BUNDLE_MODULES.cache.o if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.o=v end return v.c end end do local function __modImpl()




local String = __DARKLUA_BUNDLE_MODULES.o()

local Instances = {}

function Instances.createInstance(className, properties, parent)    
local newInstance = Instance.new(className)

    for property, value in properties do
        if property == "RandomizedName" then
            newInstance.Name = String.randomString(11)
            continue
        end

        newInstance[property] = value
    end

    
    newInstance.Parent = parent

    return newInstance
end

return Instances
end function __DARKLUA_BUNDLE_MODULES.p()local v=__DARKLUA_BUNDLE_MODULES.cache.p if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.p=v end return v.c end end do local function __modImpl()










local AssetsManager = __DARKLUA_BUNDLE_MODULES.g()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local Instances = __DARKLUA_BUNDLE_MODULES.p()

local FALLBACK_FONTS = {
    ["Menu-Semibold"] = Font.fromEnum(Enum.Font.GothamMedium),
    ["Menu-Bold"] = Font.fromEnum(Enum.Font.GothamBold),
}

local DEFAULT_FONT = Font.fromEnum(Enum.Font.Gotham)

local ThemedInstances = {}

function ThemedInstances.resolveFont(name)    
return AssetsManager.getFont(name) or FALLBACK_FONTS[name] or DEFAULT_FONT
end

function ThemedInstances.createInstance(
    className,
    properties,
    parent,
    themeProperty
)    
local image = properties.Image
    if type(image) == "string" and image ~= "" and not string.find(image, "://", 1, true) then
        properties.Image = AssetsManager.getImage(image) or ""
    end

    local fontFace = properties.FontFace
    if type(fontFace) == "string" then
        properties.FontFace = ThemedInstances.resolveFont(fontFace)
    end

    local newInstance = Instances.createInstance(className, properties, parent)

    
    if parent and newInstance:IsA("GuiObject") and parent:IsA("GuiObject") then
        local zIndex = properties.ZIndex
        newInstance.ZIndex = zIndex and parent.ZIndex + zIndex or parent.ZIndex
    end

    if type(themeProperty) == "string" then
        ThemeService.linkInstance(newInstance, themeProperty)
    elseif type(themeProperty) == "table" then
        for _, property in themeProperty do
            ThemeService.linkInstance(newInstance, property)
        end
    end

    return newInstance
end

return ThemedInstances
end function __DARKLUA_BUNDLE_MODULES.q()local v=__DARKLUA_BUNDLE_MODULES.cache.q if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.q=v end return v.c end end do local function __modImpl()












local String = __DARKLUA_BUNDLE_MODULES.o()
local Signal = __DARKLUA_BUNDLE_MODULES.m()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local ContextActionService = Env.service("ContextActionService")
local UserInputService = Env.service("UserInputService")

local BOUND_INPUT_TYPES = {
    Enum.UserInputType.MouseButton1,
    Enum.UserInputType.MouseButton2,
    Enum.UserInputType.MouseButton3,
    Enum.UserInputType.MouseWheel,
    Enum.UserInputType.MouseMovement,
    Enum.UserInputType.Touch,
}

local function boundInputs()    
local inputs = table.clone(BOUND_INPUT_TYPES)

    for _, keyCode in Enum.KeyCode:GetEnumItems() do
        if keyCode ~= Enum.KeyCode.Unknown then
            table.insert(inputs, keyCode)
        end
    end

    return inputs
end

local InputManager = {
    onInputBegan = Signal.new(),
    onInputEnded = Signal.new(),
    onInputChanged = Signal.new(),
    _actionName = nil ,
    _maid = Maid.new(),
}

local function forward(signal, inputObject)
    signal:Fire(inputObject)
end


function InputManager.listen()
    InputManager._maid:DoCleaning()

    if InputManager._actionName then
        return
    end

    local actionName = "JujuLocalMenu_" .. String.randomString(8)
    InputManager._actionName = actionName

    ContextActionService:BindAction(actionName, function(_, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            forward(InputManager.onInputBegan, inputObject)
        elseif inputState == Enum.UserInputState.End then
            forward(InputManager.onInputEnded, inputObject)
        else
            forward(InputManager.onInputChanged, inputObject)
        end

        return Enum.ContextActionResult.Sink
    end, false, table.unpack(boundInputs()))
end


function InputManager.stopListening()
    if InputManager._actionName then
        ContextActionService:UnbindAction(InputManager._actionName)
        InputManager._actionName = nil
    end

    local maid = InputManager._maid
    maid:DoCleaning()

    maid:GiveTask(UserInputService.InputBegan:Connect(function(inputObject, gameProcessed)
        if not gameProcessed then
            forward(InputManager.onInputBegan, inputObject)
        end
    end))

    maid:GiveTask(UserInputService.InputChanged:Connect(function(inputObject, gameProcessed)
        if not gameProcessed then
            forward(InputManager.onInputChanged, inputObject)
        end
    end))

    maid:GiveTask(UserInputService.InputEnded:Connect(function(inputObject, gameProcessed)
        if not gameProcessed then
            forward(InputManager.onInputEnded, inputObject)
        end
    end))
end

function InputManager.unload()
    if InputManager._actionName then
        ContextActionService:UnbindAction(InputManager._actionName)
        InputManager._actionName = nil
    end

    InputManager._maid:DoCleaning()
    InputManager.onInputBegan:DisconnectAll()
    InputManager.onInputEnded:DisconnectAll()
    InputManager.onInputChanged:DisconnectAll()
end

return InputManager
end function __DARKLUA_BUNDLE_MODULES.r()local v=__DARKLUA_BUNDLE_MODULES.cache.r if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.r=v end return v.c end end do local function __modImpl()





local Env = __DARKLUA_BUNDLE_MODULES.c()

local Workspace = Env.service("Workspace")

local Camera = {
    _viewportSize = Vector2.new(1920, 1080),
    _viewportConnection = nil ,
    _cameraConnection = nil ,
}

local function track(camera)
    if Camera._viewportConnection then
        Camera._viewportConnection:Disconnect()
        Camera._viewportConnection = nil
    end

    if not camera then
        return
    end

    Camera._viewportSize = camera.ViewportSize
    Camera._viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        Camera._viewportSize = camera.ViewportSize
    end)
end

function Camera.init()
    track(Workspace.CurrentCamera)

    Camera._cameraConnection = Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        track(Workspace.CurrentCamera)
    end)
end

function Camera.unload()
    track(nil)

    if Camera._cameraConnection then
        Camera._cameraConnection:Disconnect()
        Camera._cameraConnection = nil
    end
end

return Camera
end function __DARKLUA_BUNDLE_MODULES.s()local v=__DARKLUA_BUNDLE_MODULES.cache.s if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.s=v end return v.c end end do local function __modImpl()




local InputManager = __DARKLUA_BUNDLE_MODULES.r()
local Camera = __DARKLUA_BUNDLE_MODULES.s()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local UserInputService = Env.service("UserInputService")

local mouseMovement = Enum.UserInputType.MouseMovement
local mouseButton1 = Enum.UserInputType.MouseButton1
local touch = Enum.UserInputType.Touch



local Draggable = {}
Draggable.__index = Draggable












function Draggable.new(holderFrame)    
return setmetatable({
        _holderFrame = holderFrame,
        _isDragging = false,
        _isEnabled = false,
        _maid = Maid.new(),
        _dragMaid = Maid.new(),
    }, Draggable)
end

function Draggable.enable(self)
    if self._isEnabled then
        return
    end

    self._isEnabled = true

    local frame = self._holderFrame

    self._maid:GiveTask(frame.InputBegan:Connect(function(input)
        local inputType = input.UserInputType
        if (inputType ~= mouseButton1 and inputType ~= touch) or self._isDragging then
            return
        end

        self._isDragging = true

        local startMouse = UserInputService:GetMouseLocation()
        local startPosition = frame.AbsolutePosition

        self._dragMaid:GiveTask(InputManager.onInputChanged:Connect(function(changed)
            if changed.UserInputType ~= mouseMovement and changed.UserInputType ~= touch then
                return
            end

            local viewport = Camera._viewportSize
            local size = frame.AbsoluteSize
            local mouse = UserInputService:GetMouseLocation()
            local x = math.clamp(startPosition.X + (mouse.X - startMouse.X), 0, math.max(viewport.X - size.X, 0))
            local y = math.clamp(startPosition.Y + (mouse.Y - startMouse.Y), 0, math.max(viewport.Y - size.Y, 0))

            local anchor = frame.AnchorPoint
            frame.Position = UDim2.fromOffset(x + size.X * anchor.X, y + size.Y * anchor.Y)
        end))

        self._dragMaid:GiveTask(InputManager.onInputEnded:Connect(function(ended)
            if ended.UserInputType == mouseButton1 or ended.UserInputType == touch then
                self._isDragging = false
                self._dragMaid:DoCleaning()
            end
        end))
    end))
end

function Draggable.disable(self)
    if not self._isEnabled then
        return
    end

    self._isEnabled = false
    self._isDragging = false
    self._dragMaid:DoCleaning()
    self._maid:DoCleaning()
end

Draggable.Destroy = Draggable.disable

return Draggable
end function __DARKLUA_BUNDLE_MODULES.t()local v=__DARKLUA_BUNDLE_MODULES.cache.t if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.t=v end return v.c end end do local function __modImpl()







local Draggable = __DARKLUA_BUNDLE_MODULES.t()
local Signal = __DARKLUA_BUNDLE_MODULES.m()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local HudObject = {}
HudObject.__index = HudObject















function HudObject.new(properties)    
local self = setmetatable({
        onShow = Signal.new(),
        onHide = Signal.new(),
        _isVisible = false,
        _isDraggable = properties.isDraggable or false,
        _references = {},
        _draggable = nil,
        _holderFrame = properties.holderFrame,
        _maid = Maid.new(),
    }, HudObject)

    if self._isDraggable then
        self._draggable = Draggable.new(self._holderFrame)
        self._maid:GiveTask(self._draggable)
    end

    
    self._maid:GiveTask(self._holderFrame)
    self._maid:GiveTask(self.onShow)
    self._maid:GiveTask(self.onHide)

    return self
end

function HudObject.show(self)
    if self._isVisible then
        return
    end

    if self._draggable then
        self._draggable:enable()
    end

    self._isVisible = true
    self._holderFrame.Visible = true
    self.onShow:Fire()
end

function HudObject.hide(self)
    if not self._isVisible then
        return
    end

    if self._draggable then
        self._draggable:disable()
    end

    self._isVisible = false
    self._holderFrame.Visible = false
    self.onHide:Fire()
end

function HudObject.Destroy(self)
    self._maid:DoCleaning()
end

return HudObject
end function __DARKLUA_BUNDLE_MODULES.u()local v=__DARKLUA_BUNDLE_MODULES.cache.u if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.u=v end return v.c end end do local function __modImpl()




local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local HudObject = __DARKLUA_BUNDLE_MODULES.u()

local createInstance = ThemedInstances.createInstance

local Window = {}
Window.__index = Window
setmetatable(Window, { __index = HudObject })

function Window.new(properties)
    local references = {}

    local windowTitle = properties.windowTitle or "New Window"
    local subTitle = properties.subTitle

    references.holderFrame = createInstance("Frame", {
        Size = properties.size or UDim2.new(0, 550, 0, 400),
        Position = properties.position or UDim2.new(0.5, -275, 0.5, -200),
        ZIndex = properties.zIndex or 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Visible = false,
    }, nil, "WindowBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 8) }, references.holderFrame)

    createInstance("ImageLabel", {
        ScaleType = Enum.ScaleType.Slice,
        ImageTransparency = 0.23,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Image = "Glow",
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0.5, 0),
        ZIndex = -1,
        Size = UDim2.new(1, 8, 1, 8),
        SliceCenter = Rect.new(Vector2.new(10, 10), Vector2.new(118, 118)),
    }, references.holderFrame, "WindowShadow")

    createInstance("UIStroke", {}, references.holderFrame, "WindowBorder")

    references.topDivider = createInstance("Frame", {
        Size = UDim2.new(1, -20, 0, 1),
        Position = UDim2.new(0, 10, 0, 50),
        ZIndex = 11,
        BorderSizePixel = 0,
    }, references.holderFrame, "WindowTopDivider")

    references.topLeft = createInstance("Frame", {
        Size = UDim2.new(0, 60, 0, 30),
        Position = UDim2.new(0, 10, 0, 10),
        BorderSizePixel = 0,
        ZIndex = 1,
        AutomaticSize = Enum.AutomaticSize.X,
    }, references.holderFrame, "WindowHeaderBorder")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.topLeft)

    references.insideTopLeft = createInstance("Frame", {
        Size = UDim2.new(1, -2, 1, -2),
        Position = UDim2.new(0, 1, 0, 1),
        ZIndex = 2,
        BorderSizePixel = 0,
    }, references.topLeft, "WindowHeaderBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, references.insideTopLeft)

    createInstance("UIPadding", {
        PaddingRight = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6),
    }, references.insideTopLeft)

    createInstance("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Center,
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.insideTopLeft)

    createInstance("TextLabel", {
        LayoutOrder = 1,
        FontFace = "Menu-Semibold",
        Text = windowTitle,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3,
        TextSize = 14,
    }, references.insideTopLeft, "WindowTitle")

    if subTitle then
        references.windowSubTitleDivider = createInstance("Frame", {
            LayoutOrder = 2,
            Size = UDim2.new(0, 1, 0, 14),
            ZIndex = 4,
            BorderSizePixel = 0,
        }, references.insideTopLeft, "WindowHeaderDivider")

        references.windowSubTitleText = createInstance("TextLabel", {
            LayoutOrder = 3,
            FontFace = "Menu-Semibold",
            Text = subTitle,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            ZIndex = 3,
            TextSize = 14,
        }, references.insideTopLeft, "WindowSubTitle")
    end

    properties.holderFrame = references.holderFrame

    local self = HudObject.new(properties)
    setmetatable(self, Window)
    self._references = references

    return self
end

function Window:setSubtitleText(text)
    local label = self._references.windowSubTitleText
    if label then
        label.Text = text
    end
end

return Window
end function __DARKLUA_BUNDLE_MODULES.v()local v=__DARKLUA_BUNDLE_MODULES.cache.v if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.v=v end return v.c end end do local function __modImpl()



local Signal = __DARKLUA_BUNDLE_MODULES.m()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local Hoverable = {}
Hoverable.__index = Hoverable













function Hoverable.new(holderFrame)    
local self = setmetatable({
        onHover = Signal.new(),
        onLeave = Signal.new(),
        _holderFrame = holderFrame,
        _isEnabled = false,
        _isHovering = false,
        _maid = Maid.new(),
    }, Hoverable)

    self:enable()

    return self
end

function Hoverable.enable(self)
    if self._isEnabled then
        return
    end

    self._isEnabled = true

    self._maid:GiveTask(self._holderFrame.MouseEnter:Connect(function()
        self._isHovering = true
        self.onHover:Fire()
    end))

    self._maid:GiveTask(self._holderFrame.MouseLeave:Connect(function()
        self._isHovering = false
        self.onLeave:Fire()
    end))
end

function Hoverable.disable(self)
    if not self._isEnabled then
        return
    end

    if self._isHovering then
        self._isHovering = false
        self.onLeave:Fire()
    end

    self._isEnabled = false
    self._maid:DoCleaning()
end

function Hoverable.Destroy(self)
    self:disable()
    self.onHover:DisconnectAll()
    self.onLeave:DisconnectAll()
end

return Hoverable
end function __DARKLUA_BUNDLE_MODULES.w()local v=__DARKLUA_BUNDLE_MODULES.cache.w if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.w=v end return v.c end end do local function __modImpl()



local Signal = __DARKLUA_BUNDLE_MODULES.m()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local Clickable = {}
Clickable.__index = Clickable












function Clickable.new(holderFrames)    
local frames = {}

    if typeof(holderFrames) == "Instance" then
        frames[1] = holderFrames
    else
        for _, frame in holderFrames do
            frames[#frames + 1] = frame
        end
    end

    local self = setmetatable({
        onDown = Signal.new(),
        onRelease = Signal.new(),
        _holderFrames = frames,
        _isEnabled = false,
        _maid = Maid.new(),
    }, Clickable)

    self:enable()

    return self
end

function Clickable.enable(self)
    if self._isEnabled then
        return
    end

    self._isEnabled = true

    for _, holderFrame in self._holderFrames do
        self._maid:GiveTask(holderFrame.MouseButton1Down:Connect(function()
            self.onDown:Fire()
        end))

        self._maid:GiveTask(holderFrame.MouseButton1Up:Connect(function()
            self.onRelease:Fire()
        end))
    end
end

function Clickable.disable(self)
    if not self._isEnabled then
        return
    end

    self._isEnabled = false
    self._maid:DoCleaning()
end

function Clickable.Destroy(self)
    self:disable()
    self.onDown:DisconnectAll()
    self.onRelease:DisconnectAll()
end

return Clickable
end function __DARKLUA_BUNDLE_MODULES.x()local v=__DARKLUA_BUNDLE_MODULES.cache.x if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.x=v end return v.c end end do local function __modImpl()




local Hoverable = __DARKLUA_BUNDLE_MODULES.w()
local Clickable = __DARKLUA_BUNDLE_MODULES.x()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local HudObjectComponent = {}
HudObjectComponent.__index = HudObjectComponent















function HudObjectComponent.new(properties)    
local holderFrame = properties.holderFrame

    local self = setmetatable({
        holderFrame = holderFrame,
        _references = {},
        _hoverable = nil,
        _clickable = nil,
        _maid = Maid.new(),
    }, HudObjectComponent)

    if properties.isHoverable then
        self._hoverable = self._maid:GiveTask(Hoverable.new(holderFrame))
    end

    if properties.isClickable then
        self._clickable = self._maid:GiveTask(Clickable.new(holderFrame))
    end

    return self
end


function HudObjectComponent.Destroy(self)
    self._maid:DoCleaning()

    if self.holderFrame then
        self.holderFrame:Destroy()
    end
end

return HudObjectComponent
end function __DARKLUA_BUNDLE_MODULES.y()local v=__DARKLUA_BUNDLE_MODULES.cache.y if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.y=v end return v.c end end do local function __modImpl()





local Env = __DARKLUA_BUNDLE_MODULES.c()

local TextService = Env.service("TextService")

local Gui = {}

function Gui.getTextSize(text, font, textSize, width)    
local ok, bounds = pcall(function()
        local params = Instance.new("GetTextBoundsParams")
        params.Text = text
        params.Font = font
        params.Size = textSize
        params.Width = width or 1000

        return TextService:GetTextBoundsAsync(params)
    end)

    if ok and typeof(bounds) == "Vector2" then
        return bounds
    end

    return Vector2.new(#text * textSize * 0.55, textSize)
end

return Gui
end function __DARKLUA_BUNDLE_MODULES.z()local v=__DARKLUA_BUNDLE_MODULES.cache.z if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.z=v end return v.c end end do local function __modImpl()




local HudObjectComponent = __DARKLUA_BUNDLE_MODULES.y()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local AssetsManager = __DARKLUA_BUNDLE_MODULES.g()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Gui = __DARKLUA_BUNDLE_MODULES.z()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local updateLink = ThemeService.updateLink
local runStyle = Animation.runStyle

local TabButton = {}
TabButton.__index = TabButton
setmetatable(TabButton, { __index = HudObjectComponent })

function TabButton.new(properties)
    local title = properties.title
    local hasIcon = properties.image ~= nil and AssetsManager.getImage(properties.image) ~= nil
    local textOffset = hasIcon and 22 or 8

    local references = {}

    references.holderFrame = createInstance("TextButton", {
        Selectable = false,
        ZIndex = 16,
        Size = UDim2.new(0, 0, 0, 25),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Text = "",
        BorderSizePixel = 0,
    })

    references.buttonText = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = title,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(0, textOffset, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 15,
        TextSize = 14,
    }, references.holderFrame, "TabButtonTextUnselected")

    references.buttonImage = createInstance("ImageLabel", {
        Size = UDim2.new(0, 14, 0, 14),
        AnchorPoint = Vector2.new(0, 0.5),
        Image = properties.image or "",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 4, 0.5, 0),
        ZIndex = 15,
        BorderSizePixel = 0,
        Visible = hasIcon,
    }, references.holderFrame, "TabButtonImageUnselected")

    properties.holderFrame = references.holderFrame
    properties.isHoverable = true
    properties.isClickable = true

    local self = HudObjectComponent.new(properties)
    setmetatable(self, TabButton)

    self._references = references
    self._isSelected = false

    local textSize = Gui.getTextSize(title, references.buttonText.FontFace, 14)
    references.holderFrame.Size = UDim2.new(0, textSize.X + textOffset + 6, 0, 25)

    self._maid:GiveTask(self._hoverable.onHover:Connect(function()
        if self._isSelected then
            return
        end

        runStyle("buttonHover", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextHover") })
        runStyle("buttonHover", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageHover") })
    end))

    self._maid:GiveTask(self._hoverable.onLeave:Connect(function()
        if self._isSelected then
            return
        end

        runStyle("buttonLeave", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextUnselected") })
        runStyle("buttonLeave", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageUnselected") })
    end))

    return self
end

function TabButton:SetSelected(isSelected)
    if self._isSelected == isSelected then
        return
    end

    self._isSelected = isSelected

    local references = self._references

    if isSelected then
        runStyle("buttonActivate", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextSelected") })
        runStyle("buttonActivate", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageSelected") })
        updateLink(references.buttonImage, "TabButtonImageUnselected", "TabButtonImageSelected", true)
        updateLink(references.buttonText, "TabButtonTextUnselected", "TabButtonTextSelected", true)
    else
        runStyle("buttonDeactivate", references.buttonImage, { ImageColor3 = getThemeColor("TabButtonImageUnselected") })
        runStyle("buttonDeactivate", references.buttonText, { TextColor3 = getThemeColor("TabButtonTextUnselected") })
        updateLink(references.buttonImage, "TabButtonImageSelected", "TabButtonImageUnselected", true)
        updateLink(references.buttonText, "TabButtonTextSelected", "TabButtonTextUnselected", true)
    end
end

return TabButton
end function __DARKLUA_BUNDLE_MODULES.A()local v=__DARKLUA_BUNDLE_MODULES.cache.A if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.A=v end return v.c end end do local function __modImpl()



local HudObjectComponent = __DARKLUA_BUNDLE_MODULES.y()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local updateLink = ThemeService.updateLink
local runStyle = Animation.runStyle

local SubsectionButton = {}
SubsectionButton.__index = SubsectionButton
setmetatable(SubsectionButton, { __index = HudObjectComponent })

function SubsectionButton.new(properties)
    local holderFrame = createInstance("TextButton", {
        FontFace = "Menu-Bold",
        Selectable = false,
        ZIndex = 16,
        TextSize = 11,
        Size = UDim2.new(0, 0, 0, 25),
        Text = string.upper(properties.title),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
    }, nil, "SectionHeaderTextUnselected")

    properties.holderFrame = holderFrame
    properties.isHoverable = true
    properties.isClickable = true

    local self = HudObjectComponent.new(properties)
    setmetatable(self, SubsectionButton)

    self._references = { holderFrame = holderFrame }
    self._isSelected = false

    self._maid:GiveTask(self._hoverable.onHover:Connect(function()
        if not self._isSelected then
            runStyle("buttonHover", holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextHover") })
        end
    end))

    self._maid:GiveTask(self._hoverable.onLeave:Connect(function()
        if not self._isSelected then
            runStyle("buttonLeave", holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextUnselected") })
        end
    end))

    return self
end

function SubsectionButton:SetSelected(isSelected)
    if self._isSelected == isSelected then
        return
    end

    self._isSelected = isSelected

    local holderFrame = self.holderFrame
    local style = isSelected and "buttonActivate" or "buttonDeactivate"

    if isSelected then
        runStyle(style, holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextSelected") })
        updateLink(holderFrame, "SectionHeaderTextUnselected", "SectionHeaderTextSelected", true)
    else
        runStyle(style, holderFrame, { TextColor3 = getThemeColor("SectionHeaderTextUnselected") })
        updateLink(holderFrame, "SectionHeaderTextSelected", "SectionHeaderTextUnselected", true)
    end
end

return SubsectionButton
end function __DARKLUA_BUNDLE_MODULES.B()local v=__DARKLUA_BUNDLE_MODULES.cache.B if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.B=v end return v.c end end do local function __modImpl()




local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local ElementUtils = {}


function ElementUtils.applyProperty(instance, themeProperties, animationStyle, shouldAnimate)
    local newThemeProperty = themeProperties[1]
    local oldThemeProperty = themeProperties[2]

    local definition = ThemeService.getThemePropertyData(newThemeProperty)
    ThemeService.updateLink(instance, oldThemeProperty, newThemeProperty, true)

    local target = { [definition[1] ] = definition[2] }

    if shouldAnimate then
        Animation.runStyle(animationStyle, instance, target)
    else
        (instance )[definition[1] ] = definition[2]
    end
end

return ElementUtils
end function __DARKLUA_BUNDLE_MODULES.C()local v=__DARKLUA_BUNDLE_MODULES.cache.C if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.C=v end return v.c end end do local function __modImpl()


















local FlagValidator = {}

local function round(number, decimals)    
local multiplier = 10 ^ decimals
    return math.floor(number * multiplier + 0.5) / multiplier
end

local function findOption(options, value)    
local lowered = string.lower(value)

    for _, option in options do
        if string.lower(option) == lowered then
            return option
        end
    end

    return nil
end




function FlagValidator.normalise(meta, value)    
local kind = meta.kind

    if kind == "boolean" then
        if type(value) ~= "boolean" then
            return false, "expected true or false"
        end

        return true, value
    elseif kind == "number" then
        if type(value) ~= "number" or value ~= value or value == math.huge or value == -math.huge then
            return false, "expected a finite number"
        end

        local result = value
        if meta.min and result < meta.min then
            result = meta.min
        end
        if meta.max and result > meta.max then
            result = meta.max
        end

        return true, round(result, meta.rounding or 0)
    elseif kind == "string" then
        if type(value) ~= "string" then
            return false, "expected text"
        end

        local maxLength = meta.maxLength or 200
        if #value > maxLength then
            return false, "text is longer than " .. maxLength .. " characters"
        end

        return true, value
    elseif kind == "option" then
        if type(value) ~= "string" then
            return false, "expected one of: " .. table.concat(meta.options or {}, ", ")
        end

        local option = findOption(meta.options or {}, value)
        if not option then
            return false, "expected one of: " .. table.concat(meta.options or {}, ", ")
        end

        return true, option
    elseif kind == "options" then
        if type(value) ~= "table" then
            return false, "expected a list of options"
        end

        local result = {}
        local seen = {}

        for index, item in value do
            if type(index) ~= "number" or type(item) ~= "string" then
                return false, "expected a list of option names"
            end

            local option = findOption(meta.options or {}, item)
            if not option then
                return false, "'" .. item .. "' is not one of: " .. table.concat(meta.options or {}, ", ")
            end

            if not seen[option] then
                seen[option] = true
                table.insert(result, option)
            end
        end

        local minSelected = meta.minSelected or 0
        local maxSelected = meta.maxSelected or #(meta.options or {})

        if #result < minSelected then
            return false, "select at least " .. minSelected
        end
        if #result > maxSelected then
            return false, "select at most " .. maxSelected
        end

        return true, result
    end

    return false, "unknown flag kind '" .. tostring(kind) .. "'"
end


function FlagValidator.parse(meta, text)    
local kind = meta.kind

    if kind == "boolean" then
        local lowered = string.lower(text)
        if lowered == "true" or lowered == "on" or lowered == "yes" or lowered == "1" then
            return true, true
        elseif lowered == "false" or lowered == "off" or lowered == "no" or lowered == "0" then
            return true, false
        end

        return false, "expected on/off"
    elseif kind == "number" then
        local number = tonumber(text)
        if number == nil then
            return false, "expected a number"
        end

        return FlagValidator.normalise(meta, number)
    elseif kind == "options" then
        local items = {}
        for item in string.gmatch(text, "[^,]+") do
            table.insert(items, (string.gsub(item, "^%s*(.-)%s*$", "%1")))
        end

        return FlagValidator.normalise(meta, items)
    end

    return FlagValidator.normalise(meta, text)
end

function FlagValidator.equals(a, b)    
if type(a) == "table" and type(b) == "table" then
        if #a ~= #b then
            return false
        end

        for index = 1, #a do
            if a[index] ~= b[index] then
                return false
            end
        end

        return true
    end

    return a == b
end

function FlagValidator.copy(value)    
if type(value) == "table" then
        return table.clone(value)
    end

    return value
end

function FlagValidator.format(value)    
if type(value) == "table" then
        return table.concat(value, ", ")
    end

    return tostring(value)
end

return FlagValidator
end function __DARKLUA_BUNDLE_MODULES.D()local v=__DARKLUA_BUNDLE_MODULES.cache.D if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.D=v end return v.c end end do local function __modImpl()






local FlagValidator = __DARKLUA_BUNDLE_MODULES.D()
local Signal = __DARKLUA_BUNDLE_MODULES.m()



local FlagService = {
    
    onAnyChanged = Signal.new(),
    _values = {} ,
    _defaults = {} ,
    _meta = {} ,
    _signals = {} ,
}

local values = FlagService._values
local defaults = FlagService._defaults
local metas = FlagService._meta
local signals = FlagService._signals

local function signalFor(flag)
    local signal = signals[flag]
    if not signal then
        signal = Signal.new()
        signals[flag] = signal
    end

    return signal
end



function FlagService.register(flag, meta, default)    
if metas[flag] then
        return values[flag]
    end

    local ok, normalised = FlagValidator.normalise(meta, default)
    if not ok then
        error(("flag '%s' has an invalid default: %s"):format(flag, normalised), 2)
    end

    metas[flag] = meta
    defaults[flag] = FlagValidator.copy(normalised)
    values[flag] = normalised

    return normalised
end

function FlagService.exists(flag)    
return metas[flag] ~= nil
end

function FlagService.meta(flag)    
return metas[flag]
end

function FlagService.get(flag)    
return FlagValidator.copy(values[flag])
end

function FlagService.default(flag)    
return FlagValidator.copy(defaults[flag])
end



function FlagService.set(flag, value, source)    
local meta = metas[flag]
    if not meta then
        return false, "unknown flag '" .. tostring(flag) .. "'"
    end

    local ok, normalised = FlagValidator.normalise(meta, value)
    if not ok then
        return false, normalised
    end

    if FlagValidator.equals(values[flag], normalised) then
        return true, nil
    end

    values[flag] = normalised

    signalFor(flag):Fire(FlagValidator.copy(normalised), source)
    FlagService.onAnyChanged:Fire(flag, FlagValidator.copy(normalised), source)

    return true, nil
end

function FlagService.reset(flag, source)    
if not metas[flag] then
        return false, "unknown flag '" .. tostring(flag) .. "'"
    end

    return FlagService.set(flag, defaults[flag], source)
end

function FlagService.onChanged(flag, callback)
    return signalFor(flag):Connect(callback)
end

function FlagService.list()    
local names = {}
    for flag in metas do
        table.insert(names, flag)
    end
    table.sort(names)

    return names
end

function FlagService.snapshot()    
local result = {}
    for flag, value in values do
        result[flag] = FlagValidator.copy(value)
    end

    return result
end

function FlagService.metaTable()    
return metas
end

function FlagService.unload()
    for _, signal in signals do
        signal:DisconnectAll()
    end

    FlagService.onAnyChanged:DisconnectAll()
    table.clear(signals)
    table.clear(values)
    table.clear(defaults)
    table.clear(metas)
end

return FlagService
end function __DARKLUA_BUNDLE_MODULES.E()local v=__DARKLUA_BUNDLE_MODULES.cache.E if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.E=v end return v.c end end do local function __modImpl()









local HudObjectComponent = __DARKLUA_BUNDLE_MODULES.y()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local ElementUtils = __DARKLUA_BUNDLE_MODULES.C()
local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local FlagValidator = __DARKLUA_BUNDLE_MODULES.D()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Signal = __DARKLUA_BUNDLE_MODULES.m()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local TEXT_PROPERTIES = {
    selected = "ElementTextSelected",
    unselected = "ElementTextUnselected",
}

local BaseElement = {}
BaseElement.__index = BaseElement
setmetatable(BaseElement, { __index = HudObjectComponent })









function BaseElement.new(properties)    
properties.isHoverable = true

    local references = {}

    references.holderFrame = createInstance("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, properties.height or 16),
        BorderSizePixel = 0,
        ZIndex = 15,
    })

    references.textLabel = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = properties.text or "New Element",
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 16,
        TextSize = 14,
    }, references.holderFrame, "ElementTextUnselected")

    references.elementContainer = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.new(properties.containerWidth or 0.6, 0, 1, 0),
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
    }, references.holderFrame)

    properties.holderFrame = references.holderFrame

    local self = HudObjectComponent.new(properties)
    setmetatable(self, BaseElement)

    self._references = references
    self.onChanged = self._maid:GiveTask(Signal.new())
    self._value = nil
    self._flag = properties.flag
    self._locked = false
    self._selected = false

    if not properties.noTextHoverEffect then
        self:AddHoverCallback(function()
            runStyle("buttonHover", references.textLabel, {
                TextColor3 = getThemeColor(self._selected and "ElementTextSelectedHover" or "ElementTextHover"),
            })
        end)

        self:AddLeaveCallback(function()
            runStyle("buttonLeave", references.textLabel, {
                TextColor3 = getThemeColor(self._selected and "ElementTextSelected" or "ElementTextUnselected"),
            })
        end)
    end

    return self
end



function BaseElement:BindFlag(meta, defaultValue)
    local flag = self._flag

    if not flag then
        self._value = defaultValue
        self:SetValueInternal(defaultValue, false)
        return
    end

    self._value = FlagService.register(flag, meta, defaultValue)
    self:SetValueInternal(self._value, false)

    self._maid:GiveTask(FlagService.onChanged(flag, function(value, source)
        if source == self then
            return
        end

        self._value = value
        self:SetValueInternal(value, true)
        self.onChanged:Fire(value)
    end))
end


function BaseElement:SetValue(value)
    if self._locked then
        return
    end

    local flag = self._flag
    if flag then
        local ok = FlagService.set(flag, value, self)
        if not ok then
            
            self:SetValueInternal(self._value, true)
            return
        end

        value = FlagService.get(flag)
    end

    if FlagValidator.equals(self._value, value) then
        return
    end

    self._value = value
    self:SetValueInternal(value, true)
    self.onChanged:Fire(value)
end

function BaseElement:GetValue()    
return FlagValidator.copy(self._value)
end

function BaseElement:SetValueInternal(_value, _shouldAnimate)
    
end

function BaseElement:SetSelectedInternal(_isSelected, _shouldAnimate)
    
end

function BaseElement:SetSelected(isSelected, shouldAnimate)
    if self._selected == isSelected then
        return
    end

    self._selected = isSelected
    self:SetSelectedInternal(isSelected, shouldAnimate)

    local newProperty = isSelected and TEXT_PROPERTIES.selected or TEXT_PROPERTIES.unselected
    local oldProperty = isSelected and TEXT_PROPERTIES.unselected or TEXT_PROPERTIES.selected

    applyProperty(
        self._references.textLabel,
        { newProperty, oldProperty },
        isSelected and "buttonActivate" or "buttonDeactivate",
        shouldAnimate
    )
end

function BaseElement:SetText(text)
    self._references.textLabel.Text = text
end

function BaseElement:SetLocked(isLocked)
    self._locked = isLocked
end

function BaseElement:AddHoverCallback(callback, customHoverable)
    local hoverable = customHoverable or self._hoverable

    return self._maid:GiveTask(hoverable.onHover:Connect(function()
        if not self._locked then
            callback()
        end
    end))
end

function BaseElement:AddLeaveCallback(callback, customHoverable)
    local hoverable = customHoverable or self._hoverable

    return self._maid:GiveTask(hoverable.onLeave:Connect(function()
        if not self._locked then
            callback()
        end
    end))
end

return BaseElement
end function __DARKLUA_BUNDLE_MODULES.F()local v=__DARKLUA_BUNDLE_MODULES.cache.F if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.F=v end return v.c end end do local function __modImpl()



local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local ElementUtils = __DARKLUA_BUNDLE_MODULES.C()
local BaseElement = __DARKLUA_BUNDLE_MODULES.F()
local Clickable = __DARKLUA_BUNDLE_MODULES.x()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local TOGGLED_CIRCLE_POSITION = UDim2.new(1, 0, 0.5, 0)
local DEFAULT_CIRCLE_POSITION = UDim2.new(0, 0, 0.5, 0)
local TOGGLED_CIRCLE_ANCHOR = Vector2.new(1, 0.5)
local DEFAULT_CIRCLE_ANCHOR = Vector2.new(0, 0.5)

local ToggleProperties = {
    selected = {
        toggleCircle = "ToggleCircleSelected",
        toggleCircleBorder = "ToggleCircleBorderSelected",
        toggleFrame = "ElementBackgroundSelected",
        toggleBorder = "ElementBorderSelected",
    },
    unselected = {
        toggleCircle = "ToggleCircleUnselected",
        toggleCircleBorder = "ToggleCircleBorderUnselected",
        toggleFrame = "ElementBackgroundUnselected",
        toggleBorder = "ElementBorderUnselected",
    },
}

local Toggle = {}
Toggle.__index = Toggle
setmetatable(Toggle, { __index = BaseElement })

function Toggle.new(properties)
    local self = BaseElement.new(properties)
    setmetatable(self, Toggle)

    local references = self._references

    references.toggleFrame = createInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 40, 1, -2),
        ZIndex = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
    }, references.elementContainer, "ElementBackgroundUnselected")

    
    references.toggleTextButtonOverlay = createInstance("TextButton", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 1,
        Text = "",
        AutoButtonColor = false,
    }, references.textLabel)

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.toggleFrame)

    references.toggleBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.toggleFrame, "ElementBorderUnselected")

    references.toggleCircle = createInstance("Frame", {
        AnchorPoint = DEFAULT_CIRCLE_ANCHOR,
        Position = DEFAULT_CIRCLE_POSITION,
        Size = UDim2.new(0, 10, 0, 8),
        ZIndex = 2,
        BorderSizePixel = 0,
    }, references.toggleFrame, "ToggleCircleUnselected")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.toggleCircle)

    references.toggleCircleBorder = createInstance("UIStroke", {}, references.toggleCircle, "ToggleCircleBorderUnselected")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 2),
        PaddingLeft = UDim.new(0, 2),
    }, references.toggleFrame)

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.toggleBorder, {
            Color = getThemeColor("ElementBorderHover"),
        })
    end)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.toggleBorder, {
            Color = getThemeColor(self._selected and "ElementBorderSelected" or "ElementBorderUnselected"),
        })
    end)

    local clickable = self._maid:GiveTask(Clickable.new({ references.toggleFrame, references.toggleTextButtonOverlay }))
    self._clickable = clickable

    self._maid:GiveTask(clickable.onRelease:Connect(function()
        self:SetValue(not self._value)
    end))

    self:BindFlag({ kind = "boolean" }, properties.defaultValue == true)

    return self
end

function Toggle:SetValueInternal(value, shouldAnimate)
    self:SetSelected(value, shouldAnimate)

    local references = self._references
    local newProperties = value and ToggleProperties.selected or ToggleProperties.unselected
    local oldProperties = value and ToggleProperties.unselected or ToggleProperties.selected
    local animationStyle = value and "buttonActivate" or "buttonDeactivate"

    for referenceName, themeProperty in newProperties do
        applyProperty(references[referenceName], { themeProperty, oldProperties[referenceName] }, animationStyle, shouldAnimate)
    end

    local circle = references.toggleCircle
    local position = value and TOGGLED_CIRCLE_POSITION or DEFAULT_CIRCLE_POSITION
    local anchor = value and TOGGLED_CIRCLE_ANCHOR or DEFAULT_CIRCLE_ANCHOR

    if shouldAnimate then
        runStyle(animationStyle, circle, { Position = position, AnchorPoint = anchor })
    else
        circle.Position = position
        circle.AnchorPoint = anchor
    end
end

return Toggle
end function __DARKLUA_BUNDLE_MODULES.G()local v=__DARKLUA_BUNDLE_MODULES.cache.G if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.G=v end return v.c end end do local function __modImpl()



local Math = {}

function Math.round(number, decimals)    
local multiplier = 10 ^ (decimals or 0)
    return math.floor(number * multiplier + 0.5) / multiplier
end

return Math
end function __DARKLUA_BUNDLE_MODULES.H()local v=__DARKLUA_BUNDLE_MODULES.cache.H if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.H=v end return v.c end end do local function __modImpl()







local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local ElementUtils = __DARKLUA_BUNDLE_MODULES.C()
local BaseElement = __DARKLUA_BUNDLE_MODULES.F()
local Clickable = __DARKLUA_BUNDLE_MODULES.x()
local Hoverable = __DARKLUA_BUNDLE_MODULES.w()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Math = __DARKLUA_BUNDLE_MODULES.H()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local UserInputService = Env.service("UserInputService")
local RunService = Env.service("RunService")

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local SliderProperties = {
    selected = {
        sliderCircle = "SliderCircleSelected",
        sliderCircleBorder = "SliderCircleBorderSelected",
        valueBox = "ElementBackgroundSelected",
        valueBoxBorder = "SliderValueBoxBorderSelected",
        valueLabel = "SliderValueTextSelected",
    },
    unselected = {
        sliderCircle = "SliderCircleUnselected",
        sliderCircleBorder = "SliderCircleBorderUnselected",
        valueBox = "ElementBackgroundUnselected",
        valueBoxBorder = "SliderValueBoxBorderUnselected",
        valueLabel = "SliderValueTextUnselected",
    },
}

local VALUE_BOX_START_POSITION = UDim2.new(1, -68, 0.5, 2)
local VALUE_BOX_END_POSITION = UDim2.new(1, -68, 0.5, 0)

local Slider = {}
Slider.__index = Slider
setmetatable(Slider, { __index = BaseElement })

function Slider.new(properties)
    local self = BaseElement.new(properties)
    setmetatable(self, Slider)

    local references = self._references
    local maid = self._maid

    self._minimumValue = properties.minimumValue or 0
    self._maximumValue = properties.maximumValue or 100
    self._rounding = properties.rounding or 0
    self._valuePrefix = properties.valuePrefix
    self._valueSuffix = properties.valueSuffix
    self._dragging = false

    references.sliderBar = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 60, 0, 2),
        BorderSizePixel = 0,
    }, references.elementContainer, "ElementBackgroundUnselected")

    createInstance("UIStroke", {}, references.sliderBar, "ElementBorderUnselected")
    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.sliderBar)
    createInstance("UIPadding", { PaddingRight = UDim.new(0, 8) }, references.sliderBar)

    references.sliderFillBar = createInstance("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
    }, references.sliderBar, "SliderBarFill")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.sliderFillBar)

    references.sliderCircle = createInstance("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 8, 0, 8),
        BorderSizePixel = 0,
    }, references.sliderFillBar, "SliderCircleUnselected")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.sliderCircle)

    references.sliderCircleBorder = createInstance("UIStroke", {}, references.sliderCircle, "SliderCircleBorderUnselected")
    references.sliderBarFillBorder = createInstance("UIStroke", {}, references.sliderFillBar, "SliderBarFillBorder")

    references.valueBox = createInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        BorderSizePixel = 0,
        Position = VALUE_BOX_END_POSITION,
        Size = UDim2.new(0, 0, 1, -2),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        AutoButtonColor = false,
    }, references.elementContainer, "ElementBackgroundUnselected")

    createInstance("UICorner", { CornerRadius = UDim.new(0.25, 0) }, references.valueBox)

    references.valueBoxBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.valueBox, "SliderValueBoxBorderUnselected")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
    }, references.valueBox)

    references.valueLabel = createInstance("TextBox", {
        FontFace = "Menu-Bold",
        AnchorPoint = Vector2.new(0.5, 0),
        TextSize = 11,
        Size = UDim2.new(0, 0, 1, -1),
        Text = "",
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Interactable = false,
    }, references.valueBox, "SliderValueTextUnselected")

    references.sliderButtonOverlay = createInstance("TextButton", {
        Text = "",
        AutoButtonColor = false,
        AnchorPoint = Vector2.new(1, 0.5),
        Size = UDim2.new(0, 60, 0, 14),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, 0, 0.5, 0),
        BorderSizePixel = 0,
    }, references.elementContainer)

    

    local function valueAtMouse()        
local bar = references.sliderBar
        local mouse = UserInputService:GetMouseLocation()
        local width = math.max(bar.AbsoluteSize.X, 1)
        local alpha = math.clamp((mouse.X - bar.AbsolutePosition.X) / width, 0, 1)

        return Math.round(self._minimumValue + (self._maximumValue - self._minimumValue) * alpha, self._rounding)
    end

    local clickable = maid:GiveTask(Clickable.new({ references.sliderButtonOverlay }))
    self._clickable = clickable

    maid:GiveTask(clickable.onDown:Connect(function()
        if self._locked then
            return
        end

        self._dragging = true
        self:SetValue(valueAtMouse())

        local lastMouse = UserInputService:GetMouseLocation()
        while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
            RunService.RenderStepped:Wait()

            local mouse = UserInputService:GetMouseLocation()
            if mouse ~= lastMouse then
                lastMouse = mouse
                self:SetValue(valueAtMouse())
            end
        end

        self._dragging = false

        if not self._barHoverable._isHovering then
            self._barHoverable.onLeave:Fire()
        end
    end))

    

    local barHoverable = maid:GiveTask(Hoverable.new(references.sliderButtonOverlay))
    self._barHoverable = barHoverable

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.sliderBarFillBorder, { Color = getThemeColor("ElementBorderHover") })
        runStyle("buttonHover", references.sliderCircle, { BackgroundColor3 = getThemeColor("SliderCircleHover") })
    end, barHoverable)

    self:AddLeaveCallback(function()
        if self._dragging then
            return
        end

        runStyle("buttonLeave", references.sliderBarFillBorder, { Color = getThemeColor("SliderBarFillBorder") })
        runStyle("buttonLeave", references.sliderCircle, {
            BackgroundColor3 = getThemeColor(self._selected and "SliderCircleSelected" or "SliderCircleUnselected"),
        })
    end, barHoverable)

    local boxHoverable = maid:GiveTask(Hoverable.new(references.valueBox))

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.valueBoxBorder, { Color = getThemeColor("ElementBorderHover") })
    end, boxHoverable)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.valueBoxBorder, {
            Color = getThemeColor(self._selected and "SliderValueBoxBorderSelected" or "SliderValueBoxBorderUnselected"),
        })
    end, boxHoverable)

    

    local boxClickable = maid:GiveTask(Clickable.new({ references.valueBox }))
    local valueLabel = references.valueLabel

    maid:GiveTask(boxClickable.onRelease:Connect(function()
        if self._locked then
            return
        end

        valueLabel.Interactable = true
        valueLabel:CaptureFocus()
    end))

    maid:GiveTask(valueLabel.FocusLost:Connect(function(enterPressed)
        valueLabel.Interactable = false

        local newValue = tonumber(valueLabel.Text)
        if enterPressed and newValue ~= nil then
            self:SetValue(newValue)
        end

        self:SetValueLabel(self._value)
    end))

    

    self:AddHoverCallback(function()
        maid:Set(
            "scroll",
            UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseWheel then
                    return
                end

                
                local step = math.max((self._maximumValue - self._minimumValue) / 100, 10 ^ -self._rounding)
                self:SetValue(self._value + input.Position.Z * step)
            end)
        )
    end, barHoverable)

    self:AddLeaveCallback(function()
        maid:Set("scroll", nil)
    end, barHoverable)

    self:BindFlag({
        kind = "number",
        min = self._minimumValue,
        max = self._maximumValue,
        rounding = self._rounding,
    }, properties.defaultValue or self._minimumValue)

    return self
end

function Slider:SetValueInternal(value, shouldAnimate)
    local minimumValue = self._minimumValue
    local maximumValue = self._maximumValue
    local clamped = Math.round(math.clamp(value, minimumValue, maximumValue), self._rounding)

    self:SetSelected(clamped > minimumValue, shouldAnimate)

    local references = self._references
    local range = math.max(maximumValue - minimumValue, 1e-9)
    local fillSize = UDim2.new((clamped - minimumValue) / range, 0, 1, 0)

    if shouldAnimate then
        references.valueBox.Position = VALUE_BOX_START_POSITION
        runStyle("tabDrop", references.valueBox, { Position = VALUE_BOX_END_POSITION })
        runStyle("sliderSlide", references.sliderFillBar, { Size = fillSize })
    else
        references.sliderFillBar.Size = fillSize
    end

    self:SetValueLabel(clamped)
end

function Slider:SetValueLabel(value)
    self._references.valueLabel.Text = (self._valuePrefix or "") .. tostring(value) .. (self._valueSuffix or "")
end

function Slider:SetSelectedInternal(isSelected, shouldAnimate)
    local references = self._references
    local newProperties = isSelected and SliderProperties.selected or SliderProperties.unselected
    local oldProperties = isSelected and SliderProperties.unselected or SliderProperties.selected

    for referenceName, themeProperty in newProperties do
        applyProperty(
            references[referenceName],
            { themeProperty, oldProperties[referenceName] },
            isSelected and "buttonActivate" or "buttonDeactivate",
            shouldAnimate
        )
    end
end

return Slider
end function __DARKLUA_BUNDLE_MODULES.I()local v=__DARKLUA_BUNDLE_MODULES.cache.I if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.I=v end return v.c end end do local function __modImpl()







local HudObjectComponent = __DARKLUA_BUNDLE_MODULES.y()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local runStyle = Animation.runStyle

local DropdownOption = {}
DropdownOption.__index = DropdownOption
setmetatable(DropdownOption, { __index = HudObjectComponent })

function DropdownOption.new(optionName, parent, layoutOrder)
    local holderFrame = createInstance("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 18),
        LayoutOrder = layoutOrder,
        ZIndex = 1,
    }, parent, "DropdownOptionHoverBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 3) }, holderFrame)

    local self = HudObjectComponent.new({
        holderFrame = holderFrame,
        isClickable = true,
        isHoverable = true,
    })
    setmetatable(self, DropdownOption)

    self.optionName = optionName
    self.isSelected = false

    local references = self._references

    references.optionLabel = createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = optionName,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 6, 0, 0),
        Size = UDim2.new(1, -22, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextSize = 11,
        ZIndex = 1,
    }, holderFrame, "DropdownOptionTextUnselected")

    references.indicator = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.new(0, 5, 0, 5),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 1,
    }, holderFrame, "DropdownOptionIndicator")

    createInstance("UICorner", { CornerRadius = UDim.new(1, 0) }, references.indicator)

    self._maid:GiveTask(self._hoverable.onHover:Connect(function()
        runStyle("buttonHover", holderFrame, { BackgroundTransparency = 0 })
        runStyle("buttonHover", references.optionLabel, { TextColor3 = getThemeColor("DropdownOptionTextHover") })
    end))

    self._maid:GiveTask(self._hoverable.onLeave:Connect(function()
        runStyle("buttonLeave", holderFrame, { BackgroundTransparency = 1 })
        runStyle("buttonLeave", references.optionLabel, {
            TextColor3 = getThemeColor(self.isSelected and "DropdownOptionTextSelected" or "DropdownOptionTextUnselected"),
        })
    end))

    return self
end

function DropdownOption:SetSelected(isSelected)
    if self.isSelected == isSelected then
        return
    end

    self.isSelected = isSelected

    local references = self._references
    references.indicator.Visible = isSelected

    if isSelected then
        ThemeService.updateLink(references.optionLabel, "DropdownOptionTextUnselected", "DropdownOptionTextSelected")
    else
        ThemeService.updateLink(references.optionLabel, "DropdownOptionTextSelected", "DropdownOptionTextUnselected")
    end
end

function DropdownOption:Destroy()
    local references = self._references
    ThemeService.unlinkInstance(references.optionLabel, "DropdownOptionTextSelected")
    ThemeService.unlinkInstance(references.optionLabel, "DropdownOptionTextUnselected")
    ThemeService.unlinkInstance(references.indicator, "DropdownOptionIndicator")
    ThemeService.unlinkInstance(self.holderFrame, "DropdownOptionHoverBackground")

    HudObjectComponent.Destroy(self)
end

return DropdownOption
end function __DARKLUA_BUNDLE_MODULES.J()local v=__DARKLUA_BUNDLE_MODULES.cache.J if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.J=v end return v.c end end do local function __modImpl()








local DropdownOption = __DARKLUA_BUNDLE_MODULES.J()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Gui = __DARKLUA_BUNDLE_MODULES.z()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local UserInputService = Env.service("UserInputService")

local createInstance = ThemedInstances.createInstance

local ROW_HEIGHT = 18
local ROW_PADDING = 2
local MAX_VISIBLE_ROWS = 6

local DropdownFrame = {
    isVisible = false,
    _owner = nil ,
    _anchor = nil ,
    _frame = nil ,
    _options = {} ,
    _onSelect = nil ,
    _maid = Maid.new(),
}

local function isPointInside(guiObject, point)    
if not guiObject then
        return false
    end

    local position = guiObject.AbsolutePosition
    local size = guiObject.AbsoluteSize

    return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

local function clearOptions()
    for _, option in DropdownFrame._options do
        option:Destroy()
    end

    table.clear(DropdownFrame._options)
end

function DropdownFrame.init(screenGui)
    local frame = createInstance("ScrollingFrame", {
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Selectable = false,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 120, 0, 60),
        Visible = false,
        ZIndex = 100,
    }, screenGui, { "DropdownOptionBackground", "DropdownOptionScrollBar" })

    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, frame)
    createInstance("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, frame, "DropdownOptionBorder")
    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 3),
        PaddingLeft = UDim.new(0, 3),
        PaddingRight = UDim.new(0, 5),
    }, frame)
    createInstance("UIListLayout", {
        Padding = UDim.new(0, ROW_PADDING),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, frame)

    DropdownFrame._frame = frame
    DropdownFrame._maid:GiveTask(frame)

    
    
    
    DropdownFrame._maid:GiveTask(UserInputService.InputBegan:Connect(function(input)
        if not DropdownFrame.isVisible then
            return
        end

        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        local point = UserInputService:GetMouseLocation()
        if not isPointInside(frame, point) and not isPointInside(DropdownFrame._anchor, point) then
            DropdownFrame.close()
        end
    end))
end



function DropdownFrame.open(owner, anchor, options, selected, onSelect)
    local frame = DropdownFrame._frame
    if not frame then
        return
    end

    if DropdownFrame.isVisible and DropdownFrame._owner == owner then
        DropdownFrame.close()
        return
    end

    clearOptions()

    DropdownFrame._owner = owner
    DropdownFrame._anchor = anchor
    DropdownFrame._onSelect = onSelect

    local font = ThemedInstances.resolveFont("Menu-Bold")
    local widest = anchor.AbsoluteSize.X

    for index, optionName in options do
        local option = DropdownOption.new(optionName, frame, index)
        option:SetSelected(selected[optionName] == true)

        option._maid:GiveTask(option._clickable.onRelease:Connect(function()
            local callback = DropdownFrame._onSelect
            if callback and DropdownFrame._owner == owner then
                callback(optionName)
            end
        end))

        table.insert(DropdownFrame._options, option)
        widest = math.max(widest, Gui.getTextSize(optionName, font, 11).X + 34)
    end

    local rows = math.min(#options, MAX_VISIBLE_ROWS)
    local height = rows * ROW_HEIGHT + math.max(rows - 1, 0) * ROW_PADDING + 8

    local anchorPosition = anchor.AbsolutePosition
    local anchorSize = anchor.AbsoluteSize
    local x = anchorPosition.X + anchorSize.X - widest
    local y = anchorPosition.Y + anchorSize.Y + 4

    frame.Size = UDim2.fromOffset(widest, height)
    frame.Position = UDim2.fromOffset(x, y - 4)
    frame.CanvasPosition = Vector2.zero
    frame.Visible = true
    DropdownFrame.isVisible = true

    Animation.runStyle("secondaryDrop", frame, { Position = UDim2.fromOffset(x, y) })
end


function DropdownFrame.refresh(owner, selected)
    if DropdownFrame._owner ~= owner then
        return
    end

    for _, option in DropdownFrame._options do
        option:SetSelected(selected[option.optionName] == true)
    end
end

function DropdownFrame.close()
    if not DropdownFrame.isVisible then
        return
    end

    DropdownFrame.isVisible = false
    DropdownFrame._owner = nil
    DropdownFrame._anchor = nil
    DropdownFrame._onSelect = nil

    if DropdownFrame._frame then
        DropdownFrame._frame.Visible = false
    end

    clearOptions()
end

function DropdownFrame.isOwnedBy(owner)    
return DropdownFrame.isVisible and DropdownFrame._owner == owner
end

function DropdownFrame.unload()
    DropdownFrame.close()
    DropdownFrame._maid:DoCleaning()
    DropdownFrame._frame = nil
end

return DropdownFrame
end function __DARKLUA_BUNDLE_MODULES.K()local v=__DARKLUA_BUNDLE_MODULES.cache.K if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.K=v end return v.c end end do local function __modImpl()







local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local ElementUtils = __DARKLUA_BUNDLE_MODULES.C()
local BaseElement = __DARKLUA_BUNDLE_MODULES.F()
local DropdownFrame = __DARKLUA_BUNDLE_MODULES.K()
local Clickable = __DARKLUA_BUNDLE_MODULES.x()
local Hoverable = __DARKLUA_BUNDLE_MODULES.w()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local applyProperty = ElementUtils.applyProperty
local runStyle = Animation.runStyle

local DropdownProperties = {
    selected = {
        dropdownBox = "ElementBackgroundSelected",
        boxBorder = "ElementBorderSelected",
        boxLabel = "DropdownBoxTextSelected",
        boxArrow = "DropdownBoxTextSelected",
    },
    unselected = {
        dropdownBox = "ElementBackgroundUnselected",
        boxBorder = "ElementBorderUnselected",
        boxLabel = "DropdownBoxTextUnselected",
        boxArrow = "DropdownBoxTextUnselected",
    },
}

local Dropdown = {}
Dropdown.__index = Dropdown
setmetatable(Dropdown, { __index = BaseElement })

function Dropdown.new(properties)
    local self = BaseElement.new(properties)
    setmetatable(self, Dropdown)

    local references = self._references
    local maid = self._maid

    self._options = properties.options or {}
    self._minimumSelected = properties.minimumSelected or 0
    self._maximumSelected = properties.maximumSelected or 1
    self._isMulti = self._maximumSelected ~= 1

    assert(#self._options > 0, "dropdown '" .. tostring(properties.text) .. "' has no options")

    references.dropdownBox = createInstance("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        BorderSizePixel = 0,
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 1, -2),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        AutoButtonColor = false,
    }, references.elementContainer, "ElementBackgroundUnselected")

    createInstance("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Center,
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.dropdownBox)

    createInstance("UICorner", { CornerRadius = UDim.new(0.25, 0) }, references.dropdownBox)

    references.boxBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.dropdownBox, "ElementBorderUnselected")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 5),
        PaddingLeft = UDim.new(0, 5),
    }, references.dropdownBox)

    references.boxLabel = createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = "None",
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BorderSizePixel = 0,
        TextSize = 11,
        LayoutOrder = 1,
    }, references.dropdownBox, "DropdownBoxTextUnselected")

    
    references.boxArrow = createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = "v",
        Size = UDim2.new(0, 7, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        TextSize = 9,
        LayoutOrder = 2,
    }, references.dropdownBox, "DropdownBoxTextUnselected")

    local boxHoverable = maid:GiveTask(Hoverable.new(references.dropdownBox))

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.boxBorder, { Color = getThemeColor("ElementBorderHover") })
    end, boxHoverable)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.boxBorder, {
            Color = getThemeColor(self._selected and "ElementBorderSelected" or "ElementBorderUnselected"),
        })
    end, boxHoverable)

    local clickable = maid:GiveTask(Clickable.new({ references.dropdownBox }))
    self._clickable = clickable

    maid:GiveTask(clickable.onRelease:Connect(function()
        if self._locked then
            return
        end

        DropdownFrame.open(self, references.dropdownBox, self._options, self:_selectedSet(), function(optionName)
            self:_choose(optionName)
        end)
    end))

    maid:GiveTask(function()
        if DropdownFrame.isOwnedBy(self) then
            DropdownFrame.close()
        end
    end)

    local defaultValue = properties.defaultValue
    if self._isMulti then
        self:BindFlag({
            kind = "options",
            options = self._options,
            minSelected = self._minimumSelected,
            maxSelected = self._maximumSelected,
        }, type(defaultValue) == "table" and defaultValue or {})
    else
        self:BindFlag({
            kind = "option",
            options = self._options,
        }, defaultValue or self._options[1])
    end

    return self
end

function Dropdown:_selectedSet()    
local set = {}
    local value = self._value

    if type(value) == "table" then
        for _, optionName in value do
            set[optionName] = true
        end
    elseif type(value) == "string" then
        set[value] = true
    end

    return set
end

function Dropdown:_choose(optionName)
    if not self._isMulti then
        self:SetValue(optionName)
        DropdownFrame.close()
        return
    end

    local list = table.clone(self._value or {})
    local index = table.find(list, optionName)

    if index then
        if #list <= self._minimumSelected then
            return
        end

        table.remove(list, index)
    else
        if #list >= self._maximumSelected then
            return
        end

        table.insert(list, optionName)
    end

    self:SetValue(list)
    DropdownFrame.refresh(self, self:_selectedSet())
end

function Dropdown:SetValueInternal(value, shouldAnimate)
    local text

    if type(value) == "table" then
        if #value == 0 then
            text = "None"
        elseif #value <= 2 then
            text = table.concat(value, ", ")
        else
            text = #value .. " selected"
        end
    else
        text = tostring(value or "None")
    end

    self._references.boxLabel.Text = text
    self:SetSelected(type(value) == "string" or (type(value) == "table" and #value > 0), shouldAnimate)

    if DropdownFrame.isOwnedBy(self) then
        DropdownFrame.refresh(self, self:_selectedSet())
    end
end

function Dropdown:SetSelectedInternal(isSelected, shouldAnimate)
    local references = self._references
    local newProperties = isSelected and DropdownProperties.selected or DropdownProperties.unselected
    local oldProperties = isSelected and DropdownProperties.unselected or DropdownProperties.selected

    for referenceName, themeProperty in newProperties do
        applyProperty(
            references[referenceName],
            { themeProperty, oldProperties[referenceName] },
            isSelected and "buttonActivate" or "buttonDeactivate",
            shouldAnimate
        )
    end
end

return Dropdown
end function __DARKLUA_BUNDLE_MODULES.L()local v=__DARKLUA_BUNDLE_MODULES.cache.L if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.L=v end return v.c end end do local function __modImpl()




local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local BaseElement = __DARKLUA_BUNDLE_MODULES.F()
local Clickable = __DARKLUA_BUNDLE_MODULES.x()
local Hoverable = __DARKLUA_BUNDLE_MODULES.w()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local runStyle = Animation.runStyle

local Button = {}
Button.__index = Button
setmetatable(Button, { __index = BaseElement })

function Button.new(properties)
    properties.height = properties.height or 20
    properties.containerWidth = 1
    properties.noTextHoverEffect = true

    local self = BaseElement.new(properties)
    setmetatable(self, Button)

    local references = self._references
    local maid = self._maid

    
    references.textLabel.Visible = false

    references.button = createInstance("TextButton", {
        FontFace = "Menu-Semibold",
        Text = properties.text or "Button",
        TextSize = 13,
        Size = UDim2.new(1, 0, 1, -2),
        Position = UDim2.new(0, 0, 0, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        ZIndex = 1,
    }, references.elementContainer, { "ButtonBackground", "ButtonText" })

    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, references.button)

    references.buttonBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.button, "ButtonBorder")

    local hoverable = maid:GiveTask(Hoverable.new(references.button))

    self:AddHoverCallback(function()
        runStyle("buttonHover", references.buttonBorder, { Color = getThemeColor("ButtonBorderHover") })
    end, hoverable)

    self:AddLeaveCallback(function()
        runStyle("buttonLeave", references.buttonBorder, { Color = getThemeColor("ButtonBorder") })
    end, hoverable)

    local clickable = maid:GiveTask(Clickable.new({ references.button }))
    self._clickable = clickable
    self._callback = properties.callback

    maid:GiveTask(clickable.onRelease:Connect(function()
        if self._locked then
            return
        end

        
        references.buttonBorder.Color = getThemeColor("ElementBorderSelected")
        runStyle("buttonDeactivate", references.buttonBorder, { Color = getThemeColor("ButtonBorderHover") })

        self.onChanged:Fire()

        local callback = self._callback
        if callback then
            local ok, err = pcall(callback)
            if not ok then
                warn("[Menu] button '" .. tostring(properties.text) .. "' failed: " .. tostring(err))
            end
        end
    end))

    return self
end

function Button:SetCallback(callback)
    self._callback = callback
end

function Button:SetText(text)
    self._references.button.Text = text
end

return Button
end function __DARKLUA_BUNDLE_MODULES.M()local v=__DARKLUA_BUNDLE_MODULES.cache.M if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.M=v end return v.c end end do local function __modImpl()




local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local BaseElement = __DARKLUA_BUNDLE_MODULES.F()
local Animation = __DARKLUA_BUNDLE_MODULES.j()

local createInstance = ThemedInstances.createInstance
local getThemeColor = ThemeService.getThemeColor
local runStyle = Animation.runStyle

local Input = {}
Input.__index = Input
setmetatable(Input, { __index = BaseElement })

function Input.new(properties)
    properties.height = properties.height or 18

    local self = BaseElement.new(properties)
    setmetatable(self, Input)

    local references = self._references
    local maid = self._maid

    references.inputBox = createInstance("TextBox", {
        FontFace = "Menu-Bold",
        Text = "",
        PlaceholderText = properties.placeholder or "",
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ClearTextOnFocus = false,
        Size = UDim2.new(1, 0, 1, -2),
        Position = UDim2.new(0, 0, 0, 1),
        BorderSizePixel = 0,
        ZIndex = 1,
    }, references.elementContainer, { "InputBackground", "InputText", "InputPlaceholder" })

    createInstance("UICorner", { CornerRadius = UDim.new(0.25, 0) }, references.inputBox)
    createInstance("UIPadding", {
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6),
    }, references.inputBox)

    references.inputBorder = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, references.inputBox, "InputBorder")

    maid:GiveTask(references.inputBox.Focused:Connect(function()
        runStyle("buttonActivate", references.inputBorder, { Color = getThemeColor("InputBorderFocused") })
    end))

    maid:GiveTask(references.inputBox.FocusLost:Connect(function()
        runStyle("buttonDeactivate", references.inputBorder, { Color = getThemeColor("InputBorder") })
        self:SetValue(references.inputBox.Text)
        
        references.inputBox.Text = self._value or ""
    end))

    self:BindFlag({ kind = "string", maxLength = properties.maxLength or 60 }, properties.defaultValue or "")

    return self
end

function Input:SetValueInternal(value, _shouldAnimate)
    local box = self._references.inputBox
    if box.Text ~= value then
        box.Text = value
    end

    self:SetSelected(value ~= "", false)
end

return Input
end function __DARKLUA_BUNDLE_MODULES.N()local v=__DARKLUA_BUNDLE_MODULES.cache.N if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.N=v end return v.c end end do local function __modImpl()



local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local HudObjectComponent = __DARKLUA_BUNDLE_MODULES.y()
local Signal = __DARKLUA_BUNDLE_MODULES.m()

local createInstance = ThemedInstances.createInstance

local Label = {}
Label.__index = Label
setmetatable(Label, { __index = HudObjectComponent })

function Label.new(properties)
    local holderFrame = createInstance("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        ZIndex = 15,
    })

    local self = HudObjectComponent.new({ holderFrame = holderFrame })
    setmetatable(self, Label)

    self.onChanged = self._maid:GiveTask(Signal.new())

    self._references.textLabel = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = properties.text or "",
        TextSize = 12,
        TextWrapped = true,
        RichText = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, holderFrame, "LabelText")

    return self
end

function Label:SetText(text)
    self._references.textLabel.Text = text
end

return Label
end function __DARKLUA_BUNDLE_MODULES.O()local v=__DARKLUA_BUNDLE_MODULES.cache.O if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.O=v end return v.c end end do local function __modImpl()




local ComponentRegistry = {
    _components = {
        Window = __DARKLUA_BUNDLE_MODULES.v(),
        TabButton = __DARKLUA_BUNDLE_MODULES.A(),
        SubsectionButton = __DARKLUA_BUNDLE_MODULES.B(),
        Toggle = __DARKLUA_BUNDLE_MODULES.G(),
        Slider = __DARKLUA_BUNDLE_MODULES.I(),
        Dropdown = __DARKLUA_BUNDLE_MODULES.L(),
        Button = __DARKLUA_BUNDLE_MODULES.M(),
        Input = __DARKLUA_BUNDLE_MODULES.N(),
        Label = __DARKLUA_BUNDLE_MODULES.O(),
    } ,
}

return ComponentRegistry
end function __DARKLUA_BUNDLE_MODULES.P()local v=__DARKLUA_BUNDLE_MODULES.cache.P if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.P=v end return v.c end end do local function __modImpl()




local ComponentRegistry = __DARKLUA_BUNDLE_MODULES.P()

local BuilderService = {}

function BuilderService.createUIObject(objectType, properties)    
local component = ComponentRegistry._components[objectType]
    if not component then
        error("unknown menu element type '" .. tostring(objectType) .. "'", 2)
    end

    return component.new(properties)
end

return BuilderService
end function __DARKLUA_BUNDLE_MODULES.Q()local v=__DARKLUA_BUNDLE_MODULES.cache.Q if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Q=v end return v.c end end do local function __modImpl()





local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local BuilderService = __DARKLUA_BUNDLE_MODULES.Q()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local createInstance = ThemedInstances.createInstance

local MainWindowSubsection = {}
MainWindowSubsection.__index = MainWindowSubsection

function MainWindowSubsection.new(properties)
    local references = {}

    references.elementHolder = createInstance("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, properties.parent)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 5),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.elementHolder)

    local self = setmetatable({
        _references = references,
        _isSelected = false,
        _elements = {},
        _elementsOrdered = {},
        _subsectionButton = properties.subsectionButton,
        _maid = Maid.new(),
    }, MainWindowSubsection)

    self._maid:GiveTask(references.elementHolder)

    return self
end

function MainWindowSubsection:Select()
    if self._isSelected then
        return
    end

    self._isSelected = true
    self._references.elementHolder.Visible = true
    self._subsectionButton:SetSelected(true)
end

function MainWindowSubsection:Unselect()
    if not self._isSelected then
        return
    end

    self._isSelected = false
    self._references.elementHolder.Visible = false
    self._subsectionButton:SetSelected(false)
end

function MainWindowSubsection:CreateElement(properties)
    local elementProperties = table.clone(properties.elementProperties or {})
    elementProperties.text = elementProperties.text or properties.title

    local element = BuilderService.createUIObject(properties.element, elementProperties)

    local order = #self._elementsOrdered + 1
    element.holderFrame.LayoutOrder = order
    element.holderFrame.Parent = self._references.elementHolder

    self._elementsOrdered[order] = element
    self._elements[properties.title or tostring(order)] = element
    self._maid:GiveTask(element)

    return element
end

function MainWindowSubsection:Destroy()
    self._maid:DoCleaning()
end

return MainWindowSubsection
end function __DARKLUA_BUNDLE_MODULES.R()local v=__DARKLUA_BUNDLE_MODULES.cache.R if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.R=v end return v.c end end do local function __modImpl()







local MainWindowSubsection = __DARKLUA_BUNDLE_MODULES.R()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local BuilderService = __DARKLUA_BUNDLE_MODULES.Q()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local createInstance = ThemedInstances.createInstance

local LAYOUT_TIMEOUT = 2

local MainWindowSection = {}
MainWindowSection.__index = MainWindowSection

function MainWindowSection.new(properties)
    local references = {}

    references.holderFrame = createInstance("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        LayoutOrder = properties.layoutOrder or 0,
        ZIndex = 1,
    }, nil, "SectionBorder")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.holderFrame)
    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 1),
        PaddingBottom = UDim.new(0, 1),
        PaddingLeft = UDim.new(0, 1),
        PaddingRight = UDim.new(0, 1),
    }, references.holderFrame)

    references.inside = createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, references.holderFrame, "SectionBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.inside)

    references.header = createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        ZIndex = 2,
        BorderSizePixel = 0,
    }, references.inside, "SectionHeaderBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.header)

    
    createInstance("Frame", {
        Size = UDim2.new(1, 0, 0.5, 0),
        Position = UDim2.new(0, 0, 0.5, 0),
        ZIndex = 1,
        BorderSizePixel = 0,
    }, references.header, "SectionHeaderBackground")

    createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        ZIndex = 4,
        BorderSizePixel = 0,
    }, references.header, "SectionBorder")

    if properties.image then
        createInstance("ImageLabel", {
            Size = UDim2.new(0, 11, 0, 11),
            AnchorPoint = Vector2.new(0, 0.5),
            Image = properties.image,
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 7, 0.5, 0),
            ZIndex = 4,
            BorderSizePixel = 0,
        }, references.header, "SectionHeaderImage")
    end

    createInstance("Frame", {
        Size = UDim2.new(0, 1, 0, 5),
        Position = UDim2.new(0, 12, 0, 18),
        ZIndex = 4,
        BorderSizePixel = 0,
    }, references.header, "SectionHeaderLine")

    references.headerBottomLine = createInstance("Frame", {
        Size = UDim2.new(0, 54, 0, 1),
        Position = UDim2.new(0, 13, 0, 22),
        ZIndex = 4,
        BorderSizePixel = 0,
    }, references.header, "SectionHeaderLine")

    references.subsectionHolder = createInstance("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 21, 0, 0),
        Size = UDim2.new(1, -30, 0, 24),
        BorderSizePixel = 0,
        ZIndex = 4,
    }, references.header)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Horizontal,
    }, references.subsectionHolder)

    references.body = createInstance("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 30),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, references.inside)

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 7),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 9),
    }, references.body)

    local self = setmetatable({
        _references = references,
        _subsections = {},
        _subsectionsOrdered = {},
        _selectedSubsection = nil,
        _maid = Maid.new(),
    }, MainWindowSection)

    self._maid:GiveTask(references.holderFrame)

    return self
end

function MainWindowSection:SetSelectedSubsection(subsection)
    local last = self._selectedSubsection
    if last == subsection then
        return
    end

    if last then
        last:Unselect()
    end

    subsection:Select()
    self._selectedSubsection = subsection

    local button = subsection._subsectionButton.holderFrame
    local started = os.clock()

    while button.AbsoluteSize.X == 0 and os.clock() - started < LAYOUT_TIMEOUT do
        task.wait()
    end

    local bottomLine = self._references.headerBottomLine
    local width = (button.AbsolutePosition.X - bottomLine.AbsolutePosition.X) + 4 + button.AbsoluteSize.X

    Animation.runStyle("sectionLine", bottomLine, { Size = UDim2.new(0, math.max(width, 8), 0, 1) })
end

function MainWindowSection:CreateSubsection(properties)
    local button = BuilderService.createUIObject("SubsectionButton", { title = properties.title })
    button.holderFrame.LayoutOrder = #self._subsectionsOrdered + 1
    button.holderFrame.Parent = self._references.subsectionHolder
    self._maid:GiveTask(button)

    local subsection = MainWindowSubsection.new({
        subsectionButton = button,
        parent = self._references.body,
    })
    self._maid:GiveTask(subsection)

    local isFirst = #self._subsectionsOrdered == 0

    self._subsections[properties.title] = subsection
    table.insert(self._subsectionsOrdered, subsection)

    self._maid:GiveTask(button._clickable.onRelease:Connect(function()
        self:SetSelectedSubsection(subsection)
    end))

    if isFirst then
        task.spawn(self.SetSelectedSubsection, self, subsection)
    end

    return subsection
end

function MainWindowSection:Destroy()
    self._maid:DoCleaning()
end

return MainWindowSection
end function __DARKLUA_BUNDLE_MODULES.S()local v=__DARKLUA_BUNDLE_MODULES.cache.S if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.S=v end return v.c end end do local function __modImpl()





local MainWindowSection = __DARKLUA_BUNDLE_MODULES.S()
local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local createInstance = ThemedInstances.createInstance

local MainWindowTab = {}
MainWindowTab.__index = MainWindowTab

local function createColumn(parent, isRight)    
local column = createInstance("Frame", {
        AnchorPoint = Vector2.new(isRight and 1 or 0, 0),
        Position = UDim2.new(isRight and 1 or 0, 0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 1,
    }, parent)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 10),
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, column)

    return column
end

function MainWindowTab.new(properties)
    local references = {}

    references.tabFrame = createInstance("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 9, 0, 51),
        Size = UDim2.new(1, -18, 1, -53),
        ZIndex = 12,
        Visible = false,
    })

    references.sectionContainer = createInstance("ScrollingFrame", {
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.Never,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Selectable = false,
        BorderSizePixel = 0,
        ZIndex = 1,
    }, references.tabFrame, "DropdownOptionScrollBar")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 6),
    }, references.sectionContainer)

    references.left = createColumn(references.sectionContainer, false)
    references.right = createColumn(references.sectionContainer, true)

    local self = setmetatable({
        _tabButton = properties.tabButton,
        _isVisible = false,
        _references = references,
        _sections = {},
        _sectionsOrdered = {},
        _maid = Maid.new(),
    }, MainWindowTab)

    self._maid:GiveTask(references.tabFrame)

    return self
end

function MainWindowTab:Select()
    if self._isVisible then
        return
    end

    self._isVisible = true
    self._references.tabFrame.Visible = true
    self._tabButton:SetSelected(true)
end

function MainWindowTab:Unselect()
    if not self._isVisible then
        return
    end

    self._isVisible = false
    self._references.tabFrame.Visible = false
    self._tabButton:SetSelected(false)
end

function MainWindowTab:CreateSection(properties)
    local index = #self._sectionsOrdered + 1
    local side = properties.side or (index % 2 == 1 and "left" or "right")

    local section = MainWindowSection.new({
        title = properties.title,
        image = properties.image,
        layoutOrder = index,
    })

    section._references.holderFrame.Parent = side == "right" and self._references.right or self._references.left

    self._sections[properties.title] = section
    self._sectionsOrdered[index] = section
    self._maid:GiveTask(section)

    return section
end

function MainWindowTab:Destroy()
    self._maid:DoCleaning()
end

return MainWindowTab
end function __DARKLUA_BUNDLE_MODULES.T()local v=__DARKLUA_BUNDLE_MODULES.cache.T if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.T=v end return v.c end end do local function __modImpl()








local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local BuilderService = __DARKLUA_BUNDLE_MODULES.Q()
local MainWindowTab = __DARKLUA_BUNDLE_MODULES.T()
local Window = __DARKLUA_BUNDLE_MODULES.v()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local createInstance = ThemedInstances.createInstance
local runStyle = Animation.runStyle

local MainWindow = {}
MainWindow.__index = MainWindow
setmetatable(MainWindow, { __index = Window })

function MainWindow.init(properties)
    local window = BuilderService.createUIObject("Window", {
        isDraggable = true,
        windowTitle = properties.windowTitle,
        subTitle = properties.subTitle,
        size = UDim2.fromOffset(560, 420),
        position = UDim2.new(0.5, -280, 0.5, -210),
    })
    setmetatable(window, MainWindow)

    local references = window._references

    window._tabs = {}
    window._tabsOrdered = {}
    window._selectedTab = nil
    window._tabMaid = window._maid:GiveTask(Maid.new())

    references.topRight = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BorderSizePixel = 0,
        Position = UDim2.new(1, -10, 0, 10),
        Size = UDim2.new(0, 0, 0, 30),
        ZIndex = 1,
        AutomaticSize = Enum.AutomaticSize.X,
    }, references.holderFrame, "WindowRightHeaderBackground")

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.topRight)
    createInstance("UIStroke", {}, references.topRight, "WindowRightHeaderBorder")

    references.tabSlider = createInstance("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 1, 0),
        ZIndex = 14,
    }, nil, "TabButtonSlideBackground")

    createInstance("UIStroke", {}, references.tabSlider, "TabButtonSlideBorder")
    createInstance("UICorner", { CornerRadius = UDim.new(0, 4) }, references.tabSlider)

    references.tabContainer = createInstance("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 2),
        Size = UDim2.new(0, 0, 1, -4),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X,
    }, references.topRight)

    createInstance("UIListLayout", {
        VerticalAlignment = Enum.VerticalAlignment.Center,
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, references.tabContainer)

    createInstance("UIPadding", {
        PaddingRight = UDim.new(0, 2),
        PaddingLeft = UDim.new(0, 2),
    }, references.tabContainer)

    for _, tabProperties in properties.tabs or {} do
        local tab = window:CreateTab(tabProperties)

        for _, sectionProperties in tabProperties.sections or {} do
            local section = tab:CreateSection(sectionProperties)

            for _, subsectionProperties in sectionProperties.subsections or {} do
                local subsection = section:CreateSubsection(subsectionProperties)

                for _, elementProperties in subsectionProperties.elements or {} do
                    subsection:CreateElement(elementProperties)
                end
            end
        end
    end

    return window
end

function MainWindow:CreateTab(properties)
    local tabButton = BuilderService.createUIObject("TabButton", {
        title = properties.title,
        image = properties.image,
    })

    local order = #self._tabsOrdered + 1
    tabButton.holderFrame.LayoutOrder = order
    tabButton.holderFrame.Parent = self._references.tabContainer
    self._tabMaid:GiveTask(tabButton)

    local tab = MainWindowTab.new({ tabButton = tabButton })
    tab._references.tabFrame.Parent = self._references.holderFrame
    self._tabMaid:GiveTask(tab)

    self._tabs[properties.title] = tab
    self._tabsOrdered[order] = tab

    if order == 1 then
        self:SetSelectedTab(properties.title)
    end

    self._tabMaid:GiveTask(tabButton._clickable.onRelease:Connect(function()
        self:SetSelectedTab(properties.title)
    end))

    return tab
end

function MainWindow:SetSelectedTab(tabName)
    local tab = self._tabs[tabName]
    if not tab or tab == self._selectedTab then
        return
    end

    local lastTab = self._selectedTab
    if lastTab then
        lastTab:Unselect()
    end

    tab:Select()
    self._selectedTab = tab

    local references = self._references
    local tabSlider = references.tabSlider
    local buttonFrame = tab._tabButton.holderFrame

    if not tabSlider.Parent then
        tabSlider.Parent = buttonFrame
        tabSlider.Position = UDim2.new(0, 0, 0, 0)
        return
    end

    local tabFrame = tab._references.tabFrame
    tabFrame.Position = UDim2.new(0, 9, 0, 43)
    runStyle("tabDrop", tabFrame, { Position = UDim2.new(0, 9, 0, 51) })

    
    local lastAbsolute = tabSlider.AbsolutePosition
    tabSlider.Parent = buttonFrame
    tabSlider.Position = UDim2.new(0, lastAbsolute.X - buttonFrame.AbsolutePosition.X, 0, 0)

    runStyle("tabSlide", tabSlider, { Position = UDim2.new(0, 0, 0, 0) })
end

function MainWindow:GetTabNames()    
local names = {}
    for index, tab in self._tabsOrdered do
        names[index] = tab._tabButton._references.buttonText.Text
    end

    return names
end

return MainWindow
end function __DARKLUA_BUNDLE_MODULES.U()local v=__DARKLUA_BUNDLE_MODULES.cache.U if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.U=v end return v.c end end do local function __modImpl()



local Signal = __DARKLUA_BUNDLE_MODULES.m()

local InternalKeybind = {}
InternalKeybind.__index = InternalKeybind










function InternalKeybind.new(properties)    
return setmetatable({
        _keybindName = properties.name or "Unknown Keybind",
        _keyCode = properties.keyCode or Enum.KeyCode.Unknown,
        _onTriggered = Signal.new(),
    }, InternalKeybind)
end

function InternalKeybind.trigger(self)
    self._onTriggered:Fire()
end

return InternalKeybind
end function __DARKLUA_BUNDLE_MODULES.V()local v=__DARKLUA_BUNDLE_MODULES.cache.V if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.V=v end return v.c end end do local function __modImpl()





local InternalKeybind = __DARKLUA_BUNDLE_MODULES.V()
local InputManager = __DARKLUA_BUNDLE_MODULES.r()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local UserInputService = Env.service("UserInputService")






local SAME_PRESS_WINDOW = 0.05

local KeybindService = {
    _binds = {} ,
    _lastPressed = {} ,
    _maid = Maid.new(),
}

local binds = KeybindService._binds
local lastPressed = KeybindService._lastPressed

local function attach(bind)
    local holder = binds[bind._keyCode]
    if not holder then
        holder = {}
        binds[bind._keyCode] = holder
    end

    holder[bind._keybindName] = bind
end

local function detach(bind)
    local holder = binds[bind._keyCode]
    if not holder then
        return
    end

    holder[bind._keybindName] = nil
    if next(holder) == nil then
        binds[bind._keyCode] = nil
    end
end

function KeybindService.init()
    KeybindService._maid:GiveTask(InputManager.onInputBegan:Connect(function(input)
        if UserInputService:GetFocusedTextBox() ~= nil then
            return
        end

        local keyCode = input.KeyCode
        local holder = binds[keyCode]
        if not holder then
            return
        end

        local now = os.clock()
        local last = lastPressed[keyCode]
        if last and now - last < SAME_PRESS_WINDOW then
            return
        end
        lastPressed[keyCode] = now

        for _, bind in holder do
            bind:trigger()
        end
    end))
end

function KeybindService.createInternalBind(properties)    
local bind = InternalKeybind.new(properties)
    attach(bind)

    return bind
end

function KeybindService.setKeyCode(bind, keyCode)
    detach(bind)
    bind._keyCode = keyCode
    attach(bind)
end

function KeybindService.removeBind(bind)
    detach(bind)
    bind._onTriggered:DisconnectAll()
end

function KeybindService.unload()
    KeybindService._maid:DoCleaning()
    table.clear(lastPressed)

    for keyCode, holder in binds do
        for _, bind in holder do
            bind._onTriggered:DisconnectAll()
        end
        binds[keyCode] = nil
    end
end

return KeybindService
end function __DARKLUA_BUNDLE_MODULES.W()local v=__DARKLUA_BUNDLE_MODULES.cache.W if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.W=v end return v.c end end do local function __modImpl()



local InputManager = __DARKLUA_BUNDLE_MODULES.r()
local DropdownFrame = __DARKLUA_BUNDLE_MODULES.K()
local Signal = __DARKLUA_BUNDLE_MODULES.m()

local HudService = {
    onVisibilityChanged = Signal.new(),
    _hudObjects = {} ,
    _screenGui = nil ,
    _isOpen = false,
}

function HudService.init(properties)
    HudService._screenGui = properties.screenGui
    InputManager.stopListening()
end

function HudService.addHudObject(name, hudObject)
    HudService._hudObjects[name] = hudObject
    hudObject._holderFrame.Parent = HudService._screenGui
end

function HudService.openHud()
    if HudService._isOpen then
        return
    end

    HudService._isOpen = true

    for _, hudObject in HudService._hudObjects do
        hudObject:show()
    end

    InputManager.listen()
    HudService.onVisibilityChanged:Fire(true)
end

function HudService.closeHud()
    if not HudService._isOpen then
        return
    end

    HudService._isOpen = false
    DropdownFrame.close()

    for _, hudObject in HudService._hudObjects do
        hudObject:hide()
    end

    InputManager.stopListening()
    HudService.onVisibilityChanged:Fire(false)
end

function HudService.toggleHud()
    if HudService._isOpen then
        HudService.closeHud()
    else
        HudService.openHud()
    end
end

function HudService.unload()
    for name, hudObject in HudService._hudObjects do
        hudObject:Destroy()
        HudService._hudObjects[name] = nil
    end

    HudService._isOpen = false
    HudService._screenGui = nil
    HudService.onVisibilityChanged:DisconnectAll()
    InputManager.unload()
end

return HudService
end function __DARKLUA_BUNDLE_MODULES.X()local v=__DARKLUA_BUNDLE_MODULES.cache.X if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.X=v end return v.c end end do local function __modImpl()





local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local createInstance = ThemedInstances.createInstance

local MAX_VISIBLE = 5
local DEFAULT_DURATION = 3.5
local WIDTH = 290

local ACCENTS = {
    info = "NotificationAccentInfo",
    success = "NotificationAccentSuccess",
    warn = "NotificationAccentWarn",
    error = "NotificationAccentError",
}










local NotificationService = {
    _container = nil ,
    _active = {} ,
    _enabled = true,
    _order = 0,
    _maid = Maid.new(),
}

function NotificationService.init(screenGui)
    local container = createInstance("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, WIDTH, 1, -32),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 200,
    }, screenGui)

    createInstance("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, container)

    NotificationService._container = container
    NotificationService._maid:GiveTask(container)
end


function NotificationService.setEnabled(enabled)
    NotificationService._enabled = enabled
end

local function dismiss(entry)
    if entry.dismissed then
        return
    end

    entry.dismissed = true

    local index = table.find(NotificationService._active, entry)
    if index then
        table.remove(NotificationService._active, index)
    end

    Animation.runStyle("notificationOut", entry.frame, { BackgroundTransparency = 1 })
    Animation.runStyle("notificationOut", entry.label, { TextTransparency = 1 })
    Animation.runStyle("notificationOut", entry.stroke, { Transparency = 1 }, function()
        entry.maid:DoCleaning()
    end)
end

function NotificationService.notify(text, options)
    local container = NotificationService._container
    local kind = options and options.kind or "info"

    if not container then
        print("[notify] " .. text)
        return
    end

    if not NotificationService._enabled and kind ~= "error" then
        return
    end

    NotificationService._order += 1

    local maid = Maid.new()
    local userId = options and options.userId

    local frame = createInstance("Frame", {
        Size = UDim2.new(0, WIDTH, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = NotificationService._order,
        ZIndex = 1,
    }, nil, "NotificationBackground")
    maid:GiveTask(frame)

    createInstance("UICorner", { CornerRadius = UDim.new(0, 5) }, frame)

    local stroke = createInstance("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Transparency = 1,
    }, frame, "NotificationBorder")

    createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 14),
        PaddingRight = UDim.new(0, 10),
    }, frame)

    local accentProperty = ACCENTS[kind] or ACCENTS.info
    local accent = createInstance("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -8, 0.5, 0),
        Size = UDim2.new(0, 2, 1, 0),
        BorderSizePixel = 0,
        ZIndex = 2,
    }, frame, accentProperty)

    local textOffset = 0
    if userId then
        textOffset = 30

        createInstance("ImageLabel", {
            Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=48&h=48"):format(userId),
            Size = UDim2.fromOffset(24, 24),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, frame)
    end

    local label = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = text,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, textOffset, 0, 0),
        Size = UDim2.new(1, -textOffset, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 2,
    }, frame, "NotificationText")

    frame.Parent = container

    local entry = { frame = frame, label = label, stroke = stroke, maid = maid, dismissed = false }
    table.insert(NotificationService._active, entry)
    NotificationService._maid:GiveTask(maid)

    while #NotificationService._active > MAX_VISIBLE do
        dismiss(NotificationService._active[1])
    end

    Animation.runStyle("notificationIn", frame, { BackgroundTransparency = 0.05 })
    Animation.runStyle("notificationIn", label, { TextTransparency = 0 })
    Animation.runStyle("notificationIn", stroke, { Transparency = 0 })

    local duration = options and options.duration or DEFAULT_DURATION
    maid:GiveTask(task.delay(duration, dismiss, entry))

    
    maid:GiveTask(function()
        ThemeService.unlinkInstance(frame, "NotificationBackground")
        ThemeService.unlinkInstance(label, "NotificationText")
        ThemeService.unlinkInstance(stroke, "NotificationBorder")
        ThemeService.unlinkInstance(accent, accentProperty)
    end)
end

function NotificationService.unload()
    table.clear(NotificationService._active)
    NotificationService._maid:DoCleaning()
    NotificationService._container = nil
end

return NotificationService
end function __DARKLUA_BUNDLE_MODULES.Y()local v=__DARKLUA_BUNDLE_MODULES.cache.Y if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Y=v end return v.c end end do local function __modImpl()









local ThemedInstances = __DARKLUA_BUNDLE_MODULES.q()
local KeybindService = __DARKLUA_BUNDLE_MODULES.W()
local NotificationService = __DARKLUA_BUNDLE_MODULES.Y()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local UserInputService = Env.service("UserInputService")

local createInstance = ThemedInstances.createInstance

local HISTORY_LIMIT = 30
local OPEN_KEY = Enum.KeyCode.Quote

local CommandBar = {
    isOpen = false,
    _registry = nil ,
    _references = {} ,
    _history = {} ,
    _historyIndex = 0,
    _maid = Maid.new(),
}

local references = CommandBar._references

local function updateHint()
    local registry = CommandBar._registry
    local text = references.textBox.Text

    if text == "" then
        references.hint.Text = "help - list commands  |  Enter: run  |  Esc: close"
        return
    end

    local suggestions = registry:suggest(text)
    references.hint.Text = #suggestions > 0 and table.concat(suggestions, "   ", 1, math.min(#suggestions, 4)) or "no matching command"
end

local function pushHistory(input)
    local history = CommandBar._history
    if history[#history] ~= input then
        table.insert(history, input)
    end

    while #history > HISTORY_LIMIT do
        table.remove(history, 1)
    end

    CommandBar._historyIndex = #history + 1
end

function CommandBar.init(screenGui, registry)
    CommandBar._registry = registry

    references.holder = createInstance("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 72),
        Size = UDim2.fromOffset(460, 30),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 300,
    }, screenGui, "CommandBarBackground")
    CommandBar._maid:GiveTask(references.holder)

    createInstance("UICorner", { CornerRadius = UDim.new(0, 6) }, references.holder)
    createInstance("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, references.holder, "CommandBarBorder")

    createInstance("TextLabel", {
        FontFace = "Menu-Bold",
        Text = "'",
        TextSize = 15,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(0, 10, 1, 0),
        ZIndex = 1,
    }, references.holder, "CommandBarPrompt")

    references.textBox = createInstance("TextBox", {
        FontFace = "Menu-Semibold",
        Text = "",
        PlaceholderText = "type a command",
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(26, 0),
        Size = UDim2.new(1, -36, 1, 0),
        ZIndex = 1,
    }, references.holder, { "CommandBarText", "CommandBarPlaceholder" })

    references.hint = createInstance("TextLabel", {
        FontFace = "Menu-Semibold",
        Text = "",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 4, 1, 4),
        Size = UDim2.new(1, -8, 0, 16),
        ZIndex = 1,
    }, references.holder, "CommandBarHint")

    local textBox = references.textBox

    CommandBar._maid:GiveTask(textBox:GetPropertyChangedSignal("Text"):Connect(function()
        
        if CommandBar._stripOpenKey and string.sub(textBox.Text, 1, 1) == "'" then
            CommandBar._stripOpenKey = false
            textBox.Text = string.sub(textBox.Text, 2)
            return
        end

        updateHint()
    end))

    CommandBar._maid:GiveTask(textBox.FocusLost:Connect(function(enterPressed)
        local input = textBox.Text

        CommandBar.close()

        if not enterPressed or string.match(input, "^%s*$") then
            return
        end

        pushHistory(input)

        local ok, message = registry:execute(input)
        NotificationService.notify(message, { kind = ok and "info" or "error", duration = ok and 4 or 6 })
    end))

    CommandBar._maid:GiveTask(UserInputService.InputBegan:Connect(function(input)
        if not CommandBar.isOpen or UserInputService:GetFocusedTextBox() ~= textBox then
            return
        end

        local history = CommandBar._history
        if input.KeyCode == Enum.KeyCode.Up and #history > 0 then
            CommandBar._historyIndex = math.max(CommandBar._historyIndex - 1, 1)
            textBox.Text = history[CommandBar._historyIndex]
            textBox.CursorPosition = #textBox.Text + 1
        elseif input.KeyCode == Enum.KeyCode.Down and #history > 0 then
            CommandBar._historyIndex = math.min(CommandBar._historyIndex + 1, #history + 1)
            textBox.Text = history[CommandBar._historyIndex] or ""
            textBox.CursorPosition = #textBox.Text + 1
        end
    end))

    local openBind = KeybindService.createInternalBind({ name = "OpenCommandBar", keyCode = OPEN_KEY })
    CommandBar._maid:GiveTask(function()
        KeybindService.removeBind(openBind)
    end)

    openBind._onTriggered:Connect(function()
        CommandBar.open()
    end)
end

function CommandBar.open()
    if CommandBar.isOpen then
        return
    end

    CommandBar.isOpen = true
    CommandBar._historyIndex = #CommandBar._history + 1

    local holder = references.holder
    local textBox = references.textBox

    textBox.Text = ""
    updateHint()

    holder.Position = UDim2.new(0.5, 0, 0, 64)
    holder.Visible = true
    Animation.runStyle("commandBarIn", holder, { Position = UDim2.new(0.5, 0, 0, 72) })

    CommandBar._stripOpenKey = true

    
    task.defer(function()
        if CommandBar.isOpen then
            textBox:CaptureFocus()
            task.delay(0.2, function()
                CommandBar._stripOpenKey = false
            end)
        end
    end)
end

function CommandBar.close()
    if not CommandBar.isOpen then
        return
    end

    CommandBar.isOpen = false
    CommandBar._stripOpenKey = false
    references.holder.Visible = false

    if UserInputService:GetFocusedTextBox() == references.textBox then
        references.textBox:ReleaseFocus()
    end
end

function CommandBar.unload()
    CommandBar.isOpen = false
    CommandBar._maid:DoCleaning()
    table.clear(references)
end

return CommandBar
end function __DARKLUA_BUNDLE_MODULES.Z()local v=__DARKLUA_BUNDLE_MODULES.cache.Z if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Z=v end return v.c end end do local function __modImpl()








local MainWindow = __DARKLUA_BUNDLE_MODULES.U()
local KeybindService = __DARKLUA_BUNDLE_MODULES.W()
local ThemeService = __DARKLUA_BUNDLE_MODULES.n()
local HudService = __DARKLUA_BUNDLE_MODULES.X()
local DropdownFrame = __DARKLUA_BUNDLE_MODULES.K()
local NotificationService = __DARKLUA_BUNDLE_MODULES.Y()
local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local CommandBar = __DARKLUA_BUNDLE_MODULES.Z()
local ProjectInfo = __DARKLUA_BUNDLE_MODULES.a()
local Instances = __DARKLUA_BUNDLE_MODULES.p()
local Animation = __DARKLUA_BUNDLE_MODULES.j()
local Camera = __DARKLUA_BUNDLE_MODULES.s()
local Env = __DARKLUA_BUNDLE_MODULES.c()






local Menu = {
    
    MENU_KEYS = { "RightShift", "LeftAlt", "Insert", "End", "Home", "Delete", "F1", "F2" },
    _screenGui = nil ,
    _mainWindow = nil ,
    _menuBind = nil ,
}

function Menu.init(menuConfig, commandRegistry)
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

function Menu.isOpen()    
return HudService._isOpen
end

function Menu.toggle()
    HudService.toggleHud()
end

function Menu.setTab(tabName)    
local window = Menu._mainWindow
    if not window then
        return false, "the menu is not loaded"
    end

    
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

function Menu.getTabNames()    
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
end function __DARKLUA_BUNDLE_MODULES._()local v=__DARKLUA_BUNDLE_MODULES.cache._ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache._=v end return v.c end end do local function __modImpl()






local FlagValidator = __DARKLUA_BUNDLE_MODULES.D()







local FORMAT = "juju-local-config"
local VERSION = 1
local NAME_MAX_LENGTH = 40

local ConfigCodec = {
    FORMAT = FORMAT,
    VERSION = VERSION,
}


function ConfigCodec.sanitiseName(name)    
local trimmed = string.gsub(name, "^%s*(.-)%s*$", "%1")

    if trimmed == "" then
        return nil, "config name is empty"
    end

    if #trimmed > NAME_MAX_LENGTH then
        return nil, "config name is longer than " .. NAME_MAX_LENGTH .. " characters"
    end

    if string.find(trimmed, "[^%w _%-]") then
        return nil, "config names may only use letters, digits, spaces, '_' and '-'"
    end

    return trimmed, nil
end

function ConfigCodec.encode(values, metas)    
local flags = {}

    for flag, value in values do
        if metas[flag] then
            flags[flag] = FlagValidator.copy(value)
        end
    end

    return {
        format = FORMAT,
        version = VERSION,
        flags = flags,
    }
end


function ConfigCodec.decode(document, metas)    
if type(document) ~= "table" then
        return nil, "config is not a JSON object"
    end

    if document.format ~= FORMAT then
        return nil, "not a " .. FORMAT .. " file"
    end

    if type(document.version) ~= "number" or document.version > VERSION then
        return nil, "unsupported config version " .. tostring(document.version)
    end

    if type(document.flags) ~= "table" then
        return nil, "config has no flags table"
    end

    local result = {}
    local warnings = {}

    for flag, value in document.flags do
        if type(flag) ~= "string" then
            continue
        end

        local meta = metas[flag]
        if not meta then
            table.insert(warnings, "ignored unknown flag '" .. flag .. "'")
            continue
        end

        local ok, normalised = FlagValidator.normalise(meta, value)
        if ok then
            result[flag] = normalised
        else
            table.insert(warnings, ("ignored '%s': %s"):format(flag, tostring(normalised)))
        end
    end

    table.sort(warnings)

    return result, warnings
end

return ConfigCodec
end function __DARKLUA_BUNDLE_MODULES.aa()local v=__DARKLUA_BUNDLE_MODULES.cache.aa if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aa=v end return v.c end end do local function __modImpl()





local ConfigCodec = __DARKLUA_BUNDLE_MODULES.aa()
local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local ProjectInfo = __DARKLUA_BUNDLE_MODULES.a()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local HttpService = Env.service("HttpService")

local ConfigService = {}

local function pathFor(name)    
return ProjectInfo.configFolder .. "/" .. name .. ".json"
end

local function requireFileSystem()    
if not Env.fileSystem.available then
        return false, "configs need writefile/readfile/isfile/makefolder, which this executor does not provide"
    end

    if not Env.makeFolderPath(ProjectInfo.configFolder) then
        return false, "could not create " .. ProjectInfo.configFolder
    end

    return true, nil
end

function ConfigService.save(rawName)    
local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError     
end

    local ready, fsError = requireFileSystem()
    if not ready then
        return false, fsError     
end

    local document = ConfigCodec.encode(FlagService.snapshot(), FlagService.metaTable())
    local okEncode, json = pcall(HttpService.JSONEncode, HttpService, document)
    if not okEncode then
        return false, "could not encode config: " .. tostring(json)
    end

    local written, writeError = Env.writeFile(pathFor(name), json)
    if not written then
        return false, writeError     
end

    return true, "saved config '" .. name .. "'"
end

function ConfigService.load(rawName)    
local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError     
end

    local ready, fsError = requireFileSystem()
    if not ready then
        return false, fsError     
end

    local path = pathFor(name)
    if not Env.isFile(path) then
        return false, "no config named '" .. name .. "'"
    end

    local json, readError = Env.readFile(path)
    if not json then
        return false, readError     
end

    local okDecode, document = pcall(HttpService.JSONDecode, HttpService, json)
    if not okDecode then
        return false, "config '" .. name .. "' is not valid JSON"
    end

    local values, warnings = ConfigCodec.decode(document, FlagService.metaTable())
    if not values then
        return false, "config '" .. name .. "': " .. tostring(warnings)
    end

    local applied = 0
    for flag, value in values do
        if FlagService.set(flag, value, "config") then
            applied += 1
        end
    end

    local message = ("loaded config '%s' (%d settings)"):format(name, applied)
    if #warnings > 0 then
        message ..= "; " .. #warnings .. " skipped: " .. table.concat(warnings, "; ")
    end

    return true, message
end

function ConfigService.delete(rawName)    
local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError     
end

    local path = pathFor(name)
    if not Env.isFile(path) then
        return false, "no config named '" .. name .. "'"
    end

    local deleted, deleteError = Env.deleteFile(path)
    if not deleted then
        return false, deleteError     
end

    return true, "deleted config '" .. name .. "'"
end

function ConfigService.list()    
local ready, fsError = requireFileSystem()
    if not ready then
        return nil, fsError
    end

    local files, listError = Env.listFiles(ProjectInfo.configFolder)
    if not files then
        return nil, listError
    end

    local names = {}
    for _, path in files do
        
        local fileName = string.match(path, "([^/\\]+)%.json$")
        if fileName and ConfigCodec.sanitiseName(fileName) then
            table.insert(names, fileName)
        end
    end
    table.sort(names)

    return names, nil
end


function ConfigService.setAutoload(rawName)    
local ready, fsError = requireFileSystem()
    if not ready then
        return false, fsError     
end

    if rawName == nil then
        if Env.isFile(ProjectInfo.autoloadFile) then
            local deleted, deleteError = Env.deleteFile(ProjectInfo.autoloadFile)
            if not deleted then
                
                local written = Env.writeFile(ProjectInfo.autoloadFile, "")
                if not written then
                    return false, deleteError                 
end
            end
        end

        return true, "autoload disabled"
    end

    local name, nameError = ConfigCodec.sanitiseName(rawName)
    if not name then
        return false, nameError     
end

    if not Env.isFile(pathFor(name)) then
        return false, "no config named '" .. name .. "'"
    end

    local written, writeError = Env.writeFile(ProjectInfo.autoloadFile, name)
    if not written then
        return false, writeError     
end

    return true, "config '" .. name .. "' will load at startup"
end

function ConfigService.getAutoload()    
if not Env.fileSystem.available or not Env.isFile(ProjectInfo.autoloadFile) then
        return nil
    end

    local content = Env.readFile(ProjectInfo.autoloadFile)
    if not content then
        return nil
    end

    return ConfigCodec.sanitiseName(content)
end

return ConfigService
end function __DARKLUA_BUNDLE_MODULES.ab()local v=__DARKLUA_BUNDLE_MODULES.cache.ab if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ab=v end return v.c end end do local function __modImpl()







local CommandParser = {}

function CommandParser.tokenize(input)    
local tokens = {}
    local current = {}
    local hasToken = false
    local quote= nil
    local index = 1
    local length = #input

    while index <= length do
        local character = string.sub(input, index, index)

        if character == "\\" and index < length then
            index += 1
            table.insert(current, string.sub(input, index, index))
            hasToken = true
        elseif quote then
            if character == quote then
                quote = nil
            else
                table.insert(current, character)
            end
        elseif character == '"' or (character == "'" and not hasToken) then
            
            quote = character
            hasToken = true
        elseif string.match(character, "%s") then
            if hasToken then
                table.insert(tokens, table.concat(current))
                table.clear(current)
                hasToken = false
            end
        else
            table.insert(current, character)
            hasToken = true
        end

        index += 1
    end

    if quote then
        return nil, "unterminated " .. quote .. " quote"
    end

    if hasToken then
        table.insert(tokens, table.concat(current))
    end

    return tokens, nil
end

return CommandParser
end function __DARKLUA_BUNDLE_MODULES.ac()local v=__DARKLUA_BUNDLE_MODULES.cache.ac if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ac=v end return v.c end end do local function __modImpl()





local Errors = {}

function Errors.message(err)    
local text = tostring(err)

    
    local stripped, count = string.gsub(text, '^%[string ".-"%]:%d+: ', "", 1)
    if count > 0 then
        return stripped
    end

    
    stripped = string.gsub(text, "^[^%s:]+:%d+: ", "", 1)
    return stripped
end

return Errors
end function __DARKLUA_BUNDLE_MODULES.ad()local v=__DARKLUA_BUNDLE_MODULES.cache.ad if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ad=v end return v.c end end do local function __modImpl()






local CommandParser = __DARKLUA_BUNDLE_MODULES.ac()
local Errors = __DARKLUA_BUNDLE_MODULES.ad()

































local CommandRegistry = {}
CommandRegistry.__index = CommandRegistry

function CommandRegistry.new()    
local self = setmetatable({
        _commands = {},
        _lookup = {},
    }, CommandRegistry)

    return (self ) 
end

function CommandRegistry.register(self, definition)
    local name = string.lower(definition.name)
    assert(not self._lookup[name], "command '" .. name .. "' is already registered")

    self._commands[name] = definition
    self._lookup[name] = name

    for _, alias in definition.aliases or {} do
        local lowered = string.lower(alias)
        assert(not self._lookup[lowered], "command alias '" .. lowered .. "' is already registered")
        self._lookup[lowered] = name
    end
end

function CommandRegistry.unregister(self, name)
    local canonical = self._lookup[string.lower(name)]
    if not canonical then
        return
    end

    for alias, target in self._lookup do
        if target == canonical then
            self._lookup[alias] = nil
        end
    end

    self._commands[canonical] = nil
end

function CommandRegistry.find(self, name)    
local canonical = self._lookup[string.lower(name)]
    return canonical and self._commands[canonical] or nil
end

function CommandRegistry.list(self)    
local result= {}
    for _, definition in self._commands do
        table.insert(result, definition)
    end

    table.sort(result, function(a, b)        
return a.name < b.name
    end)

    return result
end

function CommandRegistry.usage(self, definition)    
local parts = { definition.name }

    for _, spec in definition.args or {} do
        local label = spec.name
        if spec.kind == "choice" and spec.choices then
            label = table.concat(spec.choices, "|")
        elseif spec.kind == "rest" then
            label = spec.name .. "..."
        end

        table.insert(parts, spec.optional and "[" .. label .. "]" or "<" .. label .. ">")
    end

    return table.concat(parts, " ")
end

local function coerce(spec, token)    
local kind = spec.kind

    if kind == "string" or kind == "rest" then
        return true, token
    elseif kind == "number" or kind == "integer" then
        local number = tonumber(token)
        if number == nil or number ~= number then
            return false, spec.name .. " must be a number"
        end

        if kind == "integer" and math.floor(number) ~= number then
            return false, spec.name .. " must be a whole number"
        end

        if (spec.min and number < spec.min) or (spec.max and number > spec.max) then
            return false, ("%s must be between %s and %s"):format(spec.name, tostring(spec.min or "-inf"), tostring(spec.max or "inf"))
        end

        return true, number
    elseif kind == "boolean" then
        local lowered = string.lower(token)
        if lowered == "on" or lowered == "true" or lowered == "yes" or lowered == "1" then
            return true, true
        elseif lowered == "off" or lowered == "false" or lowered == "no" or lowered == "0" then
            return true, false
        end

        return false, spec.name .. " must be on or off"
    elseif kind == "choice" then
        local lowered = string.lower(token)
        for _, choice in spec.choices or {} do
            if string.lower(choice) == lowered then
                return true, choice
            end
        end

        return false, spec.name .. " must be one of: " .. table.concat(spec.choices or {}, ", ")
    end

    return false, "unknown argument kind for " .. spec.name
end

function CommandRegistry.suggest(self, input)    
local trimmed = string.lower((string.gsub(input, "^%s+", "")))
    local first = string.match(trimmed, "^(%S*)") or ""
    local hasSpace = string.find(trimmed, "%s") ~= nil
    local result = {}

    if hasSpace then
        local definition = self:find(first)
        if definition then
            table.insert(result, self:usage(definition) .. " - " .. definition.description)
        end

        return result
    end

    for _, definition in self:list() do
        if string.sub(definition.name, 1, #first) == first then
            table.insert(result, self:usage(definition))
        end
    end

    return result
end

function CommandRegistry.execute(self, input)    
local tokens, parseError = CommandParser.tokenize(input)
    if not tokens then
        return false, parseError     
end

    if #tokens == 0 then
        return false, "type a command, or 'help' for a list"
    end

    local definition = self:find(tokens[1])
    if not definition then
        return false, "unknown command '" .. tokens[1] .. "' (try 'help')"
    end

    local specs = definition.args or {}
    local args = {}
    local tokenIndex = 2

    for _, spec in specs do
        if spec.kind == "rest" then
            if tokenIndex <= #tokens then
                args[spec.name] = table.concat(tokens, " ", tokenIndex)
                tokenIndex = #tokens + 1
            elseif not spec.optional then
                return false, "usage: " .. self:usage(definition)
            end

            continue
        end

        local token = tokens[tokenIndex]
        if token == nil then
            if spec.optional then
                continue
            end

            return false, "usage: " .. self:usage(definition)
        end

        local ok, value = coerce(spec, token)
        if not ok then
            return false, tostring(value) .. " (usage: " .. self:usage(definition) .. ")"
        end

        args[spec.name] = value
        tokenIndex += 1
    end

    if tokenIndex <= #tokens then
        return false, "too many arguments (usage: " .. self:usage(definition) .. ")"
    end

    local ok, result = pcall(definition.run, args)
    if not ok then
        
        return false, Errors.message(result)
    end

    return true, result or "done"
end

return CommandRegistry
end function __DARKLUA_BUNDLE_MODULES.ae()local v=__DARKLUA_BUNDLE_MODULES.cache.ae if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ae=v end return v.c end end do local function __modImpl()




local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local FlagValidator = __DARKLUA_BUNDLE_MODULES.D()
local ConfigService = __DARKLUA_BUNDLE_MODULES.ab()

local CoreCommands = {}









local function describeFlag(flag)    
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

function CoreCommands.register(registry, hooks)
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
            
            task.defer(hooks.unload)
            return "unloading"
        end,
    })
end

return CoreCommands
end function __DARKLUA_BUNDLE_MODULES.af()local v=__DARKLUA_BUNDLE_MODULES.cache.af if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.af=v end return v.c end end do local function __modImpl()











local Lifecycle = __DARKLUA_BUNDLE_MODULES.d()
local LoggerService = __DARKLUA_BUNDLE_MODULES.e()
local AssetsService = __DARKLUA_BUNDLE_MODULES.h()
local EnvironmentService = __DARKLUA_BUNDLE_MODULES.i()
local Menu = __DARKLUA_BUNDLE_MODULES._()
local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local ConfigService = __DARKLUA_BUNDLE_MODULES.ab()
local NotificationService = __DARKLUA_BUNDLE_MODULES.Y()
local CommandRegistry = __DARKLUA_BUNDLE_MODULES.ae()
local CoreCommands = __DARKLUA_BUNDLE_MODULES.af()
local ProjectInfo = __DARKLUA_BUNDLE_MODULES.a()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()























local Loader = {}

local function initFeatures(experience, registry)
    local localPlayer = Env.service("Players").LocalPlayer

    for _, feature in experience.features do
        
        local maid = Lifecycle.give(Maid.new())

        local context= {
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

local function reportStartup(experience, assets)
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

function Loader.init(experience)
    Lifecycle.begin()

    local ok, err = xpcall(function()
        local registry = CommandRegistry.new()

        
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
end function __DARKLUA_BUNDLE_MODULES.ag()local v=__DARKLUA_BUNDLE_MODULES.cache.ag if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ag=v end return v.c end end do local function __modImpl()





local PropertyRestorer = {}
PropertyRestorer.__index = PropertyRestorer









function PropertyRestorer.new()    
return setmetatable({
        _originals = setmetatable({}, { __mode = "k" }),
    }, PropertyRestorer)
end

function PropertyRestorer.set(self, instance, property, value)
    local originals = self._originals[instance]
    if not originals then
        originals = {}
        self._originals[instance] = originals
    end

    if originals[property] == nil then
        originals[property] = (instance )[property]
    end

    (instance )[property] = value
end

function PropertyRestorer.original(self, instance, property)    
local originals = self._originals[instance]
    if originals and originals[property] ~= nil then
        return originals[property]
    end

    return (instance )[property]
end



function PropertyRestorer.setOriginal(self, instance, property, value)
    local originals = self._originals[instance]
    if originals and originals[property] ~= nil then
        originals[property] = value
    end
end

function PropertyRestorer.isChanged(self, instance, property)    
local originals = self._originals[instance]
    return originals ~= nil and originals[property] ~= nil
end

function PropertyRestorer.restoreProperty(self, instance, property)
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
        (instance )[property] = value
    end)
end

function PropertyRestorer.restoreInstance(self, instance)
    local originals = self._originals[instance]
    if not originals then
        return
    end

    self._originals[instance] = nil

    for property, value in originals do
        pcall(function()
            (instance )[property] = value
        end)
    end
end

function PropertyRestorer.restoreAll(self)
    for instance in self._originals do
        self:restoreInstance(instance)
    end
end

PropertyRestorer.Destroy = PropertyRestorer.restoreAll

return PropertyRestorer
end function __DARKLUA_BUNDLE_MODULES.ah()local v=__DARKLUA_BUNDLE_MODULES.cache.ah if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ah=v end return v.c end end do local function __modImpl()





local Maid = __DARKLUA_BUNDLE_MODULES.b()

local CharacterWatcher = {}


function CharacterWatcher.watch(player, onCharacter)    
local watcherMaid = Maid.new()

    local function attach(character)
        local characterMaid = Maid.new()
        watcherMaid:Set("character", characterMaid)

        task.spawn(onCharacter, character, characterMaid)
    end

    watcherMaid:GiveTask(player.CharacterAdded:Connect(attach))
    watcherMaid:GiveTask(player.CharacterRemoving:Connect(function()
        watcherMaid:Set("character", nil)
    end))

    if player.Character then
        attach(player.Character)
    end

    return watcherMaid
end

return CharacterWatcher
end function __DARKLUA_BUNDLE_MODULES.ai()local v=__DARKLUA_BUNDLE_MODULES.cache.ai if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ai=v end return v.c end end do local function __modImpl()











local PropertyRestorer = __DARKLUA_BUNDLE_MODULES.ah()
local CharacterWatcher = __DARKLUA_BUNDLE_MODULES.ai()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local CharacterVisuals = {
    name = "Character visuals",
    MATERIALS = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Foil" },
}

local function hsv(hue, saturation)    
return Color3.fromHSV(hue / 360, saturation / 100, 1)
end

local function isBodyPart(instance)    
return instance:IsA("BasePart") and instance.Name ~= "HumanoidRootPart" and instance:FindFirstAncestorOfClass("Tool") == nil
end

function CharacterVisuals.init(context)
    local flags = context.flags
    local maid = context.maid

    local materialRestorer = maid:GiveTask(PropertyRestorer.new())
    local headlessRestorer = maid:GiveTask(PropertyRestorer.new())

    local character= nil
    local highlight= nil

    local function applyMaterialTo(part)
        materialRestorer:set(part, "Material", Enum.Material[flags.get("char_material")])
        materialRestorer:set(part, "Color", hsv(flags.get("char_hue"), flags.get("char_saturation")))
    end

    local function refreshMaterial()
        if not flags.get("char_material_enabled") or not character then
            materialRestorer:restoreAll()
            return
        end

        for _, descendant in character:GetDescendants() do
            if isBodyPart(descendant) then
                applyMaterialTo(descendant)
            end
        end
    end

    local function refreshHeadless()
        headlessRestorer:restoreAll()

        if not flags.get("char_headless") or not character then
            return
        end

        local head = character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then
            return
        end

        headlessRestorer:set(head, "Transparency", 1)

        for _, child in head:GetChildren() do
            if child:IsA("Decal") then
                headlessRestorer:set(child, "Transparency", 1)
            end
        end
    end

    local function refreshHighlight()
        if not flags.get("char_highlight") or not character then
            if highlight then
                highlight:Destroy()
                highlight = nil
            end

            return
        end

        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.DepthMode = Enum.HighlightDepthMode.Occluded
            highlight.Parent = Env.guiParent()
        end

        local color = hsv(flags.get("char_highlight_hue"), 70)
        highlight.Adornee = character
        highlight.FillColor = color
        highlight.OutlineColor = color
        highlight.FillTransparency = flags.get("char_highlight_fill") / 100
        highlight.OutlineTransparency = 0
    end

    maid:GiveTask(function()
        if highlight then
            highlight:Destroy()
            highlight = nil
        end
    end)

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(newCharacter, characterMaid)
        character = newCharacter

        characterMaid:GiveTask(newCharacter.DescendantAdded:Connect(function(descendant)
            if flags.get("char_material_enabled") and isBodyPart(descendant) then
                applyMaterialTo(descendant)
            end

            if
                flags.get("char_headless")
                and (descendant.Name == "Head" or (descendant:IsA("Decal") and descendant.Parent and descendant.Parent.Name == "Head"))
            then
                refreshHeadless()
            end
        end))

        characterMaid:GiveTask(function()
            if character == newCharacter then
                character = nil
            end

            materialRestorer:restoreAll()
            headlessRestorer:restoreAll()
            refreshHighlight()
        end)

        refreshMaterial()
        refreshHeadless()
        refreshHighlight()
    end))

    for _, flag in { "char_material_enabled", "char_material", "char_hue", "char_saturation" } do
        maid:GiveTask(flags.onChanged(flag, refreshMaterial))
    end

    maid:GiveTask(flags.onChanged("char_headless", refreshHeadless))

    for _, flag in { "char_highlight", "char_highlight_hue", "char_highlight_fill" } do
        maid:GiveTask(flags.onChanged(flag, refreshHighlight))
    end
end

return CharacterVisuals
end function __DARKLUA_BUNDLE_MODULES.aj()local v=__DARKLUA_BUNDLE_MODULES.cache.aj if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aj=v end return v.c end end do local function __modImpl()








return {
    Galaxy = {
        ["[SilencerAR]"] = "rbxassetid://9402007158",
        ["[SMG]"] = "rbxassetid://9387614760",
        ["[TacticalShotgun]"] = "rbxassetid://9402279010",
        ["[AK47]"] = "rbxassetid://9402132929",
        ["[AUG]"] = "rbxassetid://9401832956",
        ["[AR]"] = "rbxassetid://9402007158",
        ["[Glock]"] = "rbxassetid://9401709916",
        ["[Shotgun]"] = "rbxassetid://9387933478",
        ["[Silencer]"] = "rbxassetid://9401709916",
        ["[P90]"] = "rbxassetid://9399887933",
        ["[Revolver]"] = "rbxassetid://9370936730",
        ["[RPG]"] = "rbxassetid://9399842353",
        ["[LMG]"] = "rbxassetid://9400170566",
        ["[Flamethrower]"] = "rbxassetid://9400558000",
        ["[DrumGun]"] = "rbxassetid://9381577172",
        ["[Double-Barrel SG]"] = "rbxassetid://9401441647",
    },
    Inferno = {
        ["[SilencerAR]"] = "rbxassetid://9401972413",
        ["[SMG]"] = "rbxassetid://9387593777",
        ["[TacticalShotgun]"] = "rbxassetid://9402244359",
        ["[AK47]"] = "rbxassetid://9402094255",
        ["[AUG]"] = "rbxassetid://9401802930",
        ["[AR]"] = "rbxassetid://9401972413",
        ["[Glock]"] = "rbxassetid://9401670081",
        ["[Shotgun]"] = "rbxassetid://9387831940",
        ["[Silencer]"] = "rbxassetid://9401670081",
        ["[P90]"] = "rbxassetid://9399878713",
        ["[Revolver]"] = "rbxassetid://9370404463",
        ["[RPG]"] = "rbxassetid://9399831924",
        ["[LMG]"] = "rbxassetid://9400160302",
        ["[Flamethrower]"] = "rbxassetid://9400503673",
        ["[DrumGun]"] = "rbxassetid://9381496666",
        ["[Double-Barrel SG]"] = "rbxassetid://9401416743",
    },
    Matrix = {
        ["[SilencerAR]"] = "rbxassetid://9402023983",
        ["[SMG]"] = "rbxassetid://9387681455",
        ["[TacticalShotgun]"] = "rbxassetid://9402295362",
        ["[AK47]"] = "rbxassetid://9402147406",
        ["[AUG]"] = "rbxassetid://9401855319",
        ["[AR]"] = "rbxassetid://9402023983",
        ["[Glock]"] = "rbxassetid://9401727978",
        ["[Shotgun]"] = "rbxassetid://9387945198",
        ["[Silencer]"] = "rbxassetid://9401727978",
        ["[P90]"] = "rbxassetid://9399894480",
        ["[Revolver]"] = "rbxassetid://9380928144",
        ["[RPG]"] = "rbxassetid://9399850204",
        ["[LMG]"] = "rbxassetid://9400178599",
        ["[Flamethrower]"] = "rbxassetid://9400582867",
        ["[DrumGun]"] = "rbxassetid://9381601709",
        ["[Double-Barrel SG]"] = "rbxassetid://9401457713",
    },
    RedDeath = {
        ["[SilencerAR]"] = "rbxassetid://8213168054",
        ["[SMG]"] = "rbxassetid://8199875638",
        ["[TacticalShotgun]"] = "rbxassetid://9203641766",
        ["[AK47]"] = "rbxassetid://8213572965",
        ["[AUG]"] = "rbxassetid://8212802637",
        ["[AR]"] = "rbxassetid://8213168054",
        ["[Glock]"] = "rbxassetid://8212637463",
        ["[Shotgun]"] = "rbxassetid://8200647420",
        ["[Silencer]"] = "rbxassetid://8212637463",
        ["[P90]"] = "rbxassetid://8205381104",
        ["[Revolver]"] = "rbxassetid://8173928665",
        ["[RPG]"] = "rbxassetid://8201055935",
        ["[LMG]"] = "rbxassetid://8205713344",
        ["[Flamethrower]"] = "rbxassetid://8206707126",
        ["[DrumGun]"] = "rbxassetid://8186385983",
        ["[Double-Barrel SG]"] = "rbxassetid://8212384179",
    },
    GoldGlory = {
        ["[SilencerAR]"] = "rbxassetid://8213175568",
        ["[SMG]"] = "rbxassetid://8199883519",
        ["[TacticalShotgun]"] = "rbxassetid://9203647967",
        ["[AK47]"] = "rbxassetid://8213606202",
        ["[AUG]"] = "rbxassetid://8212809463",
        ["[AR]"] = "rbxassetid://8213175568",
        ["[Glock]"] = "rbxassetid://8212667115",
        ["[Shotgun]"] = "rbxassetid://8200657428",
        ["[Silencer]"] = "rbxassetid://8212667115",
        ["[P90]"] = "rbxassetid://8205397990",
        ["[Revolver]"] = "rbxassetid://8173955378",
        ["[RPG]"] = "rbxassetid://8201059812",
        ["[LMG]"] = "rbxassetid://8205719479",
        ["[Flamethrower]"] = "rbxassetid://8208010648",
        ["[DrumGun]"] = "rbxassetid://8186168230",
        ["[Double-Barrel SG]"] = "rbxassetid://8212394280",
    },
}
end function __DARKLUA_BUNDLE_MODULES.ak()local v=__DARKLUA_BUNDLE_MODULES.cache.ak if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ak=v end return v.c end end do local function __modImpl()










local SkinTextures = __DARKLUA_BUNDLE_MODULES.ak()
local PropertyRestorer = __DARKLUA_BUNDLE_MODULES.ah()
local CharacterWatcher = __DARKLUA_BUNDLE_MODULES.ai()
local Maid = __DARKLUA_BUNDLE_MODULES.b()

local WeaponVisuals = {
    name = "Weapon visuals",
    MATERIALS = { "ForceField", "Neon", "Glass", "SmoothPlastic", "Foil" },
}

function WeaponVisuals.skinNames()    
local names = {}
    for name in SkinTextures do
        table.insert(names, name)
    end
    table.sort(names)

    return names
end

local function hsv(hue, saturation)    
return Color3.fromHSV(hue / 360, saturation / 100, 1)
end


local function setTexture(restorer, tool, textureId)
    local default = tool:FindFirstChild("Default")
    if not default then
        return
    end

    if default:IsA("MeshPart") then
        if textureId then
            restorer:set(default, "TextureID", textureId)
        else
            restorer:restoreProperty(default, "TextureID")
        end
    elseif default:IsA("SpecialMesh") then
        if textureId then
            restorer:set(default, "TextureId", textureId)
        else
            restorer:restoreProperty(default, "TextureId")
        end
    end
end

function WeaponVisuals.init(context)
    local flags = context.flags
    local maid = context.maid

    local equipped= {}

    local function applyToTool(tool)
        local state = equipped[tool]
        if not state then
            return
        end

        local restorer = state.restorer

        local skins = flags.get("weapon_skin_enabled") and SkinTextures[flags.get("weapon_skin")]
        setTexture(restorer, tool, skins and skins[tool.Name] or nil)

        local materialEnabled = flags.get("weapon_material_enabled")
        local material = Enum.Material[flags.get("weapon_material")]
        local color = hsv(flags.get("weapon_hue"), flags.get("weapon_saturation"))

        for _, descendant in tool:GetDescendants() do
            if descendant:IsA("BasePart") then
                if materialEnabled then
                    restorer:set(descendant, "Material", material)
                    restorer:set(descendant, "Color", color)
                else
                    restorer:restoreProperty(descendant, "Material")
                    restorer:restoreProperty(descendant, "Color")
                end
            end
        end
    end

    local function refreshAll()
        for tool in equipped do
            applyToTool(tool)
        end
    end

    local function onEquipped(tool)
        if equipped[tool] then
            return
        end

        local toolMaid = Maid.new()
        local restorer = toolMaid:GiveTask(PropertyRestorer.new())
        equipped[tool] = { restorer = restorer, maid = toolMaid }

        toolMaid:GiveTask(tool.DescendantAdded:Connect(function()
            task.defer(applyToTool, tool)
        end))

        applyToTool(tool)
    end

    local function onUnequipped(tool)
        local state = equipped[tool]
        if not state then
            return
        end

        equipped[tool] = nil
        state.maid:DoCleaning()
    end

    maid:GiveTask(function()
        for tool in equipped do
            onUnequipped(tool)
        end
    end)

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(character, characterMaid)
        characterMaid:GiveTask(character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                onEquipped(child)
            end
        end))

        characterMaid:GiveTask(character.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then
                onUnequipped(child)
            end
        end))

        characterMaid:GiveTask(function()
            for tool in equipped do
                onUnequipped(tool)
            end
        end)

        for _, child in character:GetChildren() do
            if child:IsA("Tool") then
                onEquipped(child)
            end
        end
    end))

    for _, flag in { "weapon_skin_enabled", "weapon_skin", "weapon_material_enabled", "weapon_material", "weapon_hue", "weapon_saturation" } do
        maid:GiveTask(flags.onChanged(flag, refreshAll))
    end
end

return WeaponVisuals
end function __DARKLUA_BUNDLE_MODULES.al()local v=__DARKLUA_BUNDLE_MODULES.cache.al if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.al=v end return v.c end end do local function __modImpl()






return {
    order = {
        "Hitmarker",
        "Call of Duty",
        "Bubble",
        "Pop",
        "OSU",
        "Neverlose",
        "Bameware",
        "skeet",
        "Rust",
        "Lazer",
        "Error",
        "Bow Hit",
        "Bow",
        "TF2 Hitsound",
        "TF2 Critical",
    },
    ids = {
        ["Hitmarker"] = "rbxassetid://160432334",
        ["Call of Duty"] = "rbxassetid://5952120301",
        ["Bubble"] = "rbxassetid://6534947588",
        ["Pop"] = "rbxassetid://198598793",
        ["OSU"] = "rbxassetid://7147454322",
        ["Neverlose"] = "rbxassetid://7216848832",
        ["Bameware"] = "rbxassetid://3124331820",
        ["skeet"] = "rbxassetid://4817809188",
        ["Rust"] = "rbxassetid://5043539486",
        ["Lazer"] = "rbxassetid://130791043",
        ["Error"] = "rbxassetid://160715357",
        ["Bow Hit"] = "rbxassetid://1053296915",
        ["Bow"] = "rbxassetid://3442683707",
        ["TF2 Hitsound"] = "rbxassetid://3455144981",
        ["TF2 Critical"] = "rbxassetid://296102734",
    },
}
end function __DARKLUA_BUNDLE_MODULES.am()local v=__DARKLUA_BUNDLE_MODULES.cache.am if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.am=v end return v.c end end do local function __modImpl()










local ShotSounds = __DARKLUA_BUNDLE_MODULES.am()
local PropertyRestorer = __DARKLUA_BUNDLE_MODULES.ah()
local CharacterWatcher = __DARKLUA_BUNDLE_MODULES.ai()
local Maid = __DARKLUA_BUNDLE_MODULES.b()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local SoundService = Env.service("SoundService")

local ShotSound = {
    name = "Shot sound",
    SOUND_NAMES = ShotSounds.order,
}

local function getAmmoValue(tool)    
local ammo = tool:FindFirstChild("Ammo")
    if ammo and (ammo:IsA("IntValue") or ammo:IsA("NumberValue")) then
        return ammo     
end

    return nil
end

function ShotSound.init(context)
    local flags = context.flags
    local maid = context.maid

    local muteRestorer = maid:GiveTask(PropertyRestorer.new())
    local toolMaids= {}

    local function play()
        local soundId = ShotSounds.ids[flags.get("shot_sound")]
        if not soundId then
            return
        end

        local sound = Instance.new("Sound")
        sound.SoundId = soundId
        sound.Volume = flags.get("shot_sound_volume") / 50
        sound.Parent = SoundService

        sound.Ended:Once(function()
            sound:Destroy()
        end)

        
        task.delay(5, function()
            if sound.Parent then
                sound:Destroy()
            end
        end)

        sound:Play()
    end

    local function muteSound(sound, toolMaid)
        if not flags.get("shot_sound_enabled") or not flags.get("shot_sound_mute_game") then
            return
        end

        muteRestorer:set(sound, "Volume", 0)

        
        
        toolMaid:GiveTask(sound:GetPropertyChangedSignal("Volume"):Connect(function()
            if muteRestorer:isChanged(sound, "Volume") and sound.Volume ~= 0 then
                muteRestorer:setOriginal(sound, "Volume", sound.Volume)
                sound.Volume = 0
            end
        end))
    end

    local function watchTool(tool)
        if toolMaids[tool] then
            return
        end

        local toolMaid = Maid.new()
        toolMaids[tool] = toolMaid

        local ammo = getAmmoValue(tool)
        if ammo then
            local lastValue = ammo.Value

            toolMaid:GiveTask(ammo:GetPropertyChangedSignal("Value"):Connect(function()
                local value = ammo.Value
                if flags.get("shot_sound_enabled") and value < lastValue then
                    play()
                end

                lastValue = value
            end))
        end

        for _, descendant in tool:GetDescendants() do
            if descendant:IsA("Sound") then
                muteSound(descendant, toolMaid)
            end
        end

        toolMaid:GiveTask(tool.DescendantAdded:Connect(function(descendant)
            if descendant:IsA("Sound") then
                muteSound(descendant, toolMaid)
            end
        end))

        toolMaid:GiveTask(function()
            for _, descendant in tool:GetDescendants() do
                if descendant:IsA("Sound") then
                    muteRestorer:restoreInstance(descendant)
                end
            end
        end)
    end

    local function unwatchTool(tool)
        local toolMaid = toolMaids[tool]
        if toolMaid then
            toolMaids[tool] = nil
            toolMaid:DoCleaning()
        end
    end

    local function rewatchAll()
        local tools = {}
        for tool in toolMaids do
            table.insert(tools, tool)
        end

        for _, tool in tools do
            unwatchTool(tool)
            watchTool(tool)
        end
    end

    maid:GiveTask(function()
        for tool in toolMaids do
            unwatchTool(tool)
        end
    end)

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(character, characterMaid)
        characterMaid:GiveTask(character.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then
                watchTool(child)
            end
        end))

        characterMaid:GiveTask(character.ChildRemoved:Connect(function(child)
            if child:IsA("Tool") then
                unwatchTool(child)
            end
        end))

        for _, child in character:GetChildren() do
            if child:IsA("Tool") then
                watchTool(child)
            end
        end
    end))

    
    maid:GiveTask(flags.onChanged("shot_sound_enabled", rewatchAll))
    maid:GiveTask(flags.onChanged("shot_sound_mute_game", rewatchAll))

    context.commands:register({
        name = "shotsound",
        description = "play the selected shot sound once",
        run = function()
            play()
            return "playing " .. flags.get("shot_sound")
        end,
    })
end

return ShotSound
end function __DARKLUA_BUNDLE_MODULES.an()local v=__DARKLUA_BUNDLE_MODULES.cache.an if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.an=v end return v.c end end do local function __modImpl()























local ServerSelection = {
    PREFERENCES = { "Most players", "Fewest players", "Random" },
}


function ServerSelection.parse(data)    
local servers = {}

    if type(data) ~= "table" then
        return servers
    end

    for _, entry in data do
        if
            type(entry) == "table"
            and type(entry.id) == "string"
            and type(entry.playing) == "number"
            and type(entry.maxPlayers) == "number"
        then
            table.insert(servers, { id = entry.id, playing = entry.playing, maxPlayers = entry.maxPlayers })
        end
    end

    return servers
end

function ServerSelection.choose(servers, options)    
local candidates= {}

    for _, server in servers do
        if
            server.id ~= options.currentJobId
            and server.playing < server.maxPlayers
            and server.playing >= options.minPlayers
            and server.playing <= options.maxPlayers
        then
            table.insert(candidates, server)
        end
    end

    if #candidates == 0 then
        return nil, ("no server with %d-%d players and a free slot"):format(options.minPlayers, options.maxPlayers)
    end

    local chosen    
if options.preference == "Random" then
        local pick = options.random or function(low, high)
            return math.random(low, high)
        end
        chosen = candidates[pick(1, #candidates)]
    else
        local wantMost = options.preference ~= "Fewest players"
        chosen = candidates[1]

        for _, server in candidates do
            if (wantMost and server.playing > chosen.playing) or (not wantMost and server.playing < chosen.playing) then
                chosen = server
            end
        end
    end

    return chosen, ("%d/%d players"):format(chosen.playing, chosen.maxPlayers)
end

return ServerSelection
end function __DARKLUA_BUNDLE_MODULES.ao()local v=__DARKLUA_BUNDLE_MODULES.cache.ao if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ao=v end return v.c end end do local function __modImpl()













local ServerSelection = __DARKLUA_BUNDLE_MODULES.ao()
local NotificationService = __DARKLUA_BUNDLE_MODULES.Y()
local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local Env = __DARKLUA_BUNDLE_MODULES.c()
local Errors = __DARKLUA_BUNDLE_MODULES.ad()

local TeleportService = Env.service("TeleportService")
local HttpService = Env.service("HttpService")
local Players = Env.service("Players")

local MAX_PAGES = 3
local SERVERS_URL = "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"

local ServerTools = {
    name = "Server tools",
    _busy = false,
}

local function notify(text, kind)
    NotificationService.notify(text, { kind = kind or "info", duration = 5 })
end

local function fetchServers()    
local servers = {}
    local cursor = nil

    for _ = 1, MAX_PAGES do
        local url = SERVERS_URL:format(game.PlaceId)
        if cursor then
            url ..= "&cursor=" .. HttpService:UrlEncode(cursor)
        end

        local body, err = Env.httpGet(url)
        if not body then
            if #servers > 0 then
                break
            end

            return nil, "could not read the server list (" .. tostring(err) .. ")"
        end

        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, body)
        if not ok or type(decoded) ~= "table" then
            if #servers > 0 then
                break
            end

            return nil, "the server list was not valid JSON"
        end

        for _, server in ServerSelection.parse(decoded.data) do
            table.insert(servers, server)
        end

        cursor = decoded.nextPageCursor
        if type(cursor) ~= "string" or cursor == "" then
            break
        end
    end

    return servers, nil
end

function ServerTools.rejoin()    
local localPlayer = Players.LocalPlayer

    if #Players:GetPlayers() <= 1 or game.PrivateServerId ~= "" then
        
        TeleportService:Teleport(game.PlaceId, localPlayer)
        return "joining a new server (this one would close or is private)"
    end

    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
    return "rejoining this server"
end

function ServerTools.hop(minPlayers, maxPlayers)    
if ServerTools._busy then
        error("a server hop is already in progress")
    end

    ServerTools._busy = true

    local ok, result = pcall(function()
        local servers, err = fetchServers()
        if not servers then
            error(err)
        end

        local server, description = ServerSelection.choose(servers, {
            currentJobId = game.JobId,
            minPlayers = minPlayers or FlagService.get("hop_min_players"),
            maxPlayers = maxPlayers or FlagService.get("hop_max_players"),
            preference = FlagService.get("hop_preference"),
        })

        if not server then
            error(description)
        end

        TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, Players.LocalPlayer)
        return "joining a server with " .. description
    end)

    ServerTools._busy = false

    if not ok then
        error(Errors.message(result), 0)
    end

    return result
end

function ServerTools.joinScript()    
return ('game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s")'):format(game.PlaceId, game.JobId)
end

local function runAndNotify(action)
    task.spawn(function()
        local ok, message = pcall(action)
        notify(ok and message or Errors.message(message), ok and "info" or "error")
    end)
end


function ServerTools.onRejoinPressed()
    runAndNotify(ServerTools.rejoin)
end

function ServerTools.onHopPressed()
    runAndNotify(function()
        return ServerTools.hop(nil, nil)
    end)
end

function ServerTools.onCopyJoinScriptPressed()
    if Env.setClipboard(ServerTools.joinScript()) then
        notify("join script copied to the clipboard")
    else
        notify("this executor has no setclipboard", "warn")
    end
end

function ServerTools.init(context)
    context.maid:GiveTask(TeleportService.TeleportInitFailed:Connect(function(player, result, message)
        if player == context.localPlayer then
            notify(("teleport failed (%s): %s"):format(tostring(result), tostring(message)), "error")
        end
    end))

    context.commands:register({
        name = "rejoin",
        aliases = { "rj" },
        description = "rejoin this server",
        run = ServerTools.rejoin,
    })

    context.commands:register({
        name = "hop",
        description = "join another public server (optional player range)",
        args = {
            { name = "min", kind = "integer", optional = true, min = 0, max = 100 },
            { name = "max", kind = "integer", optional = true, min = 0, max = 100 },
        },
        run = function(args)
            return ServerTools.hop(args.min, args.max)
        end,
    })

    context.commands:register({
        name = "jobid",
        description = "show this server's job id (copies a join script when possible)",
        run = function()
            local copied = Env.setClipboard(ServerTools.joinScript())
            return "job id " .. game.JobId .. (copied and " (join script copied)" or "")
        end,
    })
end

return ServerTools
end function __DARKLUA_BUNDLE_MODULES.ap()local v=__DARKLUA_BUNDLE_MODULES.cache.ap if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ap=v end return v.c end end do local function __modImpl()






local CharacterVisuals = __DARKLUA_BUNDLE_MODULES.aj()
local WeaponVisuals = __DARKLUA_BUNDLE_MODULES.al()
local ShotSound = __DARKLUA_BUNDLE_MODULES.an()
local ServerSelection = __DARKLUA_BUNDLE_MODULES.ao()
local ServerTools = __DARKLUA_BUNDLE_MODULES.ap()
local ConfigService = __DARKLUA_BUNDLE_MODULES.ab()
local FlagService = __DARKLUA_BUNDLE_MODULES.E()
local NotificationService = __DARKLUA_BUNDLE_MODULES.Y()
local Lifecycle = __DARKLUA_BUNDLE_MODULES.d()
local Menu = __DARKLUA_BUNDLE_MODULES._()

local function toggle(title, flag, defaultValue)
    return { element = "Toggle", title = title, elementProperties = { flag = flag, defaultValue = defaultValue == true } }
end

local function slider(title, flag, minimum, maximum, defaultValue, extra)
    local properties = { flag = flag, minimumValue = minimum, maximumValue = maximum, defaultValue = defaultValue }
    for key, value in extra or {} do
        properties[key] = value
    end

    return { element = "Slider", title = title, elementProperties = properties }
end

local function dropdown(title, flag, options, defaultValue)
    return {
        element = "Dropdown",
        title = title,
        elementProperties = { flag = flag, options = options, defaultValue = defaultValue, maximumSelected = 1 },
    }
end

local function button(title, callback)
    return { element = "Button", title = title, elementProperties = { callback = callback } }
end

local function label(text)
    return { element = "Label", title = text, elementProperties = { text = text } }
end



local function configAction(action)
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
end function __DARKLUA_BUNDLE_MODULES.aq()local v=__DARKLUA_BUNDLE_MODULES.cache.aq if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aq=v end return v.c end end do local function __modImpl()







local CharacterWatcher = __DARKLUA_BUNDLE_MODULES.ai()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local Players = Env.service("Players")

local REPEAT_COOLDOWN = 1.5
local WAIT_TIMEOUT = 15

local DamageNotifier = {
    name = "Damage notifier",
}

function DamageNotifier.init(context)
    local flags = context.flags
    local maid = context.maid
    local lastShown= {}

    maid:GiveTask(CharacterWatcher.watch(context.localPlayer, function(character, characterMaid)
        local bodyEffects = character:WaitForChild("BodyEffects", WAIT_TIMEOUT)
        local lastDamager = bodyEffects and bodyEffects:WaitForChild("LastDamager", WAIT_TIMEOUT)

        if not lastDamager or not lastDamager:IsA("ObjectValue") or character.Parent == nil then
            return
        end

        characterMaid:GiveTask(lastDamager:GetPropertyChangedSignal("Value"):Connect(function()
            if not flags.get("damage_notifier") then
                return
            end

            
            local value = lastDamager.Value
            local attacker = nil
            if value and value:IsA("Player") then
                attacker = value
            elseif value and value:IsA("Model") then
                attacker = Players:GetPlayerFromCharacter(value)
            end

            if not attacker or attacker == context.localPlayer then
                return
            end

            local now = os.clock()
            if lastShown[attacker] and now - lastShown[attacker] < REPEAT_COOLDOWN then
                return
            end

            lastShown[attacker] = now
            context.notify(("Hit by %s (@%s)"):format(attacker.DisplayName, attacker.Name), {
                userId = attacker.UserId,
                duration = 4,
            })
        end))
    end))

    maid:GiveTask(Players.PlayerRemoving:Connect(function(player)
        lastShown[player] = nil
    end))
end

return DamageNotifier
end function __DARKLUA_BUNDLE_MODULES.ar()local v=__DARKLUA_BUNDLE_MODULES.cache.ar if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ar=v end return v.c end end do local function __modImpl()










local PropertyRestorer = __DARKLUA_BUNDLE_MODULES.ah()
local Env = __DARKLUA_BUNDLE_MODULES.c()

local Lighting = Env.service("Lighting")

local WorldVisuals = {
    name = "World visuals",
}

local function approximatelyEqual(a, b)    
if type(a) == "number" and type(b) == "number" then
        return math.abs(a - b) < 1e-3
    end

    if typeof(a) == "Color3" and typeof(b) == "Color3" then
        return math.abs(a.R - b.R) < 1e-3 and math.abs(a.G - b.G) < 1e-3 and math.abs(a.B - b.B) < 1e-3
    end

    return a == b
end



local function createOverride(restorer, maid, instance, property)
    local override = { active = false, value = nil }

    maid:GiveTask(instance:GetPropertyChangedSignal(property):Connect(function()
        if not override.active then
            return
        end

        local current = (instance )[property]
        if not approximatelyEqual(current, override.value) then
            restorer:setOriginal(instance, property, current);
            (instance )[property] = override.value
        end
    end))

    function override.apply(value)
        override.active = true
        override.value = value
        restorer:set(instance, property, value)
    end

    function override.release()
        if override.active then
            override.active = false
            restorer:restoreProperty(instance, property)
        end
    end

    maid:GiveTask(override.release)

    return override
end

function WorldVisuals.init(context)
    local flags = context.flags
    local maid = context.maid
    local restorer = maid:GiveTask(PropertyRestorer.new())

    local clockTime = createOverride(restorer, maid, Lighting, "ClockTime")
    local ambient = createOverride(restorer, maid, Lighting, "Ambient")
    local outdoorAmbient = createOverride(restorer, maid, Lighting, "OutdoorAmbient")
    local globalShadows = createOverride(restorer, maid, Lighting, "GlobalShadows")
    local fogStart = createOverride(restorer, maid, Lighting, "FogStart")
    local fogEnd = createOverride(restorer, maid, Lighting, "FogEnd")

    local colorCorrection= nil
    local ownAtmosphere= nil

    local function refreshTime()
        if flags.get("world_time_enabled") then
            clockTime.apply(flags.get("world_time"))
        else
            clockTime.release()
        end
    end

    local function refreshAmbient()
        if flags.get("world_ambient_enabled") then
            local color = Color3.fromHSV(
                flags.get("world_ambient_hue") / 360,
                flags.get("world_ambient_saturation") / 100,
                flags.get("world_ambient_brightness") / 100
            )
            ambient.apply(color)
            outdoorAmbient.apply(color)
        else
            ambient.release()
            outdoorAmbient.release()
        end
    end

    local function refreshColor()
        if not flags.get("world_color_enabled") then
            if colorCorrection then
                colorCorrection:Destroy()
                colorCorrection = nil
            end

            return
        end

        if not colorCorrection then
            
            colorCorrection = Instance.new("ColorCorrectionEffect")
            colorCorrection.Name = "JujuLocalColor"
            colorCorrection.Parent = Lighting
        end

        colorCorrection.Saturation = flags.get("world_saturation") / 100
        colorCorrection.Contrast = flags.get("world_contrast") / 100
        colorCorrection.Brightness = flags.get("world_brightness") / 100
    end

    local function refreshAtmosphere()
        local existing = Lighting:FindFirstChildOfClass("Atmosphere")
        if existing == ownAtmosphere then
            existing = nil
        end

        if not flags.get("world_atmosphere_enabled") then
            if ownAtmosphere then
                ownAtmosphere:Destroy()
                ownAtmosphere = nil
            end

            if existing then
                restorer:restoreInstance(existing)
            end

            return
        end

        local target = existing
        if not target then
            if not ownAtmosphere then
                ownAtmosphere = Instance.new("Atmosphere")
                ownAtmosphere.Name = "JujuLocalAtmosphere"
                ownAtmosphere.Parent = Lighting
            end

            target = ownAtmosphere
        end

        restorer:set(target, "Density", flags.get("world_atmosphere_density") / 100)
        restorer:set(target, "Haze", flags.get("world_atmosphere_haze") / 10)
    end

    local function refreshShadows()
        if flags.get("world_no_shadows") then
            globalShadows.apply(false)
        else
            globalShadows.release()
        end
    end

    local function refreshFog()
        if flags.get("world_no_fog") then
            fogStart.apply(100000)
            fogEnd.apply(100000)
        else
            fogStart.release()
            fogEnd.release()
        end
    end

    maid:GiveTask(function()
        if colorCorrection then
            colorCorrection:Destroy()
            colorCorrection = nil
        end

        if ownAtmosphere then
            ownAtmosphere:Destroy()
            ownAtmosphere = nil
        end
    end)

    local bindings = {
        [refreshTime] = { "world_time_enabled", "world_time" },
        [refreshAmbient] = { "world_ambient_enabled", "world_ambient_hue", "world_ambient_saturation", "world_ambient_brightness" },
        [refreshColor] = { "world_color_enabled", "world_saturation", "world_contrast", "world_brightness" },
        [refreshAtmosphere] = { "world_atmosphere_enabled", "world_atmosphere_density", "world_atmosphere_haze" },
        [refreshShadows] = { "world_no_shadows" },
        [refreshFog] = { "world_no_fog" },
    }

    for refresh, flagNames in bindings do
        for _, flag in flagNames do
            maid:GiveTask(flags.onChanged(flag, refresh))
        end

        refresh()
    end

    context.commands:register({
        name = "time",
        description = "fix the local time of day (0-24), or 'off'",
        args = { { name = "hour", kind = "string" } },
        run = function(args)
            if string.lower(args.hour) == "off" then
                flags.set("world_time_enabled", false, "command")
                return "time override off"
            end

            local hour = tonumber(args.hour)
            if not hour or hour < 0 or hour > 24 then
                error("hour must be between 0 and 24, or 'off'")
            end

            flags.set("world_time", hour, "command")
            flags.set("world_time_enabled", true, "command")
            return ("local time set to %.1f"):format(flags.get("world_time"))
        end,
    })
end

return WorldVisuals
end function __DARKLUA_BUNDLE_MODULES.as()local v=__DARKLUA_BUNDLE_MODULES.cache.as if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.as=v end return v.c end end do local function __modImpl()








local Env = __DARKLUA_BUNDLE_MODULES.c()

local RunService = Env.service("RunService")

local DEFAULT_FPS_CAP = 60

local Performance = {
    name = "Performance",
}

function Performance.init(context)
    local flags = context.flags
    local maid = context.maid

    local originalCap= nil
    local capApplied = false
    local renderingDisabled = false

    local function refreshFpsCap()
        if flags.get("fps_cap_enabled") then
            if not capApplied then
                originalCap = Env.getFpsCap()
            end

            if Env.setFpsCap(flags.get("fps_cap")) then
                capApplied = true
            else
                context.notify("This executor has no setfpscap, so the FPS cap cannot be changed.", { kind = "warn" })
                flags.set("fps_cap_enabled", false, "feature")
            end
        elseif capApplied then
            capApplied = false
            Env.setFpsCap(originalCap or DEFAULT_FPS_CAP)
        end
    end

    local function refreshRendering()
        local disable = flags.get("render_disabled")
        if disable == renderingDisabled then
            return
        end

        renderingDisabled = disable
        RunService:Set3dRenderingEnabled(not disable)
    end

    maid:GiveTask(function()
        if capApplied then
            capApplied = false
            Env.setFpsCap(originalCap or DEFAULT_FPS_CAP)
        end

        if renderingDisabled then
            renderingDisabled = false
            RunService:Set3dRenderingEnabled(true)
        end
    end)

    maid:GiveTask(flags.onChanged("fps_cap_enabled", refreshFpsCap))
    maid:GiveTask(flags.onChanged("fps_cap", refreshFpsCap))
    maid:GiveTask(flags.onChanged("render_disabled", refreshRendering))

    refreshFpsCap()
    refreshRendering()

    context.commands:register({
        name = "fps",
        description = "cap the frame rate (15-360), or 'off'",
        args = { { name = "value", kind = "string" } },
        run = function(args)
            if string.lower(args.value) == "off" then
                flags.set("fps_cap_enabled", false, "command")
                return "FPS cap off"
            end

            local value = tonumber(args.value)
            if not value then
                error("value must be a number or 'off'")
            end

            flags.set("fps_cap", value, "command")
            flags.set("fps_cap_enabled", true, "command")
            return "FPS cap " .. flags.get("fps_cap")
        end,
    })

    context.commands:register({
        name = "render",
        description = "turn 3D rendering on or off",
        args = { { name = "state", kind = "boolean" } },
        run = function(args)
            flags.set("render_disabled", not args.state, "command")
            return args.state and "rendering on" or "rendering off"
        end,
    })
end

return Performance
end function __DARKLUA_BUNDLE_MODULES.at()local v=__DARKLUA_BUNDLE_MODULES.cache.at if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.at=v end return v.c end end end




local Loader = __DARKLUA_BUNDLE_MODULES.ag()
local MenuConfig = __DARKLUA_BUNDLE_MODULES.aq()

Loader.init({
    name = "Da Hood",
    gameIds = { 1008451066 },
    menuConfig = MenuConfig,
    features = {
__DARKLUA_BUNDLE_MODULES.aj()
,
__DARKLUA_BUNDLE_MODULES.al()
,
__DARKLUA_BUNDLE_MODULES.an()
,
__DARKLUA_BUNDLE_MODULES.ar(),
__DARKLUA_BUNDLE_MODULES.as(),
__DARKLUA_BUNDLE_MODULES.at(),
__DARKLUA_BUNDLE_MODULES.ap()
,
    },
})
