---@class Zen: Atomic.Package
local package = current()

---@class Zen.Module
---@field private name string
local Module = package:class("Module")

---@param name string
function Module:init(name)
  self.name = name
end

---@return string
function Module:getName()
  return self.name
end

---@generic T: Zen.Module
---@param self T
---@param eventHandler fun(module: T, ...): any
function Module:listen(eventHandler, eventName)
  package.module:listen(self, eventName, eventHandler)
end

---@param eventName string
function Module:unlisten(eventName)
  package.module:unlisten(self, eventName)
end

---@param permission string
---@return string @permissionName
function Module:permission(permission)
  local moduleName = self:getName()
  local permissionName = (moduleName == permission and moduleName or (moduleName .. "." .. permission))

  return permissionName
end

---@param commandName string
---@param cooldown? integer
---@return Atomic.Command
function Module:command(commandName, cooldown)
  local permission = self:permission(commandName)
  return package:command(commandName, permission, cooldown)
end