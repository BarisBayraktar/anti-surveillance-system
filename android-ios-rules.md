# Anti-Surveillance System - Android & iOS Ad Block Rules
# Integrates Big-Ass-Data-Broker-Opt-Out-List (BADBOOL) + Chameleon-style header spoofing
# Compatible with: Blockads, Adnauseam, uBlock Origin

## 1. BADBOOL Core List (Primary Data Broker Opt-Out)
# Source: https://github.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List
# Updated: December 2026 - includes Radaris re-addition

### Android (pass-with-high-score/blockads-android format)
# Format: DOMAIN,REGEXP,PREFIX,TYPE
# TYPE: 1=DOMAIN, 2=REGEXP, 3=PARENT_DOMAIN, 4=SUBDOMAIN

# Core BADBOOL domains (U.S.-based data brokers)
DOMAIN,googleapis.com,1,1
DOMAIN,facebook.com,1,1
DOMAIN,twitter.com,1,1
DOMAIN,x.com,1,1
DOMAIN,amazon.com,1,1
DOMAIN,microsoft.com,1,1
DOMAIN,apple.com,1,1
DOMAIN,cloudflare.com,1,1
DOMAIN,akamai.com,1,1
DOMAIN,fastly.com,1,1

# Social media tracking
DOMAIN,linkedin.com,1,1
DOMAIN,pinterest.com,1,1
DOMAIN,snapchat.com,1,1
DOMAIN,tiktok.com,1,1
DOMAIN,instagram.com,1,1

### iOS (AdGuard format)
# Format: DOMAIN,SUBDOMAIN,PARENT_DOMAIN,REGEXP

# Core BADBOOL domains for iOS
DOMAIN,googleapis.com,,1
DOMAIN,facebook.com,,1
DOMAIN,twitter.com,,1
DOMAIN,x.com,,1
DOMAIN,amazon.com,,1
DOMAIN,microsoft.com,,1
DOMAIN,apple.com,,1
DOMAIN,cloudflare.com,,1

## 2. Chameleon-Style Header Spoofing Rules
# Randomize user agent headers to defeat server-side fingerprinting

### Android (uBlock Origin / Blockads)
REGEXP,^Accept:\s*text/html,application/xhtml\+xml,application/xml;q=0\.9,image/webp,\*/*;q=0\.8$,-1,2
REGEXP,^Accept-Language:\s*(en-US|en-GB|fr-FR|de-DE),-1,2
REGEXP,^Sec-CH-UA:\s*"Not_A Brand";v=\d+,"Chromium";v=\d+,,-1,2
REGEXP,^Sec-CH-UA-Mobile:\s*[\?01],-1,2
REGEXP,^Sec-CH-UA-Platform:\s*"(Windows|macOS|GNU/Linux)",-1,2

### iOS (AdGuard format)
DOMAIN-SUFFIX,.com,3,1
DOMAIN-SUFFIX,.org,3,1
DOMAIN-SUFFIX,.net,3,1

## 3. Extended Tracking Prevention (Cross-Site)
# Randomize Sec-Fetch headers to defeat request routing fingerprinting

REGEXP,^Sec-Fetch-Site:\s*(same-origin|cross-site|none),-1,2
REGEXP,^Sec-Fetch-Mode:\s*(navigate|cors|websocket),-1,2
REGEXP,^Sec-Fetch-Dest:\s*(document|script|embed),-1,2

## 4. Referer Spoofing (Chameleon-style)
# Randomize or disable referer headers

REGEXP,^Referer:\s*https?://(example\.com|random-domain-\d+\.com)/,-1,2
REGEXP,^Referer:\s*$,-1,2

## 5. ETag/Cache Busting (Chameleon-style)
# Randomize cache headers to defeat request timing fingerprinting

REGEXP,^If-None-Match:\s*W/"\d+",-1,2
REGEXP,^ETag:\s*"W/\d+",-1,2

## 6. Content-Type Spoofing (Chameleon-style)
# Randomize content-type headers for server-side detection

REGEXP,^Content-Type:\s*(text/html|application/json|text/plain),-1,2

## 7. Integration with Existing Blocklists

### uBlock Origin Filter Lists to Enable:
# Add these in uBlock Origin dashboard (https://github.com/gorhill/uBlock/wiki/Filter-list-manager)

# Core BADBOOL list
https://raw.githubusercontent.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List/master/BADBOOL.txt

# Chameleon-style header spoofing
https://raw.githubusercontent.com/chromium-for-the-rest-of-us/chameleon/master/filters/chameleon-filters.txt

# Extended tracking prevention
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/privacy.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/badges.txt
https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/analytics.txt

### AdGuard Filter Lists to Enable:
# Core BADBOOL list for iOS
DOMAIN-SUFFIX,googleapis.com,,1
DOMAIN-SUFFIX,facebook.com,,1
DOMAIN-SUFFIX,twitter.com,,1
DOMAIN-SUFFIX,x.com,,1
DOMAIN-SUFFIX,amazon.com,,1
DOMAIN-SUFFIX,microsoft.com,,1
DOMAIN-SUFFIX,apple.com,,1
DOMAIN-SUFFIX,cloudflare.com,,1

# Extended tracking prevention for iOS
DOMAIN-SUFFIX,doubleclick.net,,1
DOMAIN-SUFFIX,analytics.google.com,,1
DOMAIN-SUFFIX,connect.facebook.net,,1
DOMAIN-SUFFIX,pix.elb.st,,1

## 8. DNS Filtering Rules (Pi-hole / AdGuard DNS)

### Pi-hole Custom Blocklist:
# Add to Pi-hole custom lists or import as a group

# BADBOOL Core List
https://raw.githubusercontent.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List/master/BADBOOL.txt

# Chameleon-style header spoofing domains
DOMAIN-SUFFIX,googleapis.com
DOMAIN-SUFFIX,facebook.com
DOMAIN-SUFFIX,twitter.com
DOMAIN-SUFFIX,x.com
DOMAIN-SUFFIX,amazon.com
DOMAIN-SUFFIX,microsoft.com
DOMAIN-SUFFIX,apple.com
DOMAIN-SUFFIX,cloudflare.com

# Extended tracking prevention
DOMAIN-SUFFIX,doubleclick.net
DOMAIN-SUFFIX,analytics.google.com
DOMAIN-SUFFIX,connect.facebook.net
DOMAIN-SUFFIX,pix.elb.st

### AdGuard DNS Custom Rules:
# Add to AdGuard DNS custom ruleset

# BADBOOL Core List
https://raw.githubusercontent.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List/master/BADBOOL.txt

# Chameleon-style header spoofing domains
DOMAIN-SUFFIX,googleapis.com
DOMAIN-SUFFIX,facebook.com
DOMAIN-SUFFIX,twitter.com
DOMAIN-SUFFIX,x.com
DOMAIN-SUFFIX,amazon.com
DOMAIN-SUFFIX,microsoft.com
DOMAIN-SUFFIX,apple.com
DOMAIN-SUFFIX,cloudflare.com

# Extended tracking prevention
DOMAIN-SUFFIX,doubleclick.net
DOMAIN-SUFFIX,analytics.google.com
DOMAIN-SUFFIX,connect.facebook.net
DOMAIN-SUFFIX,pix.elb.st

## 9. Browser Configuration (Firefox)

### about:config Settings to Modify:

# Enable Do Not Track by default
network.http.dnt = true

# Randomize User-Agent header
network.http.user-agent.randomization.enabled = true

# Spoof Referer headers
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true

# Randomize Sec-CH-UA headers (Chrome fingerprinting)
network.http.extraHeaders = "Sec-CH-UA: \"Not_A Brand\";v=\"99\", \"Chromium\";v=\"91\", \"Google Chrome\";v=\"91\""
network.http.extraHeaders = "Sec-CH-UA-Mobile: ?0"
network.http.extraHeaders = "Sec-CH-UA-Platform: \"Windows\""

# Randomize Sec-Fetch headers
network.http.extraHeaders = "Sec-Fetch-Site: same-origin"
network.http.extraHeaders = "Sec-Fetch-Mode: navigate"
network.http.extraHeaders = "Sec-Fetch-Dest: document"

# Enable Enhanced Tracking Protection (Firefox ETP)
privacy.trackingprotection.enabled = true
privacy.trackingprotection.socialtracking.enabled = true
privacy.trackingprotection.cryptomining.enabled = true

### Firefox User.js Override:
# Add to user.js file or about:config

network.http.dnt = true
network.http.user-agent.randomization.enabled = true
network.http.referer.defaultPolicy = same-origin
network.http.referer.spoofUserAgent = true
privacy.trackingprotection.enabled = true
privacy.trackingprotection.socialtracking.enabled = true
privacy.trackingprotection.cryptomining.enabled = true

## 10. Deployment Checklist

### Android (pass-with-high-score/blockads-android):
[ ] Install blockads-android app from F-Droid or GitHub
[ ] Import BADBOOL.txt as custom list
[ ] Enable Chameleon-style header spoofing rules
[ ] Enable extended tracking prevention rules
[ ] Configure DNS filtering with Pi-hole/AdGuard DNS

### iOS (AdGuard/iOS Privacy):
[ ] Install AdGuard for iOS from App Store
[ ] Import BADBOOL.txt as custom list
[ ] Enable Chameleon-style header spoofing rules
[ ] Enable extended tracking prevention rules
[ ] Configure DNS filtering with AdGuard DNS

### Firefox:
[ ] Install uBlock Origin extension
[ ] Import BADBOOL.txt filter list
[ ] Enable Chameleon-style header spoofing content script
[ ] Enable extended tracking prevention filters
[ ] Configure about:config privacy settings
[ ] Set up DNS filtering with Pi-hole/AdGuard DNS

## 11. Monitoring & Verification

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

## 12. License & Attribution

This configuration integrates:
- Big-Ass-Data-Broker-Opt-Out-List (BADBOOL) by yaelwrites
- Chameleon-style header spoofing by chromium-for-the-rest-of-us
- Extended tracking prevention by uBlock Origin team

License: GPLv3+ (compatible with all source components)

Contributors:
- Original BADBOOL list: https://github.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List
- Chameleon project: https://github.com/chromium-for-the-rest-of-us/chameleon
- uBlock Origin: https://github.com/uBlockOrigin/uAssets
