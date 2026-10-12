---
title: "Phone Number & Country Code Pre-fill"
excerpt: "Pre-fill the phone verification step with a default phone number and country in MetaMap's Flutter plugin"
category: 61ae8e8dba577a0010791480
hidden: true
---

## Setup phone pre-fill

To pre-fill the phone verification step of the Metamap plugin, use the
`phoneCountryCode` and `phoneNumber` parameters inside `metadata`. Both are
optional — you can send one or both.

Parameter | Value
--- | ---
`phoneCountryCode` | ISO 3166-1 alpha-2 country code as a `String`, e.g. `"PE"`, `"CL"`, `"MX"`
`phoneNumber` | National phone number as a `String`, digits only (no spaces, dashes, `+` or dialing code), e.g. `"912345678"`

For example, in order to pre-fill Peru as the country and `912345678` as the
phone number, use the code snippet below:

```dart
MetaMapFlutter.showMetaMapFlow(
    clientId: "YOUR_CLIENT_ID",
    flowId: "YOUR_FLOW_ID",
    metadata: {"phoneCountryCode": "PE", "phoneNumber": "912345678"});
```

> 📘 The country is matched by its **ISO code** (`"PE"`), not by its dialing
> code. A value like `"+51"` will not select the country.
