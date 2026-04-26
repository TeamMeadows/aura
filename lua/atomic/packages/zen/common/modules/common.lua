-- well, i think that i actually should bring this to Atomic Framework

---@class Zen: Atomic.Package
local package = current()
---@private
package.module = {}
---@type table<string, Zen.Module>
package.module.storage = {}
---@type table<string, fun(self: Zen.Module, ...)[]>
package.module.listeners = {}
---@type table<string, integer>
package.module.listenersMap = {}

local Module = package:getClass("Module")

---@param name string
---@return Zen.Module
function package.module:new(name)
  local module = new(Module, name)

  self._storage[name] = module

  return module
end

---@return Zen.Module?
function package.module:get(name)
  return self.storage[name]
end

---@private
--- Returns an ready to use iterator
--- Same thing as `ipairs(package.module.listeners)`
function package.module.eventIter(eventName)
  return ipairs(package.module.listeners[eventName] or {})
end

---@private
---@param module Zen.Module
---@param eventName string
---@return string
function package.module:getEventKey(module, eventName)
  return module:getName() .. ":" .. eventName
end

---@private
---@param module Zen.Module
---@param eventName string
---@param eventHandler function
---@return integer @index
function package.module:setupEventListener(module, eventName, eventHandler)
  local listeners = self.listeners[eventName]

  if (not listeners) then
    listeners = {}
    self.listeners[eventName] = listeners

    package:listen(function(_, ...)
      for _, listener in self.eventIter(eventName) do
        listener(module, ...)
      end
    end, eventName)
  end

  local id = #listeners+1

  listeners[id] = eventHandler

  return id
end

function package.module:removeEventListener(eventName)

end

---@private
---@param module Zen.Module
---@param eventName Atomic.Package.Events | string
---@param eventHandler function
---@return string @id
function package.module:listen(module, eventName, eventHandler)
  local name = self:getEventKey(module, eventName)
  local id = self:setupEventListener(module, eventName, eventHandler)

  return name
end

---@private
---@param module Zen.Module
---@param eventName Atomic.Package.Events | string
function package.module:unlisten(module, eventName)
  local name = self:getEventKey(module, eventName)
  local index = self.listenersMap[name]

  if (not index) then
    return
  end

  self:removeEventListener(eventName)
end