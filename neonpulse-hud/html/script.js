window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === 'show') {
        const hud = document.getElementById('hud-container');
        if (data.show) {
            hud.classList.remove('hidden');
        } else {
            hud.classList.add('hidden');
        }
    }

    if (data.action === 'update') {
        // Status bars
        updateBar('health', data.health);
        updateBar('armor', data.armor);
        updateBar('hunger', data.hunger);
        updateBar('thirst', data.thirst);
        updateBar('stress', data.stress);

        // Oxygen
        const oxygenBar = document.getElementById('oxygen-bar');
        if (data.oxygen < 100) {
            oxygenBar.style.display = 'flex';
            updateBar('oxygen', data.oxygen);
        } else {
            oxygenBar.style.display = 'none';
        }

        // Voice
        updateVoice(data.voice);

        // Money
        document.getElementById('cash-amount').textContent = '$' + formatMoney(data.cash);
        document.getElementById('bank-amount').textContent = '$' + formatMoney(data.bank);

        // Speedometer
        const speedo = document.getElementById('speedometer');
        if (data.inVehicle) {
            speedo.classList.remove('hidden');
            document.getElementById('speed-value').textContent = data.speed;
            document.getElementById('speed-unit').textContent = data.unit ? data.unit.toUpperCase() : 'KMH';

            const maxSpeed = 240;
            const circumference = 327;
            const progress = Math.min(data.speed / maxSpeed, 1);
            document.getElementById('speed-arc').style.strokeDashoffset = circumference - (circumference * progress);

            // Fuel
            document.getElementById('fuel-fill').style.width = data.fuel + '%';

            // Gear
            document.getElementById('gear-value').textContent = data.gear === 0 ? 'R' : data.gear;
        } else {
            speedo.classList.add('hidden');
        }

        // Low alerts
        checkLowAlert('health', data.health, 25);
        checkLowAlert('hunger', data.hunger, 25);
        checkLowAlert('thirst', data.thirst, 25);
    }
});

function updateBar(name, value) {
    const fill = document.getElementById(name + '-fill');
    const glow = fill.parentElement.querySelector('.' + name + '-glow');
    const valSpan = document.getElementById(name + '-value');

    fill.style.width = value + '%';
    if (glow) glow.style.width = value + '%';
    if (valSpan) valSpan.textContent = value;
}

function updateVoice(level) {
    for (let i = 1; i <= 3; i++) {
        const dot = document.getElementById('voice-' + i);
        if (i <= level) {
            dot.classList.add('active');
        } else {
            dot.classList.remove('active');
        }
    }
}

function checkLowAlert(name, value, threshold) {
    const bar = document.getElementById(name + '-bar');
    if (bar) {
        if (value <= threshold) {
            bar.classList.add('low-alert');
        } else {
            bar.classList.remove('low-alert');
        }
    }
}

function formatMoney(amount) {
    return amount.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',');
}
