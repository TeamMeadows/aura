---@class AuraAdmin: Atomic.Package
local package = current()

---@class AuraAdmin.Module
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

---@generic T: AuraAdmin.Module
---@param self T
---@param listener fun(module: T, ...): any
function Module:listen(listener, eventName)
  package.module:listen(self, eventName, listener)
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