--!nonstrict
-- Minimal Lua-side signal (recovered from the v3 bundle, Shared/Utils/Signal).
--
-- Changes from v3: a connection disconnects itself rather than the first
-- connection that shares its callback, Fire iterates a snapshot so handlers
-- may disconnect while firing, and DisconnectAll/Destroy were added for unload.

local taskSpawn = task.spawn
local tableClone = table.clone
local tableFind = table.find

local Connection = {}
Connection.__index = Connection

export type Connection = typeof(setmetatable(
    {} :: {
        Connected: boolean,
        _signal: any,
        _callback: (...any) -> (),
    },
    Connection
))

function Connection.new(signal: any, callback: (...any) -> ()): Connection
    return setmetatable({
        Connected = true,
        _signal = signal,
        _callback = callback,
    }, Connection)
end

function Connection.Disconnect(self: Connection)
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

export type Signal = typeof(setmetatable(
    {} :: {
        _connections: { Connection },
    },
    Signal
))

function Signal.new(): Signal
    return setmetatable({
        _connections = {},
    }, Signal)
end

function Signal.Connect(self: Signal, callback: (...any) -> ()): Connection
    local connection = Connection.new(self, callback)
    local connections = self._connections
    connections[#connections + 1] = connection

    return connection
end

function Signal.Once(self: Signal, callback: (...any) -> ()): Connection
    local connection
    connection = self:Connect(function(...)
        connection:Disconnect()
        callback(...)
    end)

    return connection
end

function Signal.Fire(self: Signal, ...: any)
    for _, connection in tableClone(self._connections) do
        if connection.Connected then
            taskSpawn(connection._callback, ...)
        end
    end
end

function Signal.DisconnectAll(self: Signal)
    for _, connection in tableClone(self._connections) do
        connection:Disconnect()
    end
end

Signal.Destroy = Signal.DisconnectAll

return Signal
