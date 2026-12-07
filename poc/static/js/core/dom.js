/** Small DOM helpers; financial formatting lives in format.js. */
export const $ = id => document.getElementById(id);
export const text = (id, value) => {
  $(id).textContent = value ?? '—';
};
export function txNode(tag, cls, value) {
  const el = document.createElement(tag);
  if (cls) el.className = cls;
  if (value !== undefined) el.textContent = String(value ?? '—');
  return el;
}
