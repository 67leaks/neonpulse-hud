local QBCore = exports['qb-core']:GetCoreObject()
local isLoggedIn = false
local showHud = true
local playerDead = false
local inVehicle = false

-- Initialize
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    isLoggedIn = true
    Wait(2000)
    SendNUIMessage({ action = 'show', show = true })
end)

RegisterNetEvent('QBCore:Client:OnPlayerUnload', function()
    isLoggedIn = false
    SendNUIMessage({ action = 'show', show = false })
end)

-- Update loop
CreateThread(function()
    while true do
        Wait(Config.UpdateInterval)
        if isLoggedIn and showHud and not playerDead then
            local player = PlayerPedId()
            local health = GetEntityHealth(player) - 100
            if health < 0 then health = 0 end
            local maxHealth = GetEntityMaxHealth(player) - 100
            local armor = GetPedArmour(player)

            local playerData = QBCore.Functions.GetPlayerData()
            local hunger = 100
            local thirst = 100
            local stress = 0

            if playerData and playerData.metadata then
                hunger = playerData.metadata['hunger'] or 100
                thirst = playerData.metadata['thirst'] or 100
                stress = playerData.metadata['stress'] or 0
            end

            local oxygen = 100
            if IsPedSwimmingUnderWater(player) then
                oxygen = GetPlayerUnderwaterTimeRemaining(PlayerId()) * 10
            end

            local voiceLevel = 0
            if LocalPlayer.state and LocalPlayer.state.proximity then
                local proximity = LocalPlayer.state.proximity
                if proximity then
                    if proximity.distance == 1.0 then voiceLevel = 1
                    elseif proximity.distance == 3.0 then voiceLevel = 2
                    elseif proximity.distance == 7.0 then voiceLevel = 3
                    end
                end
            end

            -- Vehicle data
            local speed = 0
            local fuel = 0
            local gear = 0
            local rpm = 0
            inVehicle = IsPedInAnyVehicle(player, false)

            if inVehicle then
                local vehicle = GetVehiclePedIsIn(player, false)
                if Config.SpeedUnit == 'kmh' then
                    speed = math.floor(GetEntitySpeed(vehicle) * 3.6)
                else
                    speed = math.floor(GetEntitySpeed(vehicle) * 2.236936)
                end
                fuel = exports['qb-fuel']:GetFuel(vehicle) or 0
                gear = GetVehicleCurrentGear(vehicle)
                rpm = GetVehicleCurrentRpm(vehicle)
            end

            -- Cash/Bank
            local cash = 0
            local bank = 0
            if playerData and playerData.money then
                cash = playerData.money['cash'] or 0
                bank = playerData.money['bank'] or 0
            end

            SendNUIMessage({
                action = 'update',
                health = math.floor((health / maxHealth) * 100),
                armor = armor,
                hunger = math.floor(hunger),
                thirst = math.floor(thirst),
                stress = math.floor(stress),
                oxygen = math.floor(oxygen),
                voice = voiceLevel,
                inVehicle = inVehicle,
                speed = speed,
                fuel = math.floor(fuel),
                gear = gear,
                rpm = rpm,
                cash = cash,
                bank = bank,
                unit = Config.SpeedUnit,
            })
        end
    end
end)

-- Death handler
RegisterNetEvent('hospital:client:SetDeathState', function()
    playerDead = true
    SendNUIMessage({ action = 'show', show = false })
end)

RegisterNetEvent('hospital:client:Revive', function()
    playerDead = false
    SendNUIMessage({ action = 'show', show = true })
end)

-- Toggle HUD
RegisterCommand('togglehud', function()
    showHud = not showHud
    SendNUIMessage({ action = 'show', show = showHud })
end, false)
