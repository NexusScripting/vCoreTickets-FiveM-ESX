$(document).ready(function() {
    window.addEventListener('message', function(event) {
        let data = event.data;

        if (data.action === "openUserMenu") {
            $(".dashboard-wrapper").css("display", "grid").hide().fadeIn(300);
            $("#nav-admin").hide();
            switchPage('create');
        } 
        
        if (data.action === "openAdminMenu") {
            $(".dashboard-wrapper").css("display", "grid").hide().fadeIn(300);
            $("#nav-admin").show();
            switchPage('admin');
            renderTickets(data.tickets);
        }

        if (data.action === "close") closeMenu();
    });

    $("#close-btn").click(function() { closeMenu(); });
    $(document).keyup(function(e) { if (e.key === "Escape") closeMenu(); });

    $("#submit-ticket").click(function() {
        const title = $("#ticket-title").val();
        const reason = $("#ticket-reason").val();
        const btn = $(this);

        if(title.length < 3 || reason.length < 5) {
            showToast("Please fill out all fields!", "error");
            return;
        }

        btn.html('<i class="fa-solid fa-circle-notch fa-spin"></i> Sending...');
        setTimeout(() => {
            $.post('https://vCore_Ticket/submitTicket', JSON.stringify({ title: title, reason: reason }));
            $("#ticket-title").val(""); $("#ticket-reason").val("");
            btn.html('<span>Submit Ticket</span> <i class="fa-solid fa-paper-plane"></i>');
            closeMenu();
        }, 500);
    });
});

function closeMenu() {
    $(".dashboard-wrapper").fadeOut(200, function() { $(this).css("display", "none"); });
    $.post('https://vCore_Ticket/close', JSON.stringify({}));
}

function switchPage(pageName) {
    $("#page-create, #page-admin").hide();
    $(".nav-item").removeClass("active");
    if(pageName === 'create') { $("#page-create").fadeIn(300); $("#nav-create").addClass("active"); }
    else if(pageName === 'admin') { $("#page-admin").fadeIn(300); $("#nav-admin").addClass("active"); }
}

function renderTickets(tickets) {
    const container = $("#ticket-list");
    const subtitle = $("#admin-subtitle");
    container.html("");

    if (!tickets || tickets.length === 0) {
        subtitle.text("All caught up.");
        container.html('<div class="empty-state"><i class="fa-solid fa-mug-hot"></i><h3>No Tickets</h3><p>Time for a coffee break.</p></div>');
        return;
    }
    subtitle.text(`${tickets.length} Active Tickets`);

    tickets.forEach(ticket => {
        let badgeClass = ticket.status === 'open' ? 'open' : 'claimed';
        let badgeText = ticket.status === 'open' ? 'OPEN' : 'CLAIMED';
        let claimedBy = ticket.admin_claimed ? ` (${ticket.admin_claimed})` : '';

        let html = `
            <div class="ticket-card">
                <div>
                    <span class="badge ${badgeClass}">${badgeText}</span> <small style="color:#aaa;">${claimedBy}</small>
                    <h3 style="margin:5px 0; color:white;">${ticket.title}</h3>
                    <p style="margin:0; color:#aaa; font-size:0.9rem;">${ticket.sender_name}: ${ticket.reason}</p>
                </div>
                <div style="display:flex;">
                    <button class="btn-icon action-claim" title="Claim Ticket" onclick="adminAction(${ticket.id}, 'claim')"><i class="fa-solid fa-hand-point-up"></i></button>
                    <button class="btn-icon" style="background:#444; color:white;" title="Teleport" onclick="adminAction(${ticket.id}, 'goto')"><i class="fa-solid fa-location-crosshairs"></i></button>
                    <button class="btn-icon action-close" title="Close Ticket" onclick="adminAction(${ticket.id}, 'close')"><i class="fa-solid fa-check"></i></button>
                </div>
            </div>`;
        container.append(html);
    });
}

function showToast(msg, type="info") {
    let color = type === "error" ? "#ef4444" : "#6366f1";
    $("#toast-container").append(`<div class="toast" style="border-left-color:${color}">${msg}</div>`);
    setTimeout(() => $(".toast").first().fadeOut(300, function(){$(this).remove()}), 3000);
}

window.adminAction = function(id, act) {
    $.post('https://vCore_Ticket/adminAction', JSON.stringify({id: id, action: act}));
}