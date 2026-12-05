# Conversion mechanics in and right after mobile onboarding: paywall timing and trials, notification permission, sign-in timing, social proof, referred users (research notes for Stway, as of 4 Dec 2026)

Flags used below: **[VENDOR]** = figure published by a company that sells paywall, push, attribution or referral tooling, so it has a marketing incentive. **[OBS]** = observational or cross-app comparison, not a randomized test. **[SEC]** = secondary summary; I could not open the primary source. **[iOS-only]** = dataset excludes Google Play. Each bullet gives the year and method where the source states them.

---

## 1. Subscription conversion benchmarks (RevenueCat 2025/2026, Adapty, Superwall; categories; Android; LatAm/Brazil)

### Takeaway
Across the largest datasets (RevenueCat 2025: 75k apps; RevenueCat 2026: 115k apps; Adapty 2026: 16k apps plus 30k App Store apps for paywalls), subscription conversion is mostly a day-0 event. About 82–89% of trial starts and about 93% of first purchases happen on install day. Hard paywalls turn about 5x more downloads into payers by day 35 than freemium apps (10.7% vs 2.1% in 2026), but 1-year retention is the same. Longer trials convert better. Android and LatAm sit at the bottom of the distribution: Android D35 download-to-paid is 0.9% vs 2.6% on iOS, the LatAm trial-to-paid median is 25%, and LatAm day-14 revenue per install is about $0.06–0.09 vs $0.39 in North America.

### Cited Findings

**Datasets and methods**
- RevenueCat *State of Subscription Apps* (SOSA) 2026: 115,000+ apps, $16B+ revenue, app-level medians, published around March 2026. The blog summary gives 2025 comparisons but no exact date window — [RevenueCat, "SOSA in 10 minutes" (2026)](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026); [SOSA 2026 landing page](https://www.revenuecat.com/state-of-subscription-apps)
- RevenueCat SOSA 2025: 75,000 subscription apps, $10B+ tracked revenue, iOS and Android, anonymized — [RevenueCat SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- Adapty *State of In-App Subscriptions 2026*: 16,000 apps, $3B subscription revenue, 105,000 paywalls in experiments. Most metrics state no measurement window [VENDOR] — [Adapty 2026 report page](https://adapty.io/state-of-in-app-subscriptions/)
- Adapty *State of Paywalls 2026*: 78,000+ paywalls from 30,000+ **App Store** apps, fiscal year Oct 2025–Sep 2026, first purchases counted within 90 days of install [iOS-only][VENDOR] — [Adapty blog, "What State of Paywalls taught me…" (2026)](https://adapty.io/blog/paywall-optimization-tests/)

**Day-0 concentration**
- 89.4% of all trial starts happen on the day of install. This is SOSA 2026 data, quoted in RevenueCat's Android post of 25 Mar 2026 — [RevenueCat, "The Android paywall conversion gap"](https://www.revenuecat.com/blog/engineering/android-paywall-gap). Adapty's 2026 page shows the same 89.4% "trial starts on Day 0" — [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/). Because the figure is identical in two vendors' reports, one may be quoting the other, so treat it as one data point.
- SOSA 2025: 82% of trial starts occur on install day (stated on the report page) — [RevenueCat SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- 93% of first purchases happen on install day, and 60% of buyers subscribe on their first paywall view. 40% of buyers need more than one view, but 84% of those buy within 24h of the first view. Only 4% of buyers in the typical app come back and buy on a later day [iOS-only][VENDOR] — [Adapty State of Paywalls 2026](https://adapty.io/blog/paywall-optimization-tests/)

**Trial-to-paid by trial length**
- SOSA 2026: trials of 17–32 days have a median trial-to-paid of 42.5%, vs 25.5% for trials of 4 days or less. The share of apps using trials of 4 days or less rose from 42.1% (2025) to 46.5% (2026) — [RevenueCat 2026 summary](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026). RevenueCat's Android post instead says "55% of trials are now 4 days or shorter (up from 42%)" and that only 5% of apps offer 17+ days — [Android paywall gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap). The two may use different denominators (share of apps vs share of trials), but the conflict is unresolved.
- SOSA 2025: 17–32-day trials 45.7% median trial-to-paid vs 26.8% for shorter trials — [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- RevenueCat trial-length study, 28 Sep 2026. Method: 17,000+ apps, Aug 2025–Jul 2026, App Store and Google Play, app-level medians — [RevenueCat, "How long should your free trial be?"](https://www.revenuecat.com/blog/growth/free-trial-length)
  - **Monthly plans, trial-to-paid:** ≤4d 39.6%; 5–9d 45.9%; 10–16d 46.6%; 17–32d 43.7%.
  - **Annual plans, trial-to-paid:** ≤4d 24%; 5–9d 33%; 10–16d 43%; 17–32d 44.6%.
  - **First renewal, monthly:** no trial 49.5%; ≤4d 54.2%; 5–9d 62.8%; 10–16d 72.0%; 17–32d 77.5%.
  - **First renewal, annual:** no trial 26.6%; ≤4d 18.3%; 5–9d 25.3%; 10–16d 36.4%; 17–32d 47.5%.
  - **Region:** for monthly plans, conversion in **Latin America** (and in India/SEA and MEA) peaks with **5–9-day trials**. MEA falls from 38.3% (5–9d) to 27.4% (17–32d).
  - **Category:** the top Education, Health & Fitness and Travel apps favor 5–9-day trials. Health & Fitness monthly converts 46.8% at 5–9d vs 40.4% at 10–16d.
- **Early cancellations:**
  - SOSA 2026: 55.4% of 3-day-trial cancellations happen on Day 0 (about 51% in 2025), and 84% happen between Day 0 and Day 1 — [RevenueCat 2026 summary](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)
  - Adapty: 32% of trials are cancelled within an hour and 44% within 24h. Day-one cancellations are 55% in Europe, 40% in the US and 34% in MEA [iOS-only][VENDOR] — [Adapty State of Paywalls](https://adapty.io/blog/paywall-optimization-tests/)
- **Annual plans:** 35% of annual cancellations happen in month 1 (SOSA 2026) — [RevenueCat 2026 summary](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)

**Hard paywall vs freemium**
- **SOSA 2026:**
  - Median D35 conversion: hard paywall 10.7% vs freemium 2.1% (2025: 12.1% vs 2.1%). The top 10% of hard-paywall apps reach 38.7%.
  - Revenue per install at D60: $3.09 vs $0.38.
  - 1-year retention of yearly subscribers: hard paywall 27% vs freemium 28%, described as "statistically negligible."
  - The article labels the metric inconsistently ("trial-to-paid" in the text, "download-to-paid" in the chart).
  - Sources: [RevenueCat 2026 summary](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026); [Android paywall gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap)
- **SOSA 2025:** D35 download-to-paid 12.11% (hard) vs 2.18% (freemium). Monthly-plan retention 12.8% vs 9.3%. Refund rate 5.8% vs 3.4% — [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- **Freemium keeps converting late:** RevenueCat says "at week six, freemium converts 22.9% of its cohort vs 15.3% for hard paywalls" — [Android paywall gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap). A third-party reading of the same data says about 23% of freemium conversions happen 6+ weeks after download [SEC] — [Airbridge, "Hard paywall vs freemium in 2026"](https://www.airbridge.io/en/blog/hard-paywall-vs-freemium-2026)
- **Causality caveat:** the hard-vs-freemium gap is a cross-app comparison, not an experiment [OBS] — [Product Hunt discussion of the report](https://www.producthunt.com/p/general/to-hard-paywall-or-not-that-is-the-question)
- **Adapty:**
  - 2026 report: "hard paywalls generate 21% higher LTV per subscriber than soft paywalls" (no method stated) [VENDOR] — [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/)
  - Same-app tests: a hard paywall gets 4.7% of viewers to start a trial vs 3.2% for a soft one, while a soft paywall gets more direct purchases (0.75% vs 0.50%). Counting both, hard wins in 57% of apps [iOS-only][VENDOR] — [Adapty State of Paywalls](https://adapty.io/blog/paywall-optimization-tests/)

**Android vs iOS**
- SOSA 2026, from the 25 Mar 2026 post:
  - Median D35 download-to-paid is **Android 0.9% vs iOS 2.6%**, a nearly threefold gap. Trial-to-paid is nearly equal (32.5% vs 32.6%), so the author places the gap at the "funnel entrance" (starting a trial).
  - The author recommends checking that the Play Console default offer actually includes a free-trial phase.
  - The author also says Google Play sends no system trial-end reminder, unlike Apple. This is the author's claim; I did not verify it.
  - Source: [RevenueCat Android paywall gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap)
- **Involuntary (billing-failure) cancellations:** 31% on Google Play (28.2% in 2025) vs 14% on the App Store (15.1%). The article claims Android apps "can almost instantly recover 15–20% of lost revenue" but gives no method — [RevenueCat 2026 summary](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)
- **SOSA 2025:** 60-day revenue per install is $0.38 on the App Store vs $0.14 on Google Play (North America: $0.66 vs $0.35). Intro-offer usage is 17.6% vs 7.3% — [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)

**Categories (Education, Health & Fitness, Lifestyle)**
- **SOSA 2025:**
  - Health & Fitness trial-to-paid median 39.9% (P90 68.3%); H&F D35 download-to-paid P90 12.1%.
  - 60-day revenue per install: H&F median $0.63 (P90 $4.19); Education median $0.40 (P90 $3.13).
  - Refund rates: Education 4.86%, H&F 4.71%, Travel 1.51%.
  - Source: [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- **Adapty 2026:** H&F trial-to-paid 35.0% (highest category), Entertainment 19.1% (lowest). In H&F, annual plans bring 60.6% of revenue and first-renewal retention is 30.3%. Global install-to-trial is 10.9% and trial-to-paid 25.6% [VENDOR] — [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/)
- **Adapty State of Paywalls 2026** [iOS-only][VENDOR] — [Adapty](https://adapty.io/blog/paywall-optimization-tests/)
  - **Education:** conversion 3.28% in the US vs 0.89% in APAC; 63% of Education trials last 4–7 days.
  - Education and H&F have the fewest early cancellations and the highest trial-to-paid.
  - **H&F trial-start rate:** US 5.73%, Europe 2.93%, APAC 2.20%, **LATAM and MEA 1.46%**. H&F trial-to-paid ranges from 19.8% (MEA) to 33.3% (US).
  - **Lifestyle + Utilities:** paywalls shown after the first session bring **48%** of revenue.

**LatAm / Brazil and price**
- **LatAm (SOSA 2025):** median trial-to-paid 25.0%, with top performers at 53.3%. Day-14 revenue per install medians are $0.06–$0.09 for LATAM and India/SEA, vs $0.39 for North America — [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- **Adapty 2026 average weekly subscription prices:** Brazil $7.36, Argentina $7.99, Chile $10.54, Colombia $10.57, Mexico $10.97. Brazil ranks 4th among the fastest-growing app markets [VENDOR] — [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/)
- **Adapty State of Paywalls 2026 (LATAM):** conversion rose 5% from FY24 to FY26; the median annual price is $30.11; weekly plans make up **76%** of LATAM revenue [iOS-only][VENDOR] — [Adapty](https://adapty.io/blog/paywall-optimization-tests/)
- **Adapty 2025:** weekly plans lead in every region (LATAM 60%, MEA 53%) [SEC] — [Adapty, "State of in-app subscriptions 2025 in 10 minutes"](https://adapty.io/blog/state-of-in-app-subscriptions-2025-in-10-minutes/)
- **Price (SOSA 2025, cross-app [OBS]):** — [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
  - Lower-priced apps have higher trial-to-paid: 47.8% vs 28.4% for higher-priced apps.
  - Higher-priced apps have higher download-to-trial (9.8% vs 4.3%) and higher D35 download-to-paid (2.7% vs 1.5%).
  - Monthly-plan 1-year retention: low price 22.5%, mid 16.4%, high 12.2%. Yearly: 53.7% (low) vs 48.3% (high).
  - Overall year-1 retention: yearly 44.1%, monthly 17.0%, weekly 3.4%.
- **Plan mix (Adapty 2026, share of revenue in 2025):** weekly 55.52%, monthly 11.65%, annual 22.51%, one-time 10.32% [VENDOR] — [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/)
- **Lifetime plans:** 14% of apps offer one. Lifetime brings 1% of total subscription revenue, or 5.6% in apps that sell it. It is typically priced at about **1.3× the annual price**, and next to an annual plan it lifted revenue 10–15% in winning tests [iOS-only][VENDOR] — [Adapty State of Paywalls](https://adapty.io/blog/paywall-optimization-tests/)

**Other vendors**
- Superwall (Jordan Morgan, 22 May 2025), with no sample or method given [VENDOR] — [Superwall blog](https://superwall.com/blog/how-we-test-paywalls-at-superwall-and-how-you-can-too)
  - "Many apps see more than 50% of their revenue being captured during onboarding."
  - "On average, we see a 20% lift in revenue using these core components."
- Adapty 2026 also lists "onboarding paywalls without trials: 37.45% conversion, with the lowest long-term value." The metric is not defined on the page, so I treat it as ambiguous [VENDOR] — [Adapty 2026](https://adapty.io/state-of-in-app-subscriptions/)

### Inferences
- **Stway's benchmark row:** Stway is freemium with guest play, so the freemium line is the relevant one: about 2.1% D35 across platforms. The Android median across all models is only 0.9%, and LatAm day-14 revenue per install is roughly one-quarter to one-sixth of North America's ($0.06–0.09 vs $0.39). A realistic Brazil Android freemium download-to-paid is probably well under 1%. No vendor publishes an Android × LatAm × freemium cell, so this is an extrapolation.
- **Why day 0 dominates:** the day-0 concentration is partly mechanical, because most apps show their main offer in onboarding. Freemium apps still have a late tail: roughly 15–23% of conversions arrive 6+ weeks after download.
- **Stway's prices against these benchmarks (my arithmetic):** R$89,90/year is about 24% below 12 × R$9,90 (R$118,80). The lifetime price of R$149,90 is about 1.67× annual, above Adapty's typical 1.3×.

### Gaps
- I did not open the RevenueCat SOSA 2024 report, so no 2024-specific figures are verified here. I also did not open the full 338-page SOSA 2026 PDF, so 2026 medians for Education and Lifestyle are missing.
- I found no Brazil-only install-to-paid or trial-to-paid figure. Adapty's 2026 page says it can be filtered by country, but I could not retrieve Brazil cells.
- I did not cover the Purchasely, Apphud, Business of Apps or Phiture benchmark reports.
- Vendor blogs that came up in search cite Flo's Brazil price localization (Brazil became Flo's 3rd-largest market) and "15–30% more trials from PPP pricing." I could not trace either to a primary source.

---

## 2. Paywall timing and design (onboarding vs after first value vs contextual later; case studies; dismissible vs hard; store policy and law)

### Takeaway
Placement data say the onboarding / day-0 moment is where most subscription revenue starts. In Adapty's data it accounts for 53% of revenue and converts about 4× better per view than later paywalls (iOS-only, observational). A large minority still starts later: 38% overall, and 47–48% for monthly plans and for Lifestyle/Utilities apps. The evidence therefore favours an early, dismissible offer after one value moment plus later contextual offers, not a choice between them.

Transparent trial design has the best-documented ethical lift: in Blinkist's A/B test, a timeline plus a reminder gave +23% trial starts and −55% complaints. Both stores require clear price, renewal and trial terms, an easy cancellation path and no deceptive flows. Brazil's CDC art. 49 gives a 7-day right of withdrawal for distance purchases.

### Cited Findings

**Where conversions happen (placement)**
- Adapty *State of Paywalls 2026* [iOS-only][VENDOR][OBS] — [Adapty](https://adapty.io/blog/paywall-optimization-tests/)
  - Onboarding paywalls convert **0.85% of views vs 0.23%** for later paywalls, about $170 vs $40 per 1,000 views.
  - Onboarding starts **53%** of subscription revenue; subscriptions started after the first session bring **38%**. That later share is **48% in Lifestyle & Utilities**.
  - For monthly plans, **47%** of revenue starts after the first session (weekly 38%, annual 32%).
- Adapty's 16,000+ app dataset as reported by Airbridge: install-to-paid is **1.78% for onboarding + trial vs 0.89% for in-app + trial**. Without a trial it is 0.82% (onboarding) vs 0.76% (in-app) [SEC][VENDOR][OBS] — [Airbridge, "What makes a paywall convert?"](https://www.airbridge.io/en/blog/paywall-conversion-structural-decisions)
- Second offer after a paywall is closed: 96% of apps show nothing. The 4% that show one convert at 0.88× the main paywall, and in 45% of those apps the second offer beats the main one. The typical discount is 38% [iOS-only][VENDOR] — [Adapty](https://adapty.io/blog/paywall-optimization-tests/)
- RevenueCat (Mar 2026) recommends showing the paywall on Day 0 "after one meaningful value moment" — [Android paywall gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap)
- At Mojo, onboarding accounts for about 50% of trial starts [SEC: from search snippet] — [RevenueCat paywall guide](https://www.revenuecat.com/blog/growth/guide-to-mobile-paywalls-subscription-apps)
- Superwall's ">50% of revenue during onboarding" claim (2025) has no sample [VENDOR] — [Superwall](https://superwall.com/blog/how-we-test-paywalls-at-superwall-and-how-you-can-too)

**Case studies**
- **Blinkist transparent trial (A/B test by designer Jaycee Day, published 2021)** — [Growth.design case study #032](https://growth.design/case-studies/trial-paywall-challenge); original write-up [UX Planet, Jaycee Day (2021)](https://uxplanet.org/how-solving-our-biggest-customer-complaint-at-blinkist-led-to-a-23-increase-in-conversion-b60ad514134b) (not opened); [Purchasely summary](https://www.purchasely.com/blog/blinkist-paywall-transformation-revolutionizes-app-user-engagement)
  - User research found the top hesitation was "forgetting to cancel the trial and being charged." 33% of cancellations happened right after the trial started.
  - The winning variant addressed that fear with a trial timeline and an offer to remind the user before the trial ends.
  - Results: **+23% trial sign-ups**, push opt-in **6% → 74%**, customer complaints **−55%**, and fewer in-trial cancellations.
  - Growth.design also calls this a "1,200%" opt-in increase; 6% → 74% is about 1,133%.
- **Blinkist today (Jan 2025)** — [Onboard Me / Wyndo](https://onboardme.substack.com/p/why-most-free-trials-fail-and-how-blinkist-gets-it-right); [Jiho Lim on X](https://x.com/jiholimm/status/1821117171768123583)
  - Blinkist leads with the paid plan and shows the 7-day trial timeline ("Skeptical? Try Blinkist PRO free for 7 days") only when the user hesitates.
  - The timeline runs: today → reminder (about 2 days before the charge) → charge. One description puts the reminder on day 5 and the charge on day 7.
- **Adapty on trial explainers** [iOS-only][VENDOR; winning tests only] — [Adapty](https://adapty.io/blog/paywall-optimization-tests/)
  - Trial explainers raised ARPU **12–36%** in winning tests.
  - 24% of trial paywalls show a timeline; 61% carry a cancellation note.
  - Trial paywalls more often add reassurance near the button than non-trial paywalls (74% vs 37%).
- **Superwall:** a "No Payment Due Now" label "we've seen it work in many cases" (no numbers) [VENDOR] — [Superwall](https://superwall.com/blog/how-we-test-paywalls-at-superwall-and-how-you-can-too)
- **Duolingo Super** (Anmol Tiwari, Sub Club podcast; page undated) — [Sub Club](https://subclub.com/episode/how-clarity-and-personalization-help-drive-duolingos-growth-anmol-tiwari-duolingo)
  - The upsell is "contextual to the onboarding": onboarding asks whether the user wants to learn "with ads or without ads?" and faster or at their own pace. This produced a "significantly higher" uptake and was "one of our biggest wins last year."
  - Brand-new users are "way more likely to convert."
  - The trial went from 14 to 7 days around the end of 2024. Result: more conversions over time (together with limits on repeat trials) and "doubled our experimentation velocity."
  - There is a 3-day "free taste" of Super/Max, framed as a reward after a lesson ("you just earned this"). Trial reminders go out about 2 days before expiry.
  - The CEO says Duolingo is testing 1-month trials and that early results improve both revenue and satisfaction [SEC] — [TIKR](https://www.tikr.com/blog/duolingo-ceo-says-the-app-is-over-and-under-monetized-heres-the-bull-case)
- **Headspace** (Irrational Labs; page undated, screenshots dated Apr 2026; five variants vs control) — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)
  - A personalization quiz plus course matching raised course starts from about **31.25% to 62.97%**. The quiz alone added +7.6 pp.
  - Precommitment (planning when, where and how to meditate) added +7.5% app opens and +4% unique app-open days.
  - There was **no significant difference in active meditation days**.
  - Headspace data show that trial users with more active days convert more.
  - Separately, Headspace reportedly saw a "strong conversion lift" from a 14-day trial on annual plans vs 7 days on monthly (no figures) [SEC] — [RevenueCat 7-day trial post](https://www.revenuecat.com/blog/growth/7-day-trial-subscription-app/)
- **Calm:** prompting for a reminder after the first session is covered in §3 — [Amplitude](https://amplitude.com/blog/calm-increased-retention-amplitude)
- **Noom "plan is ready":** after 100+ quiz screens, the paywall headline reads "Your personalized health plan is ready," with a projected progress curve. No conversion numbers are public [SEC] — [Airbridge, "5 steps before the paywall"](https://www.airbridge.io/en/blog/5-steps-app-onboarding-before-the-paywall). Claims that quiz onboarding lifts trial starts 2–3× are unsourced [VENDOR] — [Built by Foundry](https://www.builtbyfoundry.io/blog/7-creator-app-trends-driving-revenue-2026). I found no public numbers for Fastic or Ladder.

**Dismissible vs hard**
- See the hard-vs-freemium data in §1. Same-app tests show hard paywalls win in 57% of apps (iOS, Adapty), and cross-app 1-year retention is equal.
- Google Play's policy gives "Dismiss button is missing or not clearly visible" as an annotated violation where a subscription isn't required to use the app — [Google Play Subscriptions policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en)

**Store policy**
- **Google Play "Subscriptions" policy** (Play Console Help 9900533, ©2026; no effective date shown) — [Google Play policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en); 2020 announcement — [Android Developers Blog](https://android-developers.googleblog.com/2020/04/building-user-trust-through-more.html)
  - "You must be transparent about your offer." Users "should not have to perform any additional action to review the information."
  - For free trials and intro offers, apps must clearly state the duration, the price, what is included, "how and when a free trial will convert to a paid subscription," and how to cancel.
  - Apps must include "access to an easy-to-use, online method to cancel."
  - Annotated violation examples:
    - monthly subscriptions that don't say they renew and charge every month;
    - **annual subscriptions that most prominently show monthly pricing**;
    - offers that don't explain automatic enrolment after the trial;
    - multi-screen flows that lead users to subscribe by accident;
    - SKU names like "Free Trial" for an auto-recurring charge;
    - offer language and currency not localized to the user's country.
  - "We do not allow apps that subject users to deceptive or manipulative purchase experiences."
  - Refunds: there is no refund for the current billing period, but some users may get a prorated refund "in accordance with applicable law."
- **Apple App Review Guidelines** — [Apple](https://developer.apple.com/app-store/review/guidelines/)
  - 3.1.2(a): a subscription must provide ongoing value; the period must last at least 7 days; free trials are set up in App Store Connect.
  - Users must not have to perform extra tasks to get what they paid for. Apps that "trick users into purchasing a subscription under false pretenses or engage in bait-and-switch" are removed.
  - 3.1.2(c): "Before asking a customer to subscribe, you should clearly describe what the user will get for the price."
  - 3.1.1(a): misleading marketing leads to removal.

**US, EU and Brazil law**
- **US FTC "click-to-cancel":** — [Sidley (Feb 2026)](https://www.sidley.com/en/insights/newsupdates/2026/02/us-ftc-signals-renewed-interest-in-click-to-cancel-rulemaking); [Jones Day (May 2026)](https://www.jonesday.com/en/insights/2026/05/ftc-revives-clicktocancel-rule-new-risks-for-subscription-businesses); [Crowell](https://www.crowell.com/en/insights/client-alerts/clicking-all-the-right-boxes-ftc-moves-to-revive-click-to-cancel-rule-following-eighth-circuit-vacatur); [Churnfree tracker](https://churnfree.com/blog/ftc-click-to-cancel-rule/); [PlainRenew](https://plainrenew.com/guides/is-the-ftc-click-to-cancel-rule-still-in-effect) [SEC: law-firm and tracker summaries]
  - The 2024 amendments were vacated in full by the 8th Circuit on 8 Jul 2025.
  - The earlier rule text was restored effective 12 Feb 2026 (91 FR 6507).
  - An ANPRM was published 13 Mar 2026 (91 FR 12318); comments closed 13 Apr 2026. Trackers report no proposed rule as of Sep–Oct 2026.
  - ROSCA enforcement continues; the FTC cited five negative-option cases since Jan 2025.
- **EU:** — [William Fry](https://www.williamfry.com/knowledge/world-consumer-rights-day-part-3-mandatory-withdrawal-button-coming-june-2026/); [Arnold & Porter (May 2026)](https://www.arnoldporter.com/en/perspectives/advisories/2026/05/eu-withdrawal-button-uk-subscription-rules-and-data-protection-risks-for-us-online-sellers)
  - Directive (EU) 2023/2673 requires a mandatory online "withdrawal function" (button, e.g. "withdraw from the contract here") for distance B2C contracts.
  - It applies from **19 Jun 2026** and must stay available for the whole 14-day withdrawal period.
  - Status of the Digital Fairness Act (trial consent, renewal reminders, cancel button, dark patterns) is **unverified**. Sources say a proposal is due in Q4 2026; one names 11 Nov 2026 [SEC] — [mean.ceo](https://mean.ceo/tpost/digital-fairness-act-saas); [Churnkey](https://churnkey.co/guides/eu-consumer-rights-directive)
- **Brazil:**
  - **CDC art. 49:** the consumer may withdraw within **7 days** of signing, or of receiving the product or service, when the contract is made outside a commercial establishment. Under the parágrafo único, amounts paid must be returned "de imediato, monetariamente atualizados" — [CDC (Planalto)](https://www.planalto.gov.br/ccivil_03/leis/l8078compilado.htm); [Aurum explainer](https://www.aurum.com.br/blog/direito-de-arrependimento/)
  - **Decreto 7.962/2013 (e-commerce):** the supplier must clearly inform how to withdraw. The consumer may withdraw "pela mesma ferramenta utilizada para a contratação," and the supplier must notify the card issuer so the charge is not posted or is reversed — [Decreto 7.962 (Planalto)](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2013/decreto/d7962.htm); [Legale](https://legale.com.br/blog/direito-arrependimento-cdc-7-dias/) [SEC]
  - Educational (non-normative) sources apply art. 49 to subscriptions bought inside phone apps such as streaming — [Jurídico AI](https://juridico.ai/?p=25784); [Jus](https://jus.com.br/artigos/83069/consumidor-arrependimento-apos-compra)
  - One consumer complaint alleges that Google Play refused a 7-day CDC refund on a subscription (anecdotal) — [Reclame Aqui](https://www.reclameaqui.com.br/google-brasil/google-play-nega-reembolso-de-assinatura-abusiva-dentro-do-prazo-de-7-dias-art-49-do-cdc_SYrhnwXu-VRejDfP/)

### Inferences
- **Stway's current gate is late:** showing Plus only on Home after 7 scenes and 2 days means most users never see an offer in the window where, per both vendors, most purchases start. A Bible habit app with monthly plans also resembles the Lifestyle / monthly-plan pattern, where about half of revenue starts after the first session. The data support doing both early and later offers, not choosing between "after the first scene" and "day 3."
- **Blinkist fits Android especially well:** if Google Play indeed sends no system trial-end reminder (RevenueCat's claim), an app-sent reminder fills the gap. It also gives a natural reason to ask for notification permission (Blinkist's opt-in went 6% → 74%).
- **One shared "7":** a 7-day trial, the CDC 7-day withdrawal window and Stway's 7-day commitment line up, so one consistent "7 days" message is possible. This is my inference, not legal advice.
- **"Plan is ready" has limits:** Headspace's result warns that personalization raises *starts* but not necessarily *sustained* behavior.

### Gaps
- I found no public randomized comparison of an onboarding paywall vs an after-first-lesson paywall vs a day-3 contextual paywall. The placement data are cross-app, observational, and largely iOS-only (Adapty).
- I found no primary numbers for Duolingo Super onboarding conversion, Calm or Headspace paywall timing, Noom, Fastic or Ladder.
- Open questions in Brazil: whether art. 49 restarts on each auto-renewal, and how Google Play's refund flow handles CDC claims. Not settled in the sources found.
- Not opened: [Lenny's Newsletter, "How Duolingo reignited user growth"](https://www.lennysnewsletter.com/i/104096876/the-streak-vector); [Sub Club, "How Headspace optimized revenue by gating content"](https://revenuecat.com/blog/growth/podcast-shreya-oswal-keya-patel-headspace).

---

## 3. Notification permission (Android 13+ vs iOS, priming, best moment, effect on retention)

### Takeaway
Since Android 13 turned notifications off by default for new installs, Android opt-in has fallen to about iOS levels. Airship calls the two "near parity"; Batch reports Android falling from 85% to 67% in a year; secondary readings of Airship put 2025 medians at about 53% (Android) vs 49% (iOS).

Google's own guidance is to ask in context, after a user action, once users know the app, with an explanation first. Android permanently suppresses the dialog after a second denial. The best concrete evidence that asking in a value context works comes from Blinkist (opt-in 6% → 74% when the reminder protects the user) and Calm (40% of new users set a reminder when asked after their first session; about 3× retention). Both are company- or vendor-reported. The often-quoted "opted-in users retain 2×" is correlational.

### Cited Findings

**Android 13 mechanics** — [Android docs: notification runtime permission](https://developer.android.com/develop/ui/views/notifications/notification-permission)
- POST_NOTIFICATIONS is a runtime permission on Android 13+. On new installs on 13+, "notifications are off by default."
- An app targeting 13+ "has complete control over when the permission dialog is displayed."
- An app targeting 12L or lower gets the dialog when it creates its first notification channel, usually at startup. One "Don't allow" then blocks further prompts until reinstall.
- Existing apps are pre-granted when the device upgrades its OS.

**Google's best practices** — [same page](https://developer.android.com/develop/ui/views/notifications/notification-permission)
- "Before you ask users to grant any permissions, let them familiarize themselves with your app."
- Trigger the prompt "from a user action," for example tapping an alert bell, following someone, or submitting an order.
- "You might wait until the third or fourth time the user launches your app."
- Request it "in the correct context, so that it's explicitly clear what the notifications are used for… users are more likely to grant the notification permission."

**General runtime-permission rules** — [Android docs: requesting permissions](https://developer.android.com/training/permissions/requesting)
- "Ask for a permission in context, when the user starts to interact with the feature that requires it."
- Show an educational rationale with a cancel option.
- "If the user taps Deny for a specific permission more than once… the user will no longer see the system permissions dialog." This is a permanent denial.
- On denial: "Don't link to system settings in an effort to convince the user," and "persistent nagging to reconsider is not respectful."

**Apple** — [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- 4.5.4: push must not be required for the app to function. Marketing pushes require explicit opt-in consent in the app's UI plus an opt-out.
- 5.1.2(i): an app may not require enabling push to access functionality or content, or to receive compensation.

**Benchmarks**
- **Airship 2026** (681B+ pushes, 3B+ users, 15 verticals, 2025 data): Android and iOS opt-in are now "near parity" because Android 13+ adoption is universal. The page itself gives no medians [VENDOR] — [Airship 2026 benchmark guide](https://www.airship.com/blog/your-guide-to-airships-mobile-app-push-notification-benchmarks-for-2026/)
- **Secondary readings of Airship:** median Android opt-in 71.3% (2023) → 59.5% (2024) → 53.3% (2025); iOS 48.85% (2025) [SEC; I couldn't confirm which page holds which figure] — [MobiLoud](https://www.mobiloud.com/blog/push-notification-opt-in-rate/); [Shno](https://www.shno.co/marketing-statistics/push-notification-statistics)
- **Batch 2025:** Android opt-in fell from 85% to 67% within a year; iOS went from 58% to 56%; the overall average is 61%. The method is not verified, and Batch's client base skews European [VENDOR] — [Batch benchmark](https://batch.com/ressources/etudes/benchmark-notifications-push-crm-mobile)
- Widely repeated figures like 81% (Android) and 51% (iOS) date from 2021, before Android 13, and are obsolete [SEC] — [MobiLoud](https://www.mobiloud.com/blog/push-notification-opt-in-rate/)

**Priming and the moment of asking**
- **Blinkist (A/B test, 2021):** opt-in went from **6% to 74%** when the trial paywall offered to remind the user before the trial ended — [Growth.design](https://growth.design/case-studies/trial-paywall-challenge)
- **Calm** (Amplitude case study, 2016–17) [VENDOR case study] — [Amplitude blog](https://amplitude.com/blog/calm-increased-retention-amplitude); [Amplitude case study](https://www.amplitude.com/case-studies/calm)
  - With the daily reminder buried in Settings, fewer than 1% of users set one. Users who did retained about 3× better (correlational).
  - In an experiment, Calm showed a reminder prompt after the first meditation: **40%** opted in, and they showed the same ~3× retention lift, still visible 12+ weeks later.
- **Vendor claims:** priming lifts opt-in 2–3×; one e-commerce guide claims 38% (cold ask) → 62% (primed). None cites a controlled experiment [VENDOR][unverified] — [Plotline](https://www.plotline.so/blog/how-to-improve-push-notification-opt-in-rates); [Ecosire](https://ecosire.com/blog/push-notification-strategies)
- **Airship:** showing in-app messages to previously opted-out users raised opt-in 14% on average [VENDOR][SEC: from search snippet; PDF host unreachable during research] — [Airship retention report PDF](https://grow.urbanairship.com/rs/313-QPJ-195/images/airship-how-push-notifications-impact-mobile-app-retention-rates.pdf)

**Effect of push on retention**
- **Airship** (undated retention report, as summarized in search) [VENDOR][SEC][unverified] — [Airship PDF](https://grow.urbanairship.com/rs/313-QPJ-195/images/airship-how-push-notifications-impact-mobile-app-retention-rates.pdf)
  - Users who received at least one push had 120% higher retention than users who received none.
  - Opted-in users who received zero pushes retained *worse* than opted-out users. This suggests the value comes from sending useful pushes, not from opt-in status itself.
- **Pushwoosh 2025:** opted-in users are 4× more engaged and 2× as likely to be retained [VENDOR][OBS] — [Pushwoosh](https://www.pushwoosh.com/blog/increase-push-notifications-opt-in/)
- **Duolingo** lists "end-of-day nudges to remind users to complete their lessons" among its retention levers (Q1 2025 shareholder letter; no isolated effect given) — [Duolingo Q1 2025 letter (SEC)](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000098/q1fy25duolingo3-31x25share.htm)

### Inferences
- **Stway's flow already has a context:** the user picks a reminder hour (7h/12h/20h), commits to 7 days, then plays the first scene. Picking the hour is a user action, which is the kind of trigger Google describes. It does come before first value, though; Calm asked after the first session. Which order works better is testable.
- **Protect the system dialog:** a second denial makes it permanent, so Stway's own explanation screen is the reusable asset. The system prompt should fire only after the user actively picks a reminder hour.
- **Planning range:** expect roughly 50–67% Android opt-in (2025 benchmarks). Without the grant, new Android 13+ users get no reminder pushes at all.

### Gaps
- I did not retrieve the OneSignal, Braze or CleverTap 2023–2026 opt-in reports, and I found no Brazil or LatAm-specific opt-in data.
- I found no public controlled experiment isolating the effect of a priming screen on Android 13+.
- I found no public data comparing asking at reminder-time selection vs asking after first value.

---

## 4. Account / sign-in timing (forced sign-up vs guest mode; deferring until value; social login)

### Takeaway
The evidence favours letting people feel value before asking for an account. Moving Duolingo's sign-up "back a few steps" is reported to have lifted DAU about 20%. Apple's guideline 5.1.1(v) requires login-free use when an app has no significant account-based features. Hard numbers on drop-off from forced sign-up in apps are mostly vendor estimates (20–40%); e-commerce checkout data (about 18–24% abandon when forced to register) is a weaker analogue.

### Cited Findings
- **Duolingo:** moving the sign-up screen back a few steps led to about a **20% increase in DAU**. This comes from a co-founder quote in a First Round interview, so it is company-reported — [Taplytics](https://taplytics.com/blog/duolingo-ab-test-onboarding). Duolingo now asks users to save progress after the first lesson [SEC] — [Product Breakdown (Medium)](https://medium.com/product-breakdown/product-breakdown-3-learnings-from-the-duolingo-app-7cb4a2e15cb3)
- **Apple 5.1.1(v):** "If your app doesn't include significant account-based features, let people use it without a login. If your app supports account creation, you must also offer account deletion within the app." — [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- **Apple 4.8:** an app that uses a third-party or social login (e.g. Google Sign-In) for the primary account must also offer an equivalent login service that:
  - limits data collection to name and email,
  - lets users keep their email private,
  - does not collect interactions for advertising without consent.
  - Source: [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- **Apple 3.1.2(a):** a subscription must be "available across all of the user's devices," which in practice requires a restore or account path — [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- **Vendor estimates:** an account wall before value loses 20–40% of users who reached it, and removing a forced step before value moves D1 retention 15–30%. No methodology is given [VENDOR][unverified] — [Chop Dawg](https://www.chopdawg.com/guest-mode-vs-forced-sign-up-what-converts-better/); [vmobify](https://vmobify.com/blog/app-onboarding-best-practices)
- **Friendbase (mobile game):** sign-up-to-play conversion went from 34% to 77.5% in the first 30 days after a redesign. The redesign added Google/Apple SSO, cut registration from 9 to 4 steps, and allowed guest play, so the effect can't be attributed to guest play alone (portfolio case) — [Martin Refi](https://www.martinrefi.com/work/friendbase-conversion)
- **E-commerce analogue:** about 18–24% abandon checkout when forced to create an account (Baymard figures as cited by vendors) [SEC] — [Corbado](https://www.corbado.com/blog/guest-checkout-vs-forced-login); [CheckoutExpert](https://checkoutexpert.com/blog/force-account-creation-before-checkout)

### Inferences
- **Keep guest play:** it matches the Duolingo evidence and Apple 5.1.1(v), which will apply when Stway launches on iOS.
- **When an account becomes worth it:** Google Play ties the purchase itself to the user's Google account. A Stway account becomes valuable when it protects something the user has: streak and progress across devices, restoring Plus or managing family/couple seats, attributing an invite reward, or joining groups and Desafio. This is my inference.

### Gaps
- I found no verified Google One Tap / Credential Manager case-study numbers.
- I found no Brazil-specific data on preferred login methods (Google vs phone/WhatsApp vs email).

---

## 5. Referred users (value and retention; invitee onboarding; deferred deep linking)

### Takeaway
The strongest causal-style evidence is Schmitt, Skiera & Van den Bulte (2011): a German bank, about 10k customers. Referred customers were about **16% more valuable**, with about an **18% lower churn hazard** that did not fade, and a margin advantage that did fade; the €25 reward returned about 60%. App-specific figures for referred-user uplift and for personalized deferred-deep-link onboarding are mostly vendor marketing. Duolingo's Friend Streak is the best app-native evidence for pairing an invitee with the inviter: users with one are 22% more likely to complete their daily lesson, and one-third of DAUs have one.

### Cited Findings
- **Schmitt, Skiera & Van den Bulte (2011), *Journal of Marketing* 75(1):46–59** — [paper PDF (Wharton)](https://faculty.wharton.upenn.edu/wp-content/uploads/2012/04/Schmitt-Skiera-vandenBulte-2011-Referral-Programs-Customer-Value.pdf)
  - **Sample:** all 5,181 customers a leading German bank acquired through its referral program in Jan–Dec 2006, plus a random sample of 4,633 non-referred customers acquired in the same period. Tracked to Sep 2008 (33 months). The referrer reward was a €25 voucher.
  - **Margin:** referred customers had a higher daily contribution margin (+7.6 cents/day ≈ €27.74/year), and the gap eroded over time.
  - **Churn:** about 13% lower hazard unadjusted and about 18% lower after controls [exp(−.198) − 1], with no erosion. 33-month survival was 82.0% vs 79.2%.
  - **Value:** observed value was +€18 raw and +€49 with controls. Six-year expected value was **+€40 (16%)**, which implies an **ROI of about 60%** on the €25 reward. The authors call this conservative because it excludes the roughly €20 lower acquisition cost of referred customers.
  - **Segments:** the advantage was smaller for older and low-margin customers. The authors advise "a selective approach."
- **Van den Bulte, Bayer, Skiera & Schmitt (2018), *Journal of Marketing Research*:** revisits the topic. Referred customers are observed to have higher margins and lower churn than customers from other channels [SEC: from search snippet] — [VdB et al. 2018 PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2017/07/VdB-et-al.-JMR-2018.pdf)
- **Nielsen trust data:**
  - 2015 global survey (about 30,000 online consumers in 60 countries): **83%** completely or somewhat trust recommendations from friends and family, the most trusted source — [Nielsen 2015](https://www.nielsen.com/insights/2015/global-trust-in-advertising-2015)
  - 2021 sell sheets: **88%** (global) and **89%** (US) trust recommendations from people they know most. The question wording differs from 2015, so the two years aren't like-for-like — [Nielsen 2021 US sell sheet](https://develop.nielsen.com/wp-content/uploads/sites/2/2022/02/2021-Nielsen-Trust-In-Advertising-U.S.-sell-sheet.pdf); [Nielsen trust page](https://www.nielsen.com/global-trust-in-advertising)
- **Duolingo Friend Streak** (product blog, 20 Sep 2024, PM Jackson Shuttleworth) — [Duolingo blog](https://blog.duolingo.com/product-lessons-friend-streak/)
  - Users share a streak with up to 5 friends. Learners with at least one Friend Streak are **"22% more likely to complete their daily lesson"**, and the likelihood rises with each extra Friend Streak. This is company-reported, with no experiment described.
  - 57% of users have at least one friend on Duolingo.
  - The team's funnel: eligible → send an invite → keep one shared streak → send more invites → reach 5 → keep them daily. **Sending the first invite is the biggest hurdle**.
- **Duolingo Q4/FY2024 shareholder letter:** one-third of DAUs have a Friend Streak, and DAU/MAU was 34.7% [SEC: attribution from search snippet; file not opened] — [Duolingo IR file](https://investors.duolingo.com/static-files/99006c40-d8cf-41ca-b5b1-c5cb1fa5ba88)
- **Airbnb Referrals 2.0** (engineering blog, Mar 2014) [SEC: Medium returned 403; figures from search snippet] — [Airbnb Engineering, "Hacking word-of-mouth"](https://medium.com/airbnb-engineering/hacking-word-of-mouth-making-referrals-work-for-airbnb-46468e7790a6)
  - The relaunch added personalized referral codes and URLs and mobile support.
  - Both sides got a **$25 travel credit once the invitee completed a first trip** (double-sided reward).
  - The team says its changes raised referral sign-ups and bookings **by over 300% per day**.
  - A secondary 2014 report says bookings rose 25% in some markets [SEC] — [Mention Me](https://www.mention-me.com/blog/en/en/airbnbs-refer-a-friend-programme)
- **Dropbox:** secondary sources disagree. They report 100k → 4M users in 15 months, a 59–60% cut in acquisition cost, and a reward of either 250MB or 500MB [SEC] — [GrowSurf](https://growsurf.com/statistics/mobile-app-referral-statistics/)
- **App referral claims:** referred users have "25% higher LTV," "D1 retention 42% vs 28%," "37% higher retention," or "AppsFlyer: 25% higher retention / 10% higher LTV." These come from aggregator pages with no traceable primary study [VENDOR][unverified] — [GrowSurf](https://growsurf.com/statistics/mobile-app-referral-statistics/); [Review42](https://resources.review42.com/referral-marketing-statistics/)
- **Deferred deep linking:**
  - AppsFlyer's product page claims +10% engagement in the first 7 days, +25% re-install rate and a "100%" D7 retention increase, with no method or baseline [VENDOR] — [AppsFlyer](https://www.appsflyer.com/products/deep-linking/deferred-deep-linking/)
  - A deep-link vendor's blog claims a personalized welcome raises referral conversion 40–60% vs generic onboarding, and that automatic attribution can double or triple referral conversion [VENDOR][unverified] — [Tolinku](https://tolinku.com/blog/deferred-deep-linking-for-onboarding/)
  - Moburst, as cited by Airbridge: deep links +51% conversion vs standard links [VENDOR][SEC] — [Airbridge](https://www.airbridge.io/en/blog/deep-linking-app-store-conversion)
  - I found no Branch or Adjust published lift study.

### Inferences
- **Why the bank result may transfer:** the bank study's mechanism is better fit plus a social tie to the referrer, giving a retention gap that persists. That plausibly fits a habit app where the invite is a joint commitment ("uma semana caminhando comigo"), but nobody has shown it transfers.
- **Where the value shows up:** in the bank study the margin advantage fades while the retention advantage persists. Reward and measurement should therefore focus on invitee retention and subscription, not first-day activity. Stway's current rule (reward when the invitee subscribes) matches Airbnb's "after first trip" trigger. Airbnb rewarded both sides; Stway currently rewards only the referrer.
- **Stway's likely bottleneck:** Duolingo found the first invite is the hardest step. Stway's lever is probably getting the first invite sent, not optimizing users who already invite a lot.

### Gaps
- I found no primary numbers for Uber or Cash App invitee onboarding and no Duolingo Friends Quests impact figures.
- I found no public A/B test of showing the inviter's name or photo on the invitee's first screen vs a generic first screen.
- I found no Brazil-specific referral data.

---

## 6. Social proof in onboarding (ratings, user counts, testimonials)

### Takeaway
Evidence is thin and almost all vendor-reported. Adapty says social proof lifted conversion 10–30% in its *winning* visual tests, and 27% of top paywalls use it. Claims for bundles of personalization, social proof and a value demo are +15–25%. Trust surveys suggest the most persuasive proof is a recommendation from someone the user knows (83–89%). The risks are deceptive or unverifiable claims under store policy and consumer law, and lost credibility.

### Cited Findings
- **Adapty State of Paywalls 2026:** 27% of the top-100 iOS paywalls show social proof. Social proof lifted conversion **10–30% in winning visual tests**, with no sample sizes and winning tests only, so survivorship bias applies [iOS-only][VENDOR] — [Adapty](https://adapty.io/blog/paywall-optimization-tests/)
- A long-scroll paywall with testimonials, feature explanations and an FAQ reportedly doubled trial starts vs a minimal single screen. This bundles several changes and is attributed to a book [SEC] — [Airbridge](https://www.airbridge.io/en/blog/paywall-conversion-structural-decisions)
- Superwall aggregate data, as cited by ASOHack: a personalization screen, a social-proof moment and a value demonstration before the paywall raise trial starts 15–25%. This also bundles several steps [VENDOR][SEC] — [ASOHack](https://asohack.com/blog/7-day-trial-paywall-conversion-data-2025)
- Superwall's own blog shows a hypothetical paywall with reviews and Apple accolades but reports no measured result — [Superwall](https://superwall.com/blog/how-we-test-paywalls-at-superwall-and-how-you-can-too)
- One vendor recommends combining a big user count, one specific testimonial and press logos [VENDOR] — [Botsi](https://www.botsi.com/blog/13-onboarding-principles-high-converting-apps)
- Trust in people the user knows is 83% (2015) and 88–89% (2021) — see §5 — [Nielsen 2015](https://www.nielsen.com/insights/2015/global-trust-in-advertising-2015)
- **Policy constraints:**
  - Apple 3.2.2(x): apps "must not force users to rate the app, review the app… in order to access functionality" — [Apple](https://developer.apple.com/app-store/review/guidelines/)
  - Google Play: subscription benefits must be truthful, and deceptive or manipulative purchase experiences are banned — [Google Play policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en)

### Inferences
- **For invitees:** the inviter is the social proof, and it is the one form the trust data rank highest.
- **For organic users:** only verifiable signals are low-risk, such as Stway's real Google Play rating or a true count of readers or scenes completed. Their effect on Stway's conversion is unknown and probably modest.

### Gaps
- I found no independent (non-vendor) randomized evidence that isolates user counts, ratings or testimonials in app onboarding.
- I did not verify Brazil-specific rules on testimonials and performance claims (CDC arts. 36–37 on misleading advertising; the CONAR self-regulation code) or the US FTC rule on fake reviews and testimonials.

---

## 7. Implications for Stway

### Takeaway
The data point to:
- an earlier, dismissible, transparent Peregrino+ offer on day 0, right after the first scene, kept alongside later contextual offers;
- a notification ask tied to the user choosing a reminder hour;
- guest-first play with accounts requested only when they protect something the user has;
- a first-run flow for invitees built around the inviter and a shared 7-day streak.

Most of the numbers behind these points are vendor-reported and observational, often iOS-only, so each change should be A/B tested on Android with holdouts. Judge the tests on revenue per install and D30 retention, not on trial starts.

### Inferences (implications, each with its evidence)
1. **Show Peregrino+ on day 0, right after the first scene, as a dismissible offer. Keep later contextual offers too, such as day 3 or completing the 7-day commitment.** Today's gate (Home, after 7 scenes and 2 days) misses the window where 82–89% of trial starts ([RevenueCat Android gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap); [SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)) and 93% of first purchases happen. Onboarding paywalls convert about 4× better per view, though later paywalls still bring 38% of revenue (47–48% for monthly plans and Lifestyle) ([Adapty, iOS](https://adapty.io/blog/paywall-optimization-tests/)). Freemium conversions keep arriving into week 6+ ([RevenueCat](https://www.revenuecat.com/blog/engineering/android-paywall-gap)). RevenueCat explicitly recommends "Day 0, after one meaningful value moment." So the open "first scene or day 3" decision is best answered with "both, tested."
2. **If Stway adds a free trial, make it about 7 days and fully transparent.** Show a dated timeline, "nothing charged today," and an app-sent reminder about 2 days before the charge.
   - Blinkist's A/B test gave +23% trial starts, −55% complaints and opt-in 6% → 74% ([Growth.design](https://growth.design/case-studies/trial-paywall-challenge)). Adapty saw trial explainers add 12–36% ARPU in winning tests ([Adapty](https://adapty.io/blog/paywall-optimization-tests/)).
   - Monthly-plan conversion in LatAm peaks with 5–9-day trials, and trials of 4 days or less do worst ([RevenueCat trial length, Sep 2026](https://www.revenuecat.com/blog/growth/free-trial-length)). Duolingo went from 14 to 7 days and saw more conversions over time ([Sub Club](https://subclub.com/episode/how-clarity-and-personalization-help-drive-duolingos-growth-anmol-tiwari-duolingo)).
   - Google Play reportedly sends no system trial-end reminder ([RevenueCat](https://www.revenuecat.com/blog/engineering/android-paywall-gap)). Play also requires disclosing when the trial converts and how to cancel ([Play policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en)).
   - A 7-day trial lines up with the 7-day commitment and with the CDC 7-day withdrawal window.
3. **Don't read the "hard paywall converts 5×" stat as a reason to wall Stway's content.** It is a cross-app comparison, and 1-year retention is the same: 27% hard vs 28% freemium ([RevenueCat 2026](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)). Guest play is Stway's acquisition engine. Where Plus is optional, Google Play requires a clearly visible dismiss option ([Play policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en)).
4. **Diagnose the Android funnel at the entrance.** Android D35 download-to-paid is about one-third of iOS (0.9% vs 2.6%), while trial-to-paid is equal (32.5% vs 32.6%) ([RevenueCat Android gap](https://www.revenuecat.com/blog/engineering/android-paywall-gap)). So the main levers are how many users *see* an offer and whether the Play Console offer is configured correctly, including the trial phase. Billing failures cause 31% of Google Play cancellations, so payment-issue recovery messaging is worth building ([RevenueCat 2026](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026)).
5. **Price display and expectations in Brazil.** Make R$89,90/ano the headline annual price, not a per-month equivalent: making monthly pricing most prominent on an annual plan is a listed Play violation ([Play policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en)). Plan for LatAm-level results: trial-to-paid median 25% and day-14 revenue per install of about $0.06–0.09 vs $0.39 in North America ([SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)). Lifetime plans typically cost about 1.3× annual and earn 5.6% of revenue in apps that sell them ([Adapty](https://adapty.io/blog/paywall-optimization-tests/)). Stway's lifetime price is about 1.67× annual (my calculation).
6. **Fire the Android notification dialog only when the user chooses a reminder hour, after Stway's own one-line explanation, and never at launch.** Google tells developers to request permission from a user action, in context, after users get to know the app. A second denial is permanent, and nagging users or sending them to Settings is discouraged ([Android docs](https://developer.android.com/develop/ui/views/notifications/notification-permission); [requesting permissions](https://developer.android.com/training/permissions/requesting)). Calm got 40% of new users to set a reminder when asked *after the first session*, with about 3× retention ([Amplitude](https://amplitude.com/blog/calm-increased-retention-amplitude)). So test the current "before the first scene" placement against "after the first scene." Expect roughly 50–67% Android opt-in ([Batch](https://batch.com/ressources/etudes/benchmark-notifications-push-crm-mobile); [Airship](https://www.airship.com/blog/your-guide-to-airships-mobile-app-push-notification-benchmarks-for-2026/)).
7. **Stay guest-first and ask for an account only when it protects something.** Good moments are saving the streak across devices, restoring Plus or managing family/couple seats, receiving or attributing an invite reward, or joining groups or Desafio. Duolingo's later sign-up lifted DAU about 20% ([Taplytics](https://taplytics.com/blog/duolingo-ab-test-onboarding)). For iOS, Apple 5.1.1(v) requires login-free use, and 4.8 requires a privacy-preserving equivalent (e.g. Sign in with Apple) if Google login is offered ([Apple](https://developer.apple.com/app-store/review/guidelines/)).
8. **Give invitees a different first run built around the inviter.** Use the deep link / Install Referrer data to show the inviter's name (and photo if available), make the "gotcha" question the first interaction, and start a two-person 7-day streak automatically.
   - Friend Streak users are 22% more likely to complete the daily lesson, and one-third of Duolingo DAUs have one ([Duolingo](https://blog.duolingo.com/product-lessons-friend-streak/)).
   - Recommendations from known people are the most trusted source, at 83–89% ([Nielsen](https://www.nielsen.com/insights/2015/global-trust-in-advertising-2015)).
   - Referred customers' retention advantage persists, at about 18% lower churn hazard and about 16% higher value ([Schmitt et al. 2011](https://faculty.wharton.upenn.edu/wp-content/uploads/2012/04/Schmitt-Skiera-vandenBulte-2011-Referral-Programs-Customer-Value.pdf)).
   - Airbnb paired personalized links with a reward for *both* sides, which Stway lacks today since only the referrer earns a Plus month ([Airbnb Eng.](https://medium.com/airbnb-engineering/hacking-word-of-mouth-making-referrals-work-for-airbnb-46468e7790a6)).
   - Treat the lift claims for personalized deep-link onboarding (40–60%, 2–3×) as vendor-only and test them yourself ([Tolinku](https://tolinku.com/blog/deferred-deep-linking-for-onboarding/); [AppsFlyer](https://www.appsflyer.com/products/deep-linking/deferred-deep-linking/)).
9. **Use social proof sparingly and keep it true.** For invitees, the friend is the proof. For organic users, use only verifiable signals such as the real Play rating or true counts. Expected lift is uncertain (10–30% in Adapty's *winning* tests only) ([Adapty](https://adapty.io/blog/paywall-optimization-tests/)), and both stores ban deceptive purchase flows and forced ratings ([Play](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en); [Apple 3.2.2(x)](https://developer.apple.com/app-store/review/guidelines/)).
10. **Build consumer-law trust into the offer for Brazil.**
    - Show price, renewal period, trial end date and cancellation path on the offer, and include an in-app cancel route ([Play policy](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en)).
    - Honour 7-day withdrawal refunds (CDC art. 49 + Decreto 7.962: withdrawal through the same channel, card charge reversed) ([CDC](https://www.planalto.gov.br/ccivil_03/leis/l8078compilado.htm); [Decreto 7.962](https://www.planalto.gov.br/ccivil_03/_ato2011-2014/2013/decreto/d7962.htm)).
    - Google Play's automated refund flow may refuse such requests ([Reclame Aqui](https://www.reclameaqui.com.br/google-brasil/google-play-nega-reembolso-de-assinatura-abusiva-dentro-do-prazo-de-7-dias-art-49-do-cdc_SYrhnwXu-VRejDfP/)), so it may be worth handling refunds directly from the developer side. That is my inference.
    - At Blinkist, transparency cut complaints 55%. The US click-to-cancel rule (vacated, now back at the ANPRM stage) and the EU withdrawal button (in force since 19 Jun 2026) matter only if Stway sells in those markets.

### Gaps
- Stway's own baselines are needed to size any of this: Android opt-in rate, day-0 offer view → purchase, conversion of invitees vs organic users, and complaint/refund rates. No public benchmark exists for Android × Brazil × freemium × Bible/religion category.
- Every number for placement, priming, personalized deep links and social proof above is vendor-reported or observational. Run holdout tests before relying on any lift figure.
