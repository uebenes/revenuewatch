/** Shared five-minute JSON cache and replaceable, abort-safe request slots.
 * Cache JSON only; never retain chart DOM. Inject transport/clock for tests.
 */
export function createAPI({
  fetcher = (...args) => fetch(...args),
  now = () => Date.now(),
  ttl = 300000
} = {}) {
  const cache = new Map();
  const jobs = new Map();
  let generation = 0;

  function cancel(slot) {
    jobs.get(slot)?.abort();
    jobs.delete(slot);
  }

  function cancelAll() {
    for (const slot of jobs.keys()) cancel(slot);
  }

  function invalidate(prefix = '') {
    generation++;
    for (const url of cache.keys())
      if (url.startsWith(prefix)) cache.delete(url);
  }
  async function read(url, signal, force = false) {
    if (signal?.aborted) throw new DOMException('Aborted', 'AbortError');
    const cached = cache.get(url);
    if (!force && cached && now() - cached.at < ttl) return cached.data;
    const version = generation;
    const response = await fetcher(url, {
      headers: {
        Accept: 'application/json'
      },
      cache: 'no-store',
      credentials: 'same-origin',
      signal
    });
    if (!response.ok) throw new Error('HTTP ' + response.status);
    const data = await response.json();
    if (signal?.aborted) throw new DOMException('Aborted', 'AbortError');
    // A save/refresh must not be undone by an older in-flight response.
    if (version === generation) cache.set(url, {
      at: now(),
      data
    });
    return data;
  }
  async function request(slot, url, consume, fail, force = false) {
    cancel(slot);
    const controller = new AbortController();
    jobs.set(slot, controller);
    try {
      const data = await read(url, controller.signal, force);
      if (jobs.get(slot) === controller) consume(data);
    } catch (error) {
      if (jobs.get(slot) === controller && error.name !== 'AbortError') fail(error);
    } finally {
      if (jobs.get(slot) === controller) jobs.delete(slot);
    }
  }
  async function saveNetModel(model) {
    const response = await fetcher('/api/settings/net-model', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json'
      },
      credentials: 'same-origin',
      body: JSON.stringify(model)
    });
    const data = await response.json();
    if (!response.ok) throw new Error(data.error || 'HTTP ' + response.status);
    return data;
  }
  return {
    read,
    request,
    cancel,
    cancelAll,
    invalidate,
    saveNetModel
  };
}
