---@class AuraAdmin: Atomic.Package
local package = current()

package:command("conf", "aura.conf")
  :argument("packageId", "string")
  :argument("configKey", "string")
  :argument("newValue", "string")
  :description("Allows you to manage the configuration of installed packages")
  :onExecute(function(executor, arguments)
    ---@diagnostic disable-next-line: cast-type-mismatch
    ---@cast arguments { packageId: string, configKey: string, newValue: string }
    if (executor ~= NULL) then
      return
    end

    local package = atomic.package.get(arguments.packageId, "*")

    if (not package) then
      return print("no package found")
    end

    local config = package:getConfiguration()

    if (not config:isContains(arguments.configKey)) then
      return print("unknown key '" .. tostring(arguments.configKey) .. "'")
    end

    config:set(arguments.configKey, arguments.newValue)
  end)