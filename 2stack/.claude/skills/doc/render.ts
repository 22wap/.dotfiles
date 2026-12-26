#!/usr/bin/env bun
// Markdown → PDF, dans le style d'un thème. Usage : render.ts <doc.md> [sortie.pdf]
// Avec `format: slides`, donne aussi une présentation HTML autonome à côté du PDF.
// Au premier lancement : playwright-core et ECharts dans ~/.cache/2stack-doc, D2 par mise. Versions fixes.
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { basename, dirname, join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { tmpdir } from "node:os";

const DEPS = { "playwright-core": "1.56.1", echarts: "6.0.0" };
const depsDir = join(process.env.HOME!, ".cache/2stack-doc", Bun.hash(JSON.stringify(DEPS)).toString(36));
if (!existsSync(join(depsDir, "node_modules/echarts"))) {
  mkdirSync(depsDir, { recursive: true });
  writeFileSync(join(depsDir, "package.json"), JSON.stringify({ private: true, dependencies: DEPS }));
  const run = Bun.spawnSync([process.execPath, "install", "--silent"], { cwd: depsDir, env: { ...process.env, PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD: "1" } });
  if (run.exitCode !== 0) throw new Error(`Installation des dépendances : ${run.stderr.toString()}`);
}
const { chromium } = await import(join(depsDir, "node_modules/playwright-core/index.mjs"));
const echartsJs = join(depsDir, "node_modules/echarts/dist/echarts.min.js");

const [input, outArg] = process.argv.slice(2);
if (!input) {
  console.error("usage: render.ts <doc.md> [sortie.pdf]");
  process.exit(2);
}
const src = resolve(input);
const out = resolve(outArg ?? src.replace(/\.md$/, "") + ".pdf");
const text = readFileSync(src, "utf8");
const front = text.match(/^---\n([\s\S]*?)\n---\n/);
if (!front) throw new Error("En-tête YAML manquant (title, theme…)");
const meta = Bun.YAML.parse(front[1]) as Record<string, any>;
if (!meta.title) throw new Error("`title` manquant dans l'en-tête");
const deck = meta.format === "slides";

const fontsDir = join(import.meta.dir, "fonts");
const themeDir = join(import.meta.dir, "themes", meta.theme ?? "eduvia");
if (!existsSync(themeDir)) throw new Error(`Thème inconnu : ${meta.theme}`);
const theme = Bun.YAML.parse(readFileSync(join(themeDir, "theme.yml"), "utf8")) as Record<string, any>;
const work = join(tmpdir(), `doc-${process.pid}`);
mkdirSync(work, { recursive: true });

const esc = (s: unknown) => String(s).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
const inline = (s: unknown) => badges(Bun.markdown.html(String(s)).replace(/^\s*<p>|<\/p>\s*$/g, ""));
// :tone[Texte] → étiquette de statut
const badges = (s: string) =>
  s.replace(/:(neutral|info|success|warning|danger|primary)\[([^\]]+)\]/g, '<span class="badge badge--$1">$2</span>');

const ICONS: Record<string, string> = {
  note: '<circle cx="12" cy="12" r="10"/><path d="M12 16v-4"/><path d="M12 8h.01"/>',
  attention: '<path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3"/><path d="M12 9v4"/><path d="M12 17h.01"/>',
  decision: '<circle cx="12" cy="12" r="10"/><path d="m9 12 2 2 4-4"/>',
};
const icon = (name: string) =>
  `<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${ICONS[name]}</svg>`;

function diagram(code: string): string {
  const file = join(work, `${Bun.hash(code)}`);
  writeFileSync(`${file}.d2`, `${readFileSync(join(themeDir, "diagram.d2"), "utf8")}\n${code}`);
  const run = Bun.spawnSync(["mise", "x", "d2@0.12.0", "--", "d2", "--pad", "4", "--no-xml-tag",
    "--font-regular", join(fontsDir, theme.diagram.regular), "--font-bold", join(fontsDir, theme.diagram.bold), `${file}.d2`, `${file}.svg`]);
  if (run.exitCode !== 0) throw new Error(`D2 : ${run.stderr.toString()}`);
  // La police du thème remplace celle que D2 embarque.
  // Largeur fixée pour que le texte ne dépasse jamais celui du document ; au-delà de la page, il rétrécit.
  return readFileSync(`${file}.svg`, "utf8").replace(/@font-face\s*\{[^}]*\}/g, "")
    .replace(/<svg ([^>]*viewBox="0 0 (\d+) )/, (_, start, w) => `<svg width="${Math.round(Number(w) * (deck ? 1.75 : 0.82))}" ${start}`);
}

// Dessiné dans Chrome : lui seul mesure les textes avec les polices du thème.
function chart(code: string): string {
  const { height = deck ? 400 : 220, ...option } = Bun.YAML.parse(code) as Record<string, any>;
  return `<div class="plot" style="height:${Number(height)}px" data-option="${esc(JSON.stringify({ animation: false, ...option }))}"></div>`;
}

// ── Markdown étendu ──────────────────────────────────────────────────────
const slots: string[] = [];
const slot = (html: string) => `\n\n<div data-slot="${slots.push(html) - 1}"></div>\n\n`;
const figure = (body: string, caption: string, kind: string) =>
  `<figure class="${kind}">${body}${caption ? `<figcaption>${inline(caption)}</figcaption>` : ""}</figure>`;

let md = text
  .slice(front[0].length)
  .replace(/^```(d2|chart)[ \t]*(.*)\n([\s\S]*?)^```$/gm, (_, kind, caption, code) =>
    slot(figure(kind === "d2" ? diagram(code) : chart(code), caption, kind)))
  .replace(/^```(\w*)[ \t]*(.*)\n([\s\S]*?)^```$/gm, (_, lang, caption, code) =>
    slot(figure(`<pre><code>${esc(code.trimEnd())}</code></pre>`, caption, "code")))
  .replace(/^:::stats\n([\s\S]*?)^:::$/gm, (_, body) =>
    slot(`<dl class="stats">${[...body.matchAll(/^- (.+?) · (.+)$/gm)]
      .map(([, value, label]) => `<div><dd>${inline(value)}</dd><dt>${inline(label)}</dt></div>`).join("")}</dl>`))
  .replace(/^:::columns$/gm, '\n<div class="columns">\n')
  .replace(/^:::column$/gm, '\n<div class="column">\n')
  .replace(/^:::keep$/gm, '\n<div class="keep">\n')
  .replace(/^:::(note|attention|decision)[ \t]*(.*)$/gm, (_, kind, title) =>
    `\n<aside class="callout callout--${kind}">${icon(kind)}<div>${title ? `<p class="callout__title">${inline(title)}</p>` : ""}\n\n`)
  .replace(/^:::end$/gm, "\n</div></aside>\n")
  .replace(/^:::$/gm, "\n</div>\n")
  .replace(/^\\page$/gm, '\n<div class="page-break"></div>\n');

let html = badges(Bun.markdown.html(md))
  .replace(/<p><img src="([^"]+)" alt="([^"]*)"[^>]*\/?><\/p>/g, (_, file, alt) => {
    const path = resolve(dirname(src), decodeURI(file));
    if (!existsSync(path)) throw new Error(`Image introuvable : ${file}`);
    return figure(`<img src="${pathToFileURL(path)}">`, alt, "image");
  })
  .replace(/<div data-slot="(\d+)"><\/div>/g, (_, i) => slots[Number(i)]);

// Titres : ancres, numéros, sommaire
const toc: { id: string; n: string; title: string }[] = [];
let n = 0;
html = html.replace(/<h2>([\s\S]*?)<\/h2>/g, (_, title) => {
  const id = `s${++n}`;
  const num = deck || meta.numbered === false ? "" : `<span class="num">${n}</span>`;
  toc.push({ id, n: num, title });
  return `<h2>${num}<span id="${id}">${title}</span></h2>`; // ancre sur le texte : elle reste sur sa vraie page
});

// Typographie française, hors balises et code : espaces insécables, apostrophes courbes
const french = (s: string) =>
  s.replace(/(<(?:pre|code|svg|style)[\s\S]*?<\/(?:pre|code|svg|style)>|<[^>]+>)|([^<]+)/g, (_, tag, txt) =>
    tag ?? txt.replace(/(?<=\p{L})(?:'|&#39;|&#x27;)(?=[\p{L}\d«])/gu, "’").replace(/ ([:;?!»%€])/g, "\u00a0$1").replace(/« /g, "«\u00a0").replace(/(\d) (?=\d{3}\b)/g, "$1\u202f"));

const svg = (file: string) => readFileSync(join(themeDir, file), "utf8").replace(/<\?xml[^>]*>/, "");
const logo = svg("logo.svg");
const mark = svg("mark.svg"); // grand motif en fond de couverture
const facts = Object.entries(meta.facts ?? {}).map(([k, v]) => `<div><dt>${esc(k)}</dt><dd>${inline(v)}</dd></div>`).join("");
const head = `<div class="cover__mark" aria-hidden="true">${mark}</div><div class="logo">${logo}</div>
  <div class="cover__main">${meta.type ? `<p class="cover__type">${esc(meta.type)}</p>` : ""}<h1>${inline(meta.title)}</h1>
  ${meta.lead ? `<p class="lead">${inline(meta.lead)}</p>` : ""}</div>${facts ? `<dl class="facts">${facts}</dl>` : ""}`;
// Une diapo par ##, une diapo de partie par #.
const slides = () => {
  const foot = (i: number) => `<div class="slide__foot"><span>${esc(theme.name)} · ${esc(meta.short ?? meta.title)}</span><span>${i + 1}</span></div>`;
  const parts = html.split(/(?=<h[12]>)/).filter((p) => p.trim());
  if (!/^<h[12]>/.test(parts[0]?.trim() ?? "")) throw new Error("Présentation : le contenu doit commencer par un titre ## ou #");
  return `<div class="stage"><section class="slide slide--titre on">${head}</section>${parts.map((part, i) => {
    const [, level, title, body] = part.match(/^<h([12])>([\s\S]*?)<\/h\1>([\s\S]*)$/)!;
    // Identifiants propres à chaque diapo : un dégradé défini dans une diapo cachée ne s'affiche pas.
    if (level === "1") return `<section class="slide slide--partie"><div class="cover__mark" aria-hidden="true">${mark.replace(/(\bid="|url\(#)/g, `$1d${i}-`)}</div><div class="cover__main"><h1>${title}</h1></div>${foot(i + 1)}</section>`;
    const phrase = !/<(?!\/?(p|strong|em|a|br)\b)/.test(body);
    return `<section class="slide${phrase ? " slide--phrase" : ""}"><h2>${title}</h2>${body.trim() ? `<div class="slide__body">${body}</div>` : ""}${foot(i + 1)}</section>`;
  }).join("")}</div>`;
};
const page = (pages: Record<string, number>) => {
  const contents = meta.toc === false || meta.cover === false ? "" : `<nav class="toc"><h2>Sommaire</h2><ol>${toc
    .map((t) => `<li><a href="#${t.id}">${t.n}<span class="toc__title">${t.title}</span><span class="toc__page">${pages[t.id] ?? "0"}</span></a></li>`).join("")}</ol></nav>`;
  const summary = meta.summary ? `<section class="summary">${badges(Bun.markdown.html(meta.summary))}</section>` : "";
  const font = (f: any) => `@font-face{font-family:"${f.family}";font-weight:${f.weight};src:url(${pathToFileURL(join(fontsDir, f.file))}) format("woff2")}`;
  const footer = `${theme.name} · ${meta.short ?? meta.title}`.replace(/["\\]/g, "");
  return `<!doctype html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>${esc(meta.title)}</title><style>
${theme.fonts.map(font).join("\n")}
${readFileSync(join(import.meta.dir, "base.css"), "utf8")}
${deck ? readFileSync(join(import.meta.dir, "slides.css"), "utf8") : `@page{@bottom-left{content:"${footer}"}}`}
${readFileSync(join(themeDir, "theme.css"), "utf8")}
</style></head><body class="${deck ? "is-deck" : meta.cover === false ? "is-note" : "has-cover"}">${french(deck ? slides() :
    `<header class="cover">${head}</header>${contents || summary ? `<div class="opening">${summary}${contents}</div>` : ""}<main>${html}</main>`)}</body></html>`;
};

// ── Rendu ────────────────────────────────────────────────────────────────
const chrome = [process.env.CHROME, Bun.which("google-chrome-stable"), Bun.which("google-chrome"), Bun.which("chromium"),
  ...new Bun.Glob(".cache/ms-playwright/chromium-*/chrome-linux*/chrome").scanSync({ cwd: process.env.HOME!, absolute: true, dot: true })]
  .find((p) => p && existsSync(p));
if (!Bun.which("pdfinfo")) throw new Error("Poppler manquant : paquet poppler (Arch) ou poppler-utils (Debian)");
if (!chrome) throw new Error("Chrome introuvable : définis CHROME");
const browser = await chromium.launch({ executablePath: chrome, args: ["--allow-file-access-from-files"] });
const sh = (...cmd: string[]) => Bun.spawnSync(cmd).stdout.toString();
try {
  const tab = await browser.newPage();
  await tab.setViewportSize(deck ? { width: 1280, height: 720 } : { width: 794, height: 1123 });
  const file = join(work, "doc.html");
  const print = async (pages: Record<string, number>) => {
    writeFileSync(file, page(pages));
    await tab.goto(pathToFileURL(file).href, { waitUntil: "load" });
    if (html.includes('class="plot"')) await tab.addScriptTag({ path: echartsJs });
    await tab.evaluate(async ({ color, zoom }) => {
      await Promise.all([...document.fonts].map((f) => f.load()));
      const css = getComputedStyle(document.documentElement);
      const v = (name: string) => css.getPropertyValue(`--${name}`).trim();
      const label = { color: v("ink-2"), fontSize: 12 * zoom };
      const chartTheme = {
        color,
        textStyle: { fontFamily: v("sans").split(",")[0].replace(/"/g, ""), ...label },
        grid: { left: 0, right: 4, top: 34 * zoom, bottom: 0, outerBoundsMode: "same", outerBoundsContain: "axisLabel" },
        legend: { left: 0, top: 0, itemWidth: 10 * zoom, itemHeight: 10 * zoom, itemGap: 18 * zoom, icon: "roundRect", textStyle: label },
        categoryAxis: { axisLine: { lineStyle: { color: v("line-strong") } }, axisTick: { show: false }, axisLabel: label, splitLine: { show: false } },
        valueAxis: { axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: v("ink-3"), fontSize: 11 * zoom }, splitLine: { lineStyle: { color: v("line") } } },
        bar: { barMaxWidth: 26 * zoom, itemStyle: { borderRadius: 3 * zoom }, label: { fontSize: 12 * zoom } },
        line: { showSymbol: false, lineStyle: { width: 2 * zoom }, smooth: false },
      };
      for (const el of document.querySelectorAll<HTMLElement>(".plot"))
        (window as any).echarts.init(el, chartTheme, { renderer: "svg" }).setOption(JSON.parse(el.dataset.option!));
      // Première colonne courte : jamais coupée sur deux lignes.
      for (const t of document.querySelectorAll("table")) {
        const first = [...t.querySelectorAll("tr > :first-child")].map((c) => c.textContent!.trim().length);
        const room = t.getBoundingClientRect().width > 400;
        if (room && Math.max(...first) <= 28) t.classList.add("fit-first");
      }
    }, { color: theme.chart, zoom: deck ? 1.6 : 1 });
    await tab.pdf({ path: out, preferCSSPageSize: true, printBackground: true, outline: true, tagged: true });
  };
  await print({});
  // Les ancres du sommaire donnent la page de chaque titre : second passage avec les vrais numéros.
  const pages = Object.fromEntries([...sh("pdfinfo", "-dests", out).matchAll(/^\s*(\d+) .*"(s\d+)"/gm)].map(([, p, id]) => [id, Number(p)]));
  if (Object.keys(pages).length && !deck) await print(pages);
  let web: string | undefined;
  if (deck) {
    // Fichier unique : graphiques déjà dessinés, polices et images intégrées.
    web = out.replace(/\.pdf$/, "") + ".html";
    const inlined = (await tab.content())
      .replace(/<script[\s\S]*?<\/script>/g, "")
      .replace(/file:\/\/[^")\s]+/g, (url) => {
        const f = Bun.file(new URL(url));
        return `data:${f.type.split(";")[0]};base64,${readFileSync(new URL(url)).toString("base64")}`;
      });
    writeFileSync(web, inlined.replace("</body>", () => `<script>${readFileSync(join(import.meta.dir, "slides.js"), "utf8")}</script></body>`));
  }

  // ── Contrôles ──
  await tab.emulateMedia({ media: "print" });
  const wide = await tab.evaluate(() => {
    const over = [...document.querySelectorAll<HTMLElement>("main, .slide")].flatMap((box) => {
      const { right, bottom } = (box.querySelector(".slide__body") ?? box).getBoundingClientRect();
      return [...box.querySelectorAll("*:not(svg *, .cover__mark, .cover__mark *, .slide__foot, .slide__foot *)")].filter((e) => {
        const r = e.getBoundingClientRect();
        return r.right > right + 1 || (box.matches(".slide") && r.bottom > bottom + 1);
      });
    });
    return over.map((e) => `${e.tagName.toLowerCase()} « ${(e.textContent ?? "").trim().slice(0, 50)} »`).slice(0, 5);
  });
  const shots = join(tmpdir(), `doc-apercu-${basename(out, ".pdf")}`);
  rmSync(shots, { recursive: true, force: true });
  mkdirSync(shots);
  sh("pdftoppm", "-r", "80", "-png", out, join(shots, "p"));
  const bbox = sh("pdftotext", "-bbox", out, "-").split("<page ").slice(1);
  const empty = deck ? undefined : bbox.map((p, i) => {
    const ys = [...p.matchAll(/yMax="([\d.]+)"/g)].map((m) => Number(m[1])).filter((y) => y < 780);
    return { page: i + 1, filled: Math.round((Math.max(0, ...ys) / 780) * 100) };
  }).filter((p, i) => p.filled < 55 && i < bbox.length - 1 && !(i === 0 && meta.cover !== false));
  console.log(JSON.stringify({ pdf: out, html: web, pages: bbox.length, apercu: shots, deborde: wide, pagesPeuRemplies: empty }, null, 1));
} finally {
  await browser.close();
  rmSync(work, { recursive: true, force: true });
}
