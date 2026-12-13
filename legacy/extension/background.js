// Anti-Surveillance System - Background Script
// Coordinates with uBlock Origin for multi-layer disruption

let config = {
  // State: whether to actively disrupt on page load
  active_disruption: true,
  
  // Click delay in ms (randomized between 50-200ms)
  click_delay_min: 50,
  click_delay_max: 200,
  
  // Pixel fire delay in ms
  pixel_fire_delay: 100,
  
  // UA spoof interval (seconds)
  ua_spoof_interval: 300,
  
  // Whitelist patterns (regex) - sites to skip disruption
  whitelists: [
    /^https:\/\/(www\.)?youtube\.com/,
    /^https:\/\/(www\.)?reddit\.com/,
    /^https:\/\/(www\.)?twitter\.com/,
    /^https:\/\/(www\.)?facebook\.com/
  ],
  
  // Blacklist patterns - always disrupt regardless of whitelist
  blacklists: [
    /^https:\/\/(www\.)?amazon\.com/,
    /^https:\/\/(www\.)?google\.com/,
    /^https:\/\/(www\.)?meta\.com/
  ]
};

// Load config from storage
function loadConfig() {
  return browser.storage.local.get(['config']).then(result => {
    if (result.config) {
      Object.assign(config, result.config);
    }
  });
}

// Save config to storage
function saveConfig(cfg) {
  return browser.storage.local.set({ config: cfg });
}

// Check if current URL matches whitelist/blacklist
function checkWhitelistBlacklist(url) {
  const urlObj = new URL(url);
  
  // Check blacklist first (always disrupt)
  for (const pattern of config.blacklists) {
    if (pattern.test(url)) return 'blacklist';
  }
  
  // Then check whitelist
  for (const pattern of config.whitelists) {
    if (pattern.test(url)) return 'whitelist';
  }
  
  return 'default';
}

// Initialize on background page load
browser.runtime.onMessage.addListener((message, sender, sendResponse) => {
  switch (message.action) {
    case 'toggle-disruption':
      config.active_disruption = !config.active_disruption;
      saveConfig(config);
      
      // Broadcast to all tabs
      browser.tabs.query({ active: true, currentWindow: true }).then(tabs => {
        tabs.forEach(tab => {
          browser.tabs.sendMessage(tab.id, {
            action: 'update-state',
            state: config.active_disruption ? 'active' : 'paused'
          });
        });
      });
      
      sendResponse({ active: config.active_disruption });
      break;
      
    case 'get-state':
      sendResponse({ 
        active: config.active_disruption,
        whitelists: config.whitelists,
        blacklists: config.blacklists
      });
      break;
      
    case 'update-config':
      Object.assign(config, message.config);
      saveConfig(config);
      sendResponse({ success: true });
      break;
  }
  
  return true; // Keep listener open for async responses
});

// Listen for tab updates and apply disruption state
browser.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
  if (changeInfo.status === 'complete') {
    const url = tab.url || '';
    const mode = checkWhitelistBlacklist(url);
    
    // Log to console for debugging
    console.log(`[ASS] Tab ${tabId}: ${url} - Mode: ${mode}`);
  }
});

// Listen for storage changes (config updates)
browser.storage.onChanged.addListener((changes, area) => {
  if (area === 'local' && changes.config) {
    Object.assign(config, changes.config.newValue);
    
    // Broadcast new config to all tabs
    browser.tabs.query({ active: true, currentWindow: true }).then(tabs => {
      tabs.forEach(tab => {
        browser.tabs.sendMessage(tab.id, {
          action: 'update-config',
          config: config
        });
      });
    });
  }
});

// Periodic UA spoofing (if enabled)
let uaSpoonTimer = null;

browser.runtime.onMessage.addListener((message) => {
  if (message.action === 'trigger-ua-spoof') {
    // Clear existing timer
    if (uaSpoonTimer) clearInterval(uaSpoonTimer);
    
    // Set new interval
    uaSpoonTimer = setInterval(() => {
      browser.tabs.query({ active: true, currentWindow: true }).then(tabs => {
        tabs.forEach(tab => {
          browser.tabs.sendMessage(tab.id, {
            action: 'spoof-ua',
            useragent: getRandomUserAgent()
          });
        });
      });
    }, config.ua_spoof_interval * 1000);
    
    sendResponse({ success: true });
  }
  
  return true;
});

// Helper: Generate random user agent for spoofing
function getRandomUserAgent() {
  const platforms = [
    'Windows NT 10.0; Win64; x64',
    'Macintosh; Intel Mac OS X 10_15_7',
    'X11; Linux x86_64',
    'iPad; CPU OS 15_0 like Mac OS X'
  ];
  
  const browsers = [
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.1.1 Safari/605.1.15',
    'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
  ];
  
  const randomPlatform = platforms[Math.floor(Math.random() * platforms.length)];
  const randomBrowser = browsers[Math.floor(Math.random() * browsers.length)];
  
  return `${randomBrowser} ${randomPlatform}`;
}

// Initialize on startup
loadConfig();

console.log('[ASS] Background script initialized');
console.log(`[ASS] Default config: active=${config.active_disruption}, ua_spoof_interval=${config.ua_spoof_interval}s`);
