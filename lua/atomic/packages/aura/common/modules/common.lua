-- well, i think that i actually should bring this to Atomic Framework

---@class AuraAdmin: Atomic.Package
local package = current()
---@private
package.module = {}
---@type table<string, AuraAdmin.Module>
package.module.storage = {}
package.module._eventHooked = {}
---@type table<string, fun(self: AuraAdmin.Module, ...)[]>
package.module.listeners = {}
---@type table<string, integer>
package.module.listenersMap = {}

local Module = package:getClass("Module")

---@param name string
---@return AuraAdmin.Module
function package.module:new(name)
  local module = new(Module, name)

  self.storage[name] = module

  return module
end

---@return AuraAdmin.Module?
function package.module:get(name)
  return self.storage[name]
end

---@param eventName string
---@param module AuraAdmin.Module
---@vararg any
---@return any
local function eventHandler(eventName, module, ...)
  local event = package.module.listeners[eventName]

  for _, listener in ipairs(event) do
    local value = listener(module, ...)

    if (value ~= nil) then
      return value
    end
  end
end

---@param module AuraAdmin.Module
---@param eventName string
---@return string
local function getListenerId(module, eventName)
  return module:getName() .. ":" .. eventName
end

---@param module AuraAdmin.Module
---@param eventName string
---@param listener fun(self: AuraAdmin.Module, ...)
function package.module:listen(module, eventName, listener)
  self.listeners[eventName] = self.listeners[eventName] or {}

  if (not self._eventHooked[eventName]) then
    self._eventHooked[eventName] = true

    package:listen(function(_, ...)
      return eventHandler(eventName, module, ...)
    end, eventName)
  end

  local id = getListenerId(module, eventName)

  self.listenersMap = self.listenersMap or {}

  local list = self.listeners[eventName]
  local index = #list + 1

  list[index] = listener
  self.listenersMap[id] = index
end

---@param module AuraAdmin.Module
---@param eventName string
function package.module:unlisten(module, eventName)
  local list = self.listeners[eventName]

  if (not list) then
    return
  end

  local id = getListenerId(module, eventName)
  local index = self.listenersMap and self.listenersMap[id]

  if (not index) then
    return
  end

  self.listenersMap[id] = nil

  local lastIndex = #list
  local lastListener = list[lastIndex]

  list[index] = lastListener
  list[lastIndex] = nil

  if (lastListener and index ~= lastIndex) then
    for k, v in pairs(self.listenersMap) do
      if v == lastIndex then
        self.listenersMap[k] = index
        break
      end
    end
  end

  if (lastIndex == 1) then
    self.listeners[eventName] = nil
    self._eventHooked[eventName] = nil
    package:unlisten(eventName)
  end
end