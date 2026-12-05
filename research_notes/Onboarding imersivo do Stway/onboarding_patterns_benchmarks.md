# Mobile onboarding: activation, early-retention benchmarks, and the measured effect of onboarding patterns (research notes, as of 4 Dec 2026)

Reliability tags used below: **[primary]** company or author first-hand, with method; **[vendor]** analytics/monetization vendor data or customer story (method partly disclosed, commercial interest); **[secondary]** aggregator/blog repeating others; **[unverified]** single secondary source, could not confirm. Every number gives its year. The web-search budget ran out near the end of this session, so a few items stayed unverified (listed in Gaps).

---

## 1. Early retention benchmarks (2023–2026) and how much churn happens in the first session and first days

### Takeaway
Most loss happens on day 0–1. In the classic Quettra dataset (2015, Android), the average app keeps 29% of installers on D1, 17% on D7 and about 10% on D30. Top apps differ mostly by a much higher D1 (75% vs 29%), not by a gentler D1→D30 slope. The 2024–2026 data say the same: about 25% D1 and about 4% D30 at the median, with education among the weakest D30 categories. Brazil and LatAm sit below global (Adjust 2025: LatAm D1 16%, D7 about 5% with Brazil at 4%, D30 about 1%). Subscription decisions are also made on Day 0: about 80–90% of trial starts and 55% of trial cancellations happen that day.

### Cited Findings
**Classic baseline (older data, still the most-cited)**
- Quettra data published by Andrew Chen (June 2015): 125M+ Android devices, five months from 1 Jan 2015, apps with more than 10k installs, Google and pre-installed apps excluded, 5,160 apps in tiers. The **average app** is active for 29.17% of installers on D1, 23.42% on D3, 17.28% on D7, 13.11% on D14, 9.55% on D30, 6.82% on D60 and 3.97% on D90. That is the source of "77% of DAUs lost within the first 3 days" and "90% within 30 days". **Top 10 apps**: D1 74.67%, D7 67.39%, D30 59.80%, D90 50.87%. **"Next 5,000" apps**: D1 34.31%, D30 13.62%. Caveat stated in the post: a "lost" DAU may still use the app weekly or monthly. Android only. — [Andrew Chen / Quettra, 2015](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/) [primary]
- Quotes from the same post. Chen: "the best way to bend the retention curve is to target the first few days of usage", and the long-term numbers are "hard to budge, no matter how many reminder emails you send". Ankit Jain (Quettra, ex-Google Play): "The key to success is to get the users hooked during that critical first 3-7 day period." — [Andrew Chen, 2015](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/)

**All-apps benchmarks, 2024–2026**
- Adjust's retention guide (undated) puts global D1 retention at 26%, with D30 "stabilizing" at about 4–6% depending on region. — [Adjust user-retention guide](https://adjust.com/resources/guides/user-retention) [vendor; seen via search summary]
- AppsFlyer data for Q3 2024, as reported via Business of Apps: iOS about 24% D1 and 3.7% D30; Android about 21% D1 and 2.1% D30. Getstream lists Android at 20.3% D1, 5.6% D7 and 2.1% D30. — [Phiture](https://phiture.com/mobilegrowthstack/managing-retention-rate-benchmarks-and-expectations/); [Getstream](https://getstream.io/blog/app-retention-guide) [secondary]
- A UXCam compilation (updated Oct 2026) uses AppsFlyer *State of App Marketing 2025* as its baseline and checks it against Adjust *Mobile App Trends 2026*. It does not attribute individual numbers. Medians (p50) / "strong" (about p75):
  - All categories: D1 25% / 30–40%, D7 8% / 10–15%, D30 4% / 5–8%.
  - **Health & fitness**: D1 25% / 35–45%, D7 10% / 15–22%, D30 5% / 8–12%.
  - Social: D1 40%, D7 18%, D30 12%. Productivity: 30% / 15% / 8%. Streaming & media: 35% / 15% / 7%. Gaming: 32% / 8% / 3% (all medians).
  - There is no education row. — [UXCam benchmarks](https://uxcam.com/blog/mobile-app-retention-benchmarks/) [secondary]
- **Education** sources conflict:
  - Business of Apps: education D30 is about 2%, "one of the lowest rates across all app sectors". — [Business of Apps – Education benchmarks](https://www.businessofapps.com/?p=98187) [secondary]
  - Getstream, mixing OneSignal 2024 and Adjust 2025 data: education D1 27.5%, D7 17.76%, D30 8.02%. — [Getstream](https://getstream.io/blog/user-retention/) [secondary]
  - The gap probably comes from different datasets and definitions (OneSignal only covers apps using its push SDK).
- Amplitude *2025 Product Benchmark Report* (blog of 30 Sep 2025; "over 2,600 companies"):
  - "When at least 7% of your original cohort of users return on day seven" a product is in the **top 25% for activation**.
  - "69% of top day seven performers were also top three-month performers."
  - "For half of all products in our analysis, over 98% of new users are no longer active at the two-week mark."
  - These findings are correlational. — [Amplitude, 2025](https://amplitude.com/blog/7-percent-retention-rule) [vendor]
- Amplitude's benchmarks page (year not confirmed): Day-7 activation median 1.95%, p75 5.59%, p90 12.38%; 3-month retention median 3.11%, p75 8.19%, p90 17.58%. This does not match the "7% = top quartile" rule. — [Amplitude Labs benchmarks](https://amplitude.com/benchmarks/product-performance) [vendor; seen via search summary]

**Brazil / Latin America**
- Adjust *Mobile app trends spotlight: LATAM 2026* (data Jan 2024–Mar 2026; Adjust-tracked apps):
  - 2025, all apps: **D1 16% across LatAm**; D7 "around 5%" with **Brazil at the lower end (4%)**; D14 about 3% with **Brazil at 2%**; D30 "around 1% across LATAM".
  - Brazil sessions grew 29% year on year in Q1 2026. Average session length went from 12.93 min (2025) to 14.62 min (Q1 2026).
  - Verticals covered: finance, shopping, gaming, utilities and social. No education or health & fitness. — [Adjust LATAM 2026 (PDF mirror)](https://investgame.net/news/pdf/2026-06-22-latam-app-trends-spotlight-report-2026_wp/); [Adjust LATAM app trends page](https://www.adjust.com/pt/resources/ebooks/latam-app-trends/) [vendor]
- TI Inside (18 Sep 2024), citing Adjust: Brazil had "the lowest retention rate in apps in the world", with D1 18.4% and D30 1.5%, against a global 19.1% D1 and 2.5% D30. — [TI Inside, 2024](https://tiinside.com.br/en/18/09/2024/Brazil-has-the-lowest-retention-rate-in-apps-in-the-world/) [secondary]
- AppsFlyer *State of Finance for Marketers – LatAm 2026*: Android D30 for finance apps is 3.6% in Brazil and 2.3% in Mexico. iOS retains better than Android at D1, D7 and D30 in Argentina, Brazil and Mexico. — [AppsFlyer, 2026](https://www.appsflyer.com/resources/reports/finance-marketers-latam-report/) [vendor; via search summary]
- Adapty *State of Onboarding 2026* (data Nov 2025–Oct 2026):
  - Brazil **completes onboarding at 86.4%**, and LatAm and SE Asia at about 90%, against 70.0% in the US.
  - Yet Brazil earns **$0.26 per onboarding open**, against a $0.37 median and $0.56 in the US. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/) [vendor]
- RevenueCat *State of Subscription Apps 2025*: LatAm median trial-to-paid is **25.0%** (top performers 53.3%), and LatAm/RoW show more conversions in week 6 or later. — [RevenueCat SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025) [vendor]
- Bible/religion context (no retention data):
  - Sensor Tower's Brazil iOS top-5 reference apps for Q4 2025 include Bible Path, at about 87K weekly downloads in Nov 2025. — [Sensor Tower BR Q4 2025](https://sensortower.com/blog/2025-q4-ios-top-5-reference-apps-revenue-br-60772727241bc16eb8784bc8)
  - YouVersion in Brazil: 84.9K–141.9K weekly downloads (Q1 2024). — [Sensor Tower BR Q1 2024](https://sensortower.com/blog/2024-q1-unified-top-5-books%20and%20reference-units-br-605cf8b2241bc16eb8cac5ae)
  - Hallow (estimate): about 280K downloads/month and about $40M net revenue in 2025. — [Appfigures](https://appfigures.com/resources/insights/hallow-lent-surge-prayer-app-revenue) [vendor estimates]

**First session and Day 0 concentration**
- Adapty 2026, median app:
  - The **first onboarding screen loses 10.2% of sessions**, "five times any later screen". From screen 3 on, each screen loses 1.5% or less.
  - Median completion is 79.4% of opens, and 91% eventually finish.
  - 94.7% of completers see a paywall within a day, against 1.2% of those who leave early. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/) [vendor]
- AppsFlyer *App uninstall report – 2025 edition* (Android, top 40 markets, Aug–Sep 2024):
  - The uninstall rate is **highest on day 1**. "The main problem is on day 1 and then also during week 1."
  - The 30-day Android uninstall rate was about 46.1% in 2024, against 46.9% in 2023. This figure comes from secondary sources. — [AppsFlyer uninstall report](https://www.appsflyer.com/resources/reports/app-uninstall-benchmarks-report/) [vendor; via search summary]
- RevenueCat SOSA 2025 (75K+ apps, $10B+): **82% of trial starts happen on install day**. Other RevenueCat texts say 80%, and Adapty says 90%. — [RevenueCat SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025); [Adapty blog](https://adapty.io/blog/subscription-app-success-2026/) [vendor]
- RevenueCat (19 Mar 2026; 115K+ apps, $16B+):
  - **55% of all trial cancellations happen on Day 0**, and about 84% of 3-day-trial cancellations happen by Day 1.
  - The first month accounts for 35% of annual-plan cancellations. — [RevenueCat 2026 benchmarks](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026/) [vendor]

### Inferences
- In Quettra's table the absolute D1→D30 drop is similar across tiers: top 10 apps lose 74.67 − 59.80 ≈ 15 pp, and the average app loses 29.17 − 9.55 ≈ 20 pp. The tiers mostly differ at **D1**, so the first session and first day are the main lever. In relative terms the top apps do keep a much larger share of D1 users (about 80% vs about 33%).
- For a pt-BR, Android-first app, the 2025 Brazil baselines (D7 about 4%, D14 about 2%) are below "global" figures. Global medians would set targets that are too high, and LatAm numbers would make modest gains look like failures if read against US data.
- Brazilians finish onboarding (86%) but pay less per open ($0.26). In Brazil, the bottleneck is probably value perception and price after onboarding more than completing the flow itself.
- Benchmarks are not comparable across vendors. They differ in definition ("active on day N" vs "returned on day 7"), dataset (paid vs organic installs, SDK customers) and platform. Stway should benchmark classic Android Dn, split organic and paid.

### Gaps
- AppsFlyer's 2025 retention-benchmarks page returned 404, so no primary 2025/26 category table for education, health & fitness, lifestyle or books/reference was retrieved. The category numbers above are secondary.
- No public retention benchmark exists for religion or Bible apps (YouVersion, Hallow, Glorify) in any source found.
- Not covered: Mixpanel benchmark reports and Sensor Tower *State of Mobile 2025/2026* retention data. Adjust's blog returned HTTP 429.

---

## 2. How leading products define and measure activation, the "aha moment" and time-to-value

### Takeaway
Activation means the first experience of core value, reached within a set time window. Teams usually find it by comparing the early behaviour of retained and churned cohorts (Facebook's "7 friends in 10 days"), then confirm it with experiments. For B2C freemium apps the milestone is small and cheap, such as one meditation session or one logged meal. Survey benchmarks put average activation at 34% (median 25%), and Amplitude treats "7% of a cohort returning on day 7" as top-quartile. The famous "magic numbers" come from correlations and are rarely backed by primary sources.

### Cited Findings
- **Facebook**: Chamath Palihapitiya, talking about Facebook's growth team, said the "keystone" was to "get any individual to seven friends in 10 days". It came from comparing cohorts that became engaged with those that did not. A commentator notes the exact numbers "weren't sacred": what mattered was a cause-and-effect hypothesis. — [TechCrunch, 13 Jan 2013](https://techcrunch.com/2013/01/13/chamath-palihapitiya-on-growth-hacking-and-how-to-create-a-sustainable-user-acquisition-engine); [25iq, 2017](https://25iq.com/2017/02/10/a-dozen-lessons-on-growth) [secondary reporting of a talk]
- **Slack**: "organizations that sent 2,000 messages had a 93% likelihood of continuing to use Slack". The only source found is a secondary case study, not a primary Slack disclosure. — [ideaplan.io](https://www.ideaplan.io/case-studies/slack-product-led-growth) [unverified]
- **Duolingo**:
  - The activation event sits inside onboarding: the user takes a lesson before signing up (details in §3a). — [First Round Review, 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) [primary interview]
  - Its growth model tracks **NURR** ("the chance a user comes back this week if they were new to the product last week"), **CURR** (users active in each of the past two weeks) and **RURR** (reactivated users).
  - In a simulation moving each rate 2% per quarter for three years, CURR had "5 times the impact of the second-best metric" on DAU. Duolingo then deliberately deprioritized new-user retention in favour of CURR. — [Jorge Mazal, Lenny's Newsletter, 28 Feb 2023](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth) [primary]
- **Activation rate benchmarks**: Lenny Rachitsky and Yuriy Timen (Oct 2022) surveyed 500+ products.
  - Average activation was **34%**, median **25%**. SaaS average 36%, median 30%.
  - B2C freemium is highest because its milestones are low-friction, "such as starting a meditation session or logging a meal".
  - Definition used: users who reach the milestone ÷ users who completed signup. The 60th percentile counts as "good" and the 80th as "great". — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/what-is-a-good-activation-rate) [survey; self-reported]
- **Reforge's "three moments" of activation** (secondary summaries; the original is paywalled):
  - Setup → Aha → Habit. Setup is "necessary but not sufficient". Aha is when "the user experiences the core value prop for the first time". Habit comes from repeating the aha.
  - Usually measured as "[X]% of new users [perform action] within [timeframe]". — [echai.ventures summary](https://echai.ventures/startingup/r/define-your-aha-moment--bc-r209); [Reforge "Activation's three moments" notes](https://hq-raydata-co.pages.dev/vault/06-reference/2026-04-03-activations-three-moments/) [secondary]
- **Amplitude (2025)**: use the day-7 return as an activation proxy, and "Measure how long it takes users to reach their activation moment", i.e. time to value. — [Amplitude, 2025](https://amplitude.com/blog/7-percent-retention-rule) [vendor]
- **Andrew Chen (2015)**: activation should have "both a qualitative goal and quantitative checks". His examples are writing a first blog post, importing an address book for social apps, or creating a project and adding coworkers. — [Andrew Chen, 2015](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/)
- **RevenueCat (Mar 2026)**, opinion with no method: "if users don't reach an 'aha!' moment within the first 60 minutes, the subscriber is already gone". It recommends treating onboarding as the primary retention mechanism. — [RevenueCat 2026](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026/) [vendor opinion]
- **Duolingo (2020)**: early on, lowering barriers to a daily habit matters more than how much users learn each day, because "we can't teach people if they stop using Duolingo". — [Duolingo blog, 2020](https://blog.duolingo.com/improving-the-streak/)

### Inferences
- Stway's natural "aha" candidate is **finishing the first ~3-minute scene in session 1**. It is the same kind of low-friction milestone as "start a meditation session". A natural "habit" candidate is some count of scene-days in the first week. Both are hypotheses for Stway to validate on its own cohorts, the same way Facebook found its number. They are not established thresholds.
- Duolingo's CURR result applies to a mature product. A young app like Stway gets most of its DAU from new users, so NURR and D1 are the right focus now.

### Gaps
- No primary source found for Slack's 2,000-messages figure, and the original Reforge text was not reached.
- No published benchmark exists for time-to-first-value in consumer mobile apps. Amplitude's time-to-value blog was not fetched.

---

## 3. Measured effect of specific onboarding patterns

### Takeaway
The strongest evidence supports doing the core activity first and asking later. Duolingo's delayed sign-up added about 20% DAU, and NN/g and a CHI study found up-front tutorials useless for simple products. Long quiz-led onboarding is a **trade-off**, not a free win. It costs completion and trial starts per open (89.7% vs 62.8% completion), yet goes with higher-value payers. In a controlled test (Everlove), removing the "problem" questions raised completion by 8.6 pp but lowered trial starts at the paywall, for roughly zero net effect. Goal screens can hurt: Duolingo found that demanding goals got in the way of habit. Progress bars help only when early progress feels fast. Skip buttons have no direct A/B evidence.

### Cited Findings

**3a. Delayed sign-up / lazy registration / gradual engagement**
- Duolingo, per Gina Gotthilf (VP Growth), *First Round Review*, 17 Jul 2017:
  - Letting users try a lesson before signing up ("moving the sign-up screen back a few steps") gave "**about a 20% increase in DAUs**".
  - Soft walls (optional sign-up with "Later") "moved the needle", for example replacing a big red "Discard my progress" button with a subtle "Later".
  - A hard wall after several lessons performs "significantly worse" without soft walls priming it first.
  - Refining the soft/hard walls later "yielded an **8.2% increase in DAUs**".
  - A "You signed up" badge had no effect and was dropped, because signing up "isn't an achievement that instills pride". — [FRR, 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) [primary interview]
- A conflicting secondary claim says the change caused a "20% jump in next-day retention" from a 12% baseline in 2012. The primary source says DAU. — [Strivecloud](https://www.strivecloud.io/blog/gamification-examples-boost-user-retention-duolingo) [unverified]
- Duolingo's flow "begins with the product and ends with optional account creation", and users with prior knowledge can take a placement test. — [Appcues GoodUX teardown](https://goodux.appcues.com/blog/duolingo-user-onboarding) [qualitative]
- Luke Wroblewski, "Sign Up Forms Must Die" (*A List Apart* #255, 2008):
  - "Gradual engagement" lets people use the service first and treats sign-up as an outcome.
  - Splitting a form across pages is not gradual engagement. — [A List Apart](https://alistapart.com/article/signupforms); [LukeW slides, 2010](https://static.lukew.com/SignUpForms_10052010.pdf)
  - Twitter's 2010 sign-up redesign **added one more screen** and conversions rose 29%. — [UIE: "Gradual Engagement Boosts Twitter Sign-Ups by 29%"](https://articles.centercentre.com/?p=223) [secondary report]

**3b. Personalization questionnaires ("long onboarding": Noom, BetterMe, Flo, Fabulous, Headspace and similar)**
- How common they are:
  - Mobbin (13 Jul 2026, updated 1 Dec 2026; 1,460 flows from 986 apps; every screen counted, permissions included): the mean is 25 screens, ranging from 3 to 187.
  - Median screens: Finance 35, **Health & Fitness 32.5, Education 25, Lifestyle 22.5**.
  - 23.4% of apps personalize. 22% show a paywall during onboarding, including 46.4% in H&F and 45.9% in Education.
  - "71% of apps that paywall during onboarding never ask the user anything about themselves."
  - Mobbin itself warns that the data "shows what onboarding flows look like, not how they perform". — [Mobbin, 2026](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows.md) [descriptive]
- Adapty, design audit of the top 50 US apps per category (2026):
  - 52% personalize (88% in H&F, 10% in Utilities). Screen prevalence: quiz 46%, "building your plan" 34% (**about 70% in H&F and Education**), feature carousel 54%, permission warm-up 39%.
  - 33% of apps with a quiz never play the answers back.
  - 9% of paywalls show the user's name, goal or date. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/) [vendor]
- Outcomes by flow length, Adapty (Nov 2025–Oct 2026, medians computed app by app):

  | Metric | 1–5 screens | 11+ screens | 21+ screens |
  |---|---|---|---|
  | Completion | 89.7% | – | 62.8% |
  | Trial starts per open | 4.95% | 2.1–2.8% | – |
  | Paid subscriptions per open | 1.20% | – | 2.33% |
  | Revenue per open | $0.36 | – | **$1.39 (~4x)** |
  | Trial-to-paid | 19.7% | ~30% | – |
  | Day-1 trial cancellations | 59.8% | 36–41% | – |
  | Subscriber value | $28 | – | $49 |

  Adapty states this is "**Not causal**" and is driven by quiz-led H&F and Education flows. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/) [vendor]
- **Everlove A/B test** (couples app; RevenueCat blog, 19 Nov 2026; about 24,000 users). The 28-step control was compared with a 19-step version that removed the "**problems in your relationship**" and "About You" questions:
  - Completion: 78.10% → **86.70%** (+8.6 pp, strong).
  - Paywall reach: 74.26% → 83.92%.
  - Trial starts among paywall viewers: 3.83% → **3.13%** (−0.70 pp, strong).
  - Paid conversion of registered users: 3.35% → 3.11% (not significant).
  - LTV per registered user: +36.9% (p = 0.093, weak).
  - The authors' reading: the short flow wins the top of the funnel, while the longer flow "built enough commitment" to lift trial starts. The net was flat. The right length "depends on where a specific funnel is leaking". — [RevenueCat / Everlove, 2026](https://www.revenuecat.com/blog/growth/everlove-onboarding-experiment/) [vendor-hosted A/B; method disclosed]
- **Headspace × Irrational Labs × Purchasely** (published 2026): five onboarding variants against a control.
  - A short quiz creating "perceived fit" raised course starts from **31.25% to 62.97%**, and beat a "default to Basics" arm with no questions by **+7.6 pp** (significant).
  - But **no significant difference in active meditation days**.
  - The matching logic over-recommended sleep content, even though stress and anxiety were the most common answers.
  - Lessons: "it is easier to be wrong than right" when trying to beat strong beginner content, and habit needs design across the whole experience, not just onboarding. — [Irrational Labs case study](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/) [consultancy write-up of an RCT; sample sizes not given]
- Fabulous, critique (opinion): the onboarding asks for a lot of information "without first building trust", and its success may come from "filtering out unmotivated potential users via a tedious onboarding process". — [The Behavioral Scientist](https://www.thebehavioralscientist.com/articles/fabulous-app-product-critique-onboarding) [opinion]

**3c. Goal and commitment screens (Duolingo daily goal, Fabulous contract)**
- Duolingo (2017): users set a daily goal during account setup, and Duolingo used it to make notifications more relevant. — [FRR, 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- Duolingo, Anton Yu (19 Nov 2020):
  - "Establishing a goal appeared to be a barrier to forming a daily habit." Almost 40% of learners active two days in a row but without a streak had picked the highest ("intense") goal.
  - Decoupling the streak (one lesson extends it) from the daily goal was an A/B test with relative effects: **D14 retention +3.3%**, daily active learners +1%, share of daily learners on a streak after 20 days +10.5%, and **+19% for new learners**.
  - Trade-off: fewer learners reached their daily goals.
  - Separately, the share of daily learners with a 7+ day streak rose from about a third to just over half within a year. That is observational. — [Duolingo blog, 2020](https://blog.duolingo.com/improving-the-streak/) [primary]
- Duolingo, Kai Herng Loh (10 May 2017):
  - **Streak Wager** A/B: "Day-7 retention showing the greatest improvement at +14%", with D1 and D14 also significantly up.
  - Weekend Amulet: users were 4% more likely to come back a week later and 5% less likely to lose their streak. FRR reports +2.1% D7 and +4% D14 for the same feature. — [Duolingo blog, 2017](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals); [FRR, 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) [primary]
- Fabulous: onboarding asks users to tick boxes committing to three morning-routine goals, described as a "moment of conscious commitment". The app reportedly grew out of Duke's Center for Advanced Hindsight and has a "Commitment Contract" feature. No outcome numbers are published. — [Google Design case study](https://design.google/library/engagement-is-fabulous-health-app); [HackerNoon](https://hackernoon.com/how-self-improvement-apps-impact-peoples-habits-89d4a1e81c93) [secondary]
- Headspace "precommitment" arm (implementation intentions: plan how, when and where, which days, which trigger):
  - App opens +7.5% and unique app-open days +4%.
  - The effect "decayed quickly after the first 2-3 days", and active meditation days did not change significantly. — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)

**3d. Progress bars**
- No mobile-onboarding A/B test on progress bars was found. The closest evidence comes from survey research: Villar, Callegaro & Yang (2013), *Social Science Computer Review* 31(6), a meta-analysis of 32 randomized experiments.
  - A constant-speed progress indicator **does not significantly reduce drop-off**.
  - **Fast-to-slow** indicators reduced drop-off. **Slow-to-fast** indicators increased it.
  - When a small incentive was promised, a constant indicator *increased* drop-off.
  - Conrad et al. (2003): what users see early matters most, and slow initial progress raises breakoff. — [Villar et al. (City Research Online)](https://openaccess.city.ac.uk/id/eprint/14427/); [Google Research listing](https://research.google/pubs/pub41653) [peer-reviewed]
- **Endowed progress effect**: Nunes & Drèze (2006, *Journal of Consumer Research*). In a field experiment, 300 car-wash cards were handed out in 2004.
  - An 8-stamp card starting empty was redeemed by **19%** of customers. A 10-stamp card with 2 stamps pre-filled was redeemed by **34%**.
  - When progress is counted in purchases, the head start needs a reason, even a weak one. — [Paper PDF (USC)](https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf); [Wharton summary](https://knowledge.wharton.upenn.edu/?p=5630) [peer-reviewed]
- NN/g holds up Fitplan's onboarding survey, which explains why it needs the data and shows a progress indicator, as good practice. This is qualitative. — [NN/g, 2020](https://www.nngroup.com/articles/mobile-app-onboarding/)

**3e. Skip buttons**
- NN/g: if a deck-of-cards tutorial is used at all, include a "highly visible Skip" option. Skipping still costs users a tap, so it is better not to have the deck. — [NN/g, 2020](https://www.nngroup.com/articles/mobile-app-onboarding/)
- In NN/g's experiment, users who skipped the tutorial did as well as or better than readers (see §6).
- Fröhlich et al. (DIS 2021, crypto-wallet apps): "most users indicated skipping the onboarding processes". — [Fröhlich et al., DIS 2021 (PDF)](https://www.unibw.de/usable-security-and-privacy/publikationen/pdf/froehlich2021dis1.pdf/@@download/file/froehlich2021dis1.pdf) [peer-reviewed]
- No A/B data on adding or removing skip buttons was found. Adapty and Mobbin don't report it.

**3f. Number of screens vs completion**
- Adapty (2026):
  - The median onboarding has **5 screens**, and 1 in 10 has 20 or more.
  - **Median completion time is 14 seconds**; flows of 21+ screens take 172 seconds.
  - Median screen counts: H&F 12, Education 9.
  - Completion falls from 89.7% (1–5 screens) to 62.8% (21+). Most of the loss is on the first screen (−10.2%).
  - Adapty's "onboarding" is the pre-paywall flow built with its builder. Mobbin counts every first-run screen in top apps (median about 25), so the two numbers are not comparable. — [Adapty](https://adapty.io/state-of-onboarding/report/); [Mobbin](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows.md)
- Everlove: cutting 9 steps gave +8.6 pp completion (above).
- Web/SaaS product tours, not mobile: Chameleon 2025 reports completion of 72% for 3 steps, 74% for 4 steps and 16% for 7+ steps. In 2024 the average was 33.5% and 5-step tours reached 21.6%. User-triggered tours reportedly complete more often. — [Chameleon 2025](https://chameleon.io/benchmark-report); [Chameleon 2024](https://www.chameleon.io/benchmark-report-24) [vendor]
- Eyecon, a Google Play case study: fewer explanatory steps reportedly raised registration conversion by 30%. The page returned 404 and could not be checked. — [Google Play Eyecon case study](https://play.google.com/console/about/eyecon-casestudy/) [unverified]

**3g. Interactive learn-by-doing vs tutorials and carousels**
- NN/g study (8 Mar 2020; 70 users; 4 iOS apps; between-subjects comparison of tutorial readers and skippers):
  - Task success 91% vs 94% (n.s.).
  - Ease (SEQ, 1–7) **4.92 vs 5.49** (p = .047): **tutorial readers found tasks harder**.
  - Time 93.49 s vs 85.17 s (n.s.), not counting the time spent reading the tutorial.
  - Conclusions: "tutorials don't make users faster or more successful" and "can make apps seem overly complicated". The same pattern was observed for coach marks and overlays. — [NN/g "Mobile Tutorials"](https://www.nngroup.com/articles/mobile-tutorials/) [primary usability research]
- Andersen et al., CHI 2012 (45,000+ players; 8 tutorial designs; 3 games):
  - Tutorials raised play time by up to **29%** only in the most complex game (Foldit).
  - They had no significant effect on engagement in the two simpler, casual games.
  - The authors: "investment in tutorials may not be justified for games with mechanics that can be discovered through experimentation". — [CHI 2012 project page](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/); [paper PDF](https://grail.cs.washington.edu/wp-content/uploads/2015/08/andersen2012tio.pdf) [peer-reviewed]
- How common they are: feature carousels appear in 54% of top US apps' onboarding (Adapty 2026). Explicit tutorials appear in 7.9% of the flows Mobbin catalogued. — [Adapty](https://adapty.io/state-of-onboarding/report/); [Mobbin](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows.md)

### Inferences
- Shorter is not always better. Twitter added a screen and won (+29%), and Everlove's longer flow raised paywall intent. What works is putting *meaningful* steps first and the core activity early. Instructional or administrative steps are the ones to cut.
- Questions that "name the pain" seem to work by raising intent and perceived fit at the moment of the offer, but they cost completion. Everlove removed exactly the "problems" questions and lost trial starts at the paywall. Headspace's fit quiz doubled starts. Neither study shows a lasting habit effect.
- Commitment and goal screens raise intent in the short term. That effect decays within days, and ambitious goals can block the habit. Low minimums (one unit extends the streak) and a streak or wager seem to matter more for D7/D14.
- For progress indicators, make early steps feel fast and avoid a bar that starts slow. A "head start" (endowed progress) is a cheap, well-replicated lever.

### Gaps
- No published A/B numbers were found for the onboarding of Noom, BetterMe, Flo, Finch, Calm (besides the reminder), Babbel, Grammarly, Brilliant or Mimo.
- No mobile A/B data on progress bars or skip buttons.
- No published head-to-head test of a carousel against an interactive first task in a consumer mobile app (with numbers) was found.

---

## 4. Published A/B tests and case studies with real numbers (catalog with rigor rating)

### Takeaway
The best-documented consumer evidence comes from Duolingo: dozens of A/B tests with stated metrics, mostly reported in interviews and on its own blogs. Calm, Headspace and Blinkist cases are vendor or agency write-ups with headline numbers and little method. Everlove (2026) is a rare onboarding-length A/B test with disclosed metrics and significance. Most other "case studies" are marketing.

### Cited Findings
| Company (year of result) | Change | Measured effect | Rigor / caveat | Source |
|---|---|---|---|---|
| Duolingo (reported 2017) | Try a lesson before sign-up | about **+20% DAU** | Internal A/B, reported in an interview | [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo (reported 2017) | Soft + hard sign-up walls refined | **+8.2% DAU** | Internal A/B | [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo (reported 2017) | In-app coach with growth-mindset copy ("your hard work is really paying off") vs control or "you're amazing" | **+7.2% D14 retention** | Internal A/B | [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo (reported 2017) | Personalized push "Hi, it's Duo"; send 23.5 h after last session | +5% DAU | Internal A/B | [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo (reported 2017) | Red dot on app icon | +6% DAU (V2 +1.6%) | Internal A/B | [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo (reported 2017) | Badges v1 | +2.4% DAU, friends added +116%; "You signed up" badge had no effect | Internal A/B | [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker) |
| Duolingo (2017) | Streak Wager | **+14% D7** | A/B, Duolingo blog | [Duolingo 2017](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals) |
| Duolingo (2020) | Streak decoupled from daily goal | **+3.3% D14**; +19% of new learners on a streak | A/B, Duolingo blog | [Duolingo 2020](https://blog.duolingo.com/improving-the-streak/) |
| Duolingo (about 2019–22) | Leaderboards | Learning time +17%; highly engaged learners about 3x; D1/D7 significantly up; DAU 4.5x over four years (whole programme) | A/B plus observational | [Mazal / Lenny 2023](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth) |
| Calm (2016) | Reminder prompt shown after the first meditation (the feature had been buried in Settings) | 40% of exposed users set a reminder, against under 1% before; about **3x retention** among setters; effect still seen 12+ weeks out | Vendor story. The comparison is setters vs non-setters (self-selected), and no intent-to-treat effect is given | [Amplitude 2016](https://amplitude.com/blog/2016/07/14/calm-increased-retention-amplitude/); [Amplitude case study](https://www.amplitude.com/case-studies/calm) |
| Headspace (published 2026) | Onboarding quiz for "perceived fit" | Course starts 31.25% → **62.97%**; +7.6 pp vs a no-question default; **meditation days n.s.** | RCT write-up by a consultancy; no sample sizes | [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/) |
| Headspace (published 2026) | Precommitment (when, where, trigger) | App opens +7.5%, open days +4%; decayed after 2–3 days | Same | [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/) |
| Headspace (undated) | Retention programme run by an agency | +109% W1 retention; +49% paid conversion within 1 day; +26% activation | Agency claim; design unclear | [Phiture](https://phiture.com/success-stories/headspace-retention/) |
| Headspace (undated) | Locking more content | "positive impact on conversion" (no number) | Podcast | [RevenueCat podcast](https://revenuecat.com/blog/growth/podcast-shreya-oswal-keya-patel-headspace) |
| Everlove (2026) | Onboarding cut from 28 to 19 steps | Completion +8.6 pp; trial starts at paywall −0.70 pp; net paid n.s.; LTV +36.9% (p = 0.093) | A/B with about 24k users; significance reported | [RevenueCat](https://www.revenuecat.com/blog/growth/everlove-onboarding-experiment/) |
| Blinkist (undated) | Transparent trial timeline plus reminder 2 days before charging | +23% trial sign-ups; −55% complaints; push opt-in 6% → 74%; +4% trial retention | **Unverified**: one newsletter, no Blinkist primary source | [B2B Pricing Insights](https://b2bpricinginsights.substack.com/p/4-min-read-how-blinkists-new-paywall); [onboardme](https://onboardme.substack.com/p/why-most-free-trials-fail-and-how-blinkist-gets-it-right) |
| Rizz App (Jan 2026) | Two-step onboarding paywall forcing an active choice | +10% onboarding conversions; +10% trial conversion | Vendor case | [Superwall](https://superwall.com/case-studies/rizz-god) |
| Twitter (2010) | Gradual-engagement sign-up (+1 screen) | +29% conversion | Reported by Wroblewski | [UIE](https://articles.centercentre.com/?p=223) |
| Unnamed retailer (2009) | Removed forced registration at checkout | +45% purchasers; +$15M in the first month; about $300M in the first year | Consultant anecdote | [Spool, "The $300 Million Button"](https://articles.centercentre.com/three_hund_million_button/) |

- Duolingo's experimentation norms (2017): ship only if a test improves the metric by at least 1%; about 100,000 DAU needed for significance; at most 3 arms; a new app should aim for "20–30% increase" wins. — [FRR, 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- Onboarding testing in practice (Adapty, 2026):
  - Only **23.5% of apps ran any onboarding A/B test** (68.2% of large apps).
  - **Only 16.2% of tests have a clear winner on paid conversion**, against about 75% on completion. The median gap between best and worst variant on paid conversion is 15.5%. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/)

### Inferences
- The Duolingo tests that matter most for a mascot-led product: growth-mindset coaching copy (+7.2% D14), a personalized push in the mascot's voice (+5% DAU), and value before sign-up (+20% DAU).
- Many onboarding tests move completion but not revenue. Test against downstream metrics (scene-1 completion, D1, D7, trial→paid) and expect most tests to come out flat.

### Gaps
- No primary numbers were found for Noom, Babbel, Grammarly, Flo, BetterMe or Finch onboarding tests.
- Growth.Design and UserOnboard teardowns were not reviewed. They are qualitative and rarely carry outcome data.
- Blinkist's numbers have no first-party confirmation.

---

## 5. Evidence for "deliver value before asking" (account, permissions, payment)

### Takeaway
For **accounts** and **permissions** the evidence points one way: ask after the user has felt the value. Duolingo's delayed sign-up added about 20% DAU, Calm's reminder prompt after the first session reached 40% uptake, and Google's own Android guidance says so. For **payment** the evidence is mixed. Hard paywalls and onboarding-end paywalls convert far more per download, and most trials start on Day 0. But more than half of trial cancellations also happen on Day 0, and selection effects muddy the comparison. Most top apps place the paywall *at the end* of onboarding, after personalization rather than at the very start.

### Cited Findings
**Account**
- Duolingo: lesson before sign-up gave about +20% DAU, and soft walls before hard walls gave +8.2% DAU. Celebrating sign-up did nothing. — [FRR, 2017](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- Forced registration at checkout was replaced by a "Continue" button with the message "You do not need to create an account to make purchases on our site". Purchasers rose 45%, worth about $300M in the first year. 45% of customers had multiple registrations (Spool, 14 Jan 2009). — [Spool](https://articles.centercentre.com/three_hund_million_button/)
- Gradual engagement: let people use the product and make sign-up the outcome. Twitter's version gave +29%. — [A List Apart, 2008](https://alistapart.com/article/signupforms); [UIE](https://articles.centercentre.com/?p=223)

**Permissions (notifications); critical for an Android-first app**
- Android 13+: for new installs, "your app's **notifications are off by default**". Google's guidance:
  - "Before you ask users to grant any permissions, let them familiarize themselves with your app."
  - Trigger the prompt "from a user action", or "wait until the third or fourth time the user launches your app".
  - "Request the permission in context … users are more likely to grant the notification permission."
  - If the app targets 12L or lower and the user taps "Don't allow" even once, the app cannot prompt again until reinstall. — [Android Developers: notification permission](https://developer.android.com/develop/ui/views/notifications/notification-permission) [primary]
- Airship push benchmarks, via secondary sources: median Android opt-in fell from **71.3% (2023) to 59.5% (2024) to 53.3% (2025)** after Android 13. iOS is about 48.85% (2025). — [mobiloud summary](https://www.mobiloud.com/blog/push-notification-statistics); [admiral.media](https://admiral.media/push-notification-strategy-mobile-apps/); primary: [Airship 2025 benchmarks](https://www.airship.com/resources/benchmark-report/mobile-app-push-notification-benchmarks-for-2025) [vendor; primary report not opened]
- Calm (2016): moving the reminder from Settings to a prompt *after the first meditation* raised setting from under 1% to 40% of users who saw the prompt. Setters showed about 3x retention. — [Amplitude, 2016](https://amplitude.com/blog/2016/07/14/calm-increased-retention-amplitude/) [vendor]
- Blinkist (unverified): framing the opt-in as "we'll remind you 2 days before your trial ends" reportedly raised push opt-in from 6% to 74%. — [B2B Pricing Insights](https://b2bpricinginsights.substack.com/p/4-min-read-how-blinkists-new-paywall)
- A permission "warm-up" screen appears in 39% of top US apps' onboarding. That is prevalence only, with no outcome data. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/)

**Payment (paywall timing and type)**
- RevenueCat 2025: about 82% of trial starts happen on install day. Median download-to-trial is 6.2% (p90: 20.3%). **Hard paywall** median download-to-paid is **12.11% vs 2.18% for freemium**. H&F trial-to-paid median is 39.9% (top 10%: 68.3%). Trials of 17–32 days convert at 45.7%, against 26.8% for shorter ones. — [RevenueCat SOSA 2025](https://www.revenuecat.com/state-of-subscription-apps-2025) [vendor]
- RevenueCat 2026:
  - Day-35 conversion is 10.7% for hard paywalls vs 2.1% for freemium (the extracted text calls it "trial-to-paid"; it is probably download-to-paid).
  - Revenue per install at D60 is $3.09 vs $0.38.
  - One-year retention of yearly subscribers is about equal (27% vs 28%).
  - 55% of trial cancellations happen on Day 0.
  - Trials of 17–32 days convert at 42.5%, against 25.5% for trials under 4 days. — [RevenueCat 2026](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026/) [vendor; correlational, since apps self-select paywall type]
- Adapty 2026:
  - **14 of 20 top US apps put the first paywall at the end of onboarding**, and only 2 of 20 right after a "plan ready" screen.
  - Completers start trials at 5.47% vs 0.24% for those who leave ("correlation, not cause").
  - 58.8% of weekly trials are cancelled within a day. — [Adapty, 2026](https://adapty.io/state-of-onboarding/report/)
- Adapty's *In-App Subscriptions 2026*, per search summary: with a trial, onboarding paywalls convert at 1.35% vs 0.89% for in-app paywalls. — [Adapty State of In-App Subscriptions 2026](https://adapty.io/state-of-in-app-subscriptions-report/) [vendor; not opened]
- Duolingo (Q4/FY2025 results, per earnings-call coverage): with DAU growth slowing (52.7M DAU in Q4 2025, +30% year on year), Duolingo chose to put more than $50M of foregone bookings into reducing friction in the free experience. It prioritized user growth over monetization and set a goal of 100M DAU by 2028. — [Yahoo Finance earnings-call highlights](https://finance.yahoo.com/news/duolingo-q4-earnings-call-highlights-041400802.html); Duolingo shareholder letters at [investors.duolingo.com](https://investors.duolingo.com/) [via search summary; the specific letter was not opened, so check the exact figures there]

### Inferences
- For Stway, "value before ask" clearly applies to **account** and the **notification permission**. On Android 13+ the system prompt can be spent only a limited number of times, and Google itself recommends asking in context.
- For **payment**, the evidence favours *showing* Peregrino+ on Day 0, because that is when trials start. It does not support putting it before the first scene, and nearly every top app puts it at the end of onboarding. LatAm's lower trial-to-paid (25%) and later conversions argue against relying only on a Day-0 hard gate.

### Gaps
- No controlled test of paywall-before-value vs paywall-after-value in a content or habit app was found; the hard-vs-freemium comparisons are cross-app correlations.
- The Airship primary report was not opened.

---

## 6. What NN/g and HCI research say about mobile onboarding (tutorials vs contextual help, deck-of-cards)

### Takeaway
NN/g's position (2020) is to skip onboarding where possible. Content customization is acceptable if brief and justified. Deck-of-cards tutorials are not recommended: in NN/g's own test they did not improve success or speed, and they made tasks *feel harder*. Interactive, practice-like walkthroughs should be kept for genuinely novel workflows. A CHI 2012 field experiment with 45,000+ players found tutorials worthwhile only in a complex game. In casual games players learn by experimenting.

### Cited Findings
- NN/g, "Mobile-App Onboarding: An Analysis of Components and Techniques" (Alita Kendrick, 21 Jun 2020). Onboarding adds interaction cost and strains memory, and users should be able to learn most apps by using them. It covers three components:
  - **Feature promotion**: limited use. Show features in context, or on the store page.
  - **Customization**: partial use. Content customization at launch is acceptable if brief and justified, and "delay requests you can't justify at launch".
  - **Instructions**: rarely warranted. Deck-of-cards is not recommended; if used, make Skip highly visible, keep to need-to-know, one concept per card.
  - Instructional overlays are "often nice-to-have and not need-to-have". Interactive walkthroughs fit novel workflows and should be brief, optional, and "feel like practice". — [NN/g, 2020](https://www.nngroup.com/articles/mobile-app-onboarding/)
- NN/g quantitative study (Mar 2020; n = 70; 4 iOS apps; Userlytics; between-subjects): success 91% vs 94% (n.s.); SEQ 4.92 vs 5.49 (p = .047); time 93.49 s vs 85.17 s (n.s., reading time not counted). The authors note it covers only four iOS apps. — [NN/g, 2020](https://www.nngroup.com/articles/mobile-tutorials/)
- Andersen et al., "The Impact of Tutorials on Games of Varying Complexity", CHI 2012, pp. 59–68: 45,000+ players, 8 tutorial designs, 3 games. Up to +29% play time in the complex game (Foldit), no significant effect in the casual games (Refraction, Hello Worlds). — [Project page](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/); [PDF](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf)
- Fröhlich et al., DIS 2021: in an interview study followed by a user study of first use of feature-rich crypto apps, most users reported skipping onboarding. — [PDF](https://www.unibw.de/usable-security-and-privacy/publikationen/pdf/froehlich2021dis1.pdf/@@download/file/froehlich2021dis1.pdf)
- Survey methodology research, on progress feedback in multi-screen flows: constant progress bars don't reduce drop-off, fast-to-slow helps and slow-to-fast hurts (Villar et al., 2013, 32 experiments). — [City Research Online](https://openaccess.city.ac.uk/id/eprint/14427/)

### Inferences
- For a "game feel" app, the research favours teaching each mechanic (lamps, streak, modes) **at the moment it is first used inside the first scene**, as a light, skippable nudge. An up-front explanation does not help.
- When a dedicated onboarding exists, it should be dominated by doing (an interactive first scene) rather than reading.

### Gaps
- No CHI paper was found that measures onboarding effects on *retention* in consumer mobile apps. Most HCI work measures usability in the lab.
- A CHI 2026 paper on avatar-guided onboarding in an mHealth app (24 participants) was located, but its results were not retrieved. — [Resch et al., CHI 2026 PDF](https://stefan-resch.github.io/assets/PDF/CHI26-2.pdf)
- The implementation-intentions meta-analysis (Gollwitzer & Sheeran, 2006) is the usual academic backing for "pick a time" reminder screens. I could not verify it in this session because the search budget was exhausted. The Headspace precommitment arm above is the applied evidence found.

---

## Implications for Stway

1. **Make the first scene the onboarding's core, before sign-up, permissions or paywall.** Duolingo's lesson-before-sign-up gave about +20% DAU, and soft→hard walls a further +8.2%. Top apps differ mainly by D1 (Quettra: 75% vs 29%). Define activation as "finished scene 1 in session 1" and track time-to-first-question as the time-to-value metric. — [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker); [Andrew Chen](https://andrewchen.com/new-data-shows-why-losing-80-of-your-mobile-users-is-normal-and-that-the-best-apps-do-much-better/)
2. **Spend the first screen on the hook.** Do not use it for a logo, carousel or permission. The first onboarding screen loses about 10.2% of sessions, five times any later screen, and after screen 3 the loss per screen is at most 1.5%. A curiosity hook that leads straight into doing the scene is the highest-leverage screen. — [Adapty 2026](https://adapty.io/state-of-onboarding/report/)
3. **Teach mechanics just in time, inside play, not in a tutorial deck.** NN/g found tutorials did not improve success and made tasks feel harder (SEQ 4.92 vs 5.49). In casual games, tutorials did not raise engagement (CHI 2012). This also fits the user's "too many mechanics" rejection: introduce one mechanic, such as lamps, when it first matters, and leave modes, Desafio and Travessia for later sessions. — [NN/g](https://www.nngroup.com/articles/mobile-tutorials/); [Andersen CHI 2012](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/)
4. **Name the pain with 1–3 quick choices that visibly change what comes next, and play the answer back.** "Perceived fit" questions doubled Headspace course starts (31% → 63%; +7.6 pp vs no questions). Removing Everlove's "problems" questions cut trial starts at the paywall by 0.7 pp. Keep it short: completion falls from 89.7% (1–5 screens) to 62.8% (21+), and Everlove's longer flow cost 8.6 pp of completion. Don't route users to weaker content based on answers; "it's easier to be wrong than right." — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/); [Everlove](https://www.revenuecat.com/blog/growth/everlove-onboarding-experiment/); [Adapty](https://adapty.io/state-of-onboarding/report/)
5. **Ask for the daily reminder right after scene 1, in context, framed as the user's own chosen time.** Calm's prompt after the first session went from under 1% to 40% uptake, with about 3x retention among setters (vendor, self-selected). Android 13+ starts with notifications off, and Google recommends asking after familiarity and in context. Android median opt-in fell to about 53% in 2025. — [Amplitude/Calm](https://amplitude.com/blog/2016/07/14/calm-increased-retention-amplitude/); [Android Developers](https://developer.android.com/develop/ui/views/notifications/notification-permission); [mobiloud/Airship](https://www.mobiloud.com/blog/push-notification-statistics)
6. **Keep the commitment minimal: one scene a day extends the streak, and don't ask for an ambitious goal in onboarding.** Duolingo found goals "a barrier to forming a daily habit". Decoupling the streak from the goal gave +3.3% D14 and +19% of new learners on a streak, and the Streak Wager gave +14% D7. Headspace's precommitment boost faded after 2–3 days, so the first week needs streak mechanics and reminders as well as the onboarding promise. — [Duolingo 2020](https://blog.duolingo.com/improving-the-streak/); [Duolingo 2017](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals); [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)
7. **Count the onboarding scene as day 1, and make early progress feel fast.** Endowed progress raised completion from 19% to 34%. Progress bars that move fast early and slow later reduce drop-off; slow-to-fast bars increase it, and constant bars do nothing. — [Nunes & Drèze 2006](https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf); [Villar et al. 2013](https://openaccess.city.ac.uk/id/eprint/14427/)
8. **Let Anan coach, with effort-praising copy, both in the scene and in reminders.** Duolingo's growth-mindset coach copy beat both control and generic praise (+7.2% D14), and the personalized "Hi, it's Duo" push gave +5% DAU. — [FRR](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
9. **Show Peregrino+ on Day 0 but after scene 1 (end of onboarding), with an honest trial timeline and reminder.** About 80–90% of trials start on Day 0, yet 55% of trial cancellations also happen on Day 0. 14 of 20 top apps paywall at the end of onboarding. Brazil completes onboarding at 86% but earns only $0.26 per open, and LatAm trial-to-paid is 25%. Treat price, trial length (longer trials convert better: 42.5% vs 25.5%) and a transparent reminder as the levers to test, rather than an earlier paywall. — [RevenueCat 2025](https://www.revenuecat.com/state-of-subscription-apps-2025); [RevenueCat 2026](https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026/); [Adapty](https://adapty.io/state-of-onboarding/report/)
10. **Benchmark against Brazilian baselines, instrument every screen, and judge tests on downstream metrics.** Expect weak absolute numbers (LatAm 2025: D1 16%, D7 about 5% with Brazil 4%, D14 Brazil 2%). Amplitude puts 7% of a cohort returning on day 7 in the top quartile. Only 16% of onboarding tests have a clear winner on paid conversion, against about 75% on completion. Use scene-1 completion, D1, D7 and trial→paid as primary metrics, not onboarding completion. — [Adjust LATAM 2026](https://investgame.net/news/pdf/2026-06-22-latam-app-trends-spotlight-report-2026_wp/); [Amplitude 2025](https://amplitude.com/blog/7-percent-retention-rule); [Adapty](https://adapty.io/state-of-onboarding/report/)
