// Anti-Surveillance System - Content Script: Header & Fingerprint Spoofing
// Integrates Chameleon features with uBlock Origin

let lastEtag = '';
let lastReferer = '';

// Initialize on page load
window.addEventListener('load', () => {
  console.log('[ASS-Headers] Headers script loaded');
  
  // Apply initial header spoofing
  applyHeaderSpoofing();
});

// Listen for background messages
window.addEventListener('message', (event) => {
  if (!event.data.action) return;
  
  switch (event.data.action) {
    case 'update-config':
      if (event.data.config) {
        Object.assign(window.ASS_CONFIG, event.data.config);
      }
      break;
      
    case 'spoof-headers':
      applyHeaderSpoofing();
      break;
  }
});

// Apply header spoofing (Chameleon-style)
function applyHeaderSpoofing() {
  // 1. Enable/Randomize Do Not Track
  const dntEnabled = Math.random() > 0.5;
  if (dntEnabled) {
    document.documentElement.setAttribute('data-ass-dnt', '1');
  } else {
    document.documentElement.removeAttribute('data-ass-dnt');
  }
  
  // 2. Spoof Accept header for server-side UA detection
  const acceptHeader = document.createElement('meta');
  acceptHeader.setAttribute('name', 'accept');
  acceptHeader.setAttribute('content', getRandomAccept());
  document.head.appendChild(acceptHeader);
  
  // 3. Spoof Accept-Language (randomize within reasonable range)
  const langOptions = [
    'en-US,en;q=0.9',
    'en-GB,en;q=0.9',
    'fr-FR,fr;q=0.9',
    'de-DE,de;q=0.9'
  ];
  const randomLang = langOptions[Math.floor(Math.random() * langOptions.length)];
  
  const langHeader = document.createElement('meta');
  langHeader.setAttribute('name', 'accept-language');
  langHeader.setAttribute('content', randomLang);
  document.head.appendChild(langHeader);
  
  // 4. Spoof Sec-CH-UA headers (Chrome fingerprinting)
  const secChUaOptions = [
    '"Not_A Brand";v="99", "Chromium";v="91", "Google Chrome";v="91"',
    '"Not_A Brand";v="99", "Chromium";v="92", "Google Chrome";v="92"',
    '"Not_A Brand";v="99", "Chromium";v="93", "Google Chrome";v="93"'
  ];
  
  const secChUaHeader = document.createElement('meta');
  secChUaHeader.setAttribute('name', 'sec-ch-ua');
  secChUaHeader.setAttribute('content', secChUaOptions[Math.floor(Math.random() * secChUaOptions.length)]);
  document.head.appendChild(secChUaHeader);
  
  // 5. Spoof Sec-CH-UA-Mobile (randomize)
  const mobileOptions = ['?0', '?1'];
  const randomMobile = mobileOptions[Math.floor(Math.random() * mobileOptions.length)];
  
  const mobileHeader = document.createElement('meta');
  mobileHeader.setAttribute('name', 'sec-ch-ua-mobile');
  mobileHeader.setAttribute('content', randomMobile);
  document.head.appendChild(mobileHeader);
  
  // 6. Spoof Sec-CH-UA-Platform (randomize)
  const platformOptions = ['"Windows"', '"macOS"', '"Linux"'];
  const randomPlatform = platformOptions[Math.floor(Math.random() * platformOptions.length)];
  
  const platformHeader = document.createElement('meta');
  platformHeader.setAttribute('name', 'sec-ch-ua-platform');
  platformHeader.setAttribute('content', `"${randomPlatform}"`);
  document.head.appendChild(platformHeader);
  
  // 7. Spoof Sec-Fetch-Site (affects request routing)
  const fetchSiteOptions = ['"same-origin"', '"cross-site"', '"none"'];
  const randomFetchSite = fetchSiteOptions[Math.floor(Math.random() * fetchSiteOptions.length)];
  
  const fetchSiteHeader = document.createElement('meta');
  fetchSiteHeader.setAttribute('name', 'sec-fetch-site');
  fetchSiteHeader.setAttribute('content', randomFetchSite);
  document.head.appendChild(fetchSiteHeader);
  
  // 8. Spoof Sec-Fetch-Mode (affects request handling)
  const fetchModeOptions = ['"navigate"', '"cors"', '"websocket"'];
  const randomFetchMode = fetchModeOptions[Math.floor(Math.random() * fetchModeOptions.length)];
  
  const fetchModeHeader = document.createElement('meta');
  fetchModeHeader.setAttribute('name', 'sec-fetch-mode');
  fetchModeHeader.setAttribute('content', randomFetchMode);
  document.head.appendChild(fetchModeHeader);
  
  // 9. Spoof Sec-Fetch-Dest (affects content type)
  const fetchDestOptions = ['"document"', '"script"', '"embed"'];
  const randomFetchDest = fetchDestOptions[Math.floor(Math.random() * fetchDestOptions.length)];
  
  const fetchDestHeader = document.createElement('meta');
  fetchDestHeader.setAttribute('name', 'sec-fetch-dest');
  fetchDestHeader.setAttribute('content', randomFetchDest);
  document.head.appendChild(fetchDestHeader);
  
  // 10. Spoof Referer (Chameleon-style)
  spoofReferer();
  
  console.log('[ASS-Headers] Headers applied successfully');
}

// Spoof Referer header (randomize or disable)
function spoofReferer() {
  const refererOptions = [
    // Disable referer
    '',
    // Random internal URL
    `https://example.com/page?${Math.random().toString(36).substring(2, 15)}`,
    // Random external URL (cross-site tracking prevention)
    `https://random-domain-${Math.floor(Math.random() * 999)}.com/`
  ];
  
  const randomReferer = refererOptions[Math.floor(Math.random() * refererOptions.length)];
  
  if (randomReferer) {
    lastReferer = randomReferer;
    
    // Set as meta tag for JavaScript to read
    const refererHeader = document.createElement('meta');
    refererHeader.setAttribute('name', 'referer');
    refererHeader.setAttribute('content', randomReferer);
    document.head.appendChild(refererHeader);
  }
}

// Get random Accept header (affects server-side UA detection)
function getRandomAccept() {
  const acceptOptions = [
    'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
    'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8',
    '*/*'
  ];
  
  return acceptOptions[Math.floor(Math.random() * acceptOptions.length)];
}

// Listen for DOM changes (new iframes, etc.)
let observer;
window.addEventListener('load', () => {
  observer = new MutationObserver(() => {
    // Re-apply header spoofing when content loads in iframes
    applyHeaderSpoofing();
  });
  
  observer.observe(document.documentElement, {
    childList: true,
    subtree: true
  });
});

// Cleanup on unload
window.addEventListener('unload', () => {
  if (observer) observer.disconnect();
  console.log('[ASS-Headers] Headers script unloaded');
});
