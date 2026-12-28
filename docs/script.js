(() => {
  // 1. Přepínač Plocha / Zamykací obrazovka
  const segBtns = document.querySelectorAll('.seg-btn');
  const viewDesktop = document.getElementById('view-desktop');
  const viewLock = document.getElementById('view-lockscreen');

  segBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      segBtns.forEach((b) => {
        b.classList.remove('active');
        b.setAttribute('aria-selected', 'false');
      });
      btn.classList.add('active');
      btn.setAttribute('aria-selected', 'true');
      const isLock = btn.dataset.mode === 'lockscreen';
      viewDesktop.classList.toggle('active', !isLock);
      viewLock.classList.toggle('active', isLock);
    });
  });

  // 2. Aktuální český čas pro taskbar a zamykací obrazovku
  const tbTime = document.getElementById('tb-time');
  const tbDate = document.getElementById('tb-date');
  const lockTime = document.getElementById('lock-time');
  const lockDate = document.getElementById('lock-date');
  const agTime = document.getElementById('sim-ag-time');

  function updateClocks() {
    const now = new Date();
    const hm = now.toLocaleTimeString('cs-CZ', { hour: '2-digit', minute: '2-digit' });
    const dShort = now.toLocaleDateString('cs-CZ');
    const dLong = now.toLocaleDateString('cs-CZ', { weekday: 'long', day: 'numeric', month: 'long' });
    if (tbTime) tbTime.textContent = hm;
    if (tbDate) tbDate.textContent = dShort;
    if (lockTime) lockTime.textContent = hm;
    if (lockDate) lockDate.textContent = dLong;
    if (agTime) agTime.textContent = `čerpání · ${hm}`;
  }
  updateClocks();
  setInterval(updateClocks, 15000);

  // Kliknutí na kartu Antigravity simuluje ruční refresh
  const agCard = document.getElementById('sim-ag-card');
  if (agCard) {
    agCard.addEventListener('click', () => {
      if (agTime) {
        agTime.textContent = 'obnovuji...';
        setTimeout(updateClocks, 450);
      }
    });
  }

  // 3. Živá simulace histogramů v náhledu Rainmeter panelu
  const HISTORY = 56;
  const series = {
    cpu: Array.from({ length: HISTORY }, () => 4 + Math.random() * 14),
    gpu: Array.from({ length: HISTORY }, () => Math.random() < 0.75 ? Math.random() * 4 : 6 + Math.random() * 12),
    ram: Array.from({ length: HISTORY }, () => 28.6 + (Math.random() - 0.5) * 0.8),
    disk: Array.from({ length: HISTORY }, () => Math.random() < 0.8 ? Math.random() * 2.5 : 4 + Math.random() * 14),
    netDown: Array.from({ length: HISTORY }, () => Math.random() < 0.7 ? Math.random() * 18 : 25 + Math.random() * 65),
    netUp: Array.from({ length: HISTORY }, () => Math.random() < 0.8 ? Math.random() * 8 : 12 + Math.random() * 28),
  };

  function drawHistogram(canvasId, data, color, maxVal = 100, secondData = null, secondColor = null) {
    const canvas = document.getElementById(canvasId);
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const w = canvas.width;
    const h = canvas.height;
    ctx.clearRect(0, 0, w, h);

    const step = w / data.length;
    ctx.fillStyle = color;
    for (let i = 0; i < data.length; i++) {
      const val = Math.min(maxVal, Math.max(0, data[i]));
      const barH = (val / maxVal) * h;
      ctx.fillRect(i * step, h - barH, Math.max(1.5, step - 1), barH);
    }

    if (secondData && secondColor) {
      ctx.fillStyle = secondColor;
      for (let i = 0; i < secondData.length; i++) {
        const val = Math.min(maxVal, Math.max(0, secondData[i]));
        const barH = (val / maxVal) * h;
        ctx.fillRect(i * step, h - barH, Math.max(1.5, step - 1), barH);
      }
    }
  }

  function stepSimulation() {
    const cpu = Math.max(2, Math.min(48, series.cpu[HISTORY - 1] + (Math.random() - 0.48) * 10));
    const gpu = Math.random() < 0.8 ? Math.random() * 6 : 8 + Math.random() * 16;
    const ram = Math.max(27, Math.min(34, series.ram[HISTORY - 1] + (Math.random() - 0.5) * 0.4));
    const disk = Math.random() < 0.82 ? Math.random() * 2.4 : 4 + Math.random() * 18;
    const netDown = Math.random() < 0.65 ? 1 + Math.random() * 16 : 20 + Math.random() * 75;
    const netUp = Math.random() < 0.78 ? 0.4 + Math.random() * 8 : 10 + Math.random() * 32;

    series.cpu.push(cpu); series.cpu.shift();
    series.gpu.push(gpu); series.gpu.shift();
    series.ram.push(ram); series.ram.shift();
    series.disk.push(disk); series.disk.shift();
    series.netDown.push(netDown); series.netDown.shift();
    series.netUp.push(netUp); series.netUp.shift();

    const ghz = (1.55 + (cpu / 100) * 2.6).toFixed(2);
    const cpuInt = Math.round(cpu);
    const gpuInt = Math.round(gpu);
    const ramUsed = ((ram / 100) * 31.2).toFixed(1);
    const ramFree = (31.2 - parseFloat(ramUsed)).toFixed(1);

    const setEl = (id, text) => { const el = document.getElementById(id); if (el) el.textContent = text; };
    const setBar = (id, pct) => { const el = document.getElementById(id); if (el) el.style.width = `${Math.min(100, Math.max(0, pct))}%`; };

    setEl('sim-cpu-val', `${ghz} GHz · ${cpuInt}%`);
    setBar('sim-cpu-bar', cpuInt);

    setEl('sim-gpu-val', `${gpuInt}%`);
    setBar('sim-gpu-bar', gpuInt);
    setEl('sim-gpu-sub', `Radeon 840M · Paměť: ${(1.35 + gpu * 0.018).toFixed(2)} GB`);

    setEl('sim-ram-val', `${ramUsed} / 31.2 GB (${Math.round(ram)}%)`);
    setBar('sim-ram-bar', ram);
    setEl('sim-ram-sub', `LPDDR5X 7500 MHz · Volná: ${ramFree} GB`);

    setEl('sim-disk-sub', `Volné: 827.8 GB · Aktivita: ${disk.toFixed(1)}%`);

    setEl('sim-net-down', `▼ ${(netDown * 4.2).toFixed(1)} kB/s`);
    setEl('sim-net-up', `▲ ${(netUp * 1.9).toFixed(1)} kB/s`);

    drawHistogram('chart-cpu', series.cpu, 'rgba(56, 189, 248, 0.52)', 60);
    drawHistogram('chart-gpu', series.gpu, 'rgba(56, 189, 248, 0.52)', 40);
    drawHistogram('chart-ram', series.ram, 'rgba(56, 189, 248, 0.50)', 100);
    drawHistogram('chart-disk', series.disk, 'rgba(56, 189, 248, 0.52)', 35);
    drawHistogram('chart-net', series.netDown, 'rgba(56, 189, 248, 0.55)', 100, series.netUp, 'rgba(147, 197, 253, 0.55)');
  }

  stepSimulation();
  setInterval(stepSimulation, 1000);

  // 4. Kopírování příkazů do schránky
  document.querySelectorAll('.copy-btn').forEach((btn) => {
    btn.addEventListener('click', async () => {
      const text = btn.dataset.copy || '';
      try {
        await navigator.clipboard.writeText(text);
        const orig = btn.textContent;
        btn.textContent = 'Zkopírováno ✓';
        btn.classList.add('copied');
        setTimeout(() => {
          btn.textContent = orig;
          btn.classList.remove('copied');
        }, 1800);
      } catch {
        btn.textContent = 'Chyba';
      }
    });
  });

  // 5. Lightbox pro zvětšení tapet
  const lb = document.getElementById('lightbox');
  const lbImg = document.getElementById('lightbox-img');
  const lbCap = document.getElementById('lightbox-cap');
  const lbClose = document.getElementById('lightbox-close');

  function closeLightbox() {
    lb.classList.remove('open');
    lb.setAttribute('aria-hidden', 'true');
  }

  document.querySelectorAll('.wp-thumb-btn').forEach((btn) => {
    btn.addEventListener('click', () => {
      lbImg.src = btn.dataset.full;
      lbImg.alt = btn.dataset.caption || '';
      lbCap.textContent = btn.dataset.caption || '';
      lb.classList.add('open');
      lb.setAttribute('aria-hidden', 'false');
    });
  });

  if (lbClose) lbClose.addEventListener('click', closeLightbox);
  if (lb) lb.addEventListener('click', (e) => { if (e.target === lb) closeLightbox(); });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeLightbox(); });
})();
