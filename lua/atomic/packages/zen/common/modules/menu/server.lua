---@class Zen: Atomic.Package
local package = current()

---@class Zen.MenuModule: Zen.Module
local MenuModule = package.module:get("menu")

local dashboardStatistic = {
  somedata = 1488
} -- <-- @todo

---@param player Player
function MenuModule:open(player)
  if (not IsValid(player)) then
    return
  end

  package:sendNetworkMessage("Menu", dashboardStatistic)
end

MenuModule:command("menu")
  :onExecute(function(executor)
    MenuModule:open(executor)
  end)