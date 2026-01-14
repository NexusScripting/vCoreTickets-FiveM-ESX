# vCore Ticket System

Clean, modern Ticket-System for ESX with optimized performance.

## Features

* **Modern Dashboard:** Clean UI with smooth animations.
* **Discord Integration:** Professional embeds for ticket creation, claiming, and closing.
* **State Management:** Tickets have statuses (Open, Claimed, Closed).
* **Admin Tools:** Claim tickets, teleport to players, and close tickets via UI.
* **Zero Latency:** Optimized for performance (0.00ms idle).
* **Customizable:** Fully configurable via `config.lua`.

## Requirements

* [es_extended](https://github.com/esx-framework/esx_core) (Legacy)
* [oxmysql](https://github.com/overextended/oxmysql)

## Installation

1.  **Download & Extract**
    * Download the script and extract it to your `resources` folder.
    * **IMPORTANT:** NEVER rename the folder! Always name it `vCore_Ticket`.

2.  **Database Import**
    * Import the `sql.sql` file into your database.

3.  **Configuration**
    * Open `config.lua`.
    * Set your **Discord Webhook URL**.
    * Configure your Admin Groups (`superadmin`, `mod`).

4.  **Server Config**
    * Add the following line to your `server.cfg`
    ensure vCore_Ticket

## Usage

### For Players
* **Command:** `/report`
* **Keybind:** `F10`

### For Admins
* **Command:** `/tickets`

## Troubleshooting

---

*Created by vCore • Have fun and make sure to join our discord*
https://discord.gg/eZkyyMfDce