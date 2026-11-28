const SHOWN = 8;
const CONTEXT = 60;

const prepare = (entries) =>
  entries.map((entry) => ({
    ...entry,
    label: [entry.title, entry.heading].join(" ").toLowerCase(),
    haystack: [entry.title, entry.heading, entry.text].join(" ").toLowerCase(),
  }));

const termsOf = (query) => query.toLowerCase().split(/\s+/).filter(Boolean);

const labelHits = (entry, terms) => terms.filter((term) => entry.label.includes(term)).length;

const find = (entries, terms) =>
  entries
    .filter((entry) => terms.every((term) => entry.haystack.includes(term)))
    .toSorted((a, b) => labelHits(b, terms) - labelHits(a, terms));

const snippet = (text, terms) => {
  const lower = text.toLowerCase();
  const at = terms.map((term) => lower.indexOf(term)).find((index) => index >= 0) ?? 0;
  const start = Math.max(0, at - CONTEXT);
  const end = Math.min(text.length, at + 2 * CONTEXT);
  return `${start > 0 ? "…" : ""}${text.slice(start, end).trim()}${end < text.length ? "…" : ""}`;
};

const plural = (count) => `${count} ${count === 1 ? "result" : "results"}`;

const element = (tag, props = {}, ...children) => {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...children);
  return node;
};

const resultItem = (entry, terms) =>
  element(
    "li",
    {},
    element(
      "a",
      { href: entry.url },
      ...(entry.heading
        ? [element("small", { textContent: entry.title }), element("b", { textContent: entry.heading })]
        : [element("b", { textContent: entry.title })]),
      element("span", { textContent: snippet(entry.text, terms) }),
    ),
  );

const notice = (text) => element("li", { className: "search-none", textContent: text });

const searchBox = ({ root, loadEntries }) => {
  const input = root.querySelector("input");
  const status = root.querySelector(".search-status");
  const results = root.querySelector(".search-results");

  let loaded;
  const loadIndex = () =>
    (loaded ??= loadEntries()
      .then((entries) => entries && prepare(entries))
      .catch(() => null));

  const close = () => {
    results.hidden = true;
    results.replaceChildren();
    status.textContent = "";
  };

  const show = async () => {
    const entries = await loadIndex();
    const terms = termsOf(input.value);
    if (terms.length === 0 || !root.contains(document.activeElement)) return close();

    const found = entries ? find(entries, terms) : [];
    const message = entries ? (found.length ? plural(found.length) : "No results") : "Search is unavailable";
    const items = found.length ? found.slice(0, SHOWN).map((entry) => resultItem(entry, terms)) : [notice(message)];
    results.replaceChildren(...items);
    status.textContent = message;
    results.hidden = false;
  };

  const links = () => [...results.querySelectorAll("a")];

  const move = (step) => {
    const all = links();
    const next = all.indexOf(document.activeElement) + step;
    (next < 0 ? input : all[Math.min(next, all.length - 1)])?.focus();
  };

  root.addEventListener("keydown", (event) => {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step) {
      event.preventDefault();
      move(step);
    } else if (event.key === "Escape") {
      close();
      input.focus();
    } else if (event.key === "Enter" && event.target === input) {
      links()[0]?.click();
    }
  });

  // Keeps focus in the box on a click, so focusout doesn't close the results before the click lands.
  results.addEventListener("mousedown", (event) => event.preventDefault());
  results.addEventListener("click", (event) => {
    if (event.target.closest("a")) close();
  });
  root.addEventListener("focusout", (event) => {
    if (!root.contains(event.relatedTarget)) close();
  });
  input.addEventListener("input", show);

  root.hidden = false;
};

const fetchEntries = (url) => fetch(url).then((response) => (response.ok ? response.json() : null));

const root = document.querySelector(".search");
searchBox({ root, loadEntries: () => fetchEntries(root.dataset.index) });
