const gallery = document.querySelector("#gallery");
const search = document.querySelector("#search");
const emptyState = document.querySelector("#empty-state");
const resultsCount = document.querySelector("#results-count");
const detail = document.querySelector("#detail");
const range = document.querySelector("#comparison-range");
let catalog;
let items = [];
let currentTheme = "dark";
let currentFilter = "all";
let selected = null;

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
    const animated = stack.shaders.some((shader) => data.shaders[shader].animated);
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

function cardFor(item) {
  const card = document.createElement("article");
  card.className = "card";

  const art = document.createElement("a");
  art.className = "card-art";
  art.href = `#${encodeURIComponent(item.id)}`;
  art.setAttribute("aria-label", `Open ${item.title} details`);
  const image = document.createElement("img");
  image.src = imagePath(item.id);
  image.alt = `${item.title}: ${item.description}`;
  image.loading = "lazy";
  image.decoding = "async";
  art.append(image);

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
  const title = document.createElement("a");
  title.href = `#${encodeURIComponent(item.id)}`;
  title.textContent = item.title;
  heading.append(title);
  const description = document.createElement("p");
  description.textContent = item.description;
  copy.append(meta, heading, description);
  card.append(art, copy);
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
  ].join(" ").toLocaleLowerCase();
  return (currentFilter === "all" || item.category === currentFilter)
    && haystack.includes(query);
}

function renderGallery() {
  const query = search.value.trim().toLocaleLowerCase();
  const visible = items.filter((item) => matches(item, query));
  gallery.replaceChildren(...visible.map(cardFor));
  resultsCount.textContent = `${visible.length} of ${items.length} entries`;
  emptyState.hidden = visible.length !== 0;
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
  document.querySelector("#comparison-stage").style.setProperty("--split", `${value}%`);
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
    detail.hidden = true;
    return;
  }
  detail.hidden = false;
  document.querySelector("#detail-category").textContent = categoryNames[selected.category];
  document.querySelector("#detail-title").textContent = selected.title;
  document.querySelector("#detail-description").textContent = selected.description;
  const badge = document.querySelector("#detail-animation");
  badge.textContent = selected.animated ? "Animated" : "Static";

  const list = document.querySelector("#components-list");
  list.replaceChildren();
  for (const shader of selected.shaders) {
    appendComponent(list, shader);
  }

  const before = document.querySelector("#comparison-original");
  const after = document.querySelector("#comparison-shader");
  before.src = imagePath("original");
  before.alt = `Unshaded terminal capture in the ${currentTheme} theme`;
  after.src = imagePath(selected.id);
  after.alt = `${selected.title} terminal capture in the ${currentTheme} theme`;
  document.querySelector("#open-original").href = imagePath("original");
  document.querySelector("#open-full-size").href = imagePath(selected.id);
  range.value = "50";
  updateComparison();
  updateCommands(selected);
}

function selectFromHash(scroll = true) {
  let id = "";
  try {
    id = decodeURIComponent(location.hash.slice(1));
  } catch {
    id = "";
  }
  selected = items.find((item) => item.id === id) ?? null;
  renderDetail();
  if (selected && scroll) {
    requestAnimationFrame(() => detail.scrollIntoView({ block: "start", behavior: "smooth" }));
  }
}

function setTheme(theme) {
  currentTheme = theme;
  document.documentElement.dataset.theme = theme;
  for (const button of document.querySelectorAll("[data-theme-choice]")) {
    button.setAttribute("aria-pressed", String(button.dataset.themeChoice === theme));
  }
  renderGallery();
  renderDetail();
}

function setupControls() {
  search.addEventListener("input", renderGallery);
  document.querySelector("#clear-search").addEventListener("click", () => {
    search.value = "";
    renderGallery();
    search.focus();
  });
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
    button.addEventListener("click", () => setTheme(button.dataset.themeChoice));
  }
  range.addEventListener("input", updateComparison);
  document.querySelector("#back-to-gallery").addEventListener("click", () => {
    history.pushState(null, "", `${location.pathname}${location.search}`);
    selectFromHash(false);
    document.querySelector("#results-heading").scrollIntoView({ block: "start", behavior: "smooth" });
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
        status.textContent = "Clipboard unavailable. The text is selected so you can copy it.";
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
    document.querySelector("#collection-summary").textContent =
      `${Object.keys(catalog.shaders).length} shaders · ${catalog.stacks.length} tested stacks`;
    setupControls();
    renderGallery();
    selectFromHash();
  } catch (error) {
    document.querySelector("#results-heading").textContent = "Gallery unavailable";
    emptyState.hidden = false;
    emptyState.textContent = `Could not load the gallery catalog. ${error.message}`;
  }
}

start();
