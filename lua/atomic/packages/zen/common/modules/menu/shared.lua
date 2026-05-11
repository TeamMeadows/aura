---@class Zen: Atomic.Package
local package = current()

---@class Zen.MenuModule: Zen.Module
local MenuModule = package.module:new("menu")

---@class Zen.Network.Menu.Client: Atomic.Network.Message
---@field somedata integer

package:networkSchema("Menu")
  :client("somedata", "u64")