import {
  valid,
  escapeHTML,
  aggregationLabel,
  date,
  metricValue
} from '../core/format.js';
const disposers = new WeakMap();
export function disposeChart(root) {
  disposers.get(root)?.();
  disposers.delete(root);
}
/** Source points only: calendar gaps remain gaps, never interpolated values. */
export function drawAnalyticsChart(root, metric, data) {
  disposeChart(root);
  const loading = false;
  const points = ['live', 'historical'].includes(metric.status) && Array.isArray(metric.points) ?
    metric.points.filter(p => /^\d{4}-\d{2}-\d{2}$/.test(p.date) && Number.isFinite(Date.parse(p
      .date)) && valid(p.value)).slice().sort((a, b) => a.date.localeCompare(b.date)) : [];
  if (!points.length) {
    root.innerHTML = '<div class="chart-empty"><strong>' + escapeHTML(loading ?
      'Zeitreihe wird geladen' : metric.status === 'error' ? 'Zeitreihe nicht verfügbar' :
      'Keine Werte im Zeitraum') + '</strong><span>' + escapeHTML(loading ? 'RevenueCat · ' +
      aggregationLabel(data.aggregation) :
      'Fehlende Werte werden nicht geschätzt oder als Null ergänzt.') + '</span></div>';
    return
  }
  const W = 600,
    H = 250,
    L = 62,
    R = 22,
    T = 18,
    B = 38,
    width = W - L - R,
    height = H - T - B,
    min = Math.min(0, ...points.map(p => p.value)),
    max = Math.max(0, ...points.map(p => p.value)),
    span = max - min || 1;
  const first = Date.parse(data.period?.start || points[0].date),
    last = Date.parse(data.period?.end || points[points.length - 1].date),
    x = p => L + (last === first ? width / 2 : (Date.parse(p.date) - first) / (last - first) *
      width),
    y = v => T + (max - v) / span * height;
  let svg = '<svg viewBox="0 0 ' + W + ' ' + H + '" role="group" tabindex="0" aria-label="' +
    escapeHTML(metric.label + ' · ' + aggregationLabel(data.aggregation) +
      '. Zum Ablesen lange drücken und ziehen, oder Pfeiltasten verwenden.') + '">';
  for (let i = 0; i < 4; i++) {
    const rawValue = max - span * i / 3,
      value = Math.abs(rawValue) < 1e-10 ? 0 : rawValue,
      yy = T + height * i / 3;
    svg += '<line x1="' + L + '" x2="' + (W - R) + '" y1="' + yy + '" y2="' + yy +
      '" stroke="var(--line)" stroke-dasharray="3 5"/><text x="' + (L - 10) + '" y="' + (yy + 4) +
      '" text-anchor="end" fill="var(--muted)" font-size="12">' + escapeHTML(new Intl.NumberFormat(
        'de-DE', {
          notation: 'compact',
          maximumFractionDigits: 1
        }).format(value) + (metric.unit === 'percent' ? ' %' : '')) + '</text>'
  }
  // Calendar gaps break the line. Never sum, interpolate or average source points.
  const dayMs = 86400000,
    segments = [];
  let current = [];
  points.forEach((p, i) => {
    if (i) {
      const prev = points[i - 1],
        gap = (Date.parse(p.date) - Date.parse(prev.date)) / dayMs,
        a = new Date(prev.date + 'T12:00:00Z'),
        b = new Date(p.date + 'T12:00:00Z'),
        monthDiff = (b.getUTCFullYear() - a.getUTCFullYear()) * 12 + b.getUTCMonth() - a
        .getUTCMonth();
      if ((data.aggregation === 'd' && gap > 1) || (data.aggregation === 'w' && gap > 7) || (
          data.aggregation === 'm' && monthDiff > 1)) {
        segments.push(current);
        current = []
      }
    }
    current.push(p)
  });
  if (current.length) segments.push(current);
  segments.forEach(s => {
    if (s.length > 1) svg += '<path d="' + s.map((p, i) => (i ? 'L' : 'M') + x(p) + ',' + y(p
        .value)).join(' ') +
      '" fill="none" stroke="var(--chart-color)" stroke-width="2.5" stroke-linejoin="round"/>'
  });
  [...new Set([0, Math.floor((points.length - 1) / 2), points.length - 1])].forEach(i => {
    svg += '<text x="' + x(points[i]) + '" y="' + (H - 9) +
      '" text-anchor="middle" fill="var(--muted)" font-size="12">' + escapeHTML(date(points[i]
        .date, true)) + '</text>'
  });
  points.forEach((p, i) => {
    svg += '<circle class="chart-point" data-index="' + i + '" cx="' + x(p) + '" cy="' + y(p
        .value) + '" r="' + (points.length > 100 ? 2.5 : 4) +
      '" fill="var(--chart-color)" stroke="var(--bg)" stroke-width="1.5"/>'
  });
  root.innerHTML =
    '<div class="chart-readout" aria-live="polite" hidden><span></span><strong></strong></div>' +
    svg + '<g class="chart-crosshair" aria-hidden="true" style="display:none"><line y1="' + T +
    '" y2="' + (H - B) + '"/><circle r="6"/></g></svg>';
  const surface = root.querySelector('svg'),
    crosshair = root.querySelector('.chart-crosshair'),
    line = crosshair.querySelector('line'),
    dot = crosshair.querySelector('circle'),
    readout = root.querySelector('.chart-readout');
  let timer = null,
    active = false,
    pointer = null,
    origin = null,
    lastX = null,
    index = -1;

  function clear() {
    clearTimeout(timer);
    timer = null;
    active = false;
    index = -1;
    readout.hidden = true;
    crosshair.style.display = 'none';
    if (pointer !== null) {
      try {
        if (surface.hasPointerCapture(pointer)) surface.releasePointerCapture(pointer)
      } catch (e) {}
    }
    pointer = null;
    origin = null
  }

  function showIndex(next) {
    if (!surface.isConnected) return;
    index = Math.max(0, Math.min(points.length - 1, next));
    const p = points[index],
      xx = x(p);
    active = true;
    line.setAttribute('x1', xx);
    line.setAttribute('x2', xx);
    dot.setAttribute('cx', xx);
    dot.setAttribute('cy', y(p.value));
    crosshair.style.display = '';
    readout.querySelector('span').textContent = date(p.date, true);
    readout.querySelector('strong').textContent = metricValue(p.value, metric.unit);
    readout.hidden = false
  }

  function nearest(clientX) {
    const rect = surface.getBoundingClientRect(),
      xx = (clientX - rect.left) / rect.width * W;
    let best = 0;
    for (let i = 1; i < points.length; i++)
      if (Math.abs(x(points[i]) - xx) < Math.abs(x(points[best]) - xx)) best = i;
    showIndex(best)
  }
  surface.addEventListener('pointerdown', e => {
    if (!e.isPrimary || (e.pointerType === 'mouse' && e.button !== 0)) return;
    clear();
    pointer = e.pointerId;
    origin = {
      x: e.clientX,
      y: e.clientY
    };
    lastX = e.clientX;
    try {
      surface.setPointerCapture(pointer)
    } catch (err) {}
    timer = setTimeout(() => {
      timer = null;
      if (pointer !== null && surface.isConnected) nearest(lastX)
    }, 450)
  });
  surface.addEventListener('pointermove', e => {
    if (e.pointerId !== pointer) return;
    lastX = e.clientX;
    if (!active) {
      if (origin && Math.hypot(e.clientX - origin.x, e.clientY - origin.y) > 10) clear();
      return
    }
    if (e.cancelable) e.preventDefault();
    nearest(e.clientX)
  }, {
    passive: false
  });
  ['pointerup', 'pointercancel', 'lostpointercapture'].forEach(name => surface.addEventListener(
    name, clear));
  surface.addEventListener('contextmenu', e => e.preventDefault());
  surface.addEventListener('keydown', e => {
    if (e.key === 'Escape') {
      clear();
      return
    }
    if (['ArrowLeft', 'ArrowRight', 'Home', 'End', ' ', 'Enter'].includes(e.key)) {
      e.preventDefault();
      if (e.key === 'Home') showIndex(0);
      else if (e.key === 'End') showIndex(points.length - 1);
      else if (e.key === 'ArrowLeft') showIndex(index < 0 ? points.length - 1 : index - 1);
      else if (e.key === 'ArrowRight') showIndex(index < 0 ? 0 : index + 1);
      else showIndex(index < 0 ? Math.floor(points.length / 2) : index)
    }
  });
  surface.addEventListener('blur', () => {
    if (pointer === null) clear()
  });
  const onScroll = () => clear();
  window.addEventListener('scroll', onScroll, {
    capture: true,
    passive: true
  });
  disposers.set(root, () => {
    clear();
    window.removeEventListener('scroll', onScroll, true);
  });

}
