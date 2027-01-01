--!nonstrict
-- Cleanup helper (based on the v3 Shared/Utils/Maid).
--
-- Fixed from v3: v3 treated every table task as an RBXScriptConnection-like
-- object and called :Disconnect on it, which errors for nested maids and
-- components; tasks are now dispatched by what they actually expose. Tasks are
-- cleaned newest-first so dependants go before what they depend on.

local coroutineRunning = coroutine.running
local taskCancel = task.cancel
local taskDefer = task.defer

local Maid = {}
Maid.__index = Maid

export type Task = any

export type Maid = typeof(setmetatable(
    {} :: {
        _tasks: { Task },
        _named: { [string]: Task },
    },
    Maid
))

function Maid.new(): Maid
    return setmetatable({
        _tasks = {},
        _named = {},
    }, Maid)
end

function Maid.is(value: any): boolean
    return type(value) == "table" and getmetatable(value) == Maid
end

local function cleanTask(task: Task)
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

function Maid.GiveTask<T>(self: Maid, task: T): T
    if task ~= nil then
        local tasks = self._tasks
        tasks[#tasks + 1] = task
    end

    return task
end

Maid.Add = Maid.GiveTask

-- Named slot: replacing a name cleans whatever was there before.
function Maid.Set(self: Maid, name: string, task: Task?)
    local previous = self._named[name]
    if previous == task then
        return
    end

    self._named[name] = task

    if previous ~= nil then
        cleanTask(previous)
    end
end

function Maid.DoCleaning(self: Maid)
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
