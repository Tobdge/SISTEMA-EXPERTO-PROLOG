'use strict';

const DEFAULT_API_PORT = '8090';
const API_URL = window.location.protocol === 'file:'
  ? `http://localhost:${DEFAULT_API_PORT}/recomendar`
  : `${window.location.origin}/recomendar`;

const CONFIG_MARKS = {
  oficina_basica: 'OB',
  oficina_productiva: 'OP',
  gaming_1080p: 'G1',
  gaming_1440p: 'G2',
  diseno_creativo: 'DC',
  workstation_4k: 'W4',
};

const CONFIG_LABELS = {
  oficina_basica: 'Oficina básica',
  oficina_productiva: 'Oficina productiva',
  gaming_1080p: 'Gaming 1080p',
  gaming_1440p: 'Gaming 1440p',
  diseno_creativo: 'Diseño creativo',
  workstation_4k: 'Workstation 4K',
};

const CRITERIO_ES = {
  presupuesto_bajo: 'Presupuesto bajo',
  presupuesto_medio: 'Presupuesto medio',
  presupuesto_alto: 'Presupuesto alto',
  uso_oficina: 'Uso principal de oficina',
  uso_gaming: 'Uso principal para gaming',
  uso_diseno: 'Uso principal para diseño',
  resolucion_1080p: 'Resolución objetivo 1080p',
  resolucion_1440p: 'Resolución objetivo 1440p',
  resolucion_4k: 'Resolución objetivo 4K',
  multitarea_ligera: 'Multitarea ligera',
  multitarea_media: 'Multitarea media',
  multitarea_alta: 'Multitarea alta',
  almacenamiento_basico: 'Almacenamiento básico',
  almacenamiento_rapido: 'Almacenamiento rápido',
  actualizacion_si: 'Interés en actualizar componentes',
  actualizacion_no: 'No se prioriza actualización futura',
};

const INPUT_TO_FACT = {
  presupuesto: {
    bajo: 'presupuesto_bajo',
    medio: 'presupuesto_medio',
    alto: 'presupuesto_alto',
  },
  uso: {
    oficina: 'uso_oficina',
    gaming: 'uso_gaming',
    diseno: 'uso_diseno',
  },
  resolucion: {
    '1080p': 'resolucion_1080p',
    '1440p': 'resolucion_1440p',
    '4k': 'resolucion_4k',
  },
  multitarea: {
    ligera: 'multitarea_ligera',
    media: 'multitarea_media',
    alta: 'multitarea_alta',
  },
  almacenamiento: {
    basico: 'almacenamiento_basico',
    rapido: 'almacenamiento_rapido',
  },
  actualizacion: {
    si: 'actualizacion_si',
    no: 'actualizacion_no',
  },
};

const themeToggle = document.getElementById('themeToggle');
let darkMode = true;

themeToggle.addEventListener('click', () => {
  darkMode = !darkMode;
  document.documentElement.setAttribute('data-theme', darkMode ? 'dark' : 'light');
  themeToggle.textContent = darkMode ? 'Oscuro' : 'Claro';
});

document.getElementById('expertForm').addEventListener('submit', async (e) => {
  e.preventDefault();

  const form = e.target;
  const inputs = {
    presupuesto: formVal(form, 'presupuesto'),
    uso: formVal(form, 'uso'),
    resolucion: formVal(form, 'resolucion'),
    multitarea: formVal(form, 'multitarea'),
    almacenamiento: formVal(form, 'almacenamiento'),
    actualizacion: formVal(form, 'actualizacion'),
  };
  const params = new URLSearchParams(inputs);

  setLoading(true);
  hideResults();

  try {
    const res = await fetch(`${API_URL}?${params}`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    renderResults(data, inputs);
  } catch (err) {
    alert(`Error al conectar con el servidor Prolog.\n\nAsegúrate de que SWI-Prolog esté corriendo:\n  ./start.sh\n\nDetalle: ${err.message}`);
  } finally {
    setLoading(false);
  }
});

function formVal(form, name) {
  return form.querySelector(`[name="${name}"]:checked`)?.value ?? '';
}

function setLoading(on) {
  document.getElementById('loader').hidden = !on;
  document.getElementById('submitBtn').disabled = on;
}

function hideResults() {
  document.getElementById('results').hidden = true;
}

function renderResults(data) {
  const mejor = data.mejor;
  const mejorObj = data.resultados.find(r => r.configuracion === mejor);
  const mejorPct = mejorObj?.porcentaje ?? 0;
  const componentes = data.componentes ?? mejorObj?.componentes ?? {};

  document.getElementById('winnerName').textContent = configLabel(mejor);
  document.getElementById('winnerPct').textContent = `${mejorPct}% de compatibilidad`;
  renderComponentSummary(componentes);

  const grid = document.getElementById('metodCards');
  grid.innerHTML = '';

  const sorted = [...data.resultados].sort((a, b) => b.porcentaje - a.porcentaje);

  sorted.forEach((r, i) => {
    const isWinner = r.configuracion === mejor;
    const card = document.createElement('div');
    card.className = `metod-card${isWinner ? ' winner' : ''}`;
    card.style.animationDelay = `${i * 80}ms`;

    card.innerHTML = `
      <div class="metod-name">
        <span class="method-mark">${CONFIG_MARKS[r.configuracion] ?? 'HW'}</span>
        ${configLabel(r.configuracion)}
        ${isWinner ? '<span class="winner-chip">Mejor ajuste</span>' : ''}
      </div>
      <div class="component-mini">
        <span>${r.componentes?.procesador ?? ''}</span>
        <span>${r.componentes?.gpu ?? ''}</span>
      </div>
      <div class="progress-track">
        <div class="progress-fill" data-target="${r.porcentaje}"></div>
      </div>
      <div class="metod-pct">${r.porcentaje}%</div>
    `;
    grid.appendChild(card);
  });

  requestAnimationFrame(() => {
    document.querySelectorAll('.progress-fill').forEach(bar => {
      const target = bar.dataset.target;
      setTimeout(() => { bar.style.width = `${target}%`; }, 80);
    });
  });

  const lista = document.getElementById('razonesList');
  lista.innerHTML = '';
  const razones = mejorObj?.razones ?? [];

  if (razones.length === 0) {
    lista.innerHTML = '<li><span class="reason-dot"></span> Ningún criterio coincidió directamente, pero es la configuración con mayor compatibilidad relativa.</li>';
  } else {
    razones.forEach((r, i) => {
      const li = document.createElement('li');
      li.style.animationDelay = `${i * 60}ms`;
      li.innerHTML = `<span class="reason-dot"></span> ${CRITERIO_ES[r] ?? r}`;
      lista.appendChild(li);
    });
  }

  renderProcessPanel(data, mejor, mejorPct);

  document.getElementById('results').hidden = false;
  document.getElementById('results').scrollIntoView({ behavior: 'smooth', block: 'start' });
}

function renderComponentSummary(componentes) {
  const summary = document.getElementById('componentSummary');
  summary.innerHTML = '';

  [
    ['Procesador', componentes.procesador],
    ['RAM', componentes.ram],
    ['GPU', componentes.gpu],
    ['Placa base', componentes.placa_base],
  ].forEach(([label, value]) => {
    const item = document.createElement('div');
    item.className = 'component-item';
    item.innerHTML = `<span>${label}</span><strong>${value ?? 'No disponible'}</strong>`;
    summary.appendChild(item);
  });
}

function renderProcessPanel(data, mejor, mejorPct) {
  document.getElementById('processIcon').textContent = CONFIG_MARKS[mejor] ?? 'HW';
  document.getElementById('processWinnerName').textContent = configLabel(mejor);
  document.getElementById('processWinnerPct').textContent = `${mejorPct}% de compatibilidad`;

  const trace = document.getElementById('codeTrace');
  trace.innerHTML = '';

  const traceBlocks = Array.isArray(data.traza) && data.traza.length
    ? data.traza
    : buildFallbackTrace(data, mejor);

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

function buildFallbackTrace(data, mejor) {
  const result = data.resultados?.find(r => r.configuracion === mejor);
  const razones = result?.razones?.join(', ') ?? 'sin_match_directo';
  return [
    {
      titulo: '1. Hechos observados',
      codigo: Object.values(INPUT_TO_FACT).map(group => Object.values(group)).flat().slice(0, 0).join('\n'),
    },
    {
      titulo: '2. Explicación',
      codigo: `Mejor = ${mejor}.\nHechosMatch = [${razones}].`,
    },
  ];
}

function configLabel(str) {
  return CONFIG_LABELS[str] ?? str.replaceAll('_', ' ');
}
