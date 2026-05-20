'use strict';

// ============================================================
//  CONFIGURACIÓN
// ============================================================
const DEFAULT_API_PORT = '8090';
const API_URL = window.location.protocol === 'file:'
  ? `http://localhost:${DEFAULT_API_PORT}/recomendar`
  : `${window.location.origin}/recomendar`;

const METOD_MARKS = {
  scrum:   'SC',
  kanban:  'KB',
  xp:      'XP',
  cascada: 'CS',
};

const METOD_LABELS = {
  scrum:   'Scrum',
  kanban:  'Kanban',
  xp:      'XP',
  cascada: 'Cascada',
};

const CRITERIO_ES = {
  requisitos_cambiantes:  'Requisitos cambiantes',
  requisitos_estables:    'Requisitos estables',
  cliente_activo:         'Cliente participa activamente',
  cliente_inactivo:       'Cliente con baja participación',
  equipo_pequeño:         'Equipo pequeño',
  equipo_mediano:         'Equipo mediano',
  equipo_grande:          'Equipo grande',
  documentacion_alta:     'Documentación alta requerida',
  documentacion_media:    'Documentación media',
  documentacion_baja:     'Documentación baja',
  entrega_rapida:         'Entrega rápida requerida',
  entrega_larga:          'Entrega sin urgencia',
  equipo_experimentado:   'Equipo con experiencia',
  equipo_novato:          'Equipo sin experiencia previa',
};

const FIELD_LABELS = {
  'tamaño':   'Tamaño del equipo',
  requisitos: 'Requisitos',
  cliente:    'Participación del cliente',
  doc:        'Documentación',
  entrega:    'Tiempo de entrega',
  exp:        'Experiencia del equipo',
};

const INPUT_LABELS = {
  'tamaño': {
    pequeño: 'equipo pequeño',
    mediano: 'equipo mediano',
    grande:  'equipo grande',
  },
  requisitos: {
    si: 'cambian frecuentemente',
    no: 'son estables',
  },
  cliente: {
    si: 'cliente activo',
    no: 'cliente poco activo',
  },
  doc: {
    baja:  'documentación baja',
    media: 'documentación media',
    alta:  'documentación alta',
  },
  entrega: {
    si: 'entrega rápida',
    no: 'entrega sin urgencia',
  },
  exp: {
    si: 'equipo con experiencia',
    no: 'equipo novato',
  },
};

const INPUT_TO_FACT = {
  'tamaño': {
    pequeño: 'equipo_pequeño',
    mediano: 'equipo_mediano',
    grande:  'equipo_grande',
  },
  requisitos: {
    si: 'requisitos_cambiantes',
    no: 'requisitos_estables',
  },
  cliente: {
    si: 'cliente_activo',
    no: 'cliente_inactivo',
  },
  doc: {
    baja:  'documentacion_baja',
    media: 'documentacion_media',
    alta:  'documentacion_alta',
  },
  entrega: {
    si: 'entrega_rapida',
    no: 'entrega_larga',
  },
  exp: {
    si: 'equipo_experimentado',
    no: 'equipo_novato',
  },
};

// ============================================================
//  TEMA (oscuro / claro)
// ============================================================
const themeToggle = document.getElementById('themeToggle');
let darkMode = true;

themeToggle.addEventListener('click', () => {
  darkMode = !darkMode;
  document.documentElement.setAttribute('data-theme', darkMode ? 'dark' : 'light');
  themeToggle.textContent = darkMode ? 'Oscuro' : 'Claro';
});

// ============================================================
//  SUBMIT → llamada real a la API Prolog
// ============================================================
document.getElementById('expertForm').addEventListener('submit', async (e) => {
  e.preventDefault();

  const form = e.target;
  const inputs = {
    'tamaño':     formVal(form, 'tamaño'),
    requisitos:   formVal(form, 'requisitos'),
    cliente:      formVal(form, 'cliente'),
    doc:          formVal(form, 'doc'),
    entrega:      formVal(form, 'entrega'),
    exp:          formVal(form, 'exp'),
  };
  const params = new URLSearchParams(inputs);

  setLoading(true);
  hideResults();

  try {
    const res  = await fetch(`${API_URL}?${params}`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    renderResults(data, inputs);
  } catch (err) {
    alert(`Error al conectar con el servidor Prolog.\n\nAsegúrate de que SWI-Prolog esté corriendo:\n  ./start.sh\n\nDetalle: ${err.message}`);
  } finally {
    setLoading(false);
  }
});

// ============================================================
//  HELPERS
// ============================================================
function formVal(form, name) {
  return form.querySelector(`[name="${name}"]:checked`)?.value ?? '';
}

function setLoading(on) {
  document.getElementById('loader').hidden  = !on;
  document.getElementById('submitBtn').disabled = on;
}

function hideResults() {
  document.getElementById('results').hidden = true;
}

// ============================================================
//  RENDER
// ============================================================
function renderResults(data, inputs) {
  // Mejor metodología
  const mejor    = data.mejor;
  const mejorObj = data.resultados.find(r => r.metodologia === mejor);
  const mejorPct = mejorObj?.porcentaje ?? 0;

  document.getElementById('winnerName').textContent = methodLabel(mejor);
  document.getElementById('winnerPct').textContent  = `${mejorPct}% de compatibilidad`;

  // Colorear winner card según pct
  const wc = document.getElementById('winnerCard');
  wc.style.setProperty('--winner-color',
    mejorPct >= 70 ? 'var(--green)' : mejorPct >= 40 ? 'var(--yellow)' : 'var(--red)');

  // Cards de metodologías
  const grid = document.getElementById('metodCards');
  grid.innerHTML = '';

  // Ordenar: mayor pct primero
  const sorted = [...data.resultados].sort((a, b) => b.porcentaje - a.porcentaje);

  sorted.forEach((r, i) => {
    const isWinner = r.metodologia === mejor;
    const card = document.createElement('div');
    card.className = `metod-card${isWinner ? ' winner' : ''}`;
    card.style.animationDelay = `${i * 80}ms`;

    const pct = r.porcentaje;
    card.innerHTML = `
      <div class="metod-name">
        <span class="method-mark">${METOD_MARKS[r.metodologia] ?? 'MT'}</span>
        ${methodLabel(r.metodologia)}
        ${isWinner ? '<span class="winner-chip">Mejor ajuste</span>' : ''}
      </div>
      <div class="progress-track">
        <div class="progress-fill" data-target="${pct}"></div>
      </div>
      <div class="metod-pct">${pct}%</div>
    `;
    grid.appendChild(card);
  });

  // Animar barras de progreso con requestAnimationFrame
  requestAnimationFrame(() => {
    document.querySelectorAll('.progress-fill').forEach(bar => {
      const target = bar.dataset.target;
      setTimeout(() => { bar.style.width = `${target}%`; }, 80);
    });
  });

  // Razones del ganador
  const lista = document.getElementById('razonesList');
  lista.innerHTML = '';
  const razones = mejorObj?.razones ?? [];

  if (razones.length === 0) {
    lista.innerHTML = '<li><span class="reason-dot"></span> Ningún criterio coincidió directamente, pero es la opción con mayor compatibilidad relativa.</li>';
  } else {
    razones.forEach((r, i) => {
      const li = document.createElement('li');
      li.style.animationDelay = `${i * 60}ms`;
      li.innerHTML = `<span class="reason-dot"></span> ${CRITERIO_ES[r] ?? r}`;
      lista.appendChild(li);
    });
  }

  renderProcessPanel({ data, mejor, mejorPct, sorted, razones, inputs });

  document.getElementById('results').hidden = false;
  document.getElementById('results').scrollIntoView({ behavior: 'smooth', block: 'start' });
}

function renderProcessPanel({ data, mejor, mejorPct, sorted, razones, inputs }) {
  document.getElementById('processIcon').textContent = METOD_MARKS[mejor] ?? 'RUN';
  document.getElementById('processWinnerName').textContent = methodLabel(mejor);
  document.getElementById('processWinnerPct').textContent = `${mejorPct}% de compatibilidad`;

  const trace = document.getElementById('codeTrace');
  trace.innerHTML = '';

  const traceBlocks = Array.isArray(data.traza) && data.traza.length
    ? data.traza
    : buildFallbackTrace({ mejor, sorted, razones, inputs });

  traceBlocks.forEach((block, index) => {
    const section = document.createElement('section');
    section.className = 'trace-block';
    section.style.animationDelay = `${index * 90}ms`;

    const header = document.createElement('div');
    header.className = 'trace-header';
    header.textContent = block.titulo ?? `Paso ${index + 1}`;

    const pre = document.createElement('pre');
    const code = document.createElement('code');
    code.textContent = block.codigo ?? '';
    pre.appendChild(code);

    section.append(header, pre);
    trace.appendChild(section);
  });
}

function buildFallbackTrace({ mejor, sorted, razones, inputs }) {
  const facts = buildFactsFromInputs(inputs);
  const ranking = sorted
    .map((r, index) => `${index + 1}. ${r.metodologia}-${r.porcentaje}`)
    .join(', ');
  const matched = razones.length ? razones.join(', ') : 'sin_match_directo';

  return [
    {
      titulo: '1. Entrada y hechos',
      codigo: `cargar_hechos(${inputs['tamaño']}, ${inputs.requisitos}, ${inputs.cliente}, ${inputs.doc}, ${inputs.entrega}, ${inputs.exp}).\n${facts.map(f => `assertz(hecho(${f})).`).join('\n')}`,
    },
    {
      titulo: '2. Compatibilidad',
      codigo: 'findall(C-P, (peso(Metodologia, C, P), hecho(C)), Matches).\nsumlist(PesosMatch, Suma).\nPorcentaje is round((Suma / Max) * 100).',
    },
    {
      titulo: '3. Selección',
      codigo: `Ranking = [${ranking}].\nHechosMatch = [${matched}].\nMejor = ${mejor}.`,
    },
  ];
}

function buildInputSummary(inputs) {
  return Object.entries(inputs)
    .map(([key, value]) => `${FIELD_LABELS[key]}: ${INPUT_LABELS[key]?.[value] ?? value}`)
    .join('; ');
}

function buildFactsFromInputs(inputs) {
  return Object.entries(inputs)
    .map(([key, value]) => INPUT_TO_FACT[key]?.[value])
    .filter(Boolean)
    .map(fact => CRITERIO_ES[fact] ?? fact);
}

function capitalize(str) {
  return str.charAt(0).toUpperCase() + str.slice(1);
}

function methodLabel(str) {
  return METOD_LABELS[str] ?? capitalize(str);
}
