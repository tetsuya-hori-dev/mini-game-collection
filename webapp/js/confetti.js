function confetti(options) {
    const canvas = document.createElement('canvas');
    canvas.style.position = 'fixed';
    canvas.style.top = '0';
    canvas.style.left = '0';
    canvas.style.width = '100vw';
    canvas.style.height = '100vh';
    canvas.style.pointerEvents = 'none';
    canvas.style.zIndex = '99999';
    document.body.appendChild(canvas);

    const ctx = canvas.getContext('2d');
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;

    const colors = ['#ffd700', '#ff4500', '#1e90ff', '#32cd32', '#ff69b4', '#da70d6'];
    const particles = [];

    // 指定された枚数の紙吹雪を作成
    const count = options.particleCount || 100;
    for (let i = 0; i < count; i++) {
        particles.push({
            x: canvas.width / 2 + (Math.random() - 0.5) * (options.spread || 70) * 4,
            y: canvas.height * (options.origin ? options.origin.y : 0.6),
            vx: (Math.random() - 0.5) * 15,
            vy: -Math.random() * 20 - 5,
            r: Math.random() * 6 + 4,
            color: colors[Math.floor(Math.random() * colors.length)],
            opacity: 1
        });
    }

    // アニメーションループ
    function update() {
        ctx.clearRect(0, 0, canvas.width, canvas.height);
        let alive = false;

        particles.forEach(p => {
            if (p.opacity > 0) {
                alive = true;
                p.x += p.vx;
                p.y += p.vy;
                p.vy += 0.3; // 重力
                p.opacity -= 0.005;

                ctx.beginPath();
                ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
                ctx.fillStyle = p.color;
                ctx.globalAlpha = Math.opacity = Math.max(0, p.opacity);
                ctx.fill();
            }
        });

        if (alive) {
            requestAnimationFrame(update);
        } else {
            canvas.remove();
        }
    }
    update();
}