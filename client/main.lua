local ESX = exports['es_extended']:getSharedObject()
local isUiOpen = false

local function CloseUI()
    SetNuiFocus(false, false)
    isUiOpen = false
    SendNUIMessage({ action = 'close' })
end

RegisterCommand('fixui', function() CloseUI() end)

RegisterCommand(Config.UserCommand, function()
    if isUiOpen then return end
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'openUserMenu' })
    isUiOpen = true
end)
RegisterKeyMapping(Config.UserCommand, 'Open Support Ticket', 'keyboard', Config.OpenKey)

RegisterCommand(Config.AdminCommand, function()
    ESX.TriggerServerCallback('esx_ticket:getTickets', function(tickets)
        if tickets then
            SetNuiFocus(true, true)
            SendNUIMessage({ action = 'openAdminMenu', tickets = tickets })
            isUiOpen = true
        else
            ESX.ShowNotification(Config.Locale.NoPermission)
        end
    end)
end)

RegisterNUICallback('close', function(data, cb)
    SetNuiFocus(false, false)
    isUiOpen = false
    cb('ok')
end)

RegisterNUICallback('submitTicket', function(data, cb)
    TriggerServerEvent('esx_ticket:createTicket', data)
    CloseUI()
    cb('ok')
end)

RegisterNUICallback('adminAction', function(data, cb)
    TriggerServerEvent('esx_ticket:adminAction', data.id, data.action)
    if data.action ~= 'goto' then
        Wait(200)
        ESX.TriggerServerCallback('esx_ticket:getTickets', function(tickets)
            SendNUIMessage({ action = 'openAdminMenu', tickets = tickets })
        end)
    end
    cb('ok')
end)

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    CloseUI()
end)