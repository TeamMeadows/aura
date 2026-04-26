---@class Zen: Atomic.Package
local package = current()

local MeadowsORM = package:getDependency("team.meadows.orm")
---@cast MeadowsORM MeadowsORM

local NOT_NULL = {"not null"}

---@class Zen.BanModule: Zen.Module
local BanModule = package.module:new("ban")

BanModule.database = MeadowsORM:create("zen_bans")
  :id()
  :column("target_id", "int", NOT_NULL)
  :column("admin_id", "int", NOT_NULL)
  :column("reason", "string", NOT_NULL)
  :column("expire", "datetime")
  :column("is_active", "bool", NOT_NULL, "TRUE")
  :column("unban_reason", "datetime")
  :relation(package.users.database, "id", "target_id")
  :relation(package.users.database, "id", "admin_id")
  :createdAt()
  :updatedAt()
  :build()

---@class Zen.BanModule.Ban: MeadowsORM.Entity
---@field getId fun(self): integer
---@field getTargetId fun(self): integer
---@field getAdminId fun(self): integer
---@field getReason fun(self): string
---@field setReason fun(self, reason: string)
---@field getExpire fun(self): Atomic.Time.NaiveDateTime?
---@field setExpire fun(self, date: Atomic.Time.NaiveDateTime?)
---@field getIsExpire fun(self): boolean
---@field setIsExpire fun(self, isExpire: boolean)
---@field getUnbanReason fun(self): string?
---@field setUnbanReason fun(self, reason: string?)
local Ban = BanModule.database:entity(package, "Ban")

---@private
---@param player Player
---@param adminNick string
---@param adminSteamId string
function BanModule.kick(player, adminNick, adminSteamId, reason, expireAt)
  player:Kick(package:getPhrase(player, "ban.kick_message", adminNick, adminSteamId, reason, expireAt))
end

---@param executor Player
---@param args { target: Player, reason: string, time: integer }
function BanModule.execute(executor, args)
  args.target:Kick(package:getPhrase(args.target, "ban.kick_message"))
end

---@private
---@param player Player
function BanModule:check(player)
  local steamId = player:SteamID64()

  async(function()
    local ban = self.database:findFirst({
      select = { -- todo <- нужно чтобы ормка поддерживала джоины
        admin_id = {
          select = {
            steamid = true,
            nickname = true
          }
        },
        reason = true,
        expire = true
      },
      where = {
        target = steamId,
        is_active = true,
      },
    })

    if (not ban or not IsValid(player)) then
      return
    end

    self.kick(player, todo())
  end)
end

BanModule:command("ban")
  :argument("target", "player")
  :argument("reason", "string")
  :argument("time", "time")
  :onExecute(BanModule.execute)

BanModule:listen(module.check, "PlayerAuthed")