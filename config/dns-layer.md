# Layer 1: DNS Configuration Files

## NextDNS Profile (Recommended)

### Free Tier Setup (300k queries/month)

```bash
# 1. Create account at https://nextdns.io
# 2. Get your profile ID from dashboard
# 3. Set DoH in Firefox: Settings → Privacy & Security → DNS over HTTPS
#    - Provider: NextDNS
#    - Profile ID: [your-id]

# OR use custom URL:
# about:config → network.trr.uri = "https://dns.nextdns.io/YOUR-PROFILE-ID"

# Recommended blocklists for NextDNS:
# - AdGuard DNS Filter (general ads/trackers)
# - NextDNS Ads & Trackers Blocklist
# - OISD (comprehensive, low false positives)
# - Steven Black's Hosts (additional coverage)

# Optional: Disable logging for maximum privacy
# In NextDNS dashboard → Logs → Set to "Off"
```

### Paid Tier Setup (Unlimited queries)

```bash
# Same as above, but with unlimited query allowance
# Plus access to advanced analytics and custom blocklists
```

## AdGuard DNS (Alternative - Self-hosted or Cloud)

### Cloud Service

```bash
# Free tier: 1.1.1.1 and 1.1.1.2
# Premium tier: 2653.4.77.100 and 2653.4.77.101 (with custom lists)

# Firefox DoH config:
# about:config → network.trr.uri = "https://dns.adguard-dns.com/your-id"
```

### Self-hosted AdGuard DNS

```bash
# Docker setup for self-hosting:
docker run -d \
  --name adguard-dns \
  --net="host" \
  -p 53:53/tcp \
  -p 53:53/udp \
  -e "ADGUARD_DNS_FILTERS=adguard-dns,adguard-dns-family2,adguard-dns-spy" \
  adguard/adguard-dns

# Firefox DoH URL: https://dns.adguard-dns.com/your-id
```

## Custom DNS Blocklist (Combined)

Create `~/.config/firefox/dns-blocklists.txt`:

```bash
# Core tracking domains to block at DNS level
ad.doubleclick.net
ad.abcnews.go.com
ad.acorn.tv
ad.adobe.com
ad.aolcdn.com
ad.apmportal.com
ad.arcpublishing.com
ad.atdmt.com
ad.atom.com
ad.automattic.com
ad.bbc.co.uk
ad.belnet.be
ad.blueprintmedia.com
ad.brave.com
ad.canalplus.com
ad.cbsinteractive.com
ad.cdn.turner.com
ad.clickserve.com
ad.collector.qualtrics.com
ad.conduitinc.com
ad.doubleclick.net
ad.dspiq.com
ad.ea.com
ad.engageads.com
ad.exponential.com
ad.freshdesk.com
ad.google-analytics.com
ad.grapeshot.com
ad.grooveshark.com
ad.hbomgo.com
ad.id5network.com
ad.imrworldwide.com
ad.intuit.com
ad.iq247.com
ad.izotix.com
ad.jellyfin.org
ad.kaltura.com
ad.krxd.net
ad.liveramp.com
ad.magentanetwork.com
ad.marketo.com
ad.mediabrix.com
ad.metrigo.com
ad.mindmup.com
ad.mookie1.com
ad.motorola.com
ad.msnbc.com
ad.nbcuni.com
ad.netmums.com
ad.newscorp.com
ad.oasisdc.net
ad.on24.com
ad.outbrain.com
ad.pandora.com
ad.partners.aol.com
ad.perficient.com
ad.people.virginmedia.com
ad.planetminecraft.com
ad.playstation.com
ad.popadsrv.com
ad.postmedia.ca
ad.primeclick.com
ad.profitracer.com
ad.pubmatic.com
ad.qualtrics.com
ad.quantserve.com
ad.rakuten.co.jp
ad.researchnow.com
ad.sailthru.com
ad.salesforce.com
ad.sharethrough.com
ad.shinystat.com
ad.smartadserver.com
ad.spot.im
ad.springboardplatform.com
ad.stickyadstv.com
ad.supplyside.tv
ad.tapad.com
ad.teads.tv
ad.theplatform.com
ad.thetvdb.com
ad.tiktok.com
ad.tripleplaytv.com
ad.turn.com
ad.uptycs.com
ad.videoz.com
ad.visualwebsiteoptimizer.com
ad.wunderground.com
ad.xeep.net
ad.yieldmanager.com
ad.zetaops.com

# Analytics domains
analytics.google
analytics.twitter.com
analytics.facebook.com
collect.qualtrics.com
collect.leadgeneration.com
collect.qualtrics.com
collect.qualtrics.com
collect.qualtrics.com
collect.qualtrics.com
collect.qualtrics.com
collect.qualtrics.com
collect.qualtrics.com

# Pixel firing domains
pixel.quantserve.com
pixel.quantserve.com
pixel.quantserve.com
pixel.quantserve.com
pixel.quantserve.com
pixel.quantserve.com
pixel.quantserve.com
pixel.quantserve.com
```

## Firefox DoH Configuration

```bash
# Method 1: GUI (Recommended for most users)
# Settings → Privacy & Security → DNS over HTTPS
# Enable → Select NextDNS or AdGuard from dropdown

# Method 2: about:config (Advanced)
about:config → network.trr.mode = 3  # Force DoH, no fallback
about:config → network.trr.uri = "https://dns.nextdns.io/YOUR-PROFILE-ID"

# Method 3: Custom profile with user.js
# Add to Firefox profile's user.js:
network.trr.mode = 3
network.trr.uri = "https://dns.nextdns.io/abc123"
```

## Verification

```bash
# Test DNS blocking is working:
curl -4 https://test.nextdns.io | grep -A5 "NextDNS Connected:"

# Should show:
# NextDNS Connected: ✓
# DoH: Active
# Your profile ID
```
