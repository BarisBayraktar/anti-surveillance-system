// SPDX-License-Identifier: GPL-3.0-or-later
const api = globalThis.browser ?? globalThis.chrome;

const LABELS = {
  trackers: "Ads, trackers, pixels, brokers, fingerprinting",
  privacy: "Strip tracking params, block ping, drop X-Client-Data",
  anticheat: "Anti-cheat vendors (breaks those games online)",
  drm: "DRM / streaming services (breaks streaming)",
};

async function renderRulesets() {
  const all = api.runtime.getManifest().declarative_net_request.rule_resources;
  const on = new Set(await api.declarativeNetRequest.getEnabledRulesets());
  const ul = document.getElementById("rulesets");
  ul.replaceChildren();
  for (const { id } of all) {
    const li = document.createElement("li");
    const label = document.createElement("label");
    const box = document.createElement("input");
    box.type = "checkbox";
    box.checked = on.has(id);
    box.addEventListener("change", () => toggle(id, box.checked));
    label.append(box, " ", LABELS[id] ?? id);
    li.append(label);
    ul.append(li);
  }
}

// What this extension blocked on the current tab, grouped by TrackerDB
// category. Chromium only returns matches from roughly the last few minutes.
async function renderExposure() {
  const table = document.getElementById("exposure");
  try {
    const labels = await (await fetch(api.runtime.getURL("rules/categories.json"))).json();
    const [tab] = await api.tabs.query({ active: true, currentWindow: true });
    const { rulesMatchedInfo } = await api.declarativeNetRequest.getMatchedRules({ tabId: tab.id });
    const counts = new Map();
    for (const { rule } of rulesMatchedInfo) {
      const name = labels[rule.rulesetId]?.[rule.ruleId] ?? `${rule.rulesetId} #${rule.ruleId}`;
      counts.set(name, (counts.get(name) ?? 0) + 1);
    }
    table.replaceChildren();
    if (!counts.size) {
      table.textContent = "Nothing blocked on this tab yet.";
      return;
    }
    for (const [name, n] of [...counts].sort((a, b) => b[1] - a[1])) {
      const tr = table.insertRow();
      tr.insertCell().textContent = name;
      const c = tr.insertCell();
      c.textContent = n;
      c.className = "n";
    }
  } catch (e) {
    table.textContent = "Counts unavailable on this page.";
  }
}

async function toggle(id, enable) {
  await api.declarativeNetRequest.updateEnabledRulesets(
    enable ? { enableRulesetIds: [id] } : { disableRulesetIds: [id] });
  const enabled = await api.declarativeNetRequest.getEnabledRulesets();
  await api.storage.local.set({ enabled });
}

renderExposure();
renderRulesets();
