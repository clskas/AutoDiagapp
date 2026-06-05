import { useState } from "react";

// ── Design tokens ──────────────────────────────────────────────────────────
const C = {
  vertD:   "#074A1C", vert:  "#0A6E2A", vertL: "#EAF3DE",
  orange:  "#E87A1A", rouge: "#CC1C1C", bleu:  "#155FA5",
  gris:    "#4A4A4A", gcl:   "#F4F4F4", blanc: "#FFFFFF",
  noir:    "#0D0D0D",
};

// ── Écrans disponibles ─────────────────────────────────────────────────────
const SCREENS = [
  { id: "brand",    label: "Branding"  },
  { id: "splash",   label: "Splash"    },
  { id: "connect",  label: "Connexion" },
  { id: "home",     label: "Accueil"   },
  { id: "live",     label: "Live"      },
  { id: "dtc",      label: "Codes DTC" },
  { id: "health",   label: "Santé"     },
  { id: "fleet",    label: "Flotte"    },
];

// ── Composants partagés ────────────────────────────────────────────────────
const Phone = ({ children }) => (
  <div style={{
    width: 310, background: "#111", borderRadius: 38,
    padding: "9px 7px",
    boxShadow: "0 20px 60px rgba(0,0,0,0.35), 0 0 0 1.5px #222",
    margin: "0 auto",
  }}>
    <div style={{
      background: C.blanc, borderRadius: 30,
      overflow: "hidden", minHeight: 570,
      display: "flex", flexDirection: "column",
    }}>
      <div style={{
        background: "#111", height: 22,
        display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0,
      }}>
        <div style={{ width: 64, height: 6, background: "#333", borderRadius: 3 }} />
      </div>
      <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
        {children}
      </div>
    </div>
  </div>
);

const StatusBar = ({ dark }) => (
  <div style={{
    background: dark ? "#111" : C.vert, color: "#fff",
    fontSize: 9, padding: "3px 14px",
    display: "flex", justifyContent: "space-between", flexShrink: 0,
  }}>
    <b>9:41</b><span>BT ● 3G 🔋</span>
  </div>
);

const TopBar = ({ title, sub }) => (
  <div style={{ background: C.vert, padding: "9px 14px 11px", flexShrink: 0, color: C.blanc }}>
    <div style={{ display: "flex", alignItems: "center", gap: 8 }}>
      <div style={{
        width: 26, height: 26, background: "rgba(255,255,255,0.15)",
        borderRadius: 7, display: "flex", alignItems: "center", justifyContent: "center", fontSize: 14,
      }}>🔧</div>
      <div>
        <div style={{ fontWeight: 700, fontSize: 13 }}>AutoDiag</div>
        {sub && <div style={{ fontSize: 9, opacity: .65 }}>{sub}</div>}
      </div>
      <div style={{ marginLeft: "auto", fontSize: 16, opacity: .8, cursor: "pointer" }}>☰</div>
    </div>
    {title && <div style={{ marginTop: 5, fontSize: 11, fontWeight: 600, opacity: .85 }}>{title}</div>}
  </div>
);

const NavBar = ({ active, go }) => {
  const items = [
    { id: "home",   icon: "🏠", label: "Accueil"  },
    { id: "live",   icon: "📡", label: "Live"     },
    { id: "dtc",    icon: "⚠️", label: "Codes"    },
    { id: "health", icon: "💚", label: "Santé"    },
    { id: "fleet",  icon: "🚛", label: "Flotte"   },
  ];
  return (
    <div style={{
      display: "flex", background: C.blanc,
      borderTop: "1px solid #eee", padding: "5px 0 3px", flexShrink: 0,
    }}>
      {items.map(it => (
        <button key={it.id} onClick={() => go(it.id)} style={{
          flex: 1, border: "none", background: "none", cursor: "pointer",
          display: "flex", flexDirection: "column", alignItems: "center", gap: 1,
          color: active === it.id ? C.vert : "#aaa",
          fontSize: 9, fontWeight: active === it.id ? 700 : 400, padding: "2px 0",
        }}>
          <span style={{ fontSize: 14 }}>{it.icon}</span>
          <span>{it.label}</span>
        </button>
      ))}
    </div>
  );
};

const Badge = ({ text, variant = "g" }) => {
  const styles = {
    g: { bg: C.vertL,              color: C.vert   },
    o: { bg: "#FEF3E8",            color: C.orange },
    r: { bg: "#FCEBEB",            color: C.rouge  },
    b: { bg: "#E6F1FB",            color: C.bleu   },
  };
  const s = styles[variant] || styles.g;
  return (
    <span style={{
      background: s.bg, color: s.color,
      borderRadius: 10, padding: "2px 8px",
      fontSize: 9, fontWeight: 600, display: "inline-block",
    }}>{text}</span>
  );
};

const ProgBar = ({ value, max = 100, color = C.vert, height = 5 }) => (
  <div style={{ background: "#eee", borderRadius: 3, height, overflow: "hidden", marginTop: 3 }}>
    <div style={{
      width: `${Math.min((value / max) * 100, 100)}%`,
      height: "100%", background: color, borderRadius: 3, transition: "width .4s",
    }} />
  </div>
);

// Arc SVG gauge
const GaugeArc = ({ value, max, color, size = 62 }) => {
  const r = size / 2 - 5, cx = size / 2, cy = size / 2;
  const circ = 2 * Math.PI * r;
  const pct = Math.min(value / max, 1);
  return (
    <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`}>
      <circle cx={cx} cy={cy} r={r} fill="none" stroke="#eee" strokeWidth={5} />
      <circle cx={cx} cy={cy} r={r} fill="none" stroke={color} strokeWidth={5}
        strokeDasharray={`${pct * circ} ${circ}`}
        strokeDashoffset={circ * 0.25} strokeLinecap="round" />
    </svg>
  );
};

// Score ring
const ScoreRing = ({ value }) => {
  const color = value > 75 ? C.vert : value > 50 ? C.orange : C.rouge;
  const r = 36, circ = 2 * Math.PI * r, pct = value / 100;
  return (
    <div style={{ position: "relative", width: 88, height: 88, margin: "0 auto 6px" }}>
      <svg width={88} height={88} viewBox="0 0 88 88" style={{ position: "absolute" }}>
        <circle cx={44} cy={44} r={r} fill="none" stroke="#eee" strokeWidth={7} />
        <circle cx={44} cy={44} r={r} fill="none" stroke={color} strokeWidth={7}
          strokeDasharray={`${pct * circ} ${circ}`}
          strokeDashoffset={circ * 0.25} strokeLinecap="round" />
      </svg>
      <div style={{
        position: "absolute", top: 0, left: 0, right: 0, bottom: 0,
        display: "flex", alignItems: "center", justifyContent: "center",
        fontSize: 20, fontWeight: 700, color,
      }}>{value}</div>
    </div>
  );
};

const Card = ({ children, style = {} }) => (
  <div style={{
    background: C.blanc, border: "1px solid #eee",
    borderRadius: 12, padding: "10px 12px", marginBottom: 8, ...style,
  }}>{children}</div>
);

const SectionLabel = ({ text }) => (
  <div style={{
    fontSize: 9, color: C.vert, fontWeight: 700,
    letterSpacing: 1, marginBottom: 7,
  }}>{text}</div>
);

// ── SCREENS ────────────────────────────────────────────────────────────────

function BrandScreen() {
  return (
    <div style={{ flex: 1, overflow: "auto" }}>
      <div style={{ background: C.vertD, padding: "28px 20px 22px", textAlign: "center" }}>
        <div style={{
          width: 68, height: 68, background: C.vert, borderRadius: 18,
          display: "flex", alignItems: "center", justifyContent: "center",
          fontSize: 34, margin: "0 auto 10px",
          boxShadow: "0 6px 18px rgba(10,110,42,0.35)",
        }}>🔧</div>
        <div style={{ color: C.blanc, fontSize: 22, fontWeight: 800, letterSpacing: .5 }}>AutoDiag</div>
        <div style={{ color: "rgba(255,255,255,0.4)", fontSize: 9, marginTop: 2, letterSpacing: 2.5 }}>DIAGNOSTIC OBD-II INTELLIGENT</div>
      </div>
      <div style={{ padding: "14px 16px" }}>
        <div style={{ fontSize: 9, color: C.vert, fontWeight: 700, letterSpacing: 1.5, marginBottom: 8 }}>PALETTE DE COULEURS</div>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 7, marginBottom: 14 }}>
          {[
            { bg: C.vertD,  label: "Vert Forêt",    hex: "#074A1C", t: C.blanc },
            { bg: C.vert,   label: "Vert Signal",   hex: "#0A6E2A", t: C.blanc },
            { bg: C.orange, label: "Orange Alerte", hex: "#E87A1A", t: C.blanc },
            { bg: C.gcl,    label: "Gris Surface",  hex: "#F4F4F4", t: C.gris  },
          ].map(s => (
            <div key={s.hex} style={{
              background: s.bg, borderRadius: 8, padding: "8px 10px",
              border: s.bg === C.gcl ? "1px solid #ddd" : "none",
            }}>
              <div style={{ fontSize: 11, fontWeight: 700, color: s.t }}>{s.label}</div>
              <div style={{ fontSize: 8, color: s.t, opacity: .6, marginTop: 1 }}>{s.hex}</div>
            </div>
          ))}
        </div>

        <div style={{ fontSize: 9, color: C.vert, fontWeight: 700, letterSpacing: 1.5, marginBottom: 8 }}>TYPOGRAPHIE</div>
        <div style={{ background: C.gcl, borderRadius: 8, padding: 12, marginBottom: 12 }}>
          <div style={{ fontSize: 18, fontWeight: 800, color: C.vertD }}>AutoDiag</div>
          <div style={{ fontSize: 8, color: C.gris, marginTop: 1 }}>Affichage — Bold 800</div>
          <div style={{ fontSize: 12, fontWeight: 600, color: C.vertD, marginTop: 6 }}>Connectez. Diagnostiquez. Anticipez.</div>
          <div style={{ fontSize: 8, color: C.gris, marginTop: 1 }}>Sous-titre — Bold 600</div>
          <div style={{ fontSize: 11, color: C.gris, marginTop: 6, lineHeight: 1.4 }}>Corps de texte — OBD-II, précis, universel.</div>
        </div>

        <div style={{ fontSize: 9, color: C.vert, fontWeight: 700, letterSpacing: 1.5, marginBottom: 8 }}>BADGES STATUT</div>
        <div style={{ display: "flex", gap: 6, flexWrap: "wrap" }}>
          {[
            { t: "✓ Normal",    v: "g" },
            { t: "⚠ Attention", v: "o" },
            { t: "🔴 Critique", v: "r" },
            { t: "🔮 Prédictif",v: "b" },
          ].map(b => <Badge key={b.t} text={b.t} variant={b.v} />)}
        </div>
      </div>
    </div>
  );
}

function SplashScreen({ go }) {
  return (
    <div style={{
      flex: 1, background: C.vertD,
      display: "flex", flexDirection: "column",
      alignItems: "center", justifyContent: "center",
      padding: 28, textAlign: "center",
    }}>
      <div style={{
        width: 88, height: 88, background: C.vert, borderRadius: 24,
        display: "flex", alignItems: "center", justifyContent: "center",
        fontSize: 42, marginBottom: 20,
        boxShadow: "0 0 0 10px rgba(10,110,42,0.18), 0 0 0 20px rgba(10,110,42,0.07)",
      }}>🔧</div>
      <div style={{ color: C.blanc, fontSize: 26, fontWeight: 800, letterSpacing: .5, marginBottom: 3 }}>AutoDiag</div>
      <div style={{ color: "rgba(255,255,255,0.4)", fontSize: 9, letterSpacing: 2.5, marginBottom: 28 }}>DIAGNOSTIC OBD-II INTELLIGENT</div>
      <div style={{ color: "rgba(255,255,255,0.65)", fontSize: 12, lineHeight: 1.6, marginBottom: 34, maxWidth: 220 }}>
        Connectez votre véhicule. Diagnostiquez. Anticipez les pannes avant qu'elles arrivent.
      </div>
      <button onClick={() => go("connect")} style={{
        width: "100%", background: C.vert, color: C.blanc,
        border: "none", borderRadius: 14, padding: "13px 0",
        fontSize: 13, fontWeight: 700, cursor: "pointer", marginBottom: 8,
      }}>🔌 Connecter mon véhicule</button>
      <button style={{
        width: "100%", background: "transparent", color: "rgba(255,255,255,0.5)",
        border: "1px solid rgba(255,255,255,0.15)", borderRadius: 14,
        padding: "13px 0", fontSize: 13, cursor: "pointer",
      }}>J'ai déjà un compte</button>
      <div style={{ color: "rgba(255,255,255,0.25)", fontSize: 9, marginTop: 22 }}>
        🔒 Données véhicule chiffrées
      </div>
    </div>
  );
}

function ConnectScreen({ go }) {
  const [step, setStep] = useState(0);
  const steps = [
    { icon: "📡", label: "Bluetooth activé",          color: C.vert },
    { icon: "🔍", label: "Boîtier ELM327 détecté",    color: C.vert },
    { icon: "🔗", label: "Protocole CAN identifié",   color: C.vert },
    { icon: "✅", label: "Véhicule connecté !",        color: C.vert },
  ];
  const doStep = () => {
    if (step < 4) setStep(s => s + 1);
  };
  return (
    <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
      <StatusBar />
      <div style={{
        background: C.gcl, padding: "10px 14px 12px",
        borderBottom: "1px solid #eee", flexShrink: 0,
      }}>
        <div style={{ fontSize: 9, color: C.gris, fontWeight: 600 }}>CONNEXION OBD-II</div>
        <div style={{ fontSize: 13, fontWeight: 700, color: C.noir, marginTop: 2 }}>Boîtier ELM327 Bluetooth</div>
      </div>
      <div style={{ flex: 1, overflow: "auto", padding: 14 }}>
        <Card style={{ textAlign: "center", padding: "18px 12px" }}>
          <div style={{
            width: 68, height: 68, borderRadius: "50%",
            background: step > 0 ? C.vertL : C.gcl,
            border: `1.5px solid ${step > 0 ? C.vert : "#ddd"}`,
            display: "flex", alignItems: "center", justifyContent: "center",
            margin: "0 auto 10px", fontSize: 28, transition: "all .3s",
          }}>🔵</div>
          <div style={{ fontSize: 12, fontWeight: 700, color: C.noir, marginBottom: 3 }}>
            {step === 0 ? "En attente…" : step === 1 ? "Recherche boîtier…" : step === 2 ? "Détecté !" : step === 3 ? "Protocole CAN" : "✅ Connecté !"}
          </div>
          <div style={{ fontSize: 10, color: C.gris }}>
            {step === 0 ? "Activez le contact du véhicule" :
             step === 1 ? "Scan Bluetooth en cours…" :
             step === 2 ? "ELM327 v1.5 trouvé" :
             step === 3 ? "ISO 15765-4 CAN identifié" :
             "Toyota Corolla 2012 · 143 000 km"}
          </div>
        </Card>

        <div style={{ marginBottom: 10 }}>
          {steps.map((s, i) => (
            <div key={i} style={{
              display: "flex", alignItems: "center", gap: 9, padding: "7px 10px",
              background: step > i ? C.vertL : C.gcl,
              borderRadius: 8, marginBottom: 5,
              border: `1px solid ${step > i ? C.vert : "#eee"}`,
              transition: "all .3s",
            }}>
              <span style={{ fontSize: 14 }}>{step > i ? "✅" : s.icon}</span>
              <span style={{
                fontSize: 11, fontWeight: step > i ? 600 : 400,
                color: step > i ? C.vert : C.gris,
              }}>{s.label}</span>
            </div>
          ))}
        </div>

        {step < 4
          ? <button onClick={doStep} style={{
              width: "100%", background: C.vert, color: C.blanc,
              border: "none", borderRadius: 10, padding: "11px 0",
              fontSize: 12, fontWeight: 700, cursor: "pointer",
            }}>{step === 0 ? "Lancer la connexion" : step < 3 ? "Étape suivante →" : "Finaliser →"}</button>
          : <button onClick={() => go("home")} style={{
              width: "100%", background: C.vert, color: C.blanc,
              border: "none", borderRadius: 10, padding: "11px 0",
              fontSize: 13, fontWeight: 700, cursor: "pointer",
            }}>Démarrer le diagnostic →</button>
        }
      </div>
    </div>
  );
}

function HomeScreen({ go }) {
  return (
    <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden", background: "#f8f8f8" }}>
      <StatusBar />
      <TopBar sub="Toyota Corolla 2012 · 143 000 km" />
      <div style={{ flex: 1, overflow: "auto", padding: "12px 12px 6px" }}>
        <div style={{
          background: "#FEF3E8", border: `1px solid ${C.orange}`,
          borderRadius: 10, padding: "8px 12px", marginBottom: 10,
          display: "flex", alignItems: "center", gap: 8,
        }}>
          <span style={{ fontSize: 18 }}>⚠️</span>
          <div>
            <div style={{ fontSize: 11, fontWeight: 700, color: C.orange }}>2 codes DTC actifs</div>
            <div style={{ fontSize: 10, color: C.gris }}>Catalyseur + capteur O2 amont</div>
          </div>
        </div>

        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 8, marginBottom: 10 }}>
          {[
            { icon: "💚", label: "Score santé",   value: "72/100", color: C.orange, screen: "health" },
            { icon: "🌡️", label: "Température",   value: "88°C",   color: C.vert,   screen: "live"   },
            { icon: "🔋", label: "Batterie",       value: "13.8V",  color: C.vert,   screen: "live"   },
            { icon: "⚠️", label: "Codes DTC",     value: "2 actifs",color: C.orange,screen: "dtc"   },
          ].map(m => (
            <div key={m.label} onClick={() => go(m.screen)} style={{
              background: C.blanc, border: "1px solid #eee", borderRadius: 12,
              padding: "10px 10px", cursor: "pointer",
            }}>
              <div style={{ fontSize: 18, marginBottom: 4 }}>{m.icon}</div>
              <div style={{ fontSize: 15, fontWeight: 700, color: m.color }}>{m.value}</div>
              <div style={{ fontSize: 9, color: C.gris, marginTop: 1 }}>{m.label}</div>
            </div>
          ))}
        </div>

        <Card>
          <SectionLabel text="ACTIVITÉ RÉCENTE" />
          {[
            { icon: "⚠️", c: C.orange, t: "P0420 — Catalyseur défaillant",    h: "Il y a 2h" },
            { icon: "✅", c: C.vert,   t: "Connexion OBD-II réussie",           h: "Hier"      },
            { icon: "📄", c: C.bleu,   t: "Rapport PDF exporté",                h: "3 jours"   },
            { icon: "🔔", c: C.vert,   t: "Vidange recommandée bientôt",        h: "5 jours"   },
          ].map((a, i) => (
            <div key={i} style={{
              display: "flex", alignItems: "center", gap: 8,
              padding: "6px 0", borderBottom: i < 3 ? "1px solid #f0f0f0" : "none",
            }}>
              <span style={{ fontSize: 13 }}>{a.icon}</span>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 10, fontWeight: 500, color: C.noir }}>{a.t}</div>
                <div style={{ fontSize: 9, color: C.gris }}>{a.h}</div>
              </div>
            </div>
          ))}
        </Card>
      </div>
      <NavBar active="home" go={go} />
    </div>
  );
}

function LiveScreen({ go }) {
  const [vals, setVals] = useState({ rpm: 2340, temp: 88, bat: 13.8, speed: 62, fuel: 45, load: 48 });
  const randomize = () => setVals({
    rpm:   Math.round(800  + Math.random() * 5200),
    temp:  Math.round(75   + Math.random() * 35),
    bat:   parseFloat((12.5 + Math.random() * 2).toFixed(1)),
    speed: Math.round(Math.random() * 140),
    fuel:  Math.round(5    + Math.random() * 90),
    load:  Math.round(10   + Math.random() * 80),
  });
  const gauges = [
    { label: "RPM",     value: vals.rpm,   max: 7000, unit: "tr/min", color: C.vert   },
    { label: "Vitesse", value: vals.speed,  max: 200,  unit: "km/h",  color: C.bleu   },
    { label: "Temp.",   value: vals.temp,   max: 120,  unit: "°C",    color: vals.temp > 100 ? C.rouge : vals.temp > 92 ? C.orange : C.vert },
    { label: "Batterie",value: vals.bat,    max: 15,   unit: "V",     color: C.vert   },
    { label: "Carburant",value: vals.fuel,  max: 100,  unit: "%",     color: vals.fuel < 15 ? C.rouge : C.orange },
    { label: "Charge",  value: vals.load,   max: 100,  unit: "%",     color: C.bleu   },
  ];
  return (
    <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
      <StatusBar />
      <TopBar title="Données temps réel" sub="OBD-II CAN · Connexion active" />
      <div style={{ flex: 1, overflow: "auto", padding: "12px 12px 6px" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: 7, marginBottom: 10 }}>
          {gauges.map(g => (
            <div key={g.label} style={{
              background: C.blanc, border: "1px solid #eee", borderRadius: 10,
              padding: "7px 5px", display: "flex", flexDirection: "column", alignItems: "center", gap: 2,
            }}>
              <GaugeArc value={g.value} max={g.max} color={g.color} size={58} />
              <div style={{ fontSize: 9, color: C.gris }}>{g.label}</div>
              <div style={{ fontSize: 13, fontWeight: 700, color: g.color }}>
                {Number.isInteger(g.value) ? g.value : g.value.toFixed(1)}
              </div>
              <div style={{ fontSize: 8, color: C.gris }}>{g.unit}</div>
            </div>
          ))}
        </div>

        <Card>
          <SectionLabel text="PARAMÈTRES AVANCÉS" />
          {[
            { label: "Pression collecteur", value: "95 kPa", variant: "g" },
            { label: "Avance allumage",     value: "12.5°",  variant: "g" },
            { label: "Débit d'air (MAF)",   value: "8.2 g/s",variant: "g" },
            { label: "Trim carburant ST",   value: "+3.1%",  variant: "o" },
          ].map((p, i) => (
            <div key={i} style={{
              display: "flex", justifyContent: "space-between", alignItems: "center",
              padding: "5px 0", borderBottom: i < 3 ? "1px solid #f0f0f0" : "none",
            }}>
              <span style={{ fontSize: 10, color: C.gris }}>{p.label}</span>
              <Badge text={p.value} variant={p.variant} />
            </div>
          ))}
        </Card>

        <button onClick={randomize} style={{
          width: "100%", background: C.vert, color: C.blanc,
          border: "none", borderRadius: 10, padding: "11px 0",
          fontSize: 12, fontWeight: 700, cursor: "pointer",
        }}>🔄 Actualiser les données</button>
      </div>
      <NavBar active="live" go={go} />
    </div>
  );
}

function DtcScreen({ go }) {
  const [cleared, setCleared] = useState(false);
  return (
    <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
      <StatusBar />
      <TopBar title="Codes de panne DTC" sub={cleared ? "0 codes actifs" : "2 actifs · 1 en attente"} />
      <div style={{ flex: 1, overflow: "auto", padding: "12px 12px 6px" }}>
        {!cleared ? (<>
          <div style={{
            background: "#FCEBEB", border: `1px solid ${C.rouge}`,
            borderRadius: 10, padding: "8px 12px", marginBottom: 10,
            display: "flex", alignItems: "center", gap: 8,
          }}>
            <span style={{ fontSize: 18 }}>🚨</span>
            <div>
              <div style={{ fontSize: 11, fontWeight: 700, color: C.rouge }}>Attention requise</div>
              <div style={{ fontSize: 10, color: C.gris }}>Consultez un mécanicien sous 7 jours</div>
            </div>
          </div>

          <Card>
            <SectionLabel text="CODES ACTIFS" />
            {[
              {
                code: "P0420", sev: "r", title: "Catalyseur — efficacité insuffisante",
                desc: "Le pot catalytique ne filtre plus correctement. Consommation accrue. À réparer sous 2 semaines.",
                cause: "Catalyseur usé ou empoisonné",
              },
              {
                code: "P0135", sev: "o", title: "Capteur O2 amont — chauffe lente",
                desc: "Le capteur lambda met trop de temps à monter en température. Affecte le mélange air/carburant.",
                cause: "Sonde λ défectueuse ou câblage",
              },
            ].map((d, i) => (
              <div key={i} style={{
                display: "flex", gap: 10, padding: "9px 0",
                borderBottom: i < 1 ? "1px solid #f0f0f0" : "none",
              }}>
                <div>
                  <div style={{ fontFamily: "monospace", fontSize: 11, fontWeight: 700, color: C.vert, marginBottom: 3 }}>{d.code}</div>
                  <Badge text={d.sev === "r" ? "Critique" : "Attention"} variant={d.sev} />
                </div>
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 11, fontWeight: 600, color: C.noir }}>{d.title}</div>
                  <div style={{ fontSize: 9, color: C.gris, marginTop: 2, lineHeight: 1.4 }}>{d.desc}</div>
                  <div style={{ fontSize: 9, color: C.bleu, marginTop: 3 }}>💡 {d.cause}</div>
                </div>
              </div>
            ))}
          </Card>

          <Card>
            <SectionLabel text="CODE EN ATTENTE" />
            <div style={{ display: "flex", gap: 10, padding: "4px 0" }}>
              <div>
                <div style={{ fontFamily: "monospace", fontSize: 11, fontWeight: 700, color: C.orange, marginBottom: 3 }}>P0171</div>
                <Badge text="Attente" variant="o" />
              </div>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 11, fontWeight: 600, color: C.noir }}>Mélange trop pauvre — banc 1</div>
                <div style={{ fontSize: 9, color: C.gris, marginTop: 2 }}>Trop d'air, pas assez de carburant. Souvent : fuite admission ou injecteurs encrassés.</div>
              </div>
            </div>
          </Card>

          <button style={{
            width: "100%", background: C.vert, color: C.blanc,
            border: "none", borderRadius: 10, padding: "11px 0",
            fontSize: 12, fontWeight: 700, cursor: "pointer", marginBottom: 7,
          }}>📄 Exporter rapport PDF</button>

          <button onClick={() => setCleared(true)} style={{
            width: "100%", background: "transparent", color: C.rouge,
            border: `1px solid ${C.rouge}`, borderRadius: 10, padding: "9px 0",
            fontSize: 11, cursor: "pointer",
          }}>🗑 Effacer les codes DTC</button>
        </>) : (
          <div style={{ textAlign: "center", paddingTop: 50 }}>
            <div style={{ fontSize: 48, marginBottom: 14 }}>✅</div>
            <div style={{ fontSize: 14, fontWeight: 700, color: C.vert, marginBottom: 6 }}>Codes effacés !</div>
            <div style={{ fontSize: 11, color: C.gris, marginBottom: 24, lineHeight: 1.5 }}>
              Les codes DTC ont été réinitialisés. Effectuez un trajet pour vérifier si les pannes réapparaissent.
            </div>
            <button onClick={() => setCleared(false)} style={{
              background: C.vert, color: C.blanc, border: "none",
              borderRadius: 10, padding: "10px 24px", fontSize: 12, fontWeight: 700, cursor: "pointer",
            }}>Relire le diagnostic</button>
          </div>
        )}
      </div>
      <NavBar active="dtc" go={go} />
    </div>
  );
}

function HealthScreen({ go }) {
  return (
    <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
      <StatusBar />
      <TopBar title="Score de santé" sub="Toyota Corolla 2012" />
      <div style={{ flex: 1, overflow: "auto", padding: "12px 12px 6px" }}>
        <Card style={{ textAlign: "center", padding: 16 }}>
          <ScoreRing value={72} />
          <div style={{ fontSize: 11, color: C.gris }}>
            Score global · <span style={{ color: C.orange, fontWeight: 700 }}>Moyen</span>
          </div>
          <div style={{ fontSize: 9, color: C.gris, marginTop: 3 }}>Basé sur 8 paramètres · Mis à jour il y a 2h</div>
        </Card>

        <Card>
          <SectionLabel text="DÉTAIL PAR SYSTÈME" />
          {[
            { label: "Moteur",            value: 80, color: C.vert   },
            { label: "Système carburant", value: 62, color: C.orange },
            { label: "Électrique",        value: 91, color: C.vert   },
            { label: "Échappement",       value: 48, color: C.rouge  },
            { label: "Freinage",          value: 85, color: C.vert   },
          ].map(s => (
            <div key={s.label} style={{ marginBottom: 8 }}>
              <div style={{ display: "flex", justifyContent: "space-between", marginBottom: 2 }}>
                <span style={{ fontSize: 10, color: C.noir }}>{s.label}</span>
                <span style={{ fontSize: 10, fontWeight: 700, color: s.color }}>{s.value}/100</span>
              </div>
              <ProgBar value={s.value} max={100} color={s.color} />
            </div>
          ))}
        </Card>

        <Card>
          <SectionLabel text="PROCHAINES MAINTENANCES" />
          {[
            { icon: "🛢",  label: "Vidange huile",         km: "3 200 km restants",  urgent: true  },
            { icon: "🌀",  label: "Filtre à air",           km: "8 500 km restants",  urgent: false },
            { icon: "⚙️", label: "Courroie distribution",  km: "22 000 km restants", urgent: false },
          ].map((m, i) => (
            <div key={i} style={{
              display: "flex", alignItems: "center", gap: 9,
              padding: "7px 0", borderBottom: i < 2 ? "1px solid #f0f0f0" : "none",
            }}>
              <span style={{ fontSize: 16 }}>{m.icon}</span>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 11, fontWeight: 600, color: C.noir }}>{m.label}</div>
                <div style={{ fontSize: 9, color: C.gris }}>{m.km}</div>
              </div>
              <Badge text={m.urgent ? "Bientôt" : "OK"} variant={m.urgent ? "o" : "g"} />
            </div>
          ))}
        </Card>
      </div>
      <NavBar active="health" go={go} />
    </div>
  );
}

function FleetScreen({ go }) {
  const vehicles = [
    { pl: "TC", name: "Toyota Corolla",  year: "2012", score: 72, color: "#155FA5", alerts: 2 },
    { pl: "P3", name: "Peugeot 308",     year: "2015", score: 88, color: "#0A6E2A", alerts: 0 },
    { pl: "RD", name: "Renault Duster",  year: "2018", score: 91, color: "#3B6D11", alerts: 0 },
    { pl: "HH", name: "Honda HR-V",      year: "2019", score: 45, color: "#E87A1A", alerts: 3 },
    { pl: "TX", name: "Toyota HiLux",    year: "2010", score: 61, color: "#993556", alerts: 1 },
  ];
  const avgScore = Math.round(vehicles.reduce((a, v) => a + v.score, 0) / vehicles.length);
  return (
    <div style={{ flex: 1, display: "flex", flexDirection: "column", overflow: "hidden" }}>
      <StatusBar />
      <TopBar title="Tableau de bord flotte" sub="5 véhicules · 6 alertes actives" />
      <div style={{ flex: 1, overflow: "auto", padding: "12px 12px 6px" }}>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 7, marginBottom: 10 }}>
          {[
            { label: "Véhicules actifs", value: "5",         color: C.vert   },
            { label: "Alertes actives",  value: "6",          color: C.rouge  },
            { label: "Score flotte moy.",value: `${avgScore}`,color: C.orange },
            { label: "Maintenances dues",value: "2",          color: C.orange },
          ].map(m => (
            <div key={m.label} style={{ background: C.gcl, borderRadius: 8, padding: "8px 10px" }}>
              <div style={{ fontSize: 18, fontWeight: 700, color: m.color }}>{m.value}</div>
              <div style={{ fontSize: 9, color: C.gris, marginTop: 1 }}>{m.label}</div>
            </div>
          ))}
        </div>

        <Card>
          <SectionLabel text="ÉTAT DE LA FLOTTE" />
          {vehicles.map((v, i) => (
            <div key={i} style={{
              display: "flex", alignItems: "center", gap: 9,
              padding: "8px 0", borderBottom: i < vehicles.length - 1 ? "1px solid #f0f0f0" : "none",
            }}>
              <div style={{
                width: 36, height: 36, borderRadius: "50%",
                background: `${v.color}22`, color: v.color,
                display: "flex", alignItems: "center", justifyContent: "center",
                fontSize: 11, fontWeight: 700, flexShrink: 0,
              }}>{v.pl}</div>
              <div style={{ flex: 1 }}>
                <div style={{ fontSize: 11, fontWeight: 600, color: C.noir }}>
                  {v.name} <span style={{ fontWeight: 400, color: C.gris }}>{v.year}</span>
                </div>
                <div style={{ width: 90, marginTop: 3 }}>
                  <ProgBar value={v.score} color={v.score < 60 ? C.rouge : v.score < 75 ? C.orange : C.vert} height={5} />
                </div>
              </div>
              <div style={{ textAlign: "right" }}>
                <Badge text={`${v.score}/100`} variant={v.score < 60 ? "r" : v.score < 75 ? "o" : "g"} />
                {v.alerts > 0 && (
                  <div style={{ fontSize: 9, color: C.rouge, marginTop: 2 }}>⚠ {v.alerts} alerte{v.alerts > 1 ? "s" : ""}</div>
                )}
              </div>
            </div>
          ))}
        </Card>

        <button style={{
          width: "100%", background: C.vert, color: C.blanc,
          border: "none", borderRadius: 10, padding: "11px 0",
          fontSize: 12, fontWeight: 700, cursor: "pointer",
        }}>📄 Rapport mensuel flotte PDF</button>
      </div>
      <NavBar active="fleet" go={go} />
    </div>
  );
}

// ── App Root ───────────────────────────────────────────────────────────────
export default function AutoDiagPrototype() {
  const [screen, setScreen] = useState("brand");

  const renderScreen = () => {
    const go = setScreen;
    switch (screen) {
      case "brand":   return <BrandScreen />;
      case "splash":  return <SplashScreen go={go} />;
      case "connect": return <ConnectScreen go={go} />;
      case "home":    return <HomeScreen go={go} />;
      case "live":    return <LiveScreen go={go} />;
      case "dtc":     return <DtcScreen go={go} />;
      case "health":  return <HealthScreen go={go} />;
      case "fleet":   return <FleetScreen go={go} />;
      default:        return <HomeScreen go={go} />;
    }
  };

  return (
    <div style={{ padding: "16px 0", background: "var(--color-background-tertiary)", minHeight: "100vh" }}>
      <div style={{ textAlign: "center", marginBottom: 16 }}>
        <div style={{ fontSize: 10, fontWeight: 700, color: "var(--color-text-secondary)", letterSpacing: 2, marginBottom: 10 }}>
          AUTODIAG — PROTOTYPE INTERACTIF
        </div>
        <div style={{ display: "flex", justifyContent: "center", flexWrap: "wrap", gap: 5, maxWidth: 480, margin: "0 auto" }}>
          {SCREENS.map(s => (
            <button key={s.id} onClick={() => setScreen(s.id)} style={{
              padding: "4px 11px",
              background: screen === s.id ? "#0A6E2A" : "transparent",
              color: screen === s.id ? "#fff" : "var(--color-text-secondary)",
              border: `1px solid ${screen === s.id ? "#0A6E2A" : "var(--color-border-tertiary)"}`,
              borderRadius: 16, fontSize: 10,
              fontWeight: screen === s.id ? 700 : 400,
              cursor: "pointer",
            }}>{s.label}</button>
          ))}
        </div>
      </div>
      <Phone>{renderScreen()}</Phone>
      <div style={{ textAlign: "center", marginTop: 12, fontSize: 9, color: "var(--color-text-tertiary)" }}>
        Naviguez entre les écrans · Tous les boutons sont interactifs
      </div>
    </div>
  );
}
