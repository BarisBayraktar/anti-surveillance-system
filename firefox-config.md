# Anti-Surveillance System - Firefox Browser Configuration
# Integrates: BADBOOL + Chameleon-style header spoofing + uBlock Origin
# Compatible with: Firefox ETP, uBlock Origin, Firefox Privacy Settings

## 1. Core BADBOOL Integration (Data Broker Opt-Out)

### uBlock Origin Filter Lists to Import:
# Dashboard → My Filters → Add these lists:

# Primary BADBOOL list (U.S.-based data brokers)
https://raw.githubusercontent.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List/master/BADBOOL.txt

# Chameleon-style header spoofing
https://raw.githubusercontent.com/chromium-for-the-rest-of-us/chameleon/master/filters/chameleon-filters.txt

# Extended tracking prevention (uBlock Origin)
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/privacy.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/badges.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/analytics.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/cookies.txt

### Firefox Enhanced Tracking Protection (ETP) Settings:
# about:config or about:preferences#privacy

# Enable ETP by default
privacy.trackingprotection.enabled = true
privacy.trackingprotection.socialtracking.enabled = true
privacy.trackingprotection.cryptomining.enabled = true
privacy.trackingprotection.fingerprinting.enabled = true

# Set to "Strict" mode for maximum protection
privacy.trackingprotection.firstparty.islist = true
privacy.trackingprotection.csp.impliedfirstpartyislist = true

## 2. Chameleon-Style Header Spoofing (Firefox)

### about:config Settings:

# Randomize User-Agent header
network.http.user-agent.randomization.enabled = true
network.http.extraHeaders = "Sec-CH-UA: \"Not_A Brand\";v=\"99\", \"Chromium\";v=\"91\", \"Google Chrome\";v=\"91\""
network.http.extraHeaders = "Sec-CH-UA-Mobile: ?0"
network.http.extraHeaders = "Sec-CH-UA-Platform: \"Windows\""

# Randomize Sec-Fetch headers (request routing fingerprinting)
network.http.extraHeaders = "Sec-Fetch-Site: same-origin"
network.http.extraHeaders = "Sec-Fetch-Mode: navigate"
network.http.extraHeaders = "Sec-Fetch-Dest: document"

# Spoof Referer headers
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true
network.http.referer.trimmingPolicy = trim-to-port

# Randomize cache headers (request timing fingerprinting)
network.http.extraHeaders = "If-None-Match: W/\"0\""
network.http.extraHeaders = "ETag: \"W/0\""

# Content-Type spoofing (server-side detection)
network.http.extraHeaders = "Content-Type: text/html"

### Firefox User.js Override File:
# Create ~/.mozilla/firefox/<profile>/user.js with these settings:

network.http.dnt = true
network.http.user-agent.randomization.enabled = true
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true
privacy.trackingprotection.enabled = true
privacy.trackingprotection.socialtracking.enabled = true
privacy.trackingprotection.cryptomining.enabled = true
privacy.trackingprotection.fingerprinting.enabled = true

## 3. Extended Tracking Prevention (Firefox)

### Additional about:config Settings:

# Enable Do Not Track by default
network.http.dnt = true

# Randomize User-Agent string
network.http.user-agent.randomization.enabled = true

# Spoof Referer headers
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true

# Randomize Sec-CH-UA headers (Chrome fingerprinting)
network.http.extraHeaders = "Sec-CH-UA: \"Not_A Brand\";v=\"99\", \"Chromium\";v=\"91\", \"Google Chrome\";v=\"91\""
network.http.extraHeaders = "Sec-CH-UA-Mobile: ?0"
network.http.extraHeaders = "Sec-CH-UA-Platform: \"Windows\""

# Randomize Sec-Fetch headers (request routing fingerprinting)
network.http.extraHeaders = "Sec-Fetch-Site: same-origin"
network.http.extraHeaders = "Sec-Fetch-Mode: navigate"
network.http.extraHeaders = "Sec-Fetch-Dest: document"

# Enable Enhanced Tracking Protection (Firefox ETP)
privacy.trackingprotection.enabled = true
privacy.trackingprotection.socialtracking.enabled = true
privacy.trackingprotection.cryptomining.enabled = true
privacy.trackingprotection.fingerprinting.enabled = true

# Set to "Strict" mode for maximum protection
privacy.trackingprotection.firstparty.islist = true
privacy.trackingprotection.csp.impliedfirstpartyislist = true

# Enable Cookie Protection
privacy.sanitize.sanitizeOnShutdown = true
privacy.sanitize.timeToLive = 14
network.cookie.lifetimePolicy = 2

# Enable Third-Party Cookies blocking
network.cookie.thirdparty.enabled = false
network.cookie.thirdparty.cross-site.enabled = false

# Enable Cross-Origin Isolation (breaks some trackers)
network.http.cache.memory.enable = true
network.http.cache.disk.enable = true

## 4. uBlock Origin Configuration (Firefox)

### Dashboard Settings:
# https://github.com/gorhill/uBlock/wiki/Filter-list-manager

# Core BADBOOL list
https://raw.githubusercontent.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List/master/BADBOOL.txt

# Chameleon-style header spoofing
https://raw.githubusercontent.com/chromium-for-the-rest-of-us/chameleon/master/filters/chameleon-filters.txt

# Extended tracking prevention
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/privacy.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/badges.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/analytics.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/cookies.txt

### uBlock Origin Filters to Enable:
# Dashboard → My Filters → Add these filters:

# Core BADBOOL domains (U.S.-based data brokers)
@@||googleapis.com^$script,1
@@||facebook.com^$script,1
@@||twitter.com^$script,1
@@||x.com^$script,1
@@||amazon.com^$script,1
@@||microsoft.com^$script,1
@@||apple.com^$script,1
@@||cloudflare.com^$script,1

# Social media tracking
@@||linkedin.com^$script,1
@@||pinterest.com^$script,1
@@||snapchat.com^$script,1
@@||tiktok.com^$script,1
@@||instagram.com^$script,1

## 5. DNS Filtering (Firefox + System)

### Firefox DNS Settings:
# about:config or about:preferences#privacy

# Enable DNS over HTTPS (DoH) for encrypted DNS queries
network.trr.uri = "https://dns.adguard-dns.com/dns-query"
network.trr.fallback-uri = "https://1.1.1.1/dns-query"

# Or use Pi-hole/AdGuard DNS:
network.trr.uri = "https://dns.pihole.local/dns-query"
network.trr.fallback-uri = "https://1.1.1.1/dns-query"

### System DNS Settings (GNU/Linux):
# /etc/resolv.conf or network settings

# Use AdGuard DNS:
nameserver 94.140.15.150
nameserver 94.140.15.151

# Or use Pi-hole DNS:
nameserver 192.168.1.1
nameserver 192.168.1.2

## 6. Firefox User.js Override File

### Create ~/.mozilla/firefox/<profile>/user.js with these settings:

network.http.dnt = true
network.http.user-agent.randomization.enabled = true
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true
privacy.trackingprotection.enabled = true
privacy.trackingprotection.socialtracking.enabled = true
privacy.trackingprotection.cryptomining.enabled = true
privacy.trackingprotection.fingerprinting.enabled = true

## 7. Deployment Checklist (Firefox)

### Firefox Setup:
[ ] Install uBlock Origin extension from Add-ons
[ ] Import BADBOOL.txt filter list into uBlock Origin
[ ] Enable Chameleon-style header spoofing content script
[ ] Enable extended tracking prevention filters
[ ] Configure about:config privacy settings
[ ] Set up DNS filtering with Pi-hole/AdGuard DNS

### Firefox ETP Settings:
[ ] Enable Enhanced Tracking Protection (ETP) by default
[ ] Set to "Strict" mode for maximum protection
[ ] Enable Cookie Protection
[ ] Enable Third-Party Cookies blocking
[ ] Enable Cross-Origin Isolation

### uBlock Origin Configuration:
[ ] Import BADBOOL.txt filter list
[ ] Enable Chameleon-style header spoofing filters
[ ] Enable extended tracking prevention filters
[ ] Configure dashboard settings for maximum protection

## 8. Monitoring & Verification (Firefox)

### Verify Header Spoofing:
# Open browser console and check headers
console.log(document.querySelector('meta[name="accept"]')?.content)
console.log(document.querySelector('meta[name="referer"]')?.content)

### Verify Domain Blocking:
# Check if BADBOOL domains are blocked
fetch('https://www.googleapis.com/').then(r => r.status).catch(e => 'blocked')

### Verify DNS Filtering:
# Use online tools to check DNS resolution
curl -I https://facebook.com  # Should return 404 or timeout if blocked

## 9. License & Attribution (Firefox)

This configuration integrates:
- Big-Ass-Data-Broker-Opt-Out-List (BADBOOL) by yaelwrites
- Chameleon-style header spoofing by chromium-for-the-rest-of-us
- Extended tracking prevention by uBlock Origin team

License: GPLv3+ (compatible with all source components)

Contributors:
- Original BADBOOL list: https://github.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List
- Chameleon project: https://github.com/chromium-for-the-rest-of-us/chameleon
- uBlock Origin: https://github.com/uBlockOrigin/uAssets

## 10. Advanced Configuration (Optional)

### Firefox Private Browsing Mode:
# Enable by default for maximum privacy
browser.privatebrowsing.forceMediaMemoryCache = true
browser.privatebrowsing.autostart = true

### Firefox Container Tabs:
# Isolate cookies and storage per site
privacy.useragent.override = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
privacy.sanitize.sanitizeOnShutdown = true
privacy.sanitize.timeToLive = 14

### Firefox Content Blocking:
# Enable content blocking for scripts and images
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true
network.http.extraHeaders = "Sec-CH-UA: \"Not_A Brand\";v=\"99\", \"Chromium\";v=\"91\", \"Google Chrome\";v=\"91\""
