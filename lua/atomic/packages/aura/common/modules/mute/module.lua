---@class AuraAdmin: Atomic.Package
local package = current()

---@class AuraAdmin.MuteModule: AuraAdmin.Module
local MuteModule = package.module:new("mute")

function MuteModule.isMuted(player)
end

function MuteModule.mute(player)
end

function MuteModule.unmute(player)
end

---@param executor Player
---@param args { target: Player, time: integer, reason: string }
function MuteModule.execute(executor, args)
end

MuteModule:command("mute")
  :argument("target", "player")
  :argument("time", "time")
  :argument("reason", "string")
  :onExecute(MuteModule.execute)