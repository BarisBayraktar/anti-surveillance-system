// SPDX-License-Identifier: GPL-3.0-or-later
// Manifest V2 on Chromium (Helium, ungoogled-chromium ...): chrome.* APIs take
// callbacks instead of returning promises. This wraps them so the shared code
// can `await` them, and exposes the result as globalThis.browser. Firefox and
// any MV3 build skip it, because their APIs already return promises.
(() => {
  if (globalThis.browser || !globalThis.chrome?.runtime) return;
  if (chrome.runtime.getManifest().manifest_version >= 3) return;

  // Synchronous functions: must not get a callback appended.
  const SYNC = new Set(["getManifest", "getURL", "connect", "addListener",
    "removeListener", "hasListener", "hasListeners", "dispatch"]);
  const cache = new WeakMap();

  function wrap(obj) {
    if (cache.has(obj)) return cache.get(obj);
    const proxy = new Proxy(obj, {
      get(target, key) {
        const v = target[key];
        if (typeof v === "function") {
          if (SYNC.has(key)) return v.bind(target);
          return (...args) => {
            if (typeof args[args.length - 1] === "function") return v.apply(target, args);
            return new Promise((resolve, reject) => {
              v.apply(target, [...args, (result) => {
                const err = chrome.runtime.lastError;
                if (err) reject(new Error(err.message));
                else resolve(result);
              }]);
            });
          };
        }
        if (v && typeof v === "object") return wrap(v);
        return v;
      },
    });
    cache.set(obj, proxy);
    return proxy;
  }

  globalThis.browser = wrap(chrome);
  globalThis.__assCompat = true; // lets the code tell "Chromium via compat" from Firefox
})();
