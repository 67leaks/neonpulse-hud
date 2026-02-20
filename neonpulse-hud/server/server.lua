local QBCore = exports['qb-core']:GetCoreObject()

-- Server-side callbacks if needed
QBCore.Functions.CreateCallback('neonpulse-hud:server:GetConfig', function(source, cb)
    cb(Config)
end)

print('^2[NeonPulse-HUD]^0 Resource started successfully!')
