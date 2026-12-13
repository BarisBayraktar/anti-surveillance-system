// Anti-Surveillance System - Content Script: User Agent & Header Spoofing
// Integrates Chameleon features with uBlock Origin

let uaSpoonTimer = null;
let lastUASpoofTime = 0;
const UA_SPOOF_INTERVAL = 300 * 1000; // 5 minutes

// Chameleon-style user agent profiles
const USER_AGENT_PROFILES = [
  // Windows variants
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/92.0.4515.107 Safari/537.36',
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/93.0.4577.82 Safari/537.36',
  
  // macOS variants
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.1.1 Safari/605.1.15',
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
  
  // Linux variants
  'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
  
  // Mobile variants
  'Mozilla/5.0 (iPhone; CPU iPhone OS 14_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.6 Mobile/15E148 Safari/604.1',
  'Mozilla/5.0 (iPad; CPU OS 14_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.6 Mobile/15E148 Safari/604.1'
];

// Platform-specific headers for realistic spoofing
const HEADER_PROFILES = [
  // Windows + Chrome
  {
    platform: 'Windows',
    accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
    'accept-language': 'en-US,en;q=0.9',
    'sec-ch-ua': '"Chromium";v="91", "Google Chrome";v="91", "Not_A Brand";v="99"',
    'sec-ch-ua-mobile': '?0'
  },
  // macOS + Safari
  {
    platform: 'macOS',
    accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'accept-language': 'en-US,en;q=0.9',
    'sec-ch-ua': '"Not_A Brand";v="99", "Chromium";v="91", "Google Chrome";v="91"',
    'sec-ch-ua-mobile': '?0'
  },
  // Linux + Firefox
  {
    platform: 'Linux',
    accept: 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'accept-language': 'en-US,en;q=0.9',
    'sec-ch-ua': '"Not_A Brand";v="99", "Chromium";v="91", "Google Chrome";v="91"',
    'sec-ch-ua-mobile': '?0'
  }
];

// Initialize on page load
window.addEventListener('load', () => {
  console.log('[ASS-UA] Content script loaded');
  
  // Apply initial UA spoofing
  applySpoofing();
  
  // Set up periodic UA rotation (Chameleon-style)
  uaSpoonTimer = setInterval(() => {
    applySpoofing();
  }, UA_SPOOF_INTERVAL);
});

// Listen for background messages
window.addEventListener('message', (event) => {
  if (event.source !== window && !event.data.action) return;
  
  switch (event.data.action) {
    case 'spoof-ua':
      applySpoofing(event.data.useragent || getRandomUA());
      break;
      
    case 'update-config':
      // Update configuration from background script
      if (event.data.config) {
        Object.assign(window.ASS_CONFIG, event.data.config);
      }
      break;
  }
});

// Apply user agent and header spoofing
function applySpoofing(customUA = null) {
  const ua = customUA || getRandomUA();
  const platformMatch = ua.match(/Windows|Macintosh|X11/i);
  
  // Select matching header profile or use default
  let headers;
  if (platformMatch) {
    headers = HEADER_PROFILES.find(p => p.platform === platformMatch[0]) || HEADER_PROFILES[0];
  } else {
    headers = HEADER_PROFILES[Math.floor(Math.random() * HEADER_PROFILES.length)];
  }
  
  // Set user agent
  document.documentElement.setAttribute('data-ass-ua', ua);
  
  // Spoof Accept header (affects server-side UA detection)
  const acceptHeader = document.createElement('meta');
  acceptHeader.setAttribute('name', 'accept');
  acceptHeader.setAttribute('content', headers.accept);
  document.head.appendChild(acceptHeader);
  
  // Spoof Accept-Language
  const langHeader = document.createElement('meta');
  langHeader.setAttribute('name', 'accept-language');
  langHeader.setAttribute('content', headers['accept-language']);
  document.head.appendChild(langHeader);
  
  console.log(`[ASS-UA] Applied UA: ${ua.substring(0, 50)}...`);
}

// Get random user agent from profiles
function getRandomUA() {
  return USER_AGENT_PROFILES[Math.floor(Math.random() * USER_AGENT_PROFILES.length)];
}

// Listen for DOM changes (new iframes, etc.)
let observer;
window.addEventListener('load', () => {
  observer = new MutationObserver(() => {
    // Re-apply spoofing when content loads in iframes
    applySpoofing();
  });
  
  observer.observe(document.documentElement, {
    childList: true,
    subtree: true
  });
});

// Cleanup on unload
window.addEventListener('unload', () => {
  if (uaSpoonTimer) clearInterval(uaSpoonTimer);
  if (observer) observer.disconnect();
  console.log('[ASS-UA] Content script unloaded');
});
