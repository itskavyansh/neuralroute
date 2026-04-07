/**
 * NeuralRoute 3D Globe Visualization
 * deck.gl GlobeView + Animated Shipment Arcs + Firebase Realtime
 */
(function () {
  'use strict';

  // ═══════════════════════════════════════════════════════════
  // CONFIGURATION
  // ═══════════════════════════════════════════════════════════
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

  const CITY_COORDS = {
    'Mumbai': [72.8777, 19.0760], 'Singapore': [103.8198, 1.3521],
    'Singapore Port': [103.8198, 1.3521], 'Shanghai': [121.4737, 31.2304],
    'Rotterdam': [4.4777, 51.9244], 'Los Angeles': [-118.2437, 34.0522],
    'New York': [-74.0060, 40.7128], 'Tokyo': [139.6917, 35.6895],
    'Dubai': [55.2708, 25.2048], 'Hamburg': [9.9937, 53.5511],
    'Busan': [129.0756, 35.1796], 'Hong Kong': [114.1694, 22.3193],
    'Tanjung Pelepas': [103.5509, 1.3621], 'Port Klang': [101.3901, 3.0008],
    'Sydney': [151.2093, -33.8688], 'Cape Town': [18.4241, -33.9249],
  };

  // ═══════════════════════════════════════════════════════════
  // COLOR UTILITIES
  // ═══════════════════════════════════════════════════════════
  function getRiskColor(score) {
    if (score <= 40) return [46, 204, 113, 220];
    if (score <= 70) return [241, 196, 15, 220];
    return [231, 76, 60, 220];
  }
  function getRiskTargetColor(score) {
    if (score <= 40) return [39, 174, 96, 220];
    if (score <= 70) return [243, 156, 18, 220];
    return [192, 57, 43, 220];
  }
  function lerpColor(a, b, t) {
    return a.map((v, i) => Math.round(v + (b[i] - v) * t));
  }
  function getRiskHeatColor(heat) {
    const r = Math.round(80 + heat * 175);
    const g = Math.round(80 + (1 - heat) * 140);
    const b = Math.round(40);
    const a = Math.round(30 + heat * 80);
    return [r, g, b, a];
  }

  // ═══════════════════════════════════════════════════════════
  // GREAT CIRCLE INTERPOLATION (for animated dots)
  // ═══════════════════════════════════════════════════════════
  function interpolateGreatCircle(src, tgt, t) {
    const toRad = d => d * Math.PI / 180;
    const toDeg = d => d * 180 / Math.PI;
    const lat1 = toRad(src[1]), lng1 = toRad(src[0]);
    const lat2 = toRad(tgt[1]), lng2 = toRad(tgt[0]);
    const d = Math.acos(
      Math.max(-1, Math.min(1,
        Math.sin(lat1) * Math.sin(lat2) +
        Math.cos(lat1) * Math.cos(lat2) * Math.cos(lng2 - lng1)
      ))
    );
    if (d < 1e-6) return [...src];
    const A = Math.sin((1 - t) * d) / Math.sin(d);
    const B = Math.sin(t * d) / Math.sin(d);
    const x = A * Math.cos(lat1) * Math.cos(lng1) + B * Math.cos(lat2) * Math.cos(lng2);
    const y = A * Math.cos(lat1) * Math.sin(lng1) + B * Math.cos(lat2) * Math.sin(lng2);
    const z = A * Math.sin(lat1) + B * Math.sin(lat2);
    return [toDeg(Math.atan2(y, x)), toDeg(Math.asin(Math.max(-1, Math.min(1, z))))];
  }

  // ═══════════════════════════════════════════════════════════
  // MOCK DATA (50 shipments from shipments.json)
  // ═══════════════════════════════════════════════════════════
  const MOCK_SHIPMENTS = [
    { id:'SHP001', origin:'Mumbai', dest:'Singapore', risk:45, status:'In Transit' },
    { id:'SHP002', origin:'Shanghai', dest:'Rotterdam', risk:82, status:'Delayed' },
    { id:'SHP003', origin:'Los Angeles', dest:'Mumbai', risk:30, status:'Delivered' },
    { id:'SHP004', origin:'Singapore', dest:'Shanghai', risk:65, status:'In Transit' },
    { id:'SHP005', origin:'Rotterdam', dest:'Los Angeles', risk:90, status:'Delayed' },
    { id:'SHP006', origin:'Mumbai', dest:'Rotterdam', risk:72, status:'In Transit' },
    { id:'SHP007', origin:'Shanghai', dest:'Singapore', risk:25, status:'Delivered' },
    { id:'SHP008', origin:'Los Angeles', dest:'Shanghai', risk:55, status:'In Transit' },
    { id:'SHP009', origin:'Singapore', dest:'Mumbai', risk:78, status:'Delayed' },
    { id:'SHP010', origin:'Rotterdam', dest:'Singapore', risk:60, status:'In Transit' },
    { id:'SHP011', origin:'Mumbai', dest:'Shanghai', risk:58, status:'In Transit' },
    { id:'SHP012', origin:'Singapore', dest:'Rotterdam', risk:88, status:'Delayed' },
    { id:'SHP013', origin:'Los Angeles', dest:'Mumbai', risk:35, status:'Delivered' },
    { id:'SHP014', origin:'Shanghai', dest:'Singapore', risk:62, status:'In Transit' },
    { id:'SHP015', origin:'Rotterdam', dest:'Los Angeles', risk:91, status:'Delayed' },
    { id:'SHP016', origin:'Mumbai', dest:'Rotterdam', risk:74, status:'In Transit' },
    { id:'SHP017', origin:'Singapore', dest:'Shanghai', risk:28, status:'Delivered' },
    { id:'SHP018', origin:'Los Angeles', dest:'Singapore', risk:52, status:'In Transit' },
    { id:'SHP019', origin:'Shanghai', dest:'Mumbai', risk:79, status:'Delayed' },
    { id:'SHP020', origin:'Rotterdam', dest:'Singapore', risk:66, status:'In Transit' },
    { id:'SHP021', origin:'Mumbai', dest:'Los Angeles', risk:85, status:'Delayed' },
    { id:'SHP022', origin:'Singapore', dest:'Mumbai', risk:48, status:'In Transit' },
    { id:'SHP023', origin:'Shanghai', dest:'Rotterdam', risk:33, status:'Delivered' },
    { id:'SHP024', origin:'Los Angeles', dest:'Shanghai', risk:59, status:'In Transit' },
    { id:'SHP025', origin:'Rotterdam', dest:'Mumbai', risk:93, status:'Delayed' },
    { id:'SHP026', origin:'Mumbai', dest:'Singapore', risk:54, status:'In Transit' },
    { id:'SHP027', origin:'Singapore', dest:'Los Angeles', risk:29, status:'Delivered' },
    { id:'SHP028', origin:'Shanghai', dest:'Mumbai', risk:76, status:'Delayed' },
    { id:'SHP029', origin:'Los Angeles', dest:'Rotterdam', risk:61, status:'In Transit' },
    { id:'SHP030', origin:'Rotterdam', dest:'Shanghai', risk:57, status:'In Transit' },
    { id:'SHP031', origin:'Mumbai', dest:'Singapore', risk:63, status:'In Transit' },
    { id:'SHP032', origin:'Shanghai', dest:'Rotterdam', risk:87, status:'Delayed' },
    { id:'SHP033', origin:'Los Angeles', dest:'Mumbai', risk:40, status:'Delivered' },
    { id:'SHP034', origin:'Singapore', dest:'Shanghai', risk:68, status:'In Transit' },
    { id:'SHP035', origin:'Rotterdam', dest:'Los Angeles', risk:92, status:'Delayed' },
    { id:'SHP036', origin:'Mumbai', dest:'Rotterdam', risk:75, status:'In Transit' },
    { id:'SHP037', origin:'Shanghai', dest:'Singapore', risk:28, status:'Delivered' },
    { id:'SHP038', origin:'Los Angeles', dest:'Shanghai', risk:55, status:'In Transit' },
    { id:'SHP039', origin:'Singapore', dest:'Mumbai', risk:78, status:'Delayed' },
    { id:'SHP040', origin:'Rotterdam', dest:'Singapore', risk:60, status:'In Transit' },
    { id:'SHP041', origin:'Mumbai', dest:'Los Angeles', risk:85, status:'Delayed' },
    { id:'SHP042', origin:'Singapore', dest:'Mumbai', risk:48, status:'In Transit' },
    { id:'SHP043', origin:'Shanghai', dest:'Rotterdam', risk:33, status:'Delivered' },
    { id:'SHP044', origin:'Los Angeles', dest:'Shanghai', risk:59, status:'In Transit' },
    { id:'SHP045', origin:'Rotterdam', dest:'Mumbai', risk:93, status:'Delayed' },
    { id:'SHP046', origin:'Singapore', dest:'Mumbai', risk:88, status:'In Transit' },
    { id:'SHP047', origin:'Singapore', dest:'Rotterdam', risk:91, status:'In Transit' },
    { id:'SHP048', origin:'Dubai', dest:'Mumbai', risk:42, status:'In Transit' },
    { id:'SHP049', origin:'Tokyo', dest:'Los Angeles', risk:37, status:'Delivered' },
    { id:'SHP050', origin:'Hong Kong', dest:'Rotterdam', risk:71, status:'In Transit' },
  ];

  // ═══════════════════════════════════════════════════════════
  // GLOBE APPLICATION
  // ═══════════════════════════════════════════════════════════
  class GlobeApp {
    constructor() {
      this.deckgl = null;
      this.arcs = new Map();
      this.countriesGeoJSON = null;
      this.riskHeatMap = new Map();
      this.animTime = 0;
      this.viewState = { longitude: 60, latitude: 15, zoom: 1.2, maxZoom: 5, minZoom: 0.5 };
      this.autoRotate = true;
      this.lastInteraction = 0;
      this.updateQueued = false;
      this.firebaseReady = false;
    }

    async init() {
      console.log('🌍 NeuralRoute Globe initializing...');

      // Resolve GlobeView — in deck.gl 8.9 standalone it's deck._GlobeView (experimental prefix)
      // Fallback chain for different bundle layouts
      const GlobeView = deck._GlobeView
        || deck.GlobeView
        || (deck.views && deck.views.GlobeView)
        || null;

      if (!GlobeView) {
        console.error('GlobeView not found. deck namespace keys:', Object.keys(deck).filter(k => k.toLowerCase().includes('view')));
        // Graceful fallback — render a notice in the container
        const el = document.getElementById('globe-container');
        if (el) {
          el.style.display = 'flex';
          el.style.alignItems = 'center';
          el.style.justifyContent = 'center';
          el.innerHTML = '<div style="color:#7faadd;font-family:Inter,sans-serif;text-align:center;padding:40px"><div style="font-size:48px;margin-bottom:16px">🌍</div><div style="font-size:16px;font-weight:600">Globe View Unavailable</div><div style="font-size:13px;margin-top:8px;opacity:0.6">deck.gl GlobeView could not be loaded</div></div>';
        }
        const overlay = document.getElementById('loading-overlay');
        if (overlay) overlay.classList.add('hidden');
        return;
      }

      // Size the canvas to full viewport explicitly (critical for rendering)
      const canvas = document.getElementById('deck-canvas');
      canvas.width = window.innerWidth;
      canvas.height = window.innerHeight;
      window.addEventListener('resize', () => {
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;
        if (this.deckgl) this.deckgl.redraw(true);
      });

      // Create deck.gl instance using canvas element directly
      this.deckgl = new deck.Deck({
        canvas: canvas,
        width: '100%',
        height: '100%',
        initialViewState: this.viewState,
        controller: true,
        views: new GlobeView({ resolution: 10 }),
        layers: [],
        parameters: {
          clearColor: [0.02, 0.02, 0.08, 1], // dark blue background
        },
        getTooltip: this._tooltip.bind(this),
        onViewStateChange: ({ viewState }) => {
          this.viewState = viewState;
          this.lastInteraction = performance.now();
          this.autoRotate = false;
          clearTimeout(this._rotateTimer);
          this._rotateTimer = setTimeout(() => { this.autoRotate = true; }, 5000);
        },
        onLoad: () => {
          console.log('🌍 deck.gl WebGL context loaded');
        },
      });

      // Start animation loop immediately — ocean sphere shows during loading
      this._animate();

      // Load world atlas and Firebase in parallel
      const [atlasResult] = await Promise.allSettled([
        fetch(WORLD_ATLAS_URL)
          .then(r => r.json())
          .then(topo => {
            this.countriesGeoJSON = topojson.feature(topo, topo.objects.countries);
            console.log('🗺️ World atlas loaded');
          }),
        this._initFirebase(),
      ]);

      if (atlasResult.status === 'rejected') {
        console.warn('World atlas load failed:', atlasResult.reason);
        this.countriesGeoJSON = { type: 'FeatureCollection', features: [] };
      }

      // Load mock data if Firebase gave us nothing
      if (this.arcs.size === 0) this._loadMockData();

      // Hide loading overlay
      const overlay = document.getElementById('loading-overlay');
      if (overlay) overlay.classList.add('hidden');
      setTimeout(() => overlay && overlay.remove(), 1000);

      console.log(`🌍 Globe ready — ${this.arcs.size} shipment arcs`);
    }

    // ────── FIREBASE ──────
    async _initFirebase() {
      try {
        if (typeof firebase === 'undefined') return;
        firebase.initializeApp(FIREBASE_CONFIG);
        this.firebaseReady = true;

        // Firestore shipments listener
        const db = firebase.firestore();
        db.collection('shipments').onSnapshot(snap => {
          let changed = false;
          snap.docChanges().forEach(ch => {
            const d = ch.doc.data();
            const id = d.ShipmentID || ch.doc.id;
            if (ch.type === 'removed') { this.arcs.delete(id); changed = true; }
            else if (this._upsertArc(id, d.Origin, d.Destination, d.RiskScore, d.Status)) changed = true;
          });
          if (changed) this._scheduleUpdate();
        }, err => {
          console.warn('Firestore error:', err);
          if (this.arcs.size === 0) { this._loadMockData(); this._rebuildLayers(); }
        });

        // RTDB listener
        const rtdb = firebase.database();
        rtdb.ref('/shipments').on('value', snap => {
          const val = snap.val();
          if (!val) return;
          let changed = false;
          Object.entries(val).forEach(([k, d]) => {
            const id = d.ShipmentID || k;
            const oc = d.origin ? [d.origin.lng, d.origin.lat] : null;
            const dc = d.destination ? [d.destination.lng, d.destination.lat] : null;
            if (oc && dc) {
              if (this._upsertArcCoords(id, oc, dc, d.risk_score || 50, d.status)) changed = true;
            } else {
              if (this._upsertArc(id, d.Origin, d.Destination, d.RiskScore || d.risk_score, d.Status || d.status)) changed = true;
            }
          });
          if (changed) this._scheduleUpdate();
        });

        // Risk regions
        db.collection('risk_regions').onSnapshot(snap => {
          snap.docs.forEach(doc => {
            this.riskHeatMap.set(doc.id, doc.data().risk_heat || 0.3);
          });
          this._scheduleUpdate();
        }, () => {});
      } catch (e) {
        console.warn('Firebase init failed, using mock data:', e);
      }
    }

    _loadMockData() {
      MOCK_SHIPMENTS.forEach(s => {
        this._upsertArc(s.id, s.origin, s.dest, s.risk, s.status);
      });
      // Mock risk heat for variety
      ['156','356','643','840','276','392','410','036'].forEach((code, i) => {
        this.riskHeatMap.set(code, 0.2 + (i % 5) * 0.15);
      });
    }

    // ────── ARC STATE ──────
    _upsertArc(id, originName, destName, riskScore, status) {
      const src = CITY_COORDS[originName];
      const tgt = CITY_COORDS[destName];
      if (!src || !tgt) return false;
      return this._upsertArcCoords(id, src, tgt, riskScore || 50, status, originName, destName);
    }

    _upsertArcCoords(id, src, tgt, risk, status, originName, destName) {
      const existing = this.arcs.get(id);
      risk = Number(risk) || 50;
      if (existing) {
        if (existing.isRerouting) return false; // Don't overwrite reroute animation
        existing.source = src;
        existing.target = tgt;
        existing.riskScore = risk;
        existing.status = status || existing.status;
        existing.color = getRiskColor(risk);
        existing.colorTarget = getRiskTargetColor(risk);
        return true;
      }
      this.arcs.set(id, {
        id, source: src, target: tgt, riskScore: risk,
        status: status || 'Unknown',
        originName: originName || 'Origin',
        destName: destName || 'Destination',
        color: getRiskColor(risk),
        colorTarget: getRiskTargetColor(risk),
        phase: Math.random(),
        isRerouting: false,
        rerouteEnd: 0,
      });
      return true;
    }

    _scheduleUpdate() {
      if (this.updateQueued) return;
      this.updateQueued = true;
      requestAnimationFrame(() => { this.updateQueued = false; this._rebuildLayers(); });
    }

    // ────── LAYER BUILDING ──────
    _rebuildLayers() {
      if (!this.deckgl) return; // not initialized yet
      const arcData = Array.from(this.arcs.values());
      const t = this.animTime;

      // Unique port positions
      const portSet = new Map();
      arcData.forEach(a => {
        const sk = a.source.join(',');
        const tk = a.target.join(',');
        if (!portSet.has(sk)) portSet.set(sk, { position: a.source, name: a.originName });
        if (!portSet.has(tk)) portSet.set(tk, { position: a.target, name: a.destName });
      });
      const portData = Array.from(portSet.values());

      // Animated dot positions (traveling along arcs)
      const dotData = arcData.map(a => {
        const progress = (t * 0.15 + a.phase) % 1;
        const pos = interpolateGreatCircle(a.source, a.target, progress);
        return { position: pos, color: a.isRerouting ? [52, 152, 219, 255] : a.color, id: a.id };
      });

      const layers = [
        // 0) Ocean sphere — full globe background always visible
        new deck.SolidPolygonLayer({
          id: 'globe-ocean',
          data: [{ contour: [[-180, 90], [180, 90], [180, -90], [-180, -90], [-180, 90]] }],
          getPolygon: d => d.contour,
          getFillColor: [8, 18, 55, 255],
          filled: true,
          pickable: false,
        }),

        // 1) Country polygons (land masses) — only when atlas loaded
        this.countriesGeoJSON ? new deck.GeoJsonLayer({
          id: 'countries-base',
          data: this.countriesGeoJSON,
          filled: true, stroked: true,
          getFillColor: [18, 28, 68, 230],
          getLineColor: [45, 75, 160, 120],
          getLineWidth: 1,
          lineWidthMinPixels: 0.4,
          pickable: false,
        }) : null,

        // 2) Risk heatmap overlay
        this.riskHeatMap.size > 0 ? new deck.GeoJsonLayer({
          id: 'risk-heatmap',
          data: this._applyRiskHeat(),
          filled: true, stroked: false,
          getFillColor: f => getRiskHeatColor(f.properties._riskHeat || 0),
          pickable: false,
        }) : null,

        // 3) Port glow (large, transparent circles)
        new deck.ScatterplotLayer({
          id: 'port-glow',
          data: portData,
          getPosition: d => d.position,
          getRadius: 120000,
          getFillColor: [80, 160, 255, 25],
          radiusMinPixels: 8,
          radiusMaxPixels: 30,
          pickable: false,
        }),

        // 4) Arc glow layer (wider, translucent)
        new deck.ArcLayer({
          id: 'arc-glow',
          data: arcData,
          getSourcePosition: d => d.source,
          getTargetPosition: d => d.target,
          getSourceColor: d => { const c = d.isRerouting ? [52,152,219] : d.color; return [...c.slice(0,3), 40]; },
          getTargetColor: d => { const c = d.isRerouting ? [41,128,185] : d.colorTarget; return [...c.slice(0,3), 40]; },
          getWidth: d => 4 + Math.sin((t * 2 + d.phase * 6.28) % 6.28) * 2,
          getHeight: 0.4,
          greatCircle: true,
          widthMinPixels: 2,
          widthMaxPixels: 10,
          pickable: false,
          updateTriggers: { getWidth: t, getSourceColor: t },
        }),

        // 5) Main arc layer
        new deck.ArcLayer({
          id: 'shipment-arcs',
          data: arcData,
          getSourcePosition: d => d.source,
          getTargetPosition: d => d.target,
          getSourceColor: d => d.isRerouting ? [52, 152, 219, 255] : d.color,
          getTargetColor: d => d.isRerouting ? [41, 128, 185, 255] : d.colorTarget,
          getWidth: d => 1.5 + Math.sin((t * 3 + d.phase * 6.28) % 6.28) * 1,
          getHeight: 0.35,
          greatCircle: true,
          widthMinPixels: 1,
          widthMaxPixels: 5,
          pickable: true,
          autoHighlight: true,
          highlightColor: [255, 255, 255, 80],
          updateTriggers: { getWidth: t, getSourceColor: t },
        }),

        // 6) Traveling dots
        new deck.ScatterplotLayer({
          id: 'arc-dots',
          data: dotData,
          getPosition: d => d.position,
          getRadius: 18000,
          getFillColor: d => d.color,
          radiusMinPixels: 2,
          radiusMaxPixels: 5,
          pickable: false,
        }),

        // 7) Port dots (bright)
        new deck.ScatterplotLayer({
          id: 'port-dots',
          data: portData,
          getPosition: d => d.position,
          getRadius: 40000,
          getFillColor: [120, 200, 255, 200],
          getLineColor: [180, 220, 255, 255],
          lineWidthMinPixels: 1,
          stroked: true,
          radiusMinPixels: 3,
          radiusMaxPixels: 7,
          pickable: false,
        }),
      ].filter(Boolean);

      this.deckgl.setProps({ layers });
    }

    _applyRiskHeat() {
      if (!this.countriesGeoJSON || !this.countriesGeoJSON.features) return this.countriesGeoJSON;
      // Cache the computed GeoJSON so we don't recalculate every frame
      if (!this._cachedHeatGeoJSON || this._heatCacheVersion !== this.riskHeatMap.size) {
        this._heatCacheVersion = this.riskHeatMap.size;
        this._cachedHeatGeoJSON = {
          ...this.countriesGeoJSON,
          features: this.countriesGeoJSON.features.map((f, i) => ({
            ...f,
            properties: {
              ...f.properties,
              // Use deterministic value from feature index instead of Math.random()
              _riskHeat: this.riskHeatMap.get(String(f.id)) || ((i * 7 + 3) % 10) * 0.04 + 0.08,
            },
          })),
        };
      }
      return this._cachedHeatGeoJSON;
    }

    // ────── TOOLTIP ──────
    _tooltip({ object }) {
      if (!object || !object.id) return null;
      const riskLabel = object.riskScore <= 40 ? '🟢 Low' : object.riskScore <= 70 ? '🟡 Medium' : '🔴 High';
      return {
        html: `<div style="font-weight:600;margin-bottom:4px">${object.id}</div>
               <div>${object.originName || '?'} → ${object.destName || '?'}</div>
               <div>Risk: ${riskLabel} (${object.riskScore})</div>
               <div>Status: ${object.status || 'Unknown'}</div>
               ${object.isRerouting ? '<div style="color:#3498db;font-weight:600">⟳ Rerouting...</div>' : ''}`,
      };
    }

    // ────── ANIMATION LOOP ──────
    _animate() {
      this.animTime = performance.now() / 1000;

      // Auto-rotate: only when user is not interacting
      if (this.autoRotate && this.deckgl) {
        this._autoLongitude = ((this._autoLongitude || this.viewState.longitude) + 0.015) % 360;
        this.deckgl.setProps({
          initialViewState: {
            ...this.viewState,
            longitude: this._autoLongitude,
            transitionDuration: 0,
          },
        });
      }

      // Rebuild layers for arc animation
      this._rebuildLayers();
      requestAnimationFrame(() => this._animate());
    }

    // ────── REROUTE API ──────
    reroute(shipmentId, newPath) {
      if (!newPath || newPath.length < 2) {
        console.error('reroute: newPath must have at least 2 points');
        return;
      }
      const src = [newPath[0].lng, newPath[0].lat];
      const tgt = [newPath[newPath.length - 1].lng, newPath[newPath.length - 1].lat];

      let arc = this.arcs.get(shipmentId);
      if (!arc) {
        // Create new arc for unknown shipment
        arc = {
          id: shipmentId, source: src, target: tgt, riskScore: 30,
          status: 'Rerouting', originName: 'Rerouted', destName: 'Rerouted',
          color: [52, 152, 219, 255], colorTarget: [41, 128, 185, 255],
          phase: Math.random(), isRerouting: true, rerouteEnd: performance.now() + 3000,
        };
        this.arcs.set(shipmentId, arc);
      } else {
        arc.source = src;
        arc.target = tgt;
        arc.isRerouting = true;
        arc.rerouteEnd = performance.now() + 3000;
        arc.color = [52, 152, 219, 255];
        arc.colorTarget = [41, 128, 185, 255];
      }

      console.log(`🔀 Rerouting ${shipmentId}: [${src}] → [${tgt}]`);

      // Transition back after 3 seconds
      setTimeout(() => {
        const a = this.arcs.get(shipmentId);
        if (a && a.isRerouting) {
          a.isRerouting = false;
          a.color = getRiskColor(a.riskScore);
          a.colorTarget = getRiskTargetColor(a.riskScore);
          console.log(`✅ Reroute complete for ${shipmentId}`);
        }
      }, 3000);
    }

    // ────── EXTRA INTEROP ──────
    updateShipment(id, data) {
      const oc = data.origin ? [data.origin.lng, data.origin.lat] : CITY_COORDS[data.Origin];
      const dc = data.destination ? [data.destination.lng, data.destination.lat] : CITY_COORDS[data.Destination];
      if (oc && dc) {
        this._upsertArcCoords(id, oc, dc, data.risk_score || data.RiskScore || 50, data.status || data.Status);
        this._scheduleUpdate();
      }
    }

    getGlobeState() {
      return { arcCount: this.arcs.size, firebaseConnected: this.firebaseReady, viewState: this.viewState };
    }
  }

  // ═══════════════════════════════════════════════════════════
  // INITIALIZATION
  // ═══════════════════════════════════════════════════════════
  const app = new GlobeApp();

  // Expose globals for JS interop
  window.reroute = (id, path) => app.reroute(id, path);
  window.updateShipment = (id, data) => app.updateShipment(id, data);
  window.getGlobeState = () => app.getGlobeState();

  // PostMessage listener for Flutter iframe interop
  window.addEventListener('message', (event) => {
    const d = event.data;
    if (!d || !d.type) return;
    if (d.type === 'reroute') app.reroute(d.shipmentId, d.newPath);
    if (d.type === 'updateShipment') app.updateShipment(d.shipmentId, d.data);
  });

  // Init when DOM is ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', () => app.init());
  } else {
    app.init();
  }

  // Cleanup on unload
  window.addEventListener('beforeunload', () => {
    if (window._firebaseApp) window._firebaseApp.delete();
  });
})();
