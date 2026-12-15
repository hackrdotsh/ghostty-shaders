import { thumbHashToDataURL } from "./thumbhash.js";
import hashes from "./hashes.js";

const gallery = document.querySelector("#gallery");
const search = document.querySelector("#search");
const emptyState = document.querySelector("#empty-state");
const resultsCount = document.querySelector("#results-count");
const detail = document.querySelector("#detail");
const range = document.querySelector("#comparison-range");
const playback = document.querySelector("#playback");
const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
let catalog;
let items = [];
let currentTheme = "dark";
let currentFilter = "all";
let selected = null;
let stopRecording = null;

const categoryNames = {
  backgrounds: "Background",
  cursors: "Cursor",
  displays: "Display",
  filters: "Filter",
  stacks: "Stack",
};

function titleFor(id) {
  return catalog.shaders[id]?.title ?? id;
}

function makeItems(data) {
  const singles = Object.entries(data.shaders).map(([id, metadata]) => ({
    id,
    ...metadata,
    shaders: [id],
  }));
  const stacks = data.stacks.map((stack) => {
    const id = stack.shaders.join("+");
    const title = stack.shaders.map(titleFor).join(" + ");
    const animated = stack.shaders.some(
      (shader) => data.shaders[shader].animated,
    );
    return {
      id,
      title,
      category: "stacks",
      description: stack.description,
      shaders: stack.shaders,
      animated,
    };
  });
  return [...singles, ...stacks];
}

function imagePath(id) {
  return `./gallery/${currentTheme}/${id}.png`;
}

function setCapture(container, id, alt = "") {
  const thumbnail = !container.classList.contains("comparison-image");
  const src = thumbnail
    ? `./thumbnails/${currentTheme}/${id}.webp`
    : imagePath(id);
  if (container.firstChild?.getAttribute("src") === src) return;

  const hash = Uint8Array.from(atob(hashes[currentTheme][id]), (c) =>
    c.charCodeAt(0),
  );
  container.style.backgroundImage = `url("${thumbHashToDataURL(hash)}")`;
  const image = new Image();
  image.alt = alt;
  image.decoding = "async";
  if (thumbnail) image.loading = "lazy";
  image.onload = () => image.classList.add("loaded");
  image.src = src;
  container.replaceChildren(image);
}

function cardFor(item) {
  const card = document.createElement("a");
  card.className = "card";
  card.href = `#${encodeURIComponent(item.id)}`;
  card.setAttribute("aria-labelledby", `title-${item.id}`);

  const image = document.createElement("div");
  image.className = "capture";
  setCapture(image, item.id);

  const copy = document.createElement("div");
  copy.className = "card-copy";
  const meta = document.createElement("div");
  meta.className = "card-meta";
  const category = document.createElement("span");
  category.className = "category-label";
  category.textContent = categoryNames[item.category];
  const animation = document.createElement("span");
  animation.className = "badge";
  animation.textContent = item.animated ? "Animated" : "Static";
  meta.append(category, animation);

  const heading = document.createElement("h3");
  heading.id = `title-${item.id}`;
  heading.textContent = item.title;
  const description = document.createElement("p");
  description.textContent = item.description;
  copy.append(meta, heading, description);
  card.append(image, copy);
  return card;
}

function matches(item, query) {
  const haystack = [
    item.id,
    item.title,
    item.description,
    item.category,
    ...item.shaders,
    ...item.shaders.map(titleFor),
  ]
    .join(" ")
    .toLocaleLowerCase();
  return (
    (currentFilter === "all" || item.category === currentFilter) &&
    haystack.includes(query)
  );
}

function renderGallery() {
  const query = search.value.trim().toLocaleLowerCase();
  let count = 0;
  for (const item of items) {
    item.card.hidden = !matches(item, query);
    if (!item.card.hidden) count++;
  }
  resultsCount.textContent =
    count === items.length
      ? `${count} entries`
      : `${count} of ${items.length} entries`;
  emptyState.hidden = count !== 0;
}

function appendComponent(item, shaderId) {
  const row = document.createElement("li");
  const title = document.createElement("span");
  title.textContent = titleFor(shaderId);
  const links = document.createElement("span");
  links.className = "component-links";
  for (const [label, attributes] of [
    ["View source", { target: "_blank", rel: "noopener" }],
    ["Download", { download: `${shaderId}.glsl` }],
  ]) {
    const link = document.createElement("a");
    link.href = `./shaders/${shaderId}.glsl`;
    link.textContent = label;
    for (const [name, value] of Object.entries(attributes)) {
      link.setAttribute(name, value);
    }
    links.append(link);
  }
  row.append(title, links);
  item.append(row);
}

function updateComparison() {
  const value = Number(range.value);
  document
    .querySelector("#comparison-stage")
    .style.setProperty("--split", `${value}%`);
  document.querySelector(".comparison-divider").hidden =
    value === 0 || value === 100;
  range.setAttribute(
    "aria-valuetext",
    `${value}% shader, ${100 - value}% original`,
  );
}

function updateCommands(item) {
  const command = `nix run github:axiom/ghostty-shaders -- ${item.shaders.join(" ")}`;
  document.querySelector("#preview-command").value = command;
  document.querySelector("#config-lines").value = item.shaders
    .map((shader) => `custom-shader = ~/.config/ghostty/shaders/${shader}.glsl`)
    .join("\n");
  document.querySelector(".copy-status").textContent = "";
}

function renderDetail() {
  if (!selected) {
    stopRecording?.();
    detail.hidden = true;
    return;
  }
  detail.hidden = false;
  document.querySelector("#detail-category").textContent =
    categoryNames[selected.category];
  document.querySelector("#detail-title").textContent = selected.title;
  document.querySelector("#detail-description").textContent =
    selected.description;
  const badge = document.querySelector("#detail-animation");
  badge.textContent = selected.animated ? "Animated" : "Static";

  const list = document.querySelector("#components-list");
  list.replaceChildren();
  for (const shader of selected.shaders) {
    appendComponent(list, shader);
  }

  range.value = "100";
  updateComparison();
  updateCommands(selected);
  updateCaptures();
}

function updateCaptures() {
  stopRecording?.();
  const before = document.querySelector("#comparison-original");
  const after = document.querySelector("#comparison-shader");
  setCapture(
    before,
    "original",
    `Unshaded terminal capture in the ${currentTheme} theme`,
  );
  setCapture(
    after,
    selected.id,
    `${selected.title} terminal capture in the ${currentTheme} theme`,
  );
  const stage = document.querySelector("#comparison-stage");
  function linkTo(src, kind) {
    stage.href = src;
    stage.setAttribute(
      "aria-label",
      `Open full-size ${selected.title} ${kind} in a new tab`,
    );
  }
  linkTo(imagePath(selected.id), "screenshot");
  if (!selected.animated) return;

  // The unshaded side only changes once, so two stills can follow the video clock.
  const start = new Image();
  start.src = imagePath("original-start");
  start.alt = "";
  start.hidden = true;
  before.append(start);

  const video = document.createElement("video");
  video.muted = true;
  video.loop = true;
  video.playsInline = true;
  video.preload = "none";
  video.hidden = true;
  video.src = `./gallery/${currentTheme}/${selected.id}.mp4`;
  after.append(video);
  playback.hidden = false;
  playback.textContent = "Play";
  function syncCursor() {
    if (!video.isConnected) return;
    start.hidden = video.hidden || video.currentTime >= video.duration / 2;
  }
  function onFrame() {
    if (!video.isConnected) return;
    syncCursor();
    video.requestVideoFrameCallback(onFrame);
  }
  if (video.requestVideoFrameCallback) video.requestVideoFrameCallback(onFrame);
  else video.ontimeupdate = syncCursor;
  video.onplaying = () => {
    if (!video.isConnected) return;
    video.hidden = false;
    playback.textContent = "Pause";
    syncCursor();
    linkTo(video.src, "recording");
  };
  video.onpause = () => {
    if (video.isConnected) playback.textContent = "Play";
  };
  stopRecording = () => {
    video.pause();
    video.remove();
    video.removeAttribute("src");
    video.load();
    start.remove();
    playback.hidden = true;
    playback.onclick = null;
    stopRecording = null;
  };
  video.onerror = () => {
    if (!video.isConnected) return;
    stopRecording();
    linkTo(imagePath(selected.id), "screenshot");
  };
  function play() {
    // Autoplay may be blocked; leave the screenshot and manual play button available.
    video.play().catch(() => {});
  }
  playback.onclick = () => (video.paused ? play() : video.pause());
  if (!reducedMotion.matches) play();
}

function selectFromHash() {
  let id = "";
  try {
    id = decodeURIComponent(location.hash.slice(1));
  } catch {
    id = "";
  }
  const previous = selected;
  selected = items.find((item) => item.id === id) ?? null;
  renderDetail();
  if (selected) {
    detail.focus({ preventScroll: true });
    detail.scrollIntoView();
  } else if (previous) {
    const target = previous.card.hidden ? search : previous.card;
    target.focus({ preventScroll: true });
    target.scrollIntoView({ block: "center" });
  }
}

function setTheme(theme) {
  currentTheme = theme;
  document.documentElement.dataset.theme = theme;
  for (const button of document.querySelectorAll("[data-theme-choice]")) {
    button.setAttribute(
      "aria-pressed",
      String(button.dataset.themeChoice === theme),
    );
  }
  for (const item of items) {
    setCapture(item.card.querySelector(".capture"), item.id);
  }
  if (selected) updateCaptures();
}

function navigate(event) {
  if (
    event.defaultPrevented ||
    event.isComposing ||
    event.altKey ||
    event.ctrlKey ||
    event.metaKey ||
    event.shiftKey ||
    event.target.isContentEditable ||
    event.target.closest("dialog, input, textarea, select")
  )
    return;

  const next = ["j", "ArrowDown", "ArrowRight"].includes(event.key);
  if (!next && !["k", "ArrowUp", "ArrowLeft"].includes(event.key)) return;

  const visible = items.filter((item) => !item.card.hidden);
  if (!visible.length) return;
  event.preventDefault();
  const current =
    visible.find((item) => item.card === event.target) ?? selected;
  const index = visible.indexOf(current);
  const target = next
    ? (visible[index + 1] ?? visible[0])
    : visible.at(index <= 0 ? -1 : index - 1);
  location.hash = encodeURIComponent(target.id);
}

function setupDocuments() {
  const dialog = document.querySelector("#document-dialog");
  const title = dialog.querySelector("h2");
  const body = dialog.querySelector(".document-body");

  if (!("closedBy" in dialog)) {
    dialog.addEventListener("click", (event) => {
      if (event.target === dialog) dialog.close();
    });
  }

  for (const link of document.querySelectorAll(
    'footer a[aria-haspopup="dialog"]',
  )) {
    link.addEventListener("click", async (event) => {
      if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey)
        return;
      event.preventDefault();
      title.textContent = link.textContent;
      const html = link.dataset.html;
      const text = document.createElement(html ? "article" : "pre");
      text.textContent = "Loading…";
      body.replaceChildren(text);
      body.scrollTop = 0;
      dialog.showModal();

      try {
        const response = await fetch(html || link.href);
        if (!response.ok)
          throw new Error(`Document request failed: ${response.status}`);
        const content = await response.text();
        if (html) {
          text.innerHTML = content;
          const heading = text.querySelector("h1");
          if (heading && text.isConnected) {
            title.textContent = heading.textContent;
            heading.remove();
          }
        } else {
          text.textContent = content;
        }
      } catch {
        const source = document.createElement("a");
        source.href = link.href;
        source.textContent = "Open the original file";
        text.replaceChildren("Could not load this document. ", source);
      }
    });
  }
}

function setupControls() {
  document.addEventListener("keydown", navigate);
  search.addEventListener("input", renderGallery);
  for (const button of document.querySelectorAll("[data-filter]")) {
    button.addEventListener("click", () => {
      currentFilter = button.dataset.filter;
      for (const filter of document.querySelectorAll("[data-filter]")) {
        filter.setAttribute("aria-pressed", String(filter === button));
      }
      renderGallery();
    });
  }
  for (const button of document.querySelectorAll("[data-theme-choice]")) {
    button.addEventListener("click", () => {
      const theme = button.dataset.themeChoice;
      if (theme === currentTheme) return;
      if (
        document.startViewTransition &&
        matchMedia("(prefers-reduced-motion: no-preference)").matches
      ) {
        document.startViewTransition(() => setTheme(theme));
      } else {
        setTheme(theme);
      }
    });
  }
  range.addEventListener("input", updateComparison);
  document.querySelector("#back-to-gallery").addEventListener("click", () => {
    history.pushState(null, "", `${location.pathname}${location.search}`);
    selectFromHash();
  });
  window.addEventListener("hashchange", () => selectFromHash());

  for (const button of document.querySelectorAll(".copy-button")) {
    button.addEventListener("click", async () => {
      const field = document.getElementById(button.dataset.copy);
      const status = document.querySelector(".copy-status");
      try {
        await navigator.clipboard.writeText(field.value);
        status.textContent = "Copied.";
      } catch {
        field.focus();
        field.select();
        status.textContent =
          "Clipboard unavailable. The text is selected so you can copy it.";
      }
    });
  }
}

async function start() {
  try {
    const response = await fetch("./catalog.json");
    if (!response.ok) {
      throw new Error(`Catalog request failed: ${response.status}`);
    }
    catalog = await response.json();
    items = makeItems(catalog);
    for (const item of items) {
      item.card = cardFor(item);
      gallery.append(item.card);
    }
    setupControls();
    renderGallery();
    selectFromHash();
  } catch (error) {
    document.querySelector("#results-heading").textContent =
      "Gallery unavailable";
    emptyState.hidden = false;
    emptyState.textContent = `Could not load the gallery catalog. ${error.message}`;
  }
}

setupDocuments();
start();
