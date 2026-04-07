/**
 * NeuralRoute 3D Globe — Monochromatic Neon Edition
 * deck.gl _GlobeView + Clickable Countries + Shipment Focus Mode
 */
(function () {
  'use strict';

  // ═══════════════════════════════════════════════════════════════════
  // CONFIGURATION
  // ═══════════════════════════════════════════════════════════════════
  const FIREBASE_CONFIG = {
    apiKey: 'AIzaSyAiGaTVS5MFL9v-EfNjqVLNvp3NE_ku3eA',
    authDomain: 'skilled-bee-492117-b4.firebaseapp.com',
    databaseURL: 'https://skilled-bee-492117-b4-default-rtdb.firebaseio.com',
    projectId: 'skilled-bee-492117-b4',
    storageBucket: 'skilled-bee-492117-b4.firebasestorage.app',
    messagingSenderId: '970934825105',
    appId: '1:970934825105:web:fba67167255f1c8c038f30',
  };
  const WORLD_ATLAS_URL = 'https://unpkg.com/world-atlas@2/countries-110m.json';

  // ═══════════════════════════════════════════════════════════════════
  // CITY / COUNTRY LOOKUP
  // ═══════════════════════════════════════════════════════════════════
  const CITY_COORDS = {
    'Mumbai': [72.8777, 19.0760], 'Singapore': [103.8198, 1.3521],
    'Singapore Port': [103.8198, 1.3521], 'Shanghai': [121.4737, 31.2304],
    'Rotterdam': [4.4777, 51.9244], 'Los Angeles': [-118.2437, 34.0522],
    'Dubai': [55.2708, 25.2048], 'Tokyo': [139.6917, 35.6895],
    'Hong Kong': [114.1694, 22.3193], 'Busan': [129.0756, 35.1796],
    'Sydney': [151.2093, -33.8688], 'Cape Town': [18.4241, -33.9249],
    'Tanjung Pelepas': [103.5509, 1.3621], 'Port Klang': [101.3901, 3.0008],
    'Hamburg': [9.9937, 53.5511], 'New York': [-74.0060, 40.7128],
  };

  // Map city name → { id: ISO 3166-1 numeric string, name: country name }
  const CITY_TO_COUNTRY = {
    'Mumbai': { id: '356', name: 'India' },
    'Singapore': { id: '702', name: 'Singapore' },
    'Singapore Port': { id: '702', name: 'Singapore' },
    'Shanghai': { id: '156', name: 'China' },
    'Hong Kong': { id: '156', name: 'China' },
    'Rotterdam': { id: '528', name: 'Netherlands' },
    'Los Angeles': { id: '840', name: 'United States' },
    'New York': { id: '840', name: 'United States' },
    'Dubai': { id: '784', name: 'UAE' },
    'Tokyo': { id: '392', name: 'Japan' },
    'Busan': { id: '410', name: 'South Korea' },
    'Sydney': { id: '36', name: 'Australia' },
    'Cape Town': { id: '710', name: 'South Africa' },
    'Tanjung Pelepas': { id: '458', name: 'Malaysia' },
    'Port Klang': { id: '458', name: 'Malaysia' },
    'Hamburg': { id: '276', name: 'Germany' },
  };

  // Country names keyed by numeric ISO string (for world-atlas feature IDs)
  const COUNTRY_NAMES = {
    '4':'Afghanistan','8':'Albania','12':'Algeria','24':'Angola','32':'Argentina',
    '36':'Australia','40':'Austria','56':'Belgium','68':'Bolivia','76':'Brazil',
    '100':'Bulgaria','116':'Cambodia','120':'Cameroon','124':'Canada',
    '144':'Sri Lanka','152':'Chile','156':'China','170':'Colombia','191':'Croatia',
    '196':'Cyprus','203':'Czech Republic','208':'Denmark','818':'Egypt',
    '231':'Ethiopia','246':'Finland','250':'France','276':'Germany','288':'Ghana',
    '300':'Greece','320':'Guatemala','348':'Hungary','356':'India','360':'Indonesia',
    '364':'Iran','372':'Ireland','376':'Israel','380':'Italy','388':'Jamaica',
    '392':'Japan','400':'Jordan','398':'Kazakhstan','404':'Kenya','410':'South Korea',
    '414':'Kuwait','418':'Laos','422':'Lebanon','458':'Malaysia','484':'Mexico',
    '504':'Morocco','508':'Mozambique','516':'Namibia','524':'Nepal',
    '528':'Netherlands','554':'New Zealand','566':'Nigeria','578':'Norway',
    '586':'Pakistan','608':'Philippines','616':'Poland','620':'Portugal',
    '630':'Puerto Rico','634':'Qatar','642':'Romania','643':'Russia',
    '682':'Saudi Arabia','686':'Senegal','694':'Sierra Leone','705':'Slovenia',
    '706':'Somalia','710':'South Africa','724':'Spain','144':'Sri Lanka',
    '729':'Sudan','752':'Sweden','756':'Switzerland','760':'Syria',
    '158':'Taiwan','764':'Thailand','788':'Tunisia','792':'Turkey',
    '800':'Uganda','784':'UAE','804':'Ukraine','826':'United Kingdom',
    '840':'United States','858':'Uruguay','862':'Venezuela','704':'Vietnam',
    '887':'Yemen','894':'Zambia','716':'Zimbabwe','702':'Singapore',
    '344':'Hong Kong','446':'Macau','50':'Bangladesh','64':'Bhutan',
    '104':'Myanmar','144':'Sri Lanka',
  };

  // ═══════════════════════════════════════════════════════════════════
  // NEON COLOR PALETTE
  // ═══════════════════════════════════════════════════════════════════
  const N = {
    ocean:           [10,  42,  100, 255],   // dark-medium blue (clearly above background)
    land:            [22,  65,  145, 255],   // medium blue (clearly above ocean)
    border:          [0,  200,  255, 200],   // bright neon cyan borders
    landSelected:    [0,  130,  230, 255],   // vivid selected blue
    borderSelected:  [0,  235,  255, 255],   // full bright cyan
    landConnected:   [0,   88,  175, 235],   // medium-bright blue
    borderConnected: [0,  205,  245, 210],   // bright connected cyan
    landFaded:       [5,   16,   40, 210],   // near-background (slightly visible)
    borderFaded:     [0,   55,   90,  40],   // barely visible dim border
    portGlow:        [0,  190,  255,  32],   // port halo glow
    portDot:         [0,  225,  255, 225],   // bright cyan port dot
  };

  // Arc colors (neon palette)
  function getRiskColor(s) {
    if (s <= 40) return [0, 255, 140, 230];
    if (s <= 70) return [255, 210, 0, 230];
    return [255, 45, 90, 230];
  }
  function getRiskTargetColor(s) {
    if (s <= 40) return [0, 200, 110, 230];
    if (s <= 70) return [255, 160, 0, 230];
    return [210, 0, 55, 230];
  }
  function riskLabel(s) {
    if (s <= 40) return { text: 'Low', cls: 'green' };
    if (s <= 70) return { text: 'Medium', cls: 'yellow' };
    return { text: 'High', cls: 'red' };
  }
  function statusClass(s) {
    if (!s) return 'status-transit';
    const l = s.toLowerCase();
    if (l.includes('delay')) return 'status-delayed';
    if (l.includes('deliver')) return 'status-delivered';
    return 'status-transit';
  }
  function riskBarColor(s) {
    if (s <= 40) return '#00ff8c';
    if (s <= 70) return '#ffd700';
    return '#ff3264';
  }

  // ═══════════════════════════════════════════════════════════════════
  // MATH UTILITIES
  // ═══════════════════════════════════════════════════════════════════
  function calcFitZoom(margin) {
    margin = margin !== undefined ? margin : 0.12;
    const minDim = Math.min(window.innerWidth, window.innerHeight);
    const targetDiam = minDim * (1 - margin * 2);
    return Math.max(-1, Math.min(2, Math.log2(targetDiam * Math.PI / 512)));
  }

  function interpolateGreatCircle(src, tgt, t) {
    const toR = d => d * Math.PI / 180, toD = d => d * 180 / Math.PI;
    const la1 = toR(src[1]), ln1 = toR(src[0]);
    const la2 = toR(tgt[1]), ln2 = toR(tgt[0]);
    const d = Math.acos(Math.max(-1, Math.min(1,
      Math.sin(la1)*Math.sin(la2) + Math.cos(la1)*Math.cos(la2)*Math.cos(ln2-ln1))));
    if (d < 1e-6) return [...src];
    const A = Math.sin((1-t)*d)/Math.sin(d), B = Math.sin(t*d)/Math.sin(d);
    const x = A*Math.cos(la1)*Math.cos(ln1) + B*Math.cos(la2)*Math.cos(ln2);
    const y = A*Math.cos(la1)*Math.sin(ln1) + B*Math.cos(la2)*Math.sin(ln2);
    const z = A*Math.sin(la1) + B*Math.sin(la2);
    return [toD(Math.atan2(y,x)), toD(Math.asin(Math.max(-1,Math.min(1,z))))];
  }

  // ═══════════════════════════════════════════════════════════════════
  // MOCK DATA (50 shipments)
  // ═══════════════════════════════════════════════════════════════════
  const MOCK_SHIPMENTS = [
    {id:'SHP001',origin:'Mumbai',dest:'Singapore',risk:45,status:'In Transit',carrier:'Maersk'},
    {id:'SHP002',origin:'Shanghai',dest:'Rotterdam',risk:82,status:'Delayed',carrier:'MSC'},
    {id:'SHP003',origin:'Los Angeles',dest:'Mumbai',risk:30,status:'Delivered',carrier:'CMA CGM'},
    {id:'SHP004',origin:'Singapore',dest:'Shanghai',risk:65,status:'In Transit',carrier:'Maersk'},
    {id:'SHP005',origin:'Rotterdam',dest:'Los Angeles',risk:90,status:'Delayed',carrier:'MSC'},
    {id:'SHP006',origin:'Mumbai',dest:'Rotterdam',risk:72,status:'In Transit',carrier:'CMA CGM'},
    {id:'SHP007',origin:'Shanghai',dest:'Singapore',risk:25,status:'Delivered',carrier:'Maersk'},
    {id:'SHP008',origin:'Los Angeles',dest:'Shanghai',risk:55,status:'In Transit',carrier:'MSC'},
    {id:'SHP009',origin:'Singapore',dest:'Mumbai',risk:78,status:'Delayed',carrier:'CMA CGM'},
    {id:'SHP010',origin:'Rotterdam',dest:'Singapore',risk:60,status:'In Transit',carrier:'Maersk'},
    {id:'SHP011',origin:'Mumbai',dest:'Shanghai',risk:58,status:'In Transit',carrier:'Maersk'},
    {id:'SHP012',origin:'Singapore',dest:'Rotterdam',risk:88,status:'Delayed',carrier:'MSC'},
    {id:'SHP013',origin:'Los Angeles',dest:'Mumbai',risk:35,status:'Delivered',carrier:'CMA CGM'},
    {id:'SHP014',origin:'Shanghai',dest:'Singapore',risk:62,status:'In Transit',carrier:'Maersk'},
    {id:'SHP015',origin:'Rotterdam',dest:'Los Angeles',risk:91,status:'Delayed',carrier:'MSC'},
    {id:'SHP016',origin:'Mumbai',dest:'Rotterdam',risk:74,status:'In Transit',carrier:'CMA CGM'},
    {id:'SHP017',origin:'Singapore',dest:'Shanghai',risk:28,status:'Delivered',carrier:'Maersk'},
    {id:'SHP018',origin:'Los Angeles',dest:'Singapore',risk:52,status:'In Transit',carrier:'MSC'},
    {id:'SHP019',origin:'Shanghai',dest:'Mumbai',risk:79,status:'Delayed',carrier:'CMA CGM'},
    {id:'SHP020',origin:'Rotterdam',dest:'Singapore',risk:66,status:'In Transit',carrier:'Maersk'},
    {id:'SHP021',origin:'Mumbai',dest:'Los Angeles',risk:85,status:'Delayed',carrier:'MSC'},
    {id:'SHP022',origin:'Singapore',dest:'Mumbai',risk:48,status:'In Transit',carrier:'CMA CGM'},
    {id:'SHP023',origin:'Shanghai',dest:'Rotterdam',risk:33,status:'Delivered',carrier:'Maersk'},
    {id:'SHP024',origin:'Los Angeles',dest:'Shanghai',risk:59,status:'In Transit',carrier:'MSC'},
    {id:'SHP025',origin:'Rotterdam',dest:'Mumbai',risk:93,status:'Delayed',carrier:'CMA CGM'},
    {id:'SHP026',origin:'Mumbai',dest:'Singapore',risk:54,status:'In Transit',carrier:'Maersk'},
    {id:'SHP027',origin:'Singapore',dest:'Los Angeles',risk:29,status:'Delivered',carrier:'MSC'},
    {id:'SHP028',origin:'Shanghai',dest:'Mumbai',risk:76,status:'Delayed',carrier:'CMA CGM'},
    {id:'SHP029',origin:'Los Angeles',dest:'Rotterdam',risk:61,status:'In Transit',carrier:'Maersk'},
    {id:'SHP030',origin:'Rotterdam',dest:'Shanghai',risk:57,status:'In Transit',carrier:'MSC'},
    {id:'SHP031',origin:'Mumbai',dest:'Singapore',risk:63,status:'In Transit',carrier:'Maersk'},
    {id:'SHP032',origin:'Shanghai',dest:'Rotterdam',risk:87,status:'Delayed',carrier:'MSC'},
    {id:'SHP033',origin:'Los Angeles',dest:'Mumbai',risk:40,status:'Delivered',carrier:'CMA CGM'},
    {id:'SHP034',origin:'Singapore',dest:'Shanghai',risk:68,status:'In Transit',carrier:'Maersk'},
    {id:'SHP035',origin:'Rotterdam',dest:'Los Angeles',risk:92,status:'Delayed',carrier:'MSC'},
    {id:'SHP036',origin:'Mumbai',dest:'Rotterdam',risk:75,status:'In Transit',carrier:'CMA CGM'},
    {id:'SHP037',origin:'Shanghai',dest:'Singapore',risk:28,status:'Delivered',carrier:'Maersk'},
    {id:'SHP038',origin:'Los Angeles',dest:'Shanghai',risk:55,status:'In Transit',carrier:'MSC'},
    {id:'SHP039',origin:'Singapore',dest:'Mumbai',risk:78,status:'Delayed',carrier:'CMA CGM'},
    {id:'SHP040',origin:'Rotterdam',dest:'Singapore',risk:60,status:'In Transit',carrier:'Maersk'},
    {id:'SHP041',origin:'Mumbai',dest:'Los Angeles',risk:85,status:'Delayed',carrier:'MSC'},
    {id:'SHP042',origin:'Singapore',dest:'Mumbai',risk:48,status:'In Transit',carrier:'CMA CGM'},
    {id:'SHP043',origin:'Shanghai',dest:'Rotterdam',risk:33,status:'Delivered',carrier:'Maersk'},
    {id:'SHP044',origin:'Los Angeles',dest:'Shanghai',risk:59,status:'In Transit',carrier:'MSC'},
    {id:'SHP045',origin:'Rotterdam',dest:'Mumbai',risk:93,status:'Delayed',carrier:'CMA CGM'},
    {id:'SHP046',origin:'Singapore',dest:'Mumbai',risk:88,status:'In Transit',carrier:'Maersk'},
    {id:'SHP047',origin:'Singapore',dest:'Rotterdam',risk:91,status:'In Transit',carrier:'MSC'},
    {id:'SHP048',origin:'Dubai',dest:'Mumbai',risk:42,status:'In Transit',carrier:'DP World'},
    {id:'SHP049',origin:'Tokyo',dest:'Los Angeles',risk:37,status:'Delivered',carrier:'NYK Line'},
    {id:'SHP050',origin:'Hong Kong',dest:'Rotterdam',risk:71,status:'In Transit',carrier:'OOCL'},
  ];

  // ═══════════════════════════════════════════════════════════════════
  // GLOBE APP
  // ═══════════════════════════════════════════════════════════════════
  class GlobeApp {
    constructor() {
      this.deckgl          = null;
      this.arcs            = new Map();    // id → arc data object
      this.countriesGeoJSON= null;
      this.riskHeatMap     = new Map();
      this.animTime        = 0;
      this.selectedCountry = null;  // { id, name, arcIds: Set, connectedIds: Set }
      this.highlightedArcId= null;  // single arc highlight on arc-click
      this.autoRotate      = true;
      this.firebaseReady   = false;
      this.updateQueued    = false;
      this._heatCacheVersion = -1;
      this._cachedHeatGeo  = null;

      const iz = calcFitZoom();
      this.viewState = { longitude: 60, latitude: 15, zoom: iz, maxZoom: 5, minZoom: iz - 1.5 };
    }

    // ─── INIT ─────────────────────────────────────────────────────────
    async init() {
      console.log('🌍 NeuralRoute Globe init');

      const GlobeView = deck._GlobeView || deck.GlobeView;
      if (!GlobeView) {
        console.error('GlobeView unavailable. deck keys:', Object.keys(deck));
        document.getElementById('loading-overlay').classList.add('hidden');
        return;
      }

      // Size canvas
      const canvas = document.getElementById('deck-canvas');
      const resizeCanvas = () => {
        canvas.width  = window.innerWidth;
        canvas.height = window.innerHeight;
        if (this.deckgl) {
          const nz = calcFitZoom();
          this.viewState = { ...this.viewState, zoom: nz, minZoom: nz - 1.5 };
          this.deckgl.setProps({ initialViewState: this.viewState });
          this.deckgl.redraw(true);
        }
      };
      resizeCanvas();
      window.addEventListener('resize', resizeCanvas);

      // Create Deck
      this.deckgl = new deck.Deck({
        canvas,
        width: '100%', height: '100%',
        initialViewState: this.viewState,
        controller: true,
        views: new GlobeView({ resolution: 10 }),
        layers: [],
        parameters: { clearColor: [0.0078, 0.047, 0.118, 1] }, // matches body #020c1e
        getTooltip: info => this._tooltip(info),
        onClick: (info, event) => this._handleClick(info, event),
        onViewStateChange: ({ viewState }) => {
          this.viewState = viewState;
          this.autoRotate = false;
          clearTimeout(this._rotateTimer);
          this._rotateTimer = setTimeout(() => { this.autoRotate = true; }, 6000);
        },
      });

      // Start animation immediately (shows ocean sphere)
      this._animate();

      // Wire UI buttons
      document.getElementById('panel-close').addEventListener('click', () => this._clearSelection());
      document.getElementById('badge-close').addEventListener('click', () => this._clearSelection());

      // Load atlas + Firebase in parallel
      const [atlasResult] = await Promise.allSettled([
        fetch(WORLD_ATLAS_URL).then(r => r.json()).then(topo => {
          this.countriesGeoJSON = topojson.feature(topo, topo.objects.countries);
          console.log('🗺️ World atlas ready,', this.countriesGeoJSON.features.length, 'countries');
        }),
        this._initFirebase(),
      ]);
      if (atlasResult.status === 'rejected') {
        this.countriesGeoJSON = { type: 'FeatureCollection', features: [] };
      }

      if (this.arcs.size === 0) this._loadMockData();

      // Dismiss loading
      const ov = document.getElementById('loading-overlay');
      ov && ov.classList.add('hidden');
      setTimeout(() => { ov && ov.remove(); }, 900);

      // Hint auto-dismiss
      setTimeout(() => {
        const h = document.getElementById('hint');
        if (h) h.classList.add('hidden');
      }, 5000);

      console.log(`🌍 Globe ready — ${this.arcs.size} arcs`);
    }

    // ─── FIREBASE ─────────────────────────────────────────────────────
    async _initFirebase() {
      try {
        if (typeof firebase === 'undefined') return;
        firebase.initializeApp(FIREBASE_CONFIG);
        this.firebaseReady = true;

        // Firestore shipments
        firebase.firestore().collection('shipments').onSnapshot(snap => {
          let dirty = false;
          snap.docChanges().forEach(ch => {
            const d = ch.doc.data();
            const id = d.ShipmentID || ch.doc.id;
            if (ch.type === 'removed') { this.arcs.delete(id); dirty = true; }
            else if (this._upsertArc(id, d.Origin, d.Destination, d.RiskScore, d.Status, d.Carrier)) dirty = true;
          });
          if (dirty) this._scheduleUpdate();
        }, () => { if (this.arcs.size === 0) { this._loadMockData(); this._scheduleUpdate(); } });

        // RTDB
        firebase.database().ref('/shipments').on('value', snap => {
          const val = snap.val(); if (!val) return;
          let dirty = false;
          Object.entries(val).forEach(([k, d]) => {
            const id = d.ShipmentID || k;
            const oc = d.origin ? [d.origin.lng, d.origin.lat] : null;
            const dc = d.destination ? [d.destination.lng, d.destination.lat] : null;
            if (oc && dc) {
              if (this._upsertArcCoords(id, oc, dc, d.risk_score||50, d.status, '', '')) dirty = true;
            } else {
              if (this._upsertArc(id, d.Origin, d.Destination, d.RiskScore||d.risk_score, d.Status||d.status, d.Carrier)) dirty = true;
            }
          });
          if (dirty) this._scheduleUpdate();
        });

        // Regional risk
        firebase.firestore().collection('risk_regions').onSnapshot(snap => {
          snap.docs.forEach(doc => this.riskHeatMap.set(doc.id, doc.data().risk_heat || 0.3));
          this._heatCacheVersion = -1;
          this._scheduleUpdate();
        }, () => {});
      } catch (e) { console.warn('Firebase error:', e); }
    }

    // ─── MOCK DATA ─────────────────────────────────────────────────────
    _loadMockData() {
      MOCK_SHIPMENTS.forEach(s => this._upsertArc(s.id, s.origin, s.dest, s.risk, s.status, s.carrier));
    }

    // ─── ARC STATE ─────────────────────────────────────────────────────
    _upsertArc(id, originName, destName, risk, status, carrier) {
      const src = CITY_COORDS[originName]; const tgt = CITY_COORDS[destName];
      if (!src || !tgt) return false;
      return this._upsertArcCoords(id, src, tgt, risk||50, status, originName, destName, carrier);
    }

    _upsertArcCoords(id, src, tgt, risk, status, oName, dName, carrier) {
      risk = Number(risk) || 50;
      const existing = this.arcs.get(id);
      if (existing) {
        if (existing.isRerouting) return false;
        Object.assign(existing, { source:src, target:tgt, riskScore:risk, status:status||existing.status,
          color:getRiskColor(risk), colorTarget:getRiskTargetColor(risk) });
        return true;
      }
      this.arcs.set(id, {
        id, source:src, target:tgt, riskScore:risk,
        status: status||'Unknown', originName: oName||'?', destName: dName||'?',
        carrier: carrier||'Unknown', color:getRiskColor(risk), colorTarget:getRiskTargetColor(risk),
        phase: Math.random(), isRerouting:false,
      });
      return true;
    }

    _scheduleUpdate() {
      if (this.updateQueued) return;
      this.updateQueued = true;
      requestAnimationFrame(() => { this.updateQueued = false; this._rebuildLayers(); });
    }

    // ─── SELECTION LOGIC ──────────────────────────────────────────────
    _selectCountry(feature) {
      const id   = String(feature.id);
      const name = COUNTRY_NAMES[id] || 'Unknown Region';

      // Find all arcs involving this country
      const cityNames = Object.entries(CITY_TO_COUNTRY)
        .filter(([, v]) => v.id === id)
        .map(([k]) => k);

      const relatedArcs = Array.from(this.arcs.values()).filter(a =>
        cityNames.includes(a.originName) || cityNames.includes(a.destName)
      );

      if (relatedArcs.length === 0) {
        this._showToast(`No shipments found for ${name}`);
        return;
      }

      // Connected country IDs (both ends of every related arc)
      const connectedIds = new Set();
      relatedArcs.forEach(a => {
        const oc = CITY_TO_COUNTRY[a.originName]; if (oc) connectedIds.add(oc.id);
        const dc = CITY_TO_COUNTRY[a.destName];   if (dc) connectedIds.add(dc.id);
      });

      this.selectedCountry = {
        id, name,
        arcIds: new Set(relatedArcs.map(a => a.id)),
        connectedIds,
      };
      this.highlightedArcId = null;
      this.autoRotate = false;
      clearTimeout(this._rotateTimer);

      // Update badge
      const badge = document.getElementById('country-badge');
      document.getElementById('badge-name-text').textContent = name;
      document.getElementById('badge-count-text').textContent = `${relatedArcs.length} shipments`;
      badge.classList.add('visible');

      // Populate + show panel
      this._showPanel(name, relatedArcs);

      // Dismiss hint
      const h = document.getElementById('hint');
      if (h) h.classList.add('hidden');
    }

    _selectArcClick(arc) {
      // Highlight this specific arc & its endpoints
      this.highlightedArcId = arc.id;
      const oc = CITY_TO_COUNTRY[arc.originName];
      const dc = CITY_TO_COUNTRY[arc.destName];
      const connectedIds = new Set();
      if (oc) connectedIds.add(oc.id);
      if (dc) connectedIds.add(dc.id);
      this.selectedCountry = {
        id: oc ? oc.id : null,
        name: `${arc.originName} ↔ ${arc.destName}`,
        arcIds: new Set([arc.id]),
        connectedIds,
        singleArc: true,
      };
      this.autoRotate = false;
      clearTimeout(this._rotateTimer);

      document.getElementById('badge-name-text').textContent = `${arc.id}`;
      document.getElementById('badge-count-text').textContent = `${arc.originName} → ${arc.destName}`;
      document.getElementById('country-badge').classList.add('visible');

      this._showPanel(`Shipment ${arc.id}`, [arc]);
    }

    _clearSelection() {
      this.selectedCountry  = null;
      this.highlightedArcId = null;
      document.getElementById('country-badge').classList.remove('visible');
      document.getElementById('info-panel').classList.remove('open');
      this._scheduleUpdate();
    }

    // ─── CLICK HANDLER ────────────────────────────────────────────────
    _handleClick(info) {
      if (!info.picked) { this._clearSelection(); return; }
      if (info.layer && info.layer.id === 'countries-fill' && info.object) {
        this._selectCountry(info.object);
        this._scheduleUpdate();
        return;
      }
      if (info.layer && info.layer.id === 'shipment-arcs' && info.object) {
        this._selectArcClick(info.object);
        this._scheduleUpdate();
        return;
      }
    }

    // ─── INFO PANEL ───────────────────────────────────────────────────
    _showPanel(title, arcs) {
      document.getElementById('panel-country-name').textContent = title;

      const avgRisk = arcs.length
        ? Math.round(arcs.reduce((s, a) => s + a.riskScore, 0) / arcs.length) : 0;

      document.getElementById('panel-stats').innerHTML = `
        <div class="stat-cell"><div class="stat-val">${arcs.length}</div><div class="stat-lbl">Shipments</div></div>
        <div class="stat-cell"><div class="stat-val" style="color:${riskBarColor(avgRisk)}">${avgRisk}</div><div class="stat-lbl">Avg Risk</div></div>
      `;

      const listEl = document.getElementById('panel-shipments');
      listEl.innerHTML = arcs.map(a => {
        const rl = riskLabel(a.riskScore);
        const sc = statusClass(a.status);
        const rw = Math.round(a.riskScore);
        return `
          <div class="ship-item ${a.id === this.highlightedArcId ? 'highlighted' : ''}"
               data-arc-id="${a.id}"
               onclick="window._globeClickArc('${a.id}')">
            <div class="ship-row1">
              <span class="ship-id">${a.id}</span>
              <span class="ship-status ${sc}">${a.status}</span>
            </div>
            <div class="ship-route">
              <span class="port">${a.originName}</span>
              <span class="ship-arrow">→</span>
              <span class="port">${a.destName}</span>
            </div>
            <div class="risk-bar">
              <div class="risk-fill" style="width:${rw}%;background:${riskBarColor(a.riskScore)}"></div>
            </div>
          </div>`;
      }).join('');

      document.getElementById('info-panel').classList.add('open');
      this._scheduleUpdate();
    }

    // ─── TOAST ────────────────────────────────────────────────────────
    _showToast(msg) {
      let t = document.getElementById('_toast');
      if (!t) {
        t = document.createElement('div');
        t.id = '_toast';
        t.style.cssText = 'position:fixed;bottom:80px;left:50%;transform:translateX(-50%);background:rgba(2,10,26,0.9);border:1px solid rgba(0,140,200,0.3);border-radius:20px;padding:8px 18px;font-size:12px;color:#4ab8d8;z-index:999;pointer-events:none;transition:opacity 0.4s';
        document.body.appendChild(t);
      }
      t.textContent = msg; t.style.opacity = '1';
      clearTimeout(t._timer);
      t._timer = setTimeout(() => { t.style.opacity = '0'; }, 2500);
    }

    // ─── LAYER HELPERS ────────────────────────────────────────────────
    _getLandColor(f) {
      if (!this.selectedCountry) return N.land;
      const fid = String(f.id);
      if (fid === this.selectedCountry.id) return N.landSelected;
      if (this.selectedCountry.connectedIds.has(fid)) return N.landConnected;
      return N.landFaded;
    }
    _getBorderColor(f) {
      if (!this.selectedCountry) return N.border;
      const fid = String(f.id);
      if (fid === this.selectedCountry.id) return N.borderSelected;
      if (this.selectedCountry.connectedIds.has(fid)) return N.borderConnected;
      return N.borderFaded;
    }
    _getBorderWidth(f) {
      if (!this.selectedCountry) return 0.6;
      const fid = String(f.id);
      if (fid === this.selectedCountry.id) return 2.0;
      if (this.selectedCountry.connectedIds.has(fid)) return 1.0;
      return 0.3;
    }
    _arcActive(arc) {
      if (!this.selectedCountry) return true;
      return this.selectedCountry.arcIds.has(arc.id);
    }
    _arcColor(arc, isTarget) {
      const base = arc.isRerouting ? [52,152,219,230] : (isTarget ? arc.colorTarget : arc.color);
      if (!this.selectedCountry) return base;
      return this._arcActive(arc) ? base : [...base.slice(0,3), 18];
    }
    _arcWidth(arc, t) {
      if (!this._arcActive(arc)) return 0.4;
      const pulse = 1.5 + Math.sin((t * 3 + arc.phase * 6.28) % 6.28) * 0.8;
      return arc.id === this.highlightedArcId ? pulse * 1.6 : pulse;
    }

    // ─── LAYER BUILDING ───────────────────────────────────────────────
    _rebuildLayers() {
      if (!this.deckgl) return;
      const arcData = Array.from(this.arcs.values());
      const t = this.animTime;

      // Port positions
      const portSet = new Map();
      arcData.forEach(a => {
        if (!portSet.has(a.source.join())) portSet.set(a.source.join(), { position:a.source, name:a.originName, id:a.originName });
        if (!portSet.has(a.target.join())) portSet.set(a.target.join(), { position:a.target, name:a.destName, id:a.destName });
      });
      const portData = Array.from(portSet.values());

      // Traveling dots on active arcs only
      const dotData = arcData
        .filter(a => this._arcActive(a))
        .map(a => {
          const prog = (t * 0.15 + a.phase) % 1;
          return { position: interpolateGreatCircle(a.source, a.target, prog), color: a.color };
        });

      const sel = this.selectedCountry;
      const selTrigger = sel ? sel.id + (this.highlightedArcId||'') : '';

      const layers = [
        // Ocean base
        new deck.SolidPolygonLayer({
          id: 'ocean', data: [{ contour:[[-180,90],[180,90],[180,-90],[-180,-90],[-180,90]] }],
          getPolygon: d => d.contour, getFillColor: N.ocean, filled:true, pickable:false,
        }),

        // Countries fill (clickable)
        this.countriesGeoJSON ? new deck.GeoJsonLayer({
          id: 'countries-fill',
          data: this.countriesGeoJSON,
          filled: true, stroked: true,
          getFillColor: f => this._getLandColor(f),
          getLineColor: f => this._getBorderColor(f),
          getLineWidth: f => this._getBorderWidth(f),
          lineWidthMinPixels: 0.4,
          pickable: true,
          autoHighlight: true,
          highlightColor: [0, 200, 255, 35],
          updateTriggers: { getFillColor: selTrigger, getLineColor: selTrigger, getLineWidth: selTrigger },
        }) : null,

        // Arc glow (inactive arcs skip glow)
        new deck.ArcLayer({
          id: 'arc-glow', data: arcData,
          getSourcePosition: d => d.source, getTargetPosition: d => d.target,
          getSourceColor: d => { if (!this._arcActive(d)) return [0,0,0,0]; const c=d.color; return [...c.slice(0,3),35]; },
          getTargetColor: d => { if (!this._arcActive(d)) return [0,0,0,0]; const c=d.colorTarget; return [...c.slice(0,3),35]; },
          getWidth: d => this._arcActive(d) ? 5 : 0,
          getHeight: 0.38, greatCircle: true,
          widthMinPixels: 0, widthMaxPixels: 12, pickable: false,
          updateTriggers: { getWidth: selTrigger, getSourceColor: selTrigger },
        }),

        // Main arcs (pickable)
        new deck.ArcLayer({
          id: 'shipment-arcs', data: arcData,
          getSourcePosition: d => d.source, getTargetPosition: d => d.target,
          getSourceColor: d => this._arcColor(d, false),
          getTargetColor: d => this._arcColor(d, true),
          getWidth: d => this._arcWidth(d, t),
          getHeight: 0.35, greatCircle: true,
          widthMinPixels: 0.5, widthMaxPixels: 6,
          pickable: true, autoHighlight: true, highlightColor: [255,255,255,60],
          updateTriggers: { getSourceColor: selTrigger, getWidth: t + selTrigger },
        }),

        // Traveling dots (only on active arcs)
        new deck.ScatterplotLayer({
          id: 'arc-dots', data: dotData,
          getPosition: d => d.position, getRadius: 16000,
          getFillColor: d => d.color,
          radiusMinPixels: 1.5, radiusMaxPixels: 4, pickable: false,
        }),

        // Port glow halos
        new deck.ScatterplotLayer({
          id: 'port-glow', data: portData,
          getPosition: d => d.position, getRadius: 110000,
          getFillColor: N.portGlow, radiusMinPixels: 6, radiusMaxPixels: 24, pickable: false,
        }),

        // Port dots
        new deck.ScatterplotLayer({
          id: 'port-dots', data: portData,
          getPosition: d => d.position, getRadius: 36000,
          getFillColor: N.portDot,
          getLineColor: [180, 240, 255, 180], lineWidthMinPixels: 1,
          stroked: true, radiusMinPixels: 2.5, radiusMaxPixels: 6, pickable: false,
        }),
      ].filter(Boolean);

      this.deckgl.setProps({ layers });
    }

    // ─── TOOLTIP ─────────────────────────────────────────────────────
    _tooltip({ object, layer }) {
      if (!object) return null;
      if (layer && layer.id === 'countries-fill') {
        const id = String(object.id);
        const name = COUNTRY_NAMES[id] || 'Unknown Region';
        const cityNames = Object.entries(CITY_TO_COUNTRY).filter(([,v])=>v.id===id).map(([k])=>k);
        const cnt = Array.from(this.arcs.values()).filter(a=>cityNames.includes(a.originName)||cityNames.includes(a.destName)).length;
        if (!cnt) return null;
        return { html: `<div style="font-weight:600;color:#00d4ff;margin-bottom:3px">${name}</div><div>${cnt} active shipment route${cnt!==1?'s':''}</div><div style="margin-top:3px;opacity:0.5;font-size:10px">Click to explore</div>` };
      }
      if (layer && layer.id === 'shipment-arcs') {
        const a = object;
        const rl = riskLabel(a.riskScore);
        const colors = { green:'#00ff8c', yellow:'#ffd700', red:'#ff3264' };
        return { html: `
          <div style="font-weight:600;color:#5ab8d8;margin-bottom:5px">${a.id}</div>
          <div>${a.originName} <span style="opacity:0.4">→</span> ${a.destName}</div>
          <div style="margin-top:4px">Risk: <span style="color:${colors[rl.cls]};font-weight:600">${rl.text} (${a.riskScore})</span></div>
          <div>Status: ${a.status}</div>
          <div style="opacity:0.5">Carrier: ${a.carrier||'—'}</div>
          <div style="margin-top:4px;opacity:0.4;font-size:10px">Click for details</div>` };
      }
      return null;
    }

    // ─── ANIMATION LOOP ──────────────────────────────────────────────
    _animate() {
      this.animTime = performance.now() / 1000;
      if (this.autoRotate && this.deckgl) {
        this._autoLng = ((this._autoLng || this.viewState.longitude) + 0.012) % 360;
        this.deckgl.setProps({ initialViewState: { ...this.viewState, longitude: this._autoLng, transitionDuration: 0 } });
      }
      this._rebuildLayers();
      requestAnimationFrame(() => this._animate());
    }

    // ─── REROUTE API ─────────────────────────────────────────────────
    reroute(shipmentId, newPath) {
      if (!newPath || newPath.length < 2) return;
      const src = [newPath[0].lng, newPath[0].lat];
      const tgt = [newPath[newPath.length-1].lng, newPath[newPath.length-1].lat];
      let arc = this.arcs.get(shipmentId);
      if (!arc) {
        arc = { id:shipmentId, source:src, target:tgt, riskScore:30, status:'Rerouting',
          originName:'?', destName:'?', carrier:'—', color:[52,152,219,230],
          colorTarget:[41,128,185,230], phase:Math.random(), isRerouting:true };
        this.arcs.set(shipmentId, arc);
      } else {
        Object.assign(arc, { source:src, target:tgt, isRerouting:true, color:[52,152,219,230], colorTarget:[41,128,185,230] });
      }
      console.log(`🔀 Rerouting ${shipmentId}`);
      setTimeout(() => {
        const a = this.arcs.get(shipmentId);
        if (a && a.isRerouting) {
          a.isRerouting = false;
          a.color = getRiskColor(a.riskScore); a.colorTarget = getRiskTargetColor(a.riskScore);
        }
      }, 3000);
    }

    updateShipment(id, data) {
      const oc = data.origin ? [data.origin.lng, data.origin.lat] : CITY_COORDS[data.Origin];
      const dc = data.destination ? [data.destination.lng, data.destination.lat] : CITY_COORDS[data.Destination];
      if (oc && dc) { this._upsertArcCoords(id, oc, dc, data.risk_score||data.RiskScore||50, data.status||data.Status, '','',''); this._scheduleUpdate(); }
    }

    getGlobeState() {
      return { arcCount: this.arcs.size, firebaseConnected: this.firebaseReady, selectedCountry: this.selectedCountry?.name };
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // BOOTSTRAP
  // ═══════════════════════════════════════════════════════════════════
  const app = new GlobeApp();
  window.reroute       = (id, path) => app.reroute(id, path);
  window.updateShipment= (id, data) => app.updateShipment(id, data);
  window.getGlobeState = ()         => app.getGlobeState();

  // Arc click from panel list
  window._globeClickArc = (arcId) => {
    const arc = app.arcs.get(arcId);
    if (arc) { app._selectArcClick(arc); }
  };

  // PostMessage interop (Flutter)
  window.addEventListener('message', e => {
    const d = e.data; if (!d || !d.type) return;
    if (d.type === 'reroute') app.reroute(d.shipmentId, d.newPath);
    if (d.type === 'updateShipment') app.updateShipment(d.shipmentId, d.data);
  });

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => app.init());
  } else {
    app.init();
  }
})();
