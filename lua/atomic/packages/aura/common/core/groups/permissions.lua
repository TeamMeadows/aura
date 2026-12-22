---@class AuraAdmin: Atomic.Package
local package = current()
package.group.permissions = {
  ---@private
  _storage = {}
}

-- todo
function package.group.permissions:register(permissionName)
end

---@param self AuraAdmin
---@param executor Player
---@param permissionName string
---@param callback fun(hasAccess: boolean, reason: string|nil)
---@param target? Player
package:listen(function(self, executor, permissionName, callback, target)
	local group = self.group:get(executor:GetUserGroup())

	if (not group) then
		return callback(false, "no_group_found")
	end

	local havePermission = group:hasPermission(permissionName)

	if (IsValid(target)) then
		---@cast target Player
		local targetGroup = self.group:get(target:GetUserGroup())

    if (not targetGroup) then
    	return callback(false, "no_group_found")
    end

		havePermission = group:getWeight() > targetGroup:getWeight()
	end

	callback(havePermission)
end, "CAMI.PlayerHasAccess")