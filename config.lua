Config = {}

Config.DateFormat = "%d/%m/%Y %H:%M"

Config.UserCommand = "report"
Config.AdminCommand = "tickets" 
Config.OpenKey = "F10"

Config.AdminGroups = {
    ['superadmin'] = true,
    ['admin'] = true,
    ['mod'] = true
}

Config.WebhookURL = "YOUR_WEBHOOK_URL_HERE"
Config.BotName = "Ticket System"
Config.ServerName = "vCore Roleplay"
Config.IconURL = "https://i.imgur.com/ZcNwBz3.png"

Config.Colors = {
    New = 5763719,
    Claimed = 16776960,
    Closed = 15548997   
}

Config.Locale = {
    TicketCreated = "Ticket #%s created successfully. Please wait for support.",
    AdminNotify = "[TICKET] New Ticket #%s by %s",
    TicketClaimed = "You are now handling Ticket #%s.",
    TicketClosed = "Ticket #%s has been closed.",
    NoPermission = "Access denied.",
    Teleported = "Teleported to ticket owner.",
    PlayerOffline = "Player is currently offline."
}