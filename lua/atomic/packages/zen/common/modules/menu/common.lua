---@class Zen: Atomic.Package
local package = current()

local MeadowsUI = package:getDependency("team.meadows.ui")
---@cast MeadowsUI MeadowsUI

local Window = MeadowsUI.Window
local Sidebar = MeadowsUI.Sidebar
local SidebarButton = MeadowsUI.SidebarButton

---@class Zen.MenuModule: Zen.Module
local MenuModule = package.module:get("menu")

local cleanPanel = function()
  return vgui.Create("DPanel")
end

local phrase = function(phrase) return package:getPhrase(NULL, phrase) end

---@param message Zen.Network.Menu.Client
function MenuModule:openMenu(message)
  return Window {
    Sidebar {
      SidebarButton("lucide/x32/house.png", phrase "menu.home", nil, cleanPanel),
      SidebarButton("lucide/x32/users.png", phrase "menu.players", nil, cleanPanel),
      SidebarButton("lucide/x32/user-round-cog.png", phrase "menu.groups", nil, cleanPanel),
      SidebarButton("lucide/x32/shield-ban.png", phrase "menu.bans", nil, cleanPanel),
      SidebarButton("lucide/x32/scroll-text.png", phrase "menu.logs", nil, cleanPanel),
      SidebarButton("lucide/x32/bolt.png", phrase "menu.settings", nil, cleanPanel),
    }
  }
end

---@param message Zen.Network.Menu.Client
package:onNetworkMessage(function(_, message)

  MenuModule:openMenu(message)
end, "Menu")