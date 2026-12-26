// Flèches, espace, clic ou glissement pour avancer ; F plein écran ; l'adresse garde la diapo (#3).
const slides = [...document.querySelectorAll(".slide")];
const show = (n) => {
  const i = Math.max(0, Math.min(slides.length - 1, n));
  slides.forEach((s, k) => s.classList.toggle("on", k === i));
  history.replaceState(null, "", `#${i + 1}`);
};
const at = () => slides.findIndex((s) => s.classList.contains("on"));
const fit = () => document.documentElement.style.setProperty("--fit", Math.min(innerWidth / 1280, innerHeight / 720));
addEventListener("resize", fit);
addEventListener("hashchange", () => show(Number(location.hash.slice(1)) - 1));
addEventListener("keydown", (e) => {
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  if (["ArrowRight", "ArrowDown", "PageDown", " ", "Enter"].includes(e.key)) show(at() + 1);
  else if (["ArrowLeft", "ArrowUp", "PageUp", "Backspace"].includes(e.key)) show(at() - 1);
  else if (e.key === "Home") show(0);
  else if (e.key === "End") show(slides.length - 1);
  else if (e.key === "f") document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen();
  else return;
  e.preventDefault();
});
let x0 = 0;
addEventListener("pointerdown", (e) => (x0 = e.clientX));
addEventListener("pointerup", (e) => {
  if (e.button || e.target.closest("a") || getSelection().toString()) return;
  const dx = e.clientX - x0;
  if (Math.abs(dx) > 40) show(at() + (dx < 0 ? 1 : -1));
  else show(at() + (e.clientX < innerWidth / 4 ? -1 : 1));
});
fit();
show((Number(location.hash.slice(1)) || 1) - 1);
