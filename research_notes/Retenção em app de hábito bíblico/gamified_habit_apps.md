# Gamified habit apps: which mechanics measurably moved D1/D7/D30 retention (Duolingo first, then Headspace/Calm, Finch, Fabulous, Strava)

Scope note: STWAY's problems are (a) about 1/3 of users do one scene and never return, (b) some binge 14-39 scenes in 1-2 days then vanish, (c) some open the app but don't play. All numbers below are company-reported unless noted. Duolingo's own A/B results are the strongest evidence available. Most third-party "benchmarks" are vendor data and only directional.

## 1. Duolingo: published experiments, numbers, growth model, and what did NOT work

### Takeaway
Duolingo's growth model ranks current-user retention (CURR) as the biggest lever on DAU, about 5x the next one. Its measured wins were mostly many small improvements to the streak, plus leagues. These include a +3.3% D14 lift from separating "one lesson extends the streak" from the daily goal, +1.7% D7 for new users from the streak animation, +17% learning time from leagues, and +2% new-user D1/D7 from the notification bandit. Features copied from other products without adapting them, such as a Gardenscapes-style moves counter, a friends leaderboard and a referral program, did little or nothing.

### Cited Findings
**Growth model / CURR (Jorge Mazal, ex-CPO, Lenny's Newsletter)**
- By mid-2018 Duolingo DAU growth had slowed to single digits YoY. Over the following four years DAU grew 4.5x — [Lenny's Newsletter, "How Duolingo reignited user growth"](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- CURR is the probability that a user is active this period given they were active in each of the prior two periods. Duolingo uses daily rates. There are sibling rates for New (NURR), Reactivated (RURR) and Resurrected (SURR) users — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Each user sits in exactly one bucket per day:
  - New: first day.
  - Current: active today and on at least one of the prior 6 days.
  - Reactivated: back after 7-29 days away.
  - Resurrected: back after 30+ days away.
  - At-risk WAU: inactive today, active in the prior 6 days.
  - At-risk MAU: inactive 7 days, active in the prior 23 days.
  - Dormant: inactive 31+ days.
  — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Sensitivity analysis: each rate was moved 2% per quarter for 3 years. CURR's impact on DAU was about 5x the next-best lever and 6x its own impact on MAU. Reactivating inactive WAU was the second lever for DAU — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Over four years CURR rose 21%, and daily churn among the best users fell by more than 40% — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- In Q2 2026 a call summary says CURR hit an all-time high, up about 1 percentage point over the last year — [Fool.com Q2 2026 call transcript](https://www.fool.com/earnings/call-transcripts/2026/08/12/duolingo-duol-q2-2026-earnings-call-transcript/) (via a search summary; not read in full)

**Leagues / leaderboards**
- Leagues (weekly, about 30 people matched on similar prior-week engagement, with promotion and demotion) raised overall learning time by 17%. They tripled the number of highly engaged learners (1+ hour/day, 5+ days/week) and gave statistically significant D1 and D7 gains — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- The earlier friends-and-family leaderboard "wasn't particularly effective." The bet was that competing with peers at a similar level matters more than personal closeness — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

**Streak experiments (Duolingo blog and retention PM)**
- The streak extension animation (including milestone-day animations) raised the likelihood that a new learner is still active 7 days later by 1.7% — [Duolingo blog, "How the streak builds habit"](https://blog.duolingo.com/how-duolingo-streak-builds-habit/)
- Letting users equip up to 2 Streak Freezes raised daily active learners by 0.38%. It did not lead learners to take more days off — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit/)
- Separating the daily goal from the streak, so that one lesson extends the streak, gave:
  - D14 retention +3.3%
  - daily active learners +1%
  - share of daily learners on a streak +10.5% within 20 days
  - for new learners, share on a streak +19%
  - learners on a 7+ day streak up "over 40%"

  Trade-off: fewer learners reached their (larger) daily goals. The change was kept — [Duolingo blog, "Improving the streak"](https://blog.duolingo.com/improving-the-streak)
- Observational: a learner with a 7-day streak is 2.4x more likely to come back the next day — [Duolingo blog, "Improving the streak"](https://blog.duolingo.com/improving-the-streak). A learner who reaches a 7-day streak is 3.6x more likely to complete their course — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit/). Mazal warns that this kind of number is partly correlation and selection bias — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Share of DAU with a 7+ day streak rose almost 3x, to more than half of DAU. The streak-saver notification was "the first big streak win," followed by calendar, animations, freezes and rewards — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth). A year after the goal/streak split, just over half of daily learners had a 7+ day streak, versus about a third before — [Duolingo blog](https://blog.duolingo.com/improving-the-streak)
- 600+ streak experiments over about 4 years.
  - Changing the CTA from "Continue" to "Commit to my goal" was described as "a massive win" that "significantly increased retention."
  - Letting users choose their own streak goal duration increased retention.
  - The streak was first based on XP and was simplified to one lesson a day.
  - Retention is most fragile in the first 7 days.
  - No numbers are given for these in the public summary — [Lenny's Podcast, Jackson Shuttleworth (Dec 2024)](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)

**Friend Streaks / social**
- Learners with at least one Friend Streak are 22% more likely to complete their daily lesson, and the likelihood rises with more Friend Streaks. This is not stated as causal. 57% of users have at least one friend on Duolingo. The cap is 5 Friend Streaks. The biggest funnel hurdle was sending the first invite — [Duolingo blog, "Product lessons from Friend Streak"](https://blog.duolingo.com/product-lessons-friend-streak/)
- FY2024: "over 10 million of our users now maintain streaks of one year or longer," and one-third of DAUs have a Friend Streak — [Duolingo Q4/FY2024 shareholder letter (SEC 8-K)](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000039/q4fy24duolingo12-31x24shar.htm) (via search snippet)

**DAU/MAU and scale**
- Q4 2024 DAU/MAU was 34.7%, up more than 4 points YoY — [Q4 2024 shareholder letter](https://www.sec.gov/Archives/edgar/data/1562088/000156208825000039/q4fy24duolingo12-31x24shar.htm)
- Q4 2025: 52.7M DAU and 133.1M MAU, which works out to about 39.6% DAU/MAU (my calculation) — [Duolingo investor letter](https://investors.duolingo.com/static-files/961ce633-3cee-49d0-bd7a-2c63731d45fb) (via search snippet)
- Q2 2026: 58.7M DAU, +23% YoY — [GlobeNewswire Q2 2026 results](https://www.globenewswire.com/news-release/2026/08/05/3339653/0/en/Duolingo-Reports-Second-Quarter-2026-Results.html)
- More than 10M users hold a 365-day streak, which is about 20% of daily users (Simon Hade, PGC London 2026). The article says this has since risen to more than 15M — [PocketGamer.biz](https://www.pocketgamer.biz/duolingo-is-restoring-lost-streaks-for-a-limited-time-aiming-to-recover-lapsed-users/)

**Notification bandit (Yancey & Settles, KDD 2020)**
- The algorithm is the "Recovering Difference Softmax" bandit. It picks the template for the daily practice reminder.
  - Reward = a lesson completed within 2 hours of the notification.
  - "Sleeping" means some templates are ineligible for some users or days.
  - "Recovering" means a recency penalty, because a template loses effect when reused.
  - Templates are scored separately per UI language.

  — [Yancey & Settles, KDD '20 (PDF)](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- Offline results:
  - Template+UI language scoring: +1.8% reward vs random.
  - Adding the recency penalty: +1.9%.
  - Always reusing the last template: -0.5% vs random, which shows a novelty effect.

  — [KDD '20](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- Online A/B test (2 weeks) against "a strong baseline" already tuned by years of A/B tests:
  - DAU +0.5%
  - lessons +0.4%
  - existing-user D1 +0.5% (D7 +0.2%, not significant)
  - new-user D1 +2.2%
  - new-user D7 +2.0%

  The authors note that new users are more sensitive "while their daily interaction with the app is still establishing habitual routines." Five months later the bandit's policy still had 2.5% higher reward than a 5% random holdout — [KDD '20](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- Channel rule: "protect the channel." Teams could optimize timing, copy and images, but sending more notifications needed strong justification and CEO approval. Mazal cites Groupon (up to 5 emails/day) burning its channel, because users who opt out stay opted out — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

**What did NOT work**
- A Gardenscapes-style moves counter was completely neutral on retention and DAU, and the team was disbanded — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- A referral program giving a free month of Super raised new users by only 3%. The best users were already subscribers, so the reward meant nothing to them — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- The friends-and-family leaderboard was not effective (see above) — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- About half of streak experiments fail. This comes from an auto-generated podcast summary, so it is low confidence — [recall.it summary](https://www.recall.it/summary/lennys-podcast/behind-the-product-duolingo-streaks-or-jackson-shuttleworth-group-pm-retention-team)
- Mazal's meta-lesson: copied features fail when the context differs. Ask why a feature works in its source product before copying it — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

**Onboarding ("lesson first, signup later")**
- Duolingo lets users start a lesson before creating an account. Several secondary sources describe this as the pattern — [Appcues GoodUX](https://goodux.appcues.com/blog/duolingo-user-onboarding)
- A Taplytics post attributes "about a 20% increase in DAUs" to Duolingo's delayed-signup testing. I could not confirm the figure against a Duolingo primary source — [Taplytics](https://taplytics.com/blog/duolingo-ab-test-onboarding)

### Inferences
- For STWAY, the CURR framing means effort on keeping users who already did 2+ days is likely worth more than the same effort on acquisition or on the D0 funnel. STWAY's "one scene and gone" third is a NURR problem, and that needs to be measured separately from CURR.
- STWAY already has a daily goal plus a streak. Duolingo's strongest single published streak result (+3.3% D14) came from making the minimum one lesson extend the streak, separate from a bigger daily goal. If STWAY's streak needs the full daily goal, that is a direct candidate to test.
- Leagues worked through matchmaking by similar engagement, not through friends. If Caravana ranks everyone together, or ranks friends, it misses the mechanism Duolingo credits.
- The Duolingo effects are small (+0.4% to +3%) but compound, and they came from hundreds of A/B tests on millions of users. A small app cannot detect a +1% effect. STWAY should favor big-swing changes and observational cohort analysis.

### Gaps
- No public figures for the streak wager (Double or Nothing), the Perfect Streak / Streak Society, the iOS widget, or the "Commit to my goal" CTA. These are only described qualitatively.
- The often-repeated claim that Duolingo sends the reminder about 23.5h after the last lesson was not verified in a primary source in this session.
- No primary Duolingo source for the delayed-signup retention number.
- The Q4 2025 / 2026 letters were not read in full. Streak counts for 2025 come from secondary reporting.

## 2. Duolingo on binge/over-consumption (hearts/energy, daily goal) and lapsed users (resurrection)

### Takeaway
Duolingo's levers against binge-then-vanish are the per-day streak, which rewards showing up rather than volume, and a currency that limits play (Hearts, now Energy). It has published no retention numbers for Hearts or Energy. For lapsed users, its biggest measured lever was a one-time streak revival event in June 2026: more than 15M learners revived a 30+ day streak, and Duolingo credited it as one of three drivers of Q2 DAU acceleration.

### Cited Findings
- Energy replaces Hearts to be "less punitive." Energy is spent on every exercise rather than only on mistakes, it recharges fully in about a day, and reviewing mistakes is free. Duolingo says it helps "newer users and less engaged users who previously got stuck" — [Duolingo blog, "Energy"](https://blog.duolingo.com/duolingo-energy/)
- An engineer said learners "do more in the Energy system than they were with Hearts." This is qualitative, not published data. Users pushed back, including a change.org petition and a 700+ day streak user who quit — [Android Authority](https://www.androidauthority.com/quitting-duolingo-energy-system-3599842/); [change.org](https://www.change.org/p/duolingo-hearts-not-energy)
- The daily goal/streak split: the streak needs only 1 lesson, and the daily goal (XP tiers up to "intense") is separate. Fewer people hit large goals, but D14 rose 3.3%. Before the split, almost 40% of learners active two days in a row without a streak had chosen the "intense" goal. Over-ambitious goals were blocking streak formation — [Duolingo blog, "Improving the streak"](https://blog.duolingo.com/improving-the-streak)
- Streak Revival event (June 1-30, 2026): learners who had previously held a 30+ day streak could restore it by completing 3 lessons in one sitting. Duolingo framed it as answering "tens of thousands" of requests across 80+ countries — [PocketGamer.biz](https://www.pocketgamer.biz/duolingo-is-restoring-lost-streaks-for-a-limited-time-aiming-to-recover-lapsed-users/)
- Q2 2026: Duolingo credited DAU acceleration (+23% YoY) to product changes, marketing, and the one-time streak revival. More than 15M learners revived streaks, per the CEO on the earnings call. Management said the event will not repeat — [GlobeNewswire Q2 2026](https://www.globenewswire.com/news-release/2026/08/05/3339653/0/en/Duolingo-Reports-Second-Quarter-2026-Results.html); [Fool.com transcript](https://www.fool.com/earnings/call-transcripts/2026/08/12/duolingo-duol-q2-2026-earnings-call-transcript/) (via search summary)
- The growth model tracks Reactivated (7-29 days away) and Resurrected (30+ days) users separately with their own rates (RURR/SURR). Reactivating at-risk WAU was the #2 DAU lever — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

### Inferences
- STWAY's binge pattern (14-39 scenes in 1-2 days) matches what the streak-over-volume design is meant to fix. Value comes from days active, not units consumed, so a binge earns no more streak than a single scene. Ideas to consider:
  - cap or taper same-day rewards after the daily goal
  - tell binge users explicitly to "come back tomorrow"
  - show tomorrow's unlock
  - offer extra content as review or practice rather than new progress

  Duolingo publishes no data on binge decay itself, so these are design inferences.
- Streak repair should be framed as a return ritual, like "3 lessons to revive." This fits the Silverman & Barasch finding (Section 4) that the ability to repair weakens the demotivating effect of a broken streak.

### Gaps
- No published Duolingo data on users who binge and then churn, or on whether Hearts/Energy improve or hurt D7/D30.
- No published retention curve for revived-streak users after the event.
- No published numbers for the paid "streak repair" or earn-back feature.

## 3. Headspace / Calm / Finch / Fabulous / Strava-style social

### Takeaway
Meditation and wellness apps retain far worse than Duolingo. The category median D30 is about 1-6%, and Calm/Headspace sit around 6-8.5% D30. The measured wins are early, specific commitment prompts, which are not deep game systems:
- Calm's reminder prompt after the first session
- Fabulous's customized onboarding, about 2x return
- Finch's pet plus widget appointment loop, with an estimated D1 54% / D7 37%

### Cited Findings
- Meditation/wellness median (Adjust, Jan-Sep 2026): D1 9.9%, D30 about 1.2% globally — [Adjust 2026 wellness trends](https://www.adjust.com/blog/meditation-and-wellness-app-trends-2026/)
- Headspace D30 7.65% and Calm D30 8.34% vs a 6.29% category average (January cohort, top Play health & fitness; year not stated) — [Apptopia](https://apptopia.com/en/blog/we-know-you-didnt-keep-your-new-years-resolutions/). Headspace D30 6.3% (AppMagic) — [Udonis](https://www.blog.udonis.co/statistics/headspace). These are third-party estimates with different methods.
- Calm:
  - Before the test, fewer than 1% of users found the Daily Reminder setting.
  - Users who set one had about 3x retention.
  - In an experiment, new users saw a prompt to set a reminder after their first meditation. 40% of them set one, and those users got the same retention lift that lasted 12+ weeks.

  Caveat: the comparison is among users who chose to set reminders, so there is self-selection, and no sample size is given — [Amplitude blog](https://amplitude.com/blog/2016/07/14/calm-increased-retention-amplitude/) (2016, older than the preferred range)
- Finch: about 10M MAU, D1/D7 54%/37% (Sensor Tower estimate cited by a third party). The core loop is:
  - complete self-care tasks
  - earn rewards
  - the pet grows

  The "Adventuring" timer works like an appointment: the pet goes on an adventure after you finish the day's tasks. Home-screen widgets drive return visits — [Deconstructor of Fun](https://www.deconstructoroffun.com/blog/x0hd2ssr80y5n7gv0w967pg7hwd7tl)
- Fabulous: users with the customized onboarding "returned to the app twice as often." It is company-reported via a Firebase case study — [Firebase Fabulous case study](https://firebase.google.cn/downloads/Firebase_Fabulous_Case_Study.pdf?hl=it). Its other design elements are:
  - a commitment contract (when/where you will do the habit)
  - a celebration step after each habit, said to help D7 with no number given

  — [Hackernoon](https://hackernoon.com/harness-behavioral-insights-to-bridge-peoples-intention-action-gap-1b394e1921c0); [Google Design](https://design.google/library/fabulous-motivating-app-engagement)
- Strava:
  - No public retention comparison for social vs non-social users was found.
  - 2025: 14B kudos (+20%), 180M users, clubs nearly 4x to 1M.
  - Users with a year-long streak are 4x more likely to log 3+ sport types.

  — [BikeRadar YIS 2025](https://www.bikeradar.com/news/strava-year-in-sport-2025). Survey: over half of athletes say they are most motivated by friends or family who exercise — [PR Newswire, Strava YIS](https://prnewswire.com/news-releases/strava-releases-year-in-sport-trend-report-showing-what-makes-and-breaks-motivation-across-generations-302019644.html)

### Inferences
- Calm's result is directly relevant to STWAY's "one scene and never return" group. Right after the first scene, ask the user to commit to a time ("When will you do tomorrow's scene?") and schedule the reminder for that time. That was the highest-leverage cheap intervention in this set.
- Finch shows that a pet or companion that needs daily care plus an appointment mechanic (something waiting tomorrow) drives D1/D7. STWAY's mascots (Anan, Esh) could carry a "waiting for you tomorrow" hook, within the user's rule that mascots never speak as God.
- Strava-style social shows high activity but no causal retention evidence in public sources.

### Gaps
- No primary Headspace or Calm retention disclosures (both are private).
- No Finch company data.
- Fabulous numbers are vendor case studies without sample sizes.
- No public Strava retention data by social graph.

## 4. Research on streaks, broken streaks, the what-the-hell effect, streak repair, and leaderboards

### Takeaway
Intact streaks in a log raise continued engagement. A visible broken streak lowers it, even when the underlying behavior is the same. The drop is stronger when people blame themselves and weaker when the streak can be repaired. Leaderboard effects are mixed: absolute ranks can make bottom-ranked users disengage, while relative or matched rankings help.

### Cited Findings
- Silverman & Barasch, "On or Off Track: How (Broken) Streaks Affect Consumer Decisions," *Journal of Consumer Research* 49(6), April 2023, 7 studies:
  - Intact logged streaks increase later engagement vs broken streaks, independent of actual past behavior. Only how the log represents the behavior matters.
  - People treat keeping the streak as a goal in itself.
  - The effect is amplified when users attribute the break to themselves and weakened when the streak can be repaired.

  — [CU Boulder summary](https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions); [UDel repository](https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb)
- An earlier working version found that broken streaks reduce continuation even when caused by external events, and that the effect fades over time — [Wharton Baker Retail grant page](https://bakerretail.wharton.upenn.edu/phd-grants/jackie-silverman-2/)
- Barasch: messaging about a broken streak "typically doesn't work," and people just drop off. Silverman: apps "might be well advised not to focus on broken streaks." Example: after a streak broke, learners switched to a different language rather than restart the same one — [CU Boulder news](https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch); [UDaily](https://udel.edu/udaily/2024/march/power-of-streaks-motivation-jackie-silverman)
- What-the-hell effect: after a perceived goal violation, people abandon the goal entirely. Examples:
  - Polivy & Herman dieting studies: dieters ate more after a preload they believed was high-calorie, even though calories were equal.
  - Cochran & Tesser (1996) on goal proximity and framing.

  Some recent evidence suggests the effect is weaker than once thought — [UCLA Sharif & Shu OBHDP 2019 PDF](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Sharif-Shu_EmergencyReserveFailure_OBHDP2019.pdf); [Wikipedia, Counterregulatory eating](https://en.wikipedia.com/wiki/Counterregulatory_eating)
- Sharif & Shu (OBHDP 2019): goals with built-in "emergency reserves" (slack days) improve persistence after a slip versus rigid goals — [UCLA Anderson PDF](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Sharif-Shu_EmergencyReserveFailure_OBHDP2019.pdf). The title and venue come from the search result; the mechanism is summarized from the paper's framing. Read the paper before relying on effect sizes.
- Leaderboards:
  - Evidence on rank effects is mixed. On Topcoder, top performers increased effort under relative scoring and bottom performers decreased it.
  - Absolute leaderboards can lead struggling students to disengage.
  - Other studies found that low ranks raised effort.
  - Personality moderates the effect.

  — [Emerald INTR 2023](https://www.emerald.com/insight/content/doi/10.1108/INTR-12-2021-0897/full/html); [HKU paper](https://hub.hku.hk/bitstream/10722/368255/1/content.pdf). In a workplace RCT (Barankay), rankings made sales worse, with top-ranked staff becoming complacent — [Wharton Knowledge](https://knowledge.wharton.upenn.edu/article/why-its-sometimes-better-not-to-tell-employees-where-they-stand/). In a MovieLens field experiment, personalized leaderboards (nearby peers) may increase contributions — [UMN thesis](https://conservancy.umn.edu/bitstreams/f4f85e78-b169-4d1e-9b21-533113feae28/download)
- Duolingo's design is consistent with this research:
  - Streak Freeze is an emergency reserve: +0.38% DAU with no more days off.
  - Small matched leagues act as relative ranking: +17% learning time.

  — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit/); [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

### Inferences
- For STWAY:
  - Give freezes (reserve days) early.
  - When a streak breaks, don't dwell on it. Avoid "you lost your 12-day streak!" copy, and reframe around repair or a fresh start.
  - Offer a time-limited repair ("do 2 scenes today to restore").
  - Attribute breaks to circumstance rather than the user ("life happens").
- Caravana should rank users against a small group matched on recent activity, so most people see a reachable next rank. A global or all-friends board likely discourages the bottom half.

### Gaps
- Effect sizes from Silverman & Barasch's individual studies were not extracted; only abstracts and summaries were read.
- No peer-reviewed study of Duolingo's streak specifically was found in this session.
- No academic RCT on paid vs free streak repair.

## 5. Notification best practices with evidence (timing, personalization, frequency fatigue)

### Takeaway
The best causal evidence is Duolingo's own:
- personalized template choice (per language and eligibility) plus novelty/recency rotation raised new-user D1/D7 by about 2%
- reusing the same message hurt
- volume was deliberately capped to protect the channel

Industry frequency and timing data is vendor-produced and correlational.

### Cited Findings
- Bandit template choice with a recency penalty: new-user D1 +2.2%, D7 +2.0%, DAU +0.5%. Reusing the same template cost 0.5% of reward. Template value differs by UI language: scores differ by 1+ percentage point for the same template across languages — [Yancey & Settles KDD '20](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- New users react most to notification improvements because their habits are still forming — [KDD '20](https://research.duolingo.com/papers/yancey.kdd20.pdf)
- Volume: Duolingo needed CEO approval to send more notifications. The Groupon example shows that over-sending permanently burns the channel through opt-outs — [Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Calm: a reminder the user sets at a moment of their choosing, prompted after the first session, gave about 3x retention among the users who set one — [Amplitude](https://amplitude.com/blog/2016/07/14/calm-increased-retention-amplitude/)
- Airship benchmark (63M users): 95% of opted-in users who get no push in the first 90 days churn. Correlational — [Airship retention benchmarks PDF](https://grow.urbanairship.com/rs/313-QPJ-195/images/WP_App_Retention_Rates_Benchmarks.pdf)
- MoEngage: more than 2 pushes/day did not drastically raise uninstalls if they were spaced out. This is a single vendor case without sample size or controls — [MoEngage](https://moengage.com/?p=13056)
- OneSignal: personalization is associated with lower opt-out and higher CTR. Correlational and vendor-produced — [OneSignal](https://onesignal.com/blog/why-do-people-opt-out-of-push-notifications/)

### Inferences
- For STWAY's "opens but doesn't play" group, the Duolingo reward definition (lesson within 2h of the notification) is the right metric for notification work, rather than opens.
- Rotate several Portuguese reminder variants with a recency penalty. Prioritize a user-chosen reminder time set right after the first scene, Calm-style. Keep a hard daily cap: the streak-saver at night plus one practice reminder.

### Gaps
- No peer-reviewed independent RCT on push frequency vs uninstall was found in this session.
- Duolingo's exact reminder-timing logic was not verified from a primary source.
- No data specific to religious or Bible apps (e.g., YouVersion) was gathered here; YouVersion was out of scope for this note.
