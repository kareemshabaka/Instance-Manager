local instances = {}
local basePos = vector3(5.6647, -710, 46)
local instancePos = vector3(3.6647, -710, 223)

local playerInstanceMap = {} -- [playerId] = instanceId

function CreateInstance(name, ownerId, type)
    local instance = {
        name = name,
        bucketId = GetHashKey(name),
        ownerId = ownerId,
        type = type,
    }

    instances[name] = instance
    return instance
end

function GetPlayerInstanceId(source)
    for index, value in ipairs(playerInstanceMap) do
        if index == source then
            return value
        end
    end

    return 0 -- if not in map, then hasnt joined a new instance, so is in instance 0 or something else happened, just assume 0
end

RegisterCommand('createInstance', function(source, args)
    local instanceName = args[1]

    if not instanceName then
        TriggerClientEvent('chat:addMessage', source, { args = { 'Error', 'Instance must have a name!' } })
        return
    end

    if instances[instanceName] then
        TriggerClientEvent('chat:addMessage', source, { args = { 'Error', 'Instance with that name already exists!' } })
        return
    end

    CreateInstance(instanceName, source, "Public")
end, false)

RegisterCommand('joinInstance', function(source, args)
    local instanceName = args[1]

    local instance = instances[instanceName]

    if not instanceName or not instance then
        TriggerClientEvent('chat:addMessage', source, { args = { 'Error', 'Not a valid instance name!' } })
        return
    end

    SetPlayerRoutingBucket(source, instance.bucketId)
    TriggerClientEvent('chat:addMessage', source, { args = { 'Success', 'You joined ' .. instance.name } })

    playerInstanceMap[source] = instance.bucketId

    SetEntityCoords(source, instancePos.x, instancePos.y, instancePos.z, true, false, false, false)
end, false)

RegisterCommand('leaveInstance', function(source)
    SetPlayerRoutingBucket(source, 0)
    playerInstanceMap[source] = 0

    TriggerClientEvent('chat:addMessage', source, { args = { 'Success', 'You left the instance' } })

    SetEntityCoords(source, basePos.x, basePos.y, basePos.z, true, false, false, false)
end, false)

RegisterCommand('listInstances', function(source)
    local instanceList = ""
    for name in pairs(instances) do
        instanceList = instanceList .. name .. " , "
    end

    if instanceList == "" then
        instanceList = "No active instances. Use /createInstance [name] to create one!"
    end

    TriggerClientEvent('chat:addMessage', source, { args = { 'Active Instances: ', instanceList } })
end, false)

RegisterCommand('getInstance', function(source)
    local currBucket = GetPlayerRoutingBucket(source)

    TriggerClientEvent('chat:addMessage', source, {
        args = { 'Server', 'You are currently in Instance ID: ' .. currBucket }
    })
end, false)

RegisterCommand('spawn', function(source, args)
    local model = args[1] or 'adder'
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    local vehicle = CreateVehicle(GetHashKey(model), coords.x + 2.0, coords.y, coords.z, heading, true, true)

    local instance = GetPlayerInstanceId(source)

    Citizen.Wait(100)
    SetEntityRoutingBucket(vehicle, instance)

    TriggerClientEvent('chat:addMessage', source,
        { args = { '^2System', model .. ' spawned in Instance ' .. instance } })
end, false)
