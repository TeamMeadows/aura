---@class Zen: Atomic.Package
local package = current()
package.group = {
  ---@private
  _storage = {}
}

local CAMI = package:getDependency("io.glua.cami")
---@cast CAMI CAMI

local LibTimer = package:getDependency("team.meadows.libtimer")
---@cast LibTimer LibTimer

---@type Zen.Group
local Group = package:getClass("Group")

function package.group:load()
  if (self:isLoading()) then
    return
  end

  package:setState("IsGroupsLoading", true)
  package.logger:debug("loading usergroups from database")

  async(function()
    local groups = self.database:findMany()

    if (not groups) then
      return package.logger:debug("no usergroups found")
    end

    for _, group in ipairs(groups) do
      self:register(group)
    end

    package.logger:info("loaded %s usergroups", #groups)
    package:setState("IsGroupsLoading", false)
  end)
end

---@return boolean
function package.group.isLoading()
  return package:getState("IsGroupsLoading") or false
end

---@param group Zen.Group
---@param notifyCami? boolean @Default = `true`
function package.group:register(group, notifyCami)
  local name = group:getName()
  self._storage[name] = group

  if (notifyCami ~= false) then
    CAMI:registerUsergroup({
      Name = name,
      Inherits = group:getInherits(),
      CAMI_Source = "Zen"
    })
  end
end

---@param group Zen.Group
---@param notifyCami? boolean @Default = `true`
function package.group:unregister(group, notifyCami)
  if (group:isDefault()) then
    return
  end

  local name = group:getName()
  self._storage[name] = nil

  if (notifyCami ~= false) then
    CAMI:unregisterUsergroup(name, "Zen")
  end
end

---@param name string
---@return Zen.Group?
function package.group:get(name)
  return self._storage[name]
end

---@param player Player
---@param usergroup string
---@param expireAt? Atomic.Time.NaiveDateTime
---@param isInitial? boolean @Default = false
---@return boolean
function package.group:setUsergroup(player, usergroup, expireAt, isInitial)
  local old = player:GetUserGroup()

  local group = self:get(usergroup)

  if (not group) then
    package.logger:err("trying to set unknown usergroup `%s` to %s", usergroup, player)
    return false
  end

  -- 1. notify cami about usergroup changes
  -- 2. update database
  --  2.1 set expire at == NULL (if expireAt = nil)
  if (not isInitial) then
    CAMI:signalUserGroupChanged(player, old, usergroup, "Zen")

    local user = package.users:get(player:getZenUserId())

    if (not user) then
      -- fatal
      package.logger:err("user `%s` not found", player:SteamID())
      return false
    end

    user:setGroup(usergroup)
    user:setExpireAt(expireAt)
  end

  -- todo use LibTimer for expireAt

  player:SetUserGroup(usergroup)

  return true
end

-- other logic
-- should be after methods/functions define

do
  local ids = { user = 1, admin = 5, superadmin = math.huge }

  for name, usergroup in pairs(CAMI:getUsergroups()) do
    local id = ids[name]
    local group = new(Group, {
      id = id,
      name = name,
      inherits = usergroup.Inherits,
      weight = id,
      default = true
    })
    print(group, group.getName)

    package.group:register(group, false) -- not notify cami because its we literally take these usergroups from it
  end
end

---@param player Player
---@param user Zen.User
package:listen(function(self, player, user)
  player:setZenUserId(user:getId())
  self.group:setUsergroup(player, user:getGroup(), user:getExpireAt(), true)
end, "Zen.OnUserLoaded")