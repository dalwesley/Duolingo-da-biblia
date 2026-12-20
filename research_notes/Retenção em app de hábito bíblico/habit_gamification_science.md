# Science of habit formation and gamification motivation, applied to a daily quiz-based Bible app (STWAY)

Context for the writer: STWAY is a Brazilian gamified Bible app built on short quiz "scenes", with a currency ("passos"), a streak, leaderboards and a daily challenge. Observed patterns: about 1/3 do one scene and never return; some binge 14-39 scenes in 1-2 days and then vanish; some open the app but do not play. The question is whether the quiz format can sustain a habit.

## 1. Habit formation: how long it takes, what drives it (Lally, Singh 2024, Wood, implementation intentions, Fogg, Hook)

### Takeaway
Habits form through context-cued repetition, not through motivation or rewards. Reaching a plateau of automaticity takes about two months on median, with huge individual spread (about 18 to 254+ days). A missed day does not break formation, but erratic performance does. If-then plans tied to a stable daily cue (implementation intentions) are the best-evidenced lever (d = .65). App reminders raise repetition but can block automaticity, because the habit then depends on the reminder rather than a real-life cue.

### Cited Findings
**Lally et al. 2010 (Eur J Soc Psychol), the canonical field study**
- 96 participants each picked one new daily health behavior (eat, drink or exercise) "in the same context" and did it for 84 days. The average time to reach maximum automaticity was 66 days, ranging from 18 days to a predicted 254 days. The 254 is extrapolated, because some curves were still rising at day 84. — [UCL News 2009](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit); [BPS Research Digest](https://bps.org.uk/research-digest/how-form-habit)
- "Missing one opportunity did not significantly impact the habit formation process", but people who were very inconsistent did not form habits. One summary adds that repeated omissions had a cumulative harmful effect on the automaticity people finally reached. The authors say the consistency level needed is unknown. — [BPS Research Digest](https://bps.org.uk/research-digest/how-form-habit); [UCL BSH blog 2012](https://blogs.ucl.ac.uk/bsh/2012/06/29/busting-the-21-days-habit-formation-myth/.)
- Automaticity follows an asymptotic curve: early repetitions add the most automaticity and later ones add less (the "plateau" shape is the basis of the 66-day estimate). — [UCL science of habits page](https://www.ucl.ac.uk/epidemiology-health-care/research/behavioural-science-health/research/healthy-habits/science-of-habits)

**Singh, Murphy, Maher & Smith 2024 (Healthcare, systematic review + meta-analysis)**
- 20 studies, 2,601 participants. Median time to form a habit was 59-66 days; means were 106-154 days; individual range 4-335 days. Only 4 studies directly measured time-to-habit, so the estimate rests on few studies. — [PubMed 39685110](https://pubmed.ncbi.nlm.nih.gov/39685110/); [PMC full text](https://pmc.ncbi.nlm.nih.gov/articles/PMC11641623/); [EurekAlert release](https://www.eurekalert.org/news-releases/1071242)
- Interventions improved habit strength with a standardized mean difference of 0.69 (95% CI 0.49-0.88). Morning practice and habits the person chose themselves tended to be stronger. — [PubMed 39685110](https://pubmed.ncbi.nlm.nih.gov/39685110/); [MDPI](https://www.mdpi.com/2227-9032/12/23/2488)
- The "21 days" folk claim is not supported. — [ScienceDaily summary](https://www.sciencedaily.com/releases/2025/01/250124151347.htm)

**Wendy Wood: context cues**
- Wood, Quinn & Kashy 2002 (JPSP) diary studies found about 43% of everyday actions were habitual: done almost daily, usually in the same location, often while thinking about something else. Later Wood papers drawing on similar diary data report 45-47%. — [APA Monitor 2020](https://apa.org/monitor/2020/11/career-lab-habits); [Wood, Quinn & Kashy 2002 PDF](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/Wood.Quinn_.Kashy_.2002_Habits_in_everyday_life.pdf); [Neal, Wood & Quinn 2006](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/Neal.Wood_.Quinn_.2006_Habits_a_repeat_performance.pdf)
- Habits are bound to stable contexts. When the context changes (e.g. a move to a new university), habits are disrupted and behavior falls back to intentions. — [Wood, Tam & Guerrero Witt 2005](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/Wood.Tam_.GuerreroWitt.2005_Changing_circumstances_disrupting_habits.pdf)

**Implementation intentions (if-then plans)**
- Gollwitzer & Sheeran 2006 meta-analysis (Advances in Experimental Social Psychology vol. 38): 94 independent tests, more than 8,000 participants. Forming "if situation X, then I do Y" plans improved goal attainment with d = .65, a medium-to-large effect. Most comparisons were against people who had only formed a goal intention, so the gain is on top of simply wanting to do it. Effects were larger when self-regulatory problems got in the way. — [WorldCat record](https://search.worldcat.org/title/Implementation-Intentions-and-Goal-Achievement:-A-Metaanalysis-of-Effects-and-Processes/oclc/4922448186); [PMC review citing it](https://pmc.ncbi.nlm.nih.gov/articles/PMC4500900); [NCI construct page](https://cancercontrol.cancer.gov/brp/research/constructs/implementation-intentions)

**Reminders vs event-based cues (directly relevant to app push notifications)**
- Stawarz, Cox & Blandford 2015 (CHI), a 4-week study: reminders supported repetition but hindered habit development, while event-based cues (tying the task to an existing routine event) increased automaticity. Positive reinforcement was ineffective for automaticity. Their review of 115 habit apps found the apps focus on self-tracking and reminders and do not support event-based cues. — [UCL Discovery](https://discovery.ucl.ac.uk/id/eprint/1468224/); [Bristol research portal](https://research-information.bris.ac.uk/en/publications/beyond-self-tracking-and-reminders-designing-smartphone-apps-that/)
- A medication follow-up: people who got reminders forgot less often but reported low automaticity. Proposed fix: write reminders that reinforce the cue-task link ("after breakfast...") rather than replace it. — [Frontiers abstract 2016](https://www.frontiersin.org/10.3389/conf.FPUBH.2016.01.00066/event_abstract)
- Stawarz, Gardner, Cox & Blandford 2020 (BMC Psychology): reminders can make the routine depend on the reminder itself, so it stops when the reminders stop. — [PMC7106637](https://pmc.ncbi.nlm.nih.gov/articles/PMC7106637)

**Hook model (Eyal 2014) and Fogg**
- The Hook model is trigger → action → variable reward → investment. It borrows the action step from BJ Fogg's Behavior Model (B = MAP: motivation, ability, prompt) and the variable-reward idea from Skinner's variable reinforcement schedules. — [Yu-kai Chou analysis](https://yukaichou.com/gamification-analysis/hook-model-octalysis-habit-addiction/); [Fortune 2017](https://fortune.com/2017/01/11/nir-eyal-hook-model/)
- Critiques come mostly from practitioners, not peer review: the loop is close to casino design ([Axbom](https://axbom.com/nir-eyal-habit-danger/)); "habit-forming" is a euphemism for addiction-inducing ([Thoughtworks](https://www.thoughtworks.com/en-us/insights/blog/addicted-industry-matures)); highly habitual products such as Google and Uber win by making rewards *less* variable ([Big Think](https://bigthink.com/?p=54491)).

### Inferences
- A quiz app expecting a habit within 1-2 weeks is out of line with the evidence. The window that matters is about 2-5 months of *regular* use, and the product has to survive the fragile first weeks before automaticity builds.
- "1 scene and never return" and "opens but doesn't play" fit a missing *real-life* cue. The app probably relies on motivation or push notifications instead of an anchor like "after my morning coffee" or "in bed before sleep". An onboarding step where the user picks an anchor ("Depois de ___, eu faço uma cena") is the most directly evidence-backed fix (implementation intentions, d = .65; event-based cues beat reminders).
- Push notifications should name the user's chosen anchor rather than generic "come back" prompts, so they strengthen the cue-behavior link instead of replacing it (Stawarz).
- Lally's finding that one missed day is harmless argues for streak mechanics that forgive single misses (see section 4), not punish them.
- Morning practice and a self-chosen habit were stronger in Singh 2024. That supports letting users choose their time and anchor, and maybe nudging toward morning devotional slots.

### Gaps
- No peer-reviewed RCT of Fogg's Tiny Habits method with effect sizes was found in this session. Fogg's B = MAP is a widely used design model but should be cited as a framework, not as tested evidence.
- No peer-reviewed empirical test of the full Hook model was found. The critiques found are opinion and practitioner pieces.
- Habit-stacking or anchoring as a named technique has no separate meta-analysis found. Its evidence base is implementation intentions plus Stawarz's event-based cues.
- Lally's exact missed-day statistics were not read in the primary paper, only via UCL/BPS summaries.

## 2. Gamification and motivation (SDT, overjustification, meta-analyses, novelty decay, points/badges/leaderboards)

### Takeaway
Gamification has small-to-medium positive average effects on learning (cognitive g = .49, motivational g = .36, behavioral g = .25). But points, levels and leaderboards mainly raise the *quantity* of activity, not intrinsic motivation. Expected, task-contingent tangible rewards reliably undermine intrinsic motivation for interesting activities (d about -0.34 to -0.40). Unexpected rewards and informational positive feedback do not undermine it, and feedback boosts it (d = +0.33). Perceived enjoyment of gamification declines with time (the novelty effect).

### Cited Findings
**Overjustification / reward undermining: Deci, Koestner & Ryan 1999 (Psychological Bulletin, 128 studies)**
- Free-choice intrinsic motivation (whether people keep doing the activity when rewards are gone) was significantly undermined by engagement-contingent (d = -0.40), completion-contingent (d = -0.36) and performance-contingent (d = -0.28) rewards, and by all rewards, all tangible rewards and all expected rewards. — [PubMed 10589297](https://pubmed.ncbi.nlm.nih.gov/10589297/); [full text PDF](https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf)
- All 92 tangible-reward studies pooled: d = -0.34 (CI -0.39 to -0.28) on free-choice behavior. Expected tangible rewards (92 studies): d = -0.36. — [full text PDF](https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf)
- **Unexpected tangible rewards did not undermine:** 9 studies, d = 0.01 (CI -0.20 to 0.22). — [full text PDF](https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf)
- **Positive (verbal, informational) feedback enhanced** free-choice behavior (d = 0.33) and self-reported interest (d = 0.31). — [PubMed 10589297](https://pubmed.ncbi.nlm.nih.gov/10589297/)
- Tangible rewards hurt children more than college students. For engagement-contingent rewards: children d = -0.46 (43 studies) vs college students d = -0.21 (12 studies). — [full text PDF](https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf)
- Undermining applies to *interesting* tasks. For dull tasks there is little intrinsic motivation to lose. — [full text PDF](https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf)
- The finding is contested. Cameron & Pierce (1994) and later reanalyses argue that negative effects are limited to tangible, expected rewards loosely tied to performance on high-interest tasks. — [PubMed 10589297](https://pubmed.ncbi.nlm.nih.gov/10589297/); [Deci, Koestner & Ryan 2001 reply](https://selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)

**Gamification meta-analyses**
- Sailer & Homner 2020 (Educational Psychology Review 32:77-112), random effects: cognitive g = .49 (95% CI .30-.69, k = 19, N = 1,686), motivational g = .36 (CI .18-.54, k = 16, N = 2,246), behavioral g = .25 (CI .04-.46, k = 9, N = 951). The cognitive effect held up in high-rigor studies. The motivational and behavioral effects were less stable. Game fiction (narrative) and social interaction were significant moderators for behavioral outcomes. — [Springer](https://link.springer.com/article/10.1007/s10648-019-09498-w); [open PDF](https://opus.bibliothek.uni-augsburg.de/opus4/files/109056/109056.pdf)
- Hamari, Koivisto & Sarsa 2014 (HICSS), 24 empirical studies: mostly positive effects, but "greatly dependent on the context... as well as on the users". The authors flag publication bias. — [Aalto portal](https://research.aalto.fi/fi/publications/does-gamification-work-a-literature-review-of-empirical-studies-o/); [summary](https://gamification-research.org/2013/09/does-gamification-work-a-look-into-research/)
- Koivisto & Hamari 2019 (Int J Information Management 45:191-210), review of 819 studies: points, badges and leaderboards are the most common mechanics. Results mostly lean positive but mixed results are common, and the field lacks coherent theory. — [Tampere repository PDF](https://trepo.tuni.fi/bitstream/10024/115953/2/the_rise_of_motivational_2019.pdf); [IDEAS](https://ideas.repec.org/a/eee/ininma/v45y2019icp191-210.html)

**Novelty decay**
- Koivisto & Hamari 2014 (Computers in Human Behavior 35:179-188), 195 Fitocracy users: perceived enjoyment and usefulness of gamification *declined with time using the service*, read as a novelty effect. Women gained more from social features. — [Tampere portal](https://researchportal.tuni.fi/en/publications/demographic-differences-in-perceived-benefits-from-gamification/); [authors' summary](https://gamification-research.org/2014/03/demographics/)

**Points, badges and leaderboards specifically**
- Mekler, Brühlmann, Tuch & Opwis 2017 (CHB 71:525-534), 2x4 experiment on an image-tagging task: points, and especially levels and leaderboards, significantly raised the *number* of tags. They did *not* raise intrinsic motivation or competence. The authors conclude these elements "functioned as extrinsic incentives, effective only for promoting performance quantity". The 2013 precursor found they neither make nor break intrinsic motivation. — [PDF](https://glassmanlab.seas.harvard.edu/annotated_works/mekler17.pdf); [2013 study](https://hcds.itu.dk/bibliography/mekler2013points)
- Hanus & Fox 2015 (Computers & Education 80:152-161), a 16-week course with 71 students measured at 4 time points, gamified with leaderboard and badges (badges mandatory) vs the same course without: the gamified group ended with *lower* intrinsic motivation, satisfaction and empowerment, and *lower final exam scores*. The exam effect was mediated by intrinsic motivation. — [dblp](https://dblp.org/rec/journals/ce/HanusF15); [UCLA SMHP copy](https://www.smhp.psych.ucla.edu/pdfdocs/gamil.pdf)

### Inferences
- In SDT terms, "passos" given *per scene completed* is a completion-contingent expected reward, the category with one of the largest undermining effects (d = -0.36 to -0.40). It risks turning "I read the Bible" into "I farm passos". Binge sessions of 14-39 scenes look like performance-quantity behavior driven by points and leaderboards (Mekler), which by the evidence does not carry over into lasting intrinsic interest.
- Safer reward design, per the evidence: (a) *unexpected* or surprise rewards (d about 0); (b) informational feedback on competence and understanding ("you connected this to Genesis 12") (d = +0.33); (c) rewards framed as acknowledging progress, not as payment for doing it. Brazilian adults are mostly not children, which softens the effect a little, but undermining is still significant for college-age adults.
- Sailer & Homner's moderators suggest STWAY's narrative "game fiction" (scenes, the caminho, mascots) and social features may matter more for behavior than points do.
- Expect the novelty effect: gamification-driven engagement in weeks 1-2 is not a sign of retention. Cohorts should be judged on week 4-12 return, not first-week scene counts.

### Gaps
- No meta-analysis of gamification's effect *over time* (a time × effect moderator) was retrieved. The novelty claim rests on Koivisto & Hamari 2014 (cross-sectional self-report) and Hanus & Fox 2015 (one course).
- No full-text SDT need-satisfaction meta-analysis for gamification (autonomy, competence, relatedness) was retrieved this session. SDT studies of specific elements exist (e.g. Sailer et al. 2017) but were not verified here.
- No peer-reviewed data on leaderboard harm to low-ranked users was found this session.

## 3. Quizzes: retrieval practice, spacing, and whether quizzes create intrinsic pull

### Takeaway
Quizzing is one of the best-evidenced *learning* techniques: practice testing beats restudy by roughly g = 0.5-0.7, and spacing adds more. Learning efficacy is not intrinsic pull, though. No evidence was found that quiz formats by themselves sustain voluntary daily return, and repeated studying feels more effective to learners than testing even though it is less effective. For spiritual content, the quiz may teach well while feeling like school.

### Cited Findings
- Roediger & Karpicke 2006 (Psychological Science 17:249-255): one week later, students who studied once and were tested three times recalled 61% of a prose passage vs 40% for those who studied repeatedly. At 5 minutes the pattern *reversed* (restudy looked better). Repeated studying raised students' *confidence* more than testing did. — [PubMed 16507066](https://pubmed.ncbi.nlm.nih.gov/16507066/); [WashU press release](https://source.washu.edu/2006/03/repeated-testtaking-better-for-retention-than-repeated-studying-research-shows/)
- Adesope, Trevisan & Sundararajan 2017 (Review of Educational Research 87:659-701): 118 articles, 272 effect sizes, 15,472 participants. Practice tests beat restudying and every other comparison condition. Multiple-choice was the most effective single format. Feedback evidence was mixed. A later review cites the overall effect as Hedges' g = 0.70 (not verified in the primary text this session). — [WSU record](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/Rethinking-the-Use-of-Tests-A/99900601154801842); [Bohrium summary](https://www.bohrium.com/paper-details/rethinking-the-use-of-tests-a-meta-analysis-of-practice-testing/813098772304232449-12187); [PMC10409703 citing g = .70](https://pmc.ncbi.nlm.nih.gov/articles/PMC10409703)
- Rowland 2014 (Psychological Bulletin) meta-analysis: testing vs restudy g = 0.50. — [PubMed 25150680](https://pubmed.ncbi.nlm.nih.gov/25150680/)
- Cepeda et al. 2006 (Psychological Bulletin): 839 assessments in 317 experiments from 184 articles show a reliable distributed-practice (spacing) benefit for verbal recall. — [PubMed 16719566](https://pubmed.ncbi.nlm.nih.gov/16719566/)
- Duolingo-internal: learners who reach a 7-day streak are 2.4x more likely to return the next day (company blog, not peer-reviewed). — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- A Lund master's thesis on Duolingo found that streak behavior is *not* significantly driven by perceived learning value, unlike psychological habit. A visible streak and a real habit are different things. — [Lund thesis](https://lup.lub.lu.se/student-papers/record/9238652/file/9238707.pdf)

### Inferences
- Quizzes are justified for *comprehension and memory of Scripture* (testing effect, plus spacing if items return across days). They are not, by themselves, a source of intrinsic pull. Pull has to come from competence feedback, narrative, meaning and relatedness (SDT).
- Roediger & Karpicke's confidence finding implies users may *feel* they learn less from quizzes than from reading, even when they learn more. Showing visible evidence of retention ("you remembered 8 of 10 from last week") could turn learning gains into felt competence.
- Answer-guessing and binge-tapping (the reason STWAY has "lamps") is the predictable result when points pay for quantity (Mekler 2017). It wastes the retrieval benefit, which needs effortful recall.
- For spiritual content, a mixed format (story or reading first, a few retrieval questions, a reflection or prayer prompt) fits both the testing effect and Sailer & Homner's "game fiction" moderator better than pure quiz chains. This is an inference. No head-to-head quiz-vs-reflection study for religious content was found.

### Gaps
- No peer-reviewed study was found on test anxiety or the "feels like school" effect in voluntary quiz apps, nor on churn in trivia apps (e.g. HQ Trivia's decline is anecdotal and was not researched here).
- No study compared quiz vs narrative vs reflection formats for devotional or spiritual outcomes.
- No study of optimal daily caps for learning apps was found. Daily-cap benefits are inferred from the spacing literature.
- Adesope's exact overall g (0.61 vs 0.70) and the classroom vs lab breakdown were not confirmed in primary text. The WSU PDF returned 403.

## 4. Binge-then-drop, spacing/daily caps, fresh starts, temptation bundling, streak design

### Takeaway
No direct study of "binge then vanish" in learning apps was found. Converging evidence says what matters is *consistency over weeks*, not volume in one session. Massed practice is worse than spaced practice for memory. Planned slack (emergency reserves) and rewarding the *return after a miss* outperform rigid streaks. Temporal landmarks (Monday, the first of the month, birthdays, new year) are natural re-engagement windows with large measured lifts.

### Cited Findings
**Fresh start effect: Dai, Milkman & Riis 2014 (Management Science)**
- Probability of a gym visit rose at the start of a new week (+33.4%), month (+14.4%), year (+11.6%) and semester (+47.1%), after school breaks (+24.3%), and after birthdays other than the 21st (+7.5%), relative to baseline. — [paper PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)
- Google searches for "diet" rose at the start of a week (+14.4%), month (+3.7%), year (+82.1%) and after federal holidays (+10.2%). — [paper PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)
- stickK goal commitments rose at the start of a week (+62.9%), month (+23.6%), year (+145.3%), after federal holidays (+55.1%) and after birthdays (+2.6%). This held across non-health goals including education and knowledge. — [paper PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)

**Bonus for returning after a miss: Milkman et al. 2021 megastudy (Nature)**
- 54 four-week digital programs tested on 61,293 members of 24 Hour Fitness. 45% of interventions significantly raised weekly gym visits, by 9-27%. The top arm gave a small bonus for *returning after a missed workout* (about +27%). The researchers framed it as stopping "a streak of misses" from building up. Expert forecasters failed to predict which interventions would work. — [Caltech record](https://authors.library.caltech.edu/records/mys88-cc756); [CMU news](https://www.cmu.edu/dietrich/news/news-stories/2021/megastudy-exercise.html); [WEF summary](https://www.weforum.org/stories/health-and-healthcare-systems/science-fitness-goal-motivation/)
- Payment amounts differ between secondary sources (9 cents vs about 20 cents across arms). This was not verified in the primary text. — [WEF](https://www.weforum.org/stories/health-and-healthcare-systems/science-fitness-goal-motivation/)

**Emergency reserves / slack: Sharif & Shu (OBHDP 2021; field experiment)**
- Goals with a built-in "emergency reserve" (e.g. 7 days a week with 2 skip passes) made people more likely to *persist after a failure* across 5 studies. In a 5-week field experiment, people with reserve goals took up to 20% more steps and hit their step goal on up to 40% more days. — [UCLA Anderson Review](https://anderson-review.ucla.edu/emergency-reserves/); [OBHDP 2019 PDF](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Sharif-Shu_EmergencyReserveFailure_OBHDP2019.pdf); [Wharton field experiment PDF](https://marketing.wharton.upenn.edu/wp-content/uploads/2016/10/Designing-More-Effective-Goals-by-Using-Emergency-Reserves-A-Field-Experiment.pdf)
- A small unpublished replication (diet, n = 11 per group) did not find the effect. — [Utrecht thesis](https://studenttheses.uu.nl/handle/20.500.12932/44466)

**Streak engineering (industry data, not peer-reviewed)**
- Duolingo: separating the streak from the daily goal raised Day-14 retention by 3.3%. A streak-wager test raised Day-7 retention by 14%. Duolingo cites the UCLA/Penn "slack" research. — [Duolingo: improving the streak](https://blog.duolingo.com/improving-the-streak); [Duolingo streak research](https://blog.duolingo.com/duolingo-streak-research/)

**Temptation bundling: Milkman, Minson & Volpp 2014 (Management Science)**
- A 9-week field experiment with 226 gym members. Tempting audiobooks were only available at the gym, and attendance rose significantly, most of all for busy people. The effect wore off after the Thanksgiving break. 61% then chose to pay for gym-only audiobook access, showing demand for this commitment device. — [PMC4381662](https://pmc.ncbi.nlm.nih.gov/articles/PMC4381662/); [Wharton summary](https://knowledge.wharton.upenn.edu/article/researchers-used-hunger-games-encourage-healthier-choices/)

**Spacing**
- Distributed practice beats massed practice for verbal recall (Cepeda et al. 2006, 839 assessments). — [PubMed 16719566](https://pubmed.ncbi.nlm.nih.gov/16719566/)

### Inferences
- Bingeing 14-39 scenes in 1-2 days is *massed* practice. It produces less durable learning, uses up the novelty fast (Koivisto & Hamari), and builds no daily cue-routine link (Lally/Wood). Volume on day 1 does not build a habit. Once the novelty and the leaderboard sprint end, nothing anchors return.
- Design implications: (a) a soft daily cap or diminishing rewards after N scenes per day, e.g. full passos for the first 1-3 scenes and then "rest". This keeps the spacing benefit and spreads content over more days (Duolingo-like). (b) Reward the *return after a miss*, not only the unbroken streak (Milkman megastudy). (c) Build streak freezes or "emergency reserves" into the streak so one miss is not a reset (Sharif & Shu; Lally: one miss is harmless). (d) Time re-engagement messages and "new caminho" invitations to Mondays, the first of the month, birthdays and the liturgical or New Year calendar (fresh start effect: +33% gym visits on a new week, +145% stickK commitments at new year).
- "Opens but doesn't play" could be met with temptation bundling, pairing something pleasant and low-effort (devotional audio, art, a short story) that is only "unlocked" by doing the daily scene.
- Lifts from temptation bundling and incentives tend to fade after interruptions (Thanksgiving), so holidays are churn risks as well as fresh-start opportunities.

### Gaps
- No peer-reviewed study found that directly links early session volume (bingeing) to later churn in learning or habit apps. This is a key gap. STWAY's own cohort data would be the best evidence. Cutting retention by first-day scene count is recommended.
- No peer-reviewed RCT of daily caps in learning apps was found.
- "Consumption vs commitment" literature (e.g. goal pursuit "licensing" after early progress) was not retrieved this session.

## 5. Social accountability and commitment devices

### Takeaway
Commitment devices work, but few people take them up. In CARES, only 11% signed, and the offer raised 6-month quit rates by about 3-6 percentage points, effects that persisted to 12 months. People do value self-binding when it is offered in an attractive form (61% paid for temptation bundling). Social features are a significant moderator of gamification's behavioral effects.

### Cited Findings
- Giné, Karlan & Zinman 2010 (AEJ: Applied), CARES smoking-cessation commitment savings account in the Philippines: about 11% of those offered signed up. Being *offered* CARES raised the chance of passing a 6-month nicotine urine test by about 3.3-5.8 percentage points, and the effect persisted in surprise tests at 12 months. — [AEA replication data description](https://www.aeaweb.org/aej/app/data/2009-0213_data.zip); [J-PAL summary](https://www.povertyactionlab.org/print/pdf/node/1468); [NBER working paper](https://conference.nber.org/confer/2008/si2008/HC/zinman.pdf)
- Temptation bundling as a self-chosen commitment: 61% paid for it. — [PMC4381662](https://pmc.ncbi.nlm.nih.gov/articles/PMC4381662/)
- stickK commitments themselves cluster around fresh-start dates (+62.9% at a new week). — [Dai et al. 2014](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)
- Social interaction was a significant moderator of gamification's *behavioral* effects (Sailer & Homner 2020). — [Springer](https://link.springer.com/article/10.1007/s10648-019-09498-w)
- Women reported more benefit from the social features of gamification (Koivisto & Hamari 2014). — [Tampere portal](https://researchportal.tuni.fi/en/publications/demographic-differences-in-perceived-benefits-from-gamification/)

### Inferences
- Optional, opt-in commitment features suit a minority. Expect about 10% uptake (CARES), but they can produce durable effects for those who opt in. Examples: "commit to 5 days this week with a friend", or a passos wager (Duolingo's streak wager gave +14% D7).
- Relatedness (SDT) and the evidence favor small, close accountability (a reading partner, a group, a companion cord) over large public leaderboards, whose main effect is performance quantity (Mekler).

### Gaps
- No peer-reviewed accountability-partner RCT with effect sizes was retrieved this session (e.g. exercise buddy studies).
- No direct evidence on leaderboard demotivation for bottom-ranked users was retrieved.
- No study of social or group accountability in religious practice apps was found.

## 6. Intrinsic religious motivation and whether extrinsic rewards for religious practice backfire

### Takeaway
Religion research distinguishes motivation that is internalized as one's own value (intrinsic or "identified") from motivation that is pressured or self-serving (extrinsic or "introjected"). The pressured forms go with worse well-being and do not track real religious commitment. No study was found that directly tests extrinsic rewards (points or badges) for religious practice. Extrapolating from the reward-undermining literature, rewarding Bible engagement with currency risks pushing motivation toward the less healthy, less durable forms.

### Cited Findings
- Ryan, Rigby & King 1993 (JPSP 65:586-596), 4 Christian samples: *introjection* (doing religious practice out of guilt or approval pressure) was linked to poorer psychological adjustment. *Identification* (practice as a personally valued choice) was linked to better well-being. The two were nearly uncorrelated (r ≈ .07). This produced the Christian Religious Internalization Scale. — [Ewha portal](https://pure.ewha.ac.kr/en/publications/two-types-of-religious-internalization-and-their-relations-to-rel/); [CORE PDF](https://core.ac.uk/download/232868712.pdf); [CRIS description](https://db.arabpsychology.com/scales/christian-religious-internalization-scale/)
- Donahue 1985 (JPSP 48:400-419) meta-analysis of Allport & Ross's intrinsic/extrinsic religiousness: *extrinsic* religiousness correlated positively with negatively evaluated traits (e.g. self-reported racism r = .28, k = 7) and was *uncorrelated* with religious belief and commitment. Intrinsic religiousness correlated with religious commitment and not with negative traits. — [Scilit record](https://scilit.com/publications/c5d0f975641f11f76af7f8a3f591eb7b); [Hall, Matz & Wood 2010 citing Donahue](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/hall.matz_.wood_.2010.final_why_dont_we_practice_what_we_preach.pdf)
- SDT research on religion continues to find that autonomous religious motivation predicts better outcomes than controlled motivation, for example in adolescents. — [Hardy, Nelson et al. 2022](https://selfdeterminationtheory.org/wp-content/uploads/2024/09/2022_HardyNelsonEtAl_AdolescentReligious.pdf); [Brambilla & Assor 2020](https://selfdeterminationtheory.org/wp-content/uploads/2020/10/2020_BrambillaAssor_UnderstandingReligion.pdf); [Neyrinck, Lens et al. 2010](https://selfdeterminationtheory.org/wp-content/uploads/2014/04/2010_NeyrinckLensetal_JSSR.pdf)
- Peer-reviewed research on gamified Bible or devotional apps is essentially absent. Existing religious-app research (e.g. Pray.com usage) is descriptive. Some commercial Bible apps pay teens in redeemable coins. — [J Religion & Health 2024 (Pray.com)](https://link.springer.com/article/10.1007/s10943-024-02004-9); [search summary of app landscape](https://www.biblegateway.com/learn/?p=6908)

### Inferences
- Mapped to STWAY: a user who plays "to keep the streak", "to not lose passos" or "to beat others on the leaderboard" shows *controlled or introjected* motivation, which Ryan et al. link to worse outcomes and which SDT predicts will not last. A user who plays "because I want to understand the Bible" or "it helps me pray" shows *identified* motivation, the form associated with long-term practice and well-being.
- Design should frame passos and streaks as *informational markers of a journey* (competence feedback, d = +0.33) rather than as payment. Rewards should be partly unexpected (d ≈ 0, not negative). Copy should avoid guilt or loss framing ("você vai perder seu streak!"), which feeds introjection. This fits the existing product rule that mascots never speak as God and that there is rest after a goal.
- A short internalization check (adapted CRIS items, e.g. "Jogo porque quero entender" vs "Jogo para não perder a sequência") in a survey could segment users and test whether gamified features shift motivation toward the controlled forms.

### Gaps
- No experimental study was found on whether tangible or virtual rewards for prayer, Bible reading or religious practice undermine later voluntary practice. This is the core open question, and the answer here is an extrapolation from general SDT.
- No peer-reviewed longitudinal study of spiritual-disciplines habit formation (daily Bible reading automaticity) was found. The Center for Bible Engagement "4+ days a week" claim was not verified this session and is not peer-reviewed.
- No study of gamification specifically in Brazilian or evangelical/Catholic populations was found.
