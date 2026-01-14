local ESX = exports['es_extended']:getSharedObject()

local function IsAdmin(xPlayer)
    if not xPlayer then return false end
    local group = xPlayer.getGroup()
    return Config.AdminGroups[group] == true
end

local function SendDiscordLog(title, color, fields)
    if Config.WebhookURL == "YOUR_WEBHOOK_URL_HERE" or Config.WebhookURL == "" then return end

    local embed = {
        {
            ["color"] = color,
            ["title"] = title,
            ["author"] = {
                ["name"] = Config.ServerName,
                ["icon_url"] = Config.IconURL
            },
            ["fields"] = fields,
            ["footer"] = {
                ["text"] = Config.BotName .. " • " .. os.date(Config.DateFormat),
            },
        }
    }

    PerformHttpRequest(Config.WebhookURL, function(err, text, headers) end, 'POST', json.encode({
        username = Config.BotName,
        avatar_url = Config.IconURL,
        embeds = embed
    }), { ['Content-Type'] = 'application/json' })
end

RegisterNetEvent('esx_ticket:createTicket', function(data)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    MySQL.insert('INSERT INTO tickets (identifier, sender_name, title, reason) VALUES (?, ?, ?, ?)', {
        xPlayer.identifier,
        xPlayer.getName(),
        data.title,
        data.reason
    }, function(id)
        if not id then return end
        
        xPlayer.showNotification(string.format(Config.Locale.TicketCreated, id))

        local xPlayers = ESX.GetPlayers()
        for i=1, #xPlayers do
            local xTarget = ESX.GetPlayerFromId(xPlayers[i])
            if IsAdmin(xTarget) then
                xTarget.showNotification(string.format(Config.Locale.AdminNotify, id, xPlayer.getName()))
            end
        end

        local fields = {
            { name = "Player", value = xPlayer.getName(), inline = true },
            { name = "ID", value = tostring(src), inline = true },
            { name = "Ticket ID", value = "#"..tostring(id), inline = true },
            { name = "Title", value = data.title, inline = false },
            { name = "Reason", value = "```"..data.reason.."```", inline = false }
        }
        SendDiscordLog("🔔 New Ticket Created", Config.Colors.New, fields)
    end)
end)

ESX.RegisterServerCallback('esx_ticket:getTickets', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if IsAdmin(xPlayer) then
        MySQL.query('SELECT * FROM tickets WHERE status != ? ORDER BY created_at DESC', {'closed'}, function(result)
            cb(result or {})
        end)
    else
        cb(false)
    end
end)

RegisterNetEvent('esx_ticket:adminAction', function(ticketId, action)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)

    if not IsAdmin(xPlayer) then return end

    if action == 'goto' then
        MySQL.scalar('SELECT identifier FROM tickets WHERE id = ?', {ticketId}, function(identifier)
            if identifier then
                local targetPlayer = ESX.GetPlayerFromIdentifier(identifier)
                if targetPlayer then
                    xPlayer.setCoords(targetPlayer.getCoords(true))
                    xPlayer.showNotification(Config.Locale.Teleported)
                else
                    xPlayer.showNotification(Config.Locale.PlayerOffline)
                end
            end
        end)
        return
    end

    local newStatus = (action == 'close') and 'closed' or 'claimed'
    
    MySQL.update('UPDATE tickets SET status = ?, admin_claimed = ? WHERE id = ?', {
        newStatus,
        (action == 'claim' and xPlayer.getName() or nil),
        ticketId
    }, function(affectedRows)
        if action == 'close' then
            xPlayer.showNotification(string.format(Config.Locale.TicketClosed, ticketId))
            
            local fields = {
                { name = "Ticket ID", value = "#"..tostring(ticketId), inline = true },
                { name = "Closed By", value = xPlayer.getName(), inline = true }
            }
            SendDiscordLog("🔴 Ticket Closed", Config.Colors.Closed, fields)
        else
            xPlayer.showNotification(string.format(Config.Locale.TicketClaimed, ticketId))
            
            local fields = {
                { name = "Ticket ID", value = "#"..tostring(ticketId), inline = true },
                { name = "Claimed By", value = xPlayer.getName(), inline = true }
            }
            SendDiscordLog("🟡 Ticket Claimed", Config.Colors.Claimed, fields)
        end
    end)
end)