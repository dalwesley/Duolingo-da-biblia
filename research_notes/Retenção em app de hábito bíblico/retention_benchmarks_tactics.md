# Mobile app retention benchmarks (D1/D7/D30) and first-session / first-week tactics, for STWAY (Brazilian gamified Bible app, Android-first)

Context to keep in mind: STWAY sees D1 ~36% and D7 ~33% on ~21 users. Its D7 means "played a scene on any day from 7 to 13 after the first scene". That is a window (bracket) metric counted from first *activity*. Most industry benchmarks below are "classic day-N": active on exactly day N, counted from *install*. The two are not directly comparable (see Q1 inferences and Q5).

Research limits: several primary pages returned HTTP 429/403 (Adjust blog, Business of Apps, tiinside, Adjust LATAM blog), and Amplitude's education benchmark page returned 404. Some figures below come from search-result excerpts of those primary sources, not full-page reads. Each one is flagged.

---

## Q1. Benchmarks D1/D7/D30 by category, platform and region (definitions noted)

### Takeaway
Global, classic day-N, install-based retention clusters around D1 ~25-26%, D7 ~8-13%, D30 ~4-7%. Health & Fitness and Education sit near or slightly below the overall median, and Brazil/LATAM sits below global. No source publishes a "Religion/Faith" category. STWAY's D1 of 36% looks like a "strong performer" (~P75) number, but its D7 of 33% is a window metric counted from activation, so it cannot be set against classic D7 benchmarks (8-15%).

### Cited Findings

**Overall / cross-category (classic day-N, install-based)**
- Adjust cross-platform: ~26% D1, ~13% D7, ~7% D30. iOS: 27% D1, 14% D7, 11% D14, 8% D30. From search excerpts of [Adjust – What makes a good retention rate](https://www.adjust.com/blog/what-makes-a-good-retention-rate/); the full page was rate-limited (429) and could not be verified.
- UXCam 2026 compilation table (methodology: AppsFlyer State of App Marketing 2025 full-year data as baseline, cross-checked with Adjust 2026 and Sensor Tower 2026; "strong performer" ≈ P75, "median" = P50) — [UXCam mobile app retention benchmarks](https://uxcam.com/blog/mobile-app-retention-benchmarks.md):
  - Overall: D1 30-40% (P75) / 25% (median); D7 10-15% / 8%; D30 5-8% / 4%
  - Health & Fitness: D1 35-45% / 25%; D7 15-22% / 10%; D30 8-12% / 5%
  - Gaming: D1 40-50% / 32%; D7 12-18% / 8%; D30 5-8% / 3%
  - Social: D1 50-60% / 40%; D7 25-30% / 18%; D30 15-20% / 12%
  - Productivity: D1 40-50% / 30%; D7 22-28% / 15%; D30 12-18% / 8%
  - Streaming & Media: D1 45-55% / 35%; D7 20-28% / 15%; D30 10-15% / 7%
  - Ecommerce: D1 25-30% / 18%; D7 8-12% / 5%; D30 3-6% / 2%
  - The page has **no** Education, Lifestyle, Books/Reference, or Android-vs-iOS tables and does not attribute each row to a single source, so treat it as a compilation.
- Education: one compilation (attributed to OneSignal data) lists Education D1 27.5%, D7 17.76%, D30 8.02%, with Entertainment at 28.4/18.15/8.46 and Business at 25.38/16.85/6.94 — [GetStream retention guide](https://getstream.io/blog/user-retention/). Business of Apps instead says Education D30 is ~2%, "one of the lowest rates across all app sectors" (search excerpt; the page returned 403) — [Business of Apps education benchmarks](https://www.businessofapps.com/?p=98187). **These conflict by about 4x on D30.** OneSignal-type data likely covers apps with push SDKs that already engage users, while Business of Apps likely uses MMP install-based data.
- Health & Fitness, another compilation (citing Sendbird): D1 ~20-27%, D7 ~7%, D30 ~3% (search excerpt via [UXCam](https://uxcam.com/blog/mobile-app-retention-benchmarks/)). This is lower than the UXCam median table above.
- Pushwoosh 2025: iOS average D7 6.89%, D30 3.10% — [Pushwoosh retention benchmarks](https://pushwoosh.com/blog/increase-user-retention-rate). This is markedly lower than Adjust's figures and shows how much the method (per-app averaging, thresholds) moves the numbers.
- AppsFlyer 2025 retention report (2024 data): D1 and D3 fell year over year while D14/D30 stayed stable. Android D30 by country: Japan 4.15%, UK 2.73% (no Brazil figure in the excerpt) — [AppsFlyer 2025 app retention benchmarks](https://appsflyer.com/?p=453529) (search excerpt; the report index page had no tables).

**Games (relevant to trivia/quiz mechanics)**
- GameAnalytics 2026 summary: top 25% of mobile games have D1 just above 30%, top 10% ~40%. Median D7 just under 4%, top 25% D7 ~6-7% — [GameDevReports: GameAnalytics benchmarks 2026](https://gamedevreports.substack.com/p/gameanalytics-mobile-and-pc-game).
- GameAnalytics Q1 2024 medians (all markets): D1 22.91%, D7 4.2%, D28 0.85% — [GameDevReports: GameAnalytics Q1'24](https://gamedevreports.substack.com/p/gameanalytics-benchmarks-in-mobile).
- Puzzle games show the highest D7 of all genres, and Board/Card/Puzzle have the highest short- and long-term retention (2025) — [GameDevReports: GameAnalytics 2025](https://gamedevreports.substack.com/p/gameanalytics-mobile-gaming-benchmarks).
- Older genre data (2019, dated): top Trivia/Word/Puzzle titles reached D7 15-25%. Classic genres (Board, Card, Word) had D28 up to 10% for the best titles, with a median of ~6-7% — [Game World Observer: GameAnalytics 2019](https://gameworldobserver.com/2019/07/01/gameanalytics-benchmark-stats). Hypercasual analysis: best trivia titles ~50% D1, and word games led D7 at 23% — [PocketGamer.biz GameAnalytics H1 2019](https://www.pocketgamer.biz/data-and-research/71692/five-key-takeaways-gameanalytics-h1-2019-mobile-benchmark-report/entry/2/).

**Android-specific, long-run shape**
- Quettra (Android only, >125M devices, Jan-May 2015, excluding apps <10k installs): the average app keeps 23.42% of users at D3, 9.55% at D30, 3.97% at D90 ("loses 77% of DAU in 3 days, 90% by 30"). The top 10 apps had D1 74.67%, D7 67.39%, D30 59.80%, D90 50.87%. The D1→D30 *shape* of top apps is similar; they just start higher — [Andrew Chen: losing 80% of mobile users is normal](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/). (Dated, but Android-specific.)

**Religion / Faith category**
- I found no published D1/D7/D30 benchmark for a Religion/Faith/Bible category from Adjust, AppsFlyer, Amplitude, GameAnalytics, Statista (public excerpts) or Business of Apps. The YouVersion material is company-reported engagement, not retention curves (see Q4).

### Inferences
- **Definition mismatch is the biggest issue for STWAY's D7.** Its D7 = "any scene on days 7-13" is a 7-day *bracket*, closer to "week-2 retention" than classic D7. Bracket retention is mechanically much higher than exact-day retention, because a user only needs to show up on one of 7 days. Benchmarks for classic D7 (8-15% P50-P75) therefore cannot be compared with STWAY's 33%. The closest comparable framings are Amplitude-style "week 1/week 2 retention" or "unbounded" retention.
- **Denominator mismatch inflates STWAY further.** STWAY counts from first scene (already activated users). MMP benchmarks count from install, including people who never open or never finish onboarding. If STWAY's installs-to-first-scene conversion is, say, 70%, the install-based D1 would be about 36% × 0.7 ≈ 25%, which is median.
- **Sample bias:** 21 early users are likely organic, friends/church or invite-driven, and these retain far better than paid or broad installs. Expect the numbers to fall as acquisition scales.
- To compare against benchmarks, STWAY should *also* compute classic D1/D7/D30 (active exactly on day N) from install. The reasonable reference band for a gamified habit/learning app is then: D1 25% (median) to 35-45% (strong); D7 8-10% (median) to 15-22% (strong); D30 4-5% (median) to 8-12% (strong).

### Gaps
- No Religion/Faith category benchmark exists in any accessible source.
- Lifestyle and Books/Reference category D1/D7/D30 from a primary source (Adjust/AppsFlyer full tables, Statista's paywalled "Android retention by category 2024" — [Statista](https://www.statista.com/statistics/1497465/android-apps-retention-rate-by-category)) could not be read.
- The Adjust benchmark page with category splits (Education, Health & Fitness, etc.) was rate-limited, so per-category Adjust numbers are unverified.
- The Mixpanel and Sensor Tower 2023-2026 category retention numbers were not retrieved.

---

## Q2. Amplitude "7% D7 / top quartile", and week-1 → long-term retention (smile / flattening curves)

### Takeaway
Amplitude's 2025 Product Benchmark Report (>2,600 companies, web and mobile mixed) says 7% of a cohort returning on day 7 puts a product in the top 25% for "activation". 69% of top day-7 performers were also top 3-month performers, so week-1 retention is the best early predictor of long-term retention. Amplitude's own benchmark page gives different percentiles, so the "7%" figure is approximate.

### Cited Findings
- "If at least 7% of the original cohort returns on day seven, the product has crossed into the top 25% for activation performance." 69% of top day-7 performers were also top 3-month performers. For half of all products, >98% of new users were inactive at two weeks. Day-14 activation for P90 products is ~9%. Enterprise D7: top 10% 12.4% vs median 2.1%. Dataset: >2,600 companies, 2025 Product Benchmark Report — [Amplitude: the 7% retention rule](https://amplitude.com/blog/7-percent-retention-rule).
- Amplitude Labs' benchmark page shows a different distribution: weekly activation P50 0.45%, P75 4.40%, P90 9.51%. By that table, 7% is between P75 and P90 — [Amplitude Labs product-performance benchmarks](https://amplitude.com/benchmarks/product-performance) (search excerpt; labels may differ from the blog).
- The same report found no meaningful relationship between acquisition quartile and retention quartile: growing top-of-funnel does not predict retention — [Amplitude 7% rule / 2025 report](https://amplitude.com/blog/7-percent-retention-rule).
- Amplitude's recommended tactics: find the early behaviour most correlated with long-term retention via cohorts, cut time-to-value, split week 1 into activation checkpoints, use progressive disclosure, personalize onboarding by intent, limit early decisions, give immediate feedback — [Amplitude](https://amplitude.com/blog/7-percent-retention-rule).
- Andrew Chen: retention "decays at a predictable half-life", early retention predicts later retention, and "if D1 is 10% the problem is likely the product itself", not A/B tweaks or notifications — [Andrew Chen: why retention is so hard](https://andrewchen.substack.com/p/lessons-learned-from-staring-at-thousands). His illustrative funnel was ~40% next day / 20% next week / 10% at 30 days (illustrative, not a measured benchmark; often quoted as a "40-20-10 rule").
- Quettra/Andrew Chen: users decide which apps to drop within the "critical first 3-7 day period". The best lever is the first few days, especially the first visit. "We miss you" emails do not bend the curve much — [Andrew Chen](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/).
- Lenny Rachitsky's 6-month retention bars (practitioner survey of ~20 growth leaders plus public data): consumer social ~25% good / ~45% great; consumer transactional ~30% / ~50%; consumer SaaS ~40% / ~70%. "Retained" = still active at 6 months — [Lenny's Newsletter: what is good retention](https://www.lennysnewsletter.com/p/what-is-good-retention-issue-29).
- a16z: the more users who reach the "aha" moment on d0, the more come back on d1. Social-app benchmarks use DAU/MAU and weekly retention — [a16z: how to benchmark your social app](https://a16z.com/2023/03/03/how-to-benchmark-your-social-app/).

### Inferences
- Amplitude's 7% is classic exact-day D7, measured over all digital products including web and B2B, so it is a low bar for a consumer habit app. For a mobile gamified daily app, the UXCam/AppsFlyer-derived mobile figures (D7 P75 15-22%) are the better yardstick.
- What matters for STWAY is whether the curve **flattens** (D30 ≈ D60 ≈ D90 in absolute terms). Its D7 bracket of 33% says nothing yet about flattening. It should track cohort curves to D30/D60 and look for an asymptote. Lenny's 6-month bars (25% for social-like products) are a fair "PMF" target for a habit app, measured as "active in month 6".
- A "smile curve" (retention rising again later, through resurrection) is described in practitioner literature, but I did not retrieve a primary source with data for it in this pass.

### Gaps
- The full Amplitude 2025 report (methodology, industry splits for education/media/consumer) was not read. Only the blog and benchmark-page excerpts were.
- No retrieved source quantifies a "smile curve" for consumer apps.

---

## Q3. Brazil / LATAM specifics: retention level, Android dominance, notification opt-in on Android 13+

### Takeaway
Brazil retains *worse* than global and sits at the bottom of LATAM in Adjust's data. D1 is similar to global, but the drop by D7/D30 is steeper. iOS retains better than Android in Brazil, and STWAY is Android-first. Android 13+ requires a runtime notification permission, and average Android opt-in fell from ~85% to ~67% after it.

### Cited Findings
- Adjust (Sept 2024, cross-platform, top-3 apps per vertical combination): Brazil had the lowest retention in LATAM, D1 18.4% falling to D30 1.5%, against a global average of D1 19.1% and D30 2.5%. The headline says "lowest in the world", but the body supports "lowest in the region" — [TI Inside citing Adjust](https://tiinside.com.br/en/18/09/2024/Brazil-has-the-lowest-retention-rate-in-apps-in-the-world/) (search excerpt; the page returned 403).
- Adjust LATAM App Trends 2026 (data Jan 2024–Mar 2026): LATAM D1 ~26%, about the same as global. By D7 retention is ~5% in most markets, with Brazil at 4%. Brazil D14 ~2%, LATAM D30 ~1%. Vertical: finance D1 ~11% LATAM (Brazil 10%); shopping D30 Brazil 3% vs ~2% regional — [Adjust LATAM app trends 2026](https://www.adjust.com/blog/latam-app-trends-2026/) and [PDF mirror](https://investgame.net/wp-content/uploads/2026/06/2026-06-22-latam-app-trends-spotlight-report-2026_wp.pdf) (search excerpts; the blog returned 429). *Note: the D7 4% / D30 1% figures are far below Adjust's global averages, which suggests a different method, such as averaging across many small apps or including gaming. Treat them as directional.*
- AppsFlyer LatAm finance report: Brazil Android D30 3.6%, and iOS kept a higher share of users at D1/D7/D30 in Argentina, Brazil and Mexico — [AppsFlyer State of Finance for Marketers – LatAm 2026](https://www.appsflyer.com/resources/reports/finance-marketers-latam-report/) (search excerpt).
- Brazil: 183M internet users, 86.2% penetration (2025) — [DataReportal Digital 2025: Brazil](https://datareportal.com/reports/digital-2025-brazil).
- Android 13+: notifications are **off by default for new installs**, and the app must request POST_NOTIFICATIONS. Google advises asking in context (for example after a user action) and says users are more likely to grant it when the reason is explained. Apps installed before the OS upgrade are pre-granted — [Android Developers: notification runtime permission](https://developer.android.com/guide/topics/ui/notifiers/notification-permission).
- Batch benchmark: average Android opt-in fell from 85% to 67% within a year of Android 13 aligning with Apple's consent model — [Batch push benchmark](https://batch.com/blog/case-studies/benchmark-notifications-push-crm-mobile) (via search excerpt).
- Pushwoosh 2024 research: Android 13 opt-in was still higher than the iOS average in most categories studied (ecommerce the exception). The 2025 range across industries/platforms is 23-92% — [Pushwoosh: Android 13 opt-in rates research](https://pushwoosh.com/blog/android-13-opt-in-rates-research).
- Airship 2025 (secondary summary): median opt-in for retail apps ~49.95% Android vs 43.5% iPhone; food & drink ~57.7% and travel ~60.4% on Android — [Airship 2025 push benchmarks PDF](https://growth.airship.com/rs/313-QPJ-195/images/Airship-2025-Push-Notification-Benchmarks-EN.pdf?version=0) / [Airship 2026 benchmarks](https://www.airship.com/mobile-app-push-notification-benchmarks-for-2026/) (figures via a secondary summary; not verified in the PDF).

### Inferences
- Benchmark STWAY against Brazil/LATAM numbers as well as global. A Brazilian Android app matching global median D7/D30 is already above its local peers.
- Given the ~67% average Android opt-in and lower figures for apps that ask on first launch, a habit app whose second session depends on a daily reminder loses a third or more of its reminder reach if it asks badly. Opt-in rate by build should be a tracked KPI.
- Brazil's Android share (not retrieved here; StatCounter typically shows ~80%) means the device mix will pull retention toward the lower Android figures.

### Gaps
- No Brazil-specific notification opt-in figure for Android 13+.
- No current Brazil Android vs iOS market-share figure was retrieved in this pass.
- No Brazil-specific category retention for Education/Lifestyle/Games was found.

---

## Q4. First-session and first-week tactics with evidence

### Takeaway
The evidence consistently points to the first visit and days 1-7 as the main leverage point. The tactics with the best support are: reach the core value moment fast (time-to-value), a clear daily habit unit with a visible streak that is protected by a well-timed reminder, contextual (not first-launch) notification permission requests, a light commitment (goal/time), and a social tie. Controlled public evidence is thin outside Duolingo's own reports; most tactic evidence comes from vendors or practitioners.

### Cited Findings

**Activation / "aha" and time-to-value**
- Amplitude: find the early behaviour that best predicts long-term retention through cohort analysis, measure time-to-value, remove steps that do not contribute, split week 1 into activation checkpoints, show users how to complete a task instead of explaining features, limit early decisions — [Amplitude](https://amplitude.com/blog/7-percent-retention-rule).
- a16z: more users reaching "aha" on d0 means more d1 returners — [a16z](https://a16z.com/2023/03/03/how-to-benchmark-your-social-app/).
- Andrew Chen/Quettra: the best way to bend the curve is the first few days, especially the first visit, through activation, not notification spam — [Andrew Chen](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/).
- (The "Facebook 7 friends in 10 days" activation metric is widely cited in growth literature, but I did not retrieve a primary source for it in this pass. Use it as an illustration of the *form* of an activation metric — X actions in Y days — not as a verified fact.)

**Streaks, daily goal, reminders (Duolingo, closest analogue)**
- Duolingo's own blog: decoupling the daily goal from the streak raised D14 retention by +3.3% (relative), daily active learners +1%, and the share of daily learners on a streak +10.5% within 20 days. A later change raised learners on a 7+ day streak by >40% — [Duolingo blog: improving the streak](https://blog.duolingo.com/improving-the-streak).
- Jorge Mazal (ex-Duolingo CPO) on Lenny's Newsletter. DAU grew 4.5x in 4 years. The biggest lever was CURR (current-user retention rate), with "a gigantic impact on DAU", ~5x the second-best metric. CURR rose 21% over 4 years and cut daily churn of best users by >40%. Leaderboards: +17% learning time, highly engaged learners tripled, statistically significant D1 and D7 gains. The streak-saver notification was "the first big streak win". Users on 7+ day streaks went from a small share to over half of DAU. Notifications: "protect the channel"; raising volume needed CEO approval; gains came from timing, templates, copy, localization and a bandit algorithm. Duolingo deliberately deprioritized new-user retention in favour of CURR. An earlier gamification attempt was "completely neutral" — [Lenny's Newsletter: How Duolingo reignited user growth](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth).

**Notification permission timing**
- Android: ask in context, and explain the reason because users are more likely to grant it then — [Android Developers](https://developer.android.com/guide/topics/ui/notifiers/notification-permission).
- OneSignal: opt-in depends more on *when/how* you ask than on the system prompt. Ask after a value moment (for example completing onboarding), using a soft pre-prompt. Claims timing/copy changes routinely shift opt-in by tens of points (vendor claim, no data published) — [OneSignal docs: prompt for push permissions](https://documentation.onesignal.com/docs/en/prompt-for-push-permissions.md).
- Practitioner anecdote: a day-one system prompt produced <20% opt-in, attributed to timing. Recommends instrumenting the soft-ask and the OS prompt separately — [DEV: Flutter push permission timing](https://dev.to/ianjasperrr/flutter-push-notification-permission-timing-ux-patterns-that-protect-opt-in-rates-1an5); [DEV: when to ask for push permission](https://dev.to/pykero/when-to-ask-for-push-notification-permission-and-when-not-to-42a3). (Single anecdotes, no controlled study found.)

**Bible-app analogue (YouVersion; company-reported, no retention curves)**
- YouVersion data: shorter plans (4-5 days) have higher completion rates. Having even one friend in the app makes a user "16% more likely to stay engaged" (no methodology) — [K-LOVE on YouVersion](https://www.klove.com/news/faith/how-to-stick-with-bible-reading-commitment-as-2022-gets-underway-29304).
- YouVersion added a consecutive-days (streak) counter. The founder framed it as making it easier to do what users came to do — [Christianity Today](https://www.christianitytoday.com/?p=27022).
- 2021: 1.4 billion plan days completed. Mon-Sat engagement was up 24% versus pre-pandemic — [YouVersion 2021 press release](https://prnewswire.com/news-releases/youversion-reveals-2021-verse-of-the-year-and-bible-app-trends-301434951.html).
- Nir Eyal describes YouVersion's daily plans and notifications as habit-forming design (no retention metrics). Its first desktop prototype had low retention — [Nir Eyal: The Bible App](https://www.nirandfar.com/the-app-of-god-getting-100-million-downloads-is-more-psychology-than-miracles/).
- Sunday seasonality: 18.2M people engaged and >798k installs on Sunday Jan 5 (2025) — [CBN](https://cbn.com/news/us/youversion-bible-app-breaks-record-single-day-downloads).

**WhatsApp / re-engagement in Brazil**
- WhatsApp reaches ~99% of Brazilian internet users (~147M; Statista estimate cited by Canaltech) — [Canaltech](https://canaltech.com.br/apps/o-que-os-brasileiros-mais-fazem-no-whatsapp-segundo-pesquisa/). Another source says 169M users — [Hyperleap](https://hyperleap.ai/blog/whatsapp-business-statistics-2026).
- WhatsApp open rates: vendor claims of 90-98% (opted-in) versus ~21.5% for email — [Hyperleap](https://hyperleap.ai/blog/whatsapp-business-statistics-2026); [Aurora Inbox](https://www.aurorainbox.com/en/2026/03/01/whatsapp-business-2025-statistics/?tab=suite). Meta case studies: Sem Parar 65% open rate — [WhatsApp Business: Sem Parar](https://whatsappbusiness.com/resources/success-stories/sem-parar/). Blip client base averaged 69.48% — [ABES](https://abes.org.br/en/?p=110097). One blog says 12-20%, which conflicts with these — [Everything PR](https://everything-pr.com/email-marketing-brazil). **The evidence is vendor-heavy and inconsistent.**
- Andrew Chen: "We Miss You" re-engagement emails are unlikely to bend the curve significantly — [Andrew Chen](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/).

### Inferences (applied to STWAY)
- **Define one activation metric now**, for example "completed first scene and came back for a 2nd scene within 48h", or "3 scenes on 3 different days in the first 7 days". Then test which one best predicts D30 once the data exists. The 1/3 "one-and-done" group is exactly the users who never reach a second session, so the **second-session trigger** is the highest-leverage target.
- **First session:** get the user into the first scene with minimal setup. End it with a clear "tomorrow" hook: next scene preview, streak day 1 shown, a light commitment ("what time do you usually pray/read?"). Then ask for notification permission at that value moment with a soft pre-prompt that explains the reminder. This matches Android guidance and the OneSignal/Duolingo practice of time + copy + context over volume.
- **Day-1 reminder** at the user-chosen time, plus a streak-protect reminder: Duolingo's first big streak win was the streak-saver notification. Keep volume low ("protect the channel").
- **Social tie** (YouVersion: one friend → +16% engagement; Duolingo leaderboards → D1/D7 gains). STWAY's Desafio/groups/invite features are the matching levers. Inviting a friend in week 1 is a plausible activation candidate.
- **Short first goal:** YouVersion's 4-5 day plans complete best, so a 5- or 7-day starter path with a visible end may beat open-ended progress.
- **WhatsApp** suits *user-initiated* sharing (invite links, Desafio results) and opted-in reminders. Automated outbound re-engagement in Brazil needs opt-in and WhatsApp Business API cost, and the evidence for re-engaging churned users is weak.
- **Widgets:** I found no retrieved evidence on home-screen widgets and retention. Leave as untested.

### Gaps
- No controlled public study quantifies the lift from notification-permission timing, "pick a time" commitments, or widgets on retention.
- No primary source retrieved for "Facebook 7 friends in 10 days".
- No public YouVersion retention curve (D1/D7/D30).
- No credible Brazil-specific WhatsApp re-engagement retention study (only open-rate claims).

---

## Q5. Analyzing retention with small samples (CIs, cohort sizes, leading indicators)

### Takeaway
With n≈21, STWAY's D1 (36%) and D7 (33%) have 95% confidence intervals roughly 17-57%. They are consistent with anything from "below median" to "top decile", so they cannot be judged yet. About 80 users per cohort gives ±10pp, ~320 gives ±5pp, and detecting a 10pp lift in an A/B test needs ~356 users per arm.

### Cited Findings / computed values
(The numbers below were computed with the standard Wilson score interval and the two-proportion sample-size formula, α=0.05 and power 0.8. These are standard statistics, not taken from a web source.)
- 7/21 (33.3%): 95% Wilson CI **17.2%–54.6%**
- 8/21 (38.1%): 95% CI **20.8%–59.1%**
- 30/100 (30%): 21.9%–39.6%; 60/200: 24.1%–36.7%; 150/500: 26.1%–34.2%
- Users needed to estimate a ~30% rate to within ±10pp: **81**; ±5pp: **323**; ±3pp: **897**
- A/B test 30% vs 40% (10pp lift): **~356 per arm**; 30% vs 35% (5pp lift): **~1,377 per arm**
- Adjust recommends tracking days 1, 3, 7, 14, 28 and 30, and checking for vertical-specific critical days — [Adjust user retention guide](https://adjust.com/resources/guides/user-retention) (search excerpt).
- Amplitude: early (D7/week-1) performance predicts 3-month performance (69% overlap among top performers), so early indicators are valid proxies — [Amplitude](https://amplitude.com/blog/7-percent-retention-rule).
- Duolingo's model uses state-based rates (new, current, resurrected, at-risk users, with CURR the strongest DAU lever), which can be estimated from fewer users than long-horizon cohorts — [Lenny's Newsletter: Duolingo](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth).

### Inferences
- **Do not draw conclusions from the current 21 users.** Report the CIs next to the point estimates in the admin dashboard.
- **Pool cohorts** (weekly cohorts merged into monthly) until each comparison has ≥80-100 users. Prefer faster, higher-frequency indicators:
  - **D1 (exact day)** and **"returned within 48h"**: the second-session rate is the direct inverse of the one-and-done share.
  - **Days active in first 7 days** (distribution 1…7): more informative per user than a binary D7, and lets you see whether the "1 day only" bucket shrinks.
  - **Scenes in first session / first-session completion**, and **notification opt-in rate**.
- Compute **both** the current bracket D7 (days 7-13) **and** classic exact-day D7/D30 from install. That allows honest benchmark comparison and avoids overstating results to the founder or investors.
- With these sample sizes, avoid split A/B tests for small effects. Use sequential before/after comparisons by build (with CIs) and only test large expected changes (≥10pp) until volume grows.
- Segment by acquisition source (invite/Desafio link versus store organic) as early as possible. Early invited users likely inflate retention.

### Gaps
- I did not retrieve a published source on recommended minimum cohort sizes for mobile retention benchmarking. The sizes above are derived from standard binomial statistics.
