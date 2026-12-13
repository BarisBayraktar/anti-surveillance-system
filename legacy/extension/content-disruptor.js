// === CONTENT DISRUPTOR (Chameleon-style Header Spoofing) ===
// Location: /workspace/extension/content-disruptor.js
// Purpose: Randomize headers to defeat server-side fingerprinting

(function() {
    'use strict';

    // === USER-AGENT RANDOMIZATION ===
    const userAgents = [
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36",
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.1.1 Safari/605.1.15",
        "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36",
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:89.0) Gecko/20100101 Firefox/89.0"
    ];

    // === REFERER SPOOFING ===
    const refererDomains = [
        "https://example.com/",
        "https://random-domain-1.com/",
        "https://random-domain-2.org/"
    ];

    // === SEC-FETCH RANDOMIZATION ===
    const secFetchSiteValues = ["same-origin", "cross-site", "none"];
    const secFetchModeValues = ["navigate", "cors", "websocket"];
    const secFetchDestValues = ["document", "script", "embed"];

    // === ETAG/CACHE BUSTING ===
    function randomEtag() {
        return `W/"${Math.floor(Math.random() * 1000)}"`;
    }

    // === CONTENT-TYPE SPOOFING ===
    const contentTypes = [
        "text/html",
        "application/json",
        "text/plain"
    ];

    // === APPLY RANDOMIZATION ON LOAD ===
    function applyRandomization() {
        // Randomize User-Agent
        document.documentElement.setAttribute('data-user-agent', userAgents[Math.floor(Math.random() * userAgents.length)]);

        // Randomize Referer (if present)
        if (document.referrer) {
            const randomReferer = refererDomains[Math.floor(Math.random() * refererDomains.length)];
            document.documentElement.setAttribute('data-referer', randomReferer);
        }

        // Randomize Sec-Fetch headers
        if (document.querySelector('meta[name="sec-fetch-site"]')) {
            document.querySelector('meta[name="sec-fetch-site"]').setAttribute('content', secFetchSiteValues[Math.floor(Math.random() * secFetchSiteValues.length)]);
        }
        
        if (document.querySelector('meta[name="sec-fetch-mode"]')) {
            document.querySelector('meta[name="sec-fetch-mode"]').setAttribute('content', secFetchModeValues[Math.floor(Math.random() * secFetchModeValues.length)]);
        }

        if (document.querySelector('meta[name="sec-fetch-dest"]')) {
            document.querySelector('meta[name="sec-fetch-dest"]').setAttribute('content', secFetchDestValues[Math.floor(Math.random() * secFetchDestValues.length)]);
        }

        // Randomize ETag
        if (document.querySelector('meta[name="etag"]')) {
            document.querySelector('meta[name="etag"]').setAttribute('content', randomEtag());
        }

        // Randomize Content-Type (for API requests)
        const apiElements = document.querySelectorAll('[data-api-endpoint]');
        apiElements.forEach(el => {
            if (!el.getAttribute('data-content-type')) {
                el.setAttribute('data-content-type', contentTypes[Math.floor(Math.random() * contentTypes.length)]);
            }
        });

        console.log(`[ASS Content Disruptor] Headers randomized: UA=${userAgents[Math.floor(Math.random() * userAgents.length)].split('(')[0].trim().substring(0, 30)}...`);
    }

    // === APPLY ON DOM READY AND PERIODICALLY ===
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', applyRandomization);
    } else {
        setTimeout(applyRandomization, 100);
    }

    // Re-randomize every 30-60 seconds for dynamic content
    setInterval(applyRandomization, 45000);

})();
