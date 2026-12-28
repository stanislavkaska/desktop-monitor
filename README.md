# Antigravity Desktop Monitor (Rainmeter 5.0 + Windows 11)

Moderní celovýškový systémový monitor pro **Rainmeter 5.0** v jednotném designu **Midnight Sapphire Glass**, sladěný s tmavým modrým motivem Windows 11 a doplněný o živé sledování týdenních a 5hodinových limitů **Google Antigravity** a dvojici vlastních tapet (plocha + zamykací obrazovka).

🌐 **Živá prezentace:** `https://monitor.zkusmo.cz/`

---

## Co sada obsahuje

### 1. Rainmeter skiny (`skins/CustomMonitor/`)
- **Celovýškový postranní panel (`Dashboard/Dashboard.ini`)** – ukotvený na celou výšku pracovní plochy (`#WORKAREAHEIGHT#`) nad hlavním panelem:
  - **Procesor** – živá frekvence v GHz (včetně boostu přes Windows PerfMon), vytížení %, počet jader/vláken, ukazatel a živý graf v čase.
  - **Grafika (GPU)** – aktuální vytížení GPU (`UsageMonitor` / `Alias=GPU`), vyhrazená + sdílená paměť GPU v GB a živý graf.
  - **Paměť (RAM)** – obsazená / celková paměť v GB, procenta, typ a takt paměti, volná kapacita a graf v čase.
  - **Disk (`C:`)** – obsazená / celková kapacita, volné místo, živá aktivita disku (`% Disk Time`) a graf v čase.
  - **Síť** – rychlost stahování (`▼`) a odesílání (`▲`) s automatickým škálováním jednotek a duálním živým grafem.
  - **Antigravity** – živé čerpání všech 4 oficiálních limitů (**Gemini týden / 5h**, **Claude/GPT týden / 5h**) přes oficiální příkaz `agy usage --json`, včetně přesného místního data a času resetu i odpočtu. Kliknutím na nadpis *Antigravity* se limity okamžitě obnoví.
- **Samostatné modulární widgety** – každou sekci (`CPU`, `GPU`, `Memory`, `Disk`, `Network`, `Antigravity`) lze na plochu umístit i samostatně.
- **Sdílené nastavení (`@Resources/Variables.inc`)** – centrální úprava barev, fontů, šířky, popisků hardwaru a písmene disku.

### 2. Vlastní 3D tapety (`wallpapers/`, 1920×1200 · 16:10)
- `Antigravity_Wallpaper.png` – modré 3D vrstvené logo Antigravity posunuté doprava mimo levý panel, s hladkým ditherovaným tmavě modrým pozadím bez pruhování.
- `Antigravity_LockScreen.png` – barevná 3D varianta loga Antigravity vycentrovaná na střed pro zamykací a přihlašovací obrazovku.
- `Antigravity_LockScreen_lower.png` – barevná varianta posunutá níže pod hodiny zamykací obrazovky Windows 11.

---

## Požadavky
- **Windows 10 / 11**
- **[Rainmeter 5.0+](https://www.rainmeter.net/)**
- **Oficiální Antigravity CLI (`agy`)** pro živé čtení limitů:
  ```powershell
  irm https://antigravity.google/cli/install.ps1 | iex
  ```
  *(CLI automaticky sdílí přihlášení s desktopovou aplikací Antigravity přes Windows Credential Manager, případně se přihlaste jednorázově příkazem `agy login`.)*

---

## Rychlá instalace

```powershell
git clone https://github.com/stanislavkaska/desktop-monitor.git
cd desktop-monitor

# Nainstaluje pouze skiny do Rainmeteru:
.\install.ps1

# Nebo nainstaluje skiny, automaticky zjistí váš hardware a rovnou nastaví tapety:
.\install.ps1 -AutoDetectHardware -ApplyWallpapers -UseLowerLockScreen
```

---

## Publikace webu na GitHub Pages
Statický web je připraven ve složce `docs/`. Po nahrání repozitáře na GitHub:
1. Otevřete na GitHubu **Settings → Pages**.
2. V sekci **Build and deployment** zvolte **Source: Deploy from a branch**.
3. Vyberte větev **`main`** a složku **`/docs`**, poté klikněte na **Save**.
4. Během minuty bude web dostupný na `https://stanislavkaska.github.io/desktop-monitor/`.

---

## Licence a ochranné známky
- **Kód, Rainmeter skiny, skripty a web (`docs/`):** publikováno pod licencí **[MIT](LICENSE)**.
- **Písma na webu:** `Inter` a `JetBrains Mono` (SIL Open Font License 1.1 přes Google Fonts).
- **Neoficiální komunitní projekt:** Tento repozitář je soukromý / neoficiální projekt a není nijak spojen se společnostmi Google, Microsoft, Anthropic, OpenAI, AMD ani tvůrci Rainmeteru, ani jimi není schválen.
- **Tapety a loga (`wallpapers/`):** Tapety jsou vlastní nekomerční fanouškovské 3D úpravy určené pro osobní použití na ploše. Všechny ochranné známky, názvy produktů a loga (Google Antigravity, Gemini, Windows 11, Rainmeter, Claude, GPT, AMD Ryzen, Radeon) jsou majetkem příslušných vlastníků.

