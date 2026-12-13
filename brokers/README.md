# Data brokers: getting your data removed

Blocking stops *new* data from leaving your devices. Brokers already hold
profiles built from public records, purchases, apps and other brokers. Those
have to be removed by request.

## Where to start

| Where you live | Use |
|---|---|
| United States | **[BADBOOL: Big Ass Data Broker Opt-Out List](https://github.com/yaelwrites/Big-Ass-Data-Broker-Opt-Out-List)** by Yael Grauer. Brokers ranked by priority, with the exact opt-out steps. Start with the ones marked ☠. Track progress with the [opt-out tracker](https://dontcarryanumbrella.github.io/optout-tracker/) BADBOOL recommends. |
| California | [DROP portal](http://consumer.drop.privacy.ca.gov): one free request to 500+ registered brokers (CA Delete Act) |
| EU / EEA / UK | GDPR Art. 17 (erasure) and Art. 21 (objection) requests. Generators: [datarequests.org](https://www.datarequests.org), [My Data Done Right](https://www.mydatadoneright.eu) |
| Search results | Google [Results About You](https://support.google.com/websearch/answer/12719076) |
| Breaches | [Have I Been Pwned](https://haveibeenpwned.com): see which breaches exposed your email address, and get alerts for new ones. Change any password listed there |

## Stop feeding them again

- `trackerdb/brokers.toml` blocks broker data-management and identity-graph
  endpoints (LiveRamp, Adobe Audience Manager, Salesforce DMP) in the
  extension and DNS lists.
- Use email aliases (SimpleLogin, addy.io, Proton Pass) and a separate phone
  number for shops and sign-ups.
- Turn off loyalty-card linking and opt out of "data sharing" in banking and
  phone carrier privacy settings. Carriers sell location and usage data.
