# Immersive, game-like first-run experiences: teaching through play, mascots, emotional design, haptics and motion

Research notes for the Stway onboarding redesign. Compiled 4 Dec 2026. Evidence labels: **[EMP]** = empirical study, controlled experiment or company A/B test with numbers; **[DATA]** = industry/vendor data without a published method; **[PLAT]** = platform or standards guidance (Apple, Google, W3C, Flutter); **[DEV]** = designer/developer statement or commentary (practice-based opinion); **[EXPERT]** = UX-research or expert opinion (NN/g, IxDF); **[CRIT]** = third-party analysis, teardown, review, wiki summary or award citation. The shared web-search budget for this session ran out partway through. Items that still needed targeted searching are listed under Gaps.

---

## 1. Teaching through play: how games teach without text (World 1-1, kishōtenketsu, Portal, Half-Life 2, Celeste, "show don't tell")

### Takeaway
The canonical games teach by staging a safe space where one action is the natural thing to do, letting the player act and see the consequence, then reusing the same verb with a twist (kishōtenketsu), wrapped in story so it "doesn't feel like training". The strongest empirical study (Andersen et al., CHI 2012, >45,000 players) found that explicit tutorials paid off only in the most complex game. In simpler games, players "learn more from experimentation than from reading text", and an on-demand help button even reduced play.

### Cited Findings
- [DEV] Miyamoto (Eurogamer video interview with Takashi Tezuka, Sept 2015) described World 1-1 as a tutorial level containing what the player needs to "gradually and naturally understand what they're doing". The aim is that players quickly "learn what the game is all about" so they can "start to play more freely". Nintendo applies this to all its games because once players realize what they need to do, "it becomes their game". — [Game Developer, C. Kerr, 8 Sep 2015](https://gamedeveloper.com/design/how-miyamoto-built-i-super-mario-bros-i-legendary-world-1-1); original video: [YouTube](https://www.youtube.com/watch?v=zRGRJRUWafY)
- [DEV, secondhand summary of the same video] Details of the design:
  - The mushroom power-up was chosen because the team figured a "suspicious mushroom" would be understood worldwide.
  - Hidden coins in blocks were "an easy way to reinforce the action of jumping to hit them".
  - New players tend to jump over the first mushroom, mistaking it for an enemy. The overhead blocks usually make them touch it, grow, and realize it's a power-up.
  - A "seemingly random hole with nothing in it" quietly prepares the player for what comes later.
  - Source: [SoraNews24, 9 Sep 2015](https://soranews24.com/2015/09/09/super-mario-bros-creator-explains-how-and-why-he-designed-world-1-1-of-the-8-bit-classic-%e3%80%90video%e3%80%91/)
- [DEV, secondhand and machine-read Japanese] The Goomba was made as a simpler first enemy in place of a Koopa, because stomping and then kicking a shell was too hard for first-time players. — [Gigazine](https://gigazine.net/news/20150914-mario-world-making). [TechTimes](https://www.techtimes.com/articles/83004/20150908/shigeru-miyamoto-dishes-staying-power-mario-world-1.htm) reports that the Goomba was added in a later revision of the level.
- [DEV] Super Mario 3D Land director Koichi Hayashida said its level structure is based on the four-act kishōtenketsu narrative structure: a mechanic is introduced, developed so players grow their skill, given a twist that makes them think about it differently, then concluded. — [Nintendo Life, Apr 2012](https://www.nintendolife.com/news/2012/04/super_mario_3d_land_director_shares_level_design_inspirations); [Wikipedia: Koichi Hayashida](https://en.wikipedia.org/wiki/Koichi_Hayashida)
- [CRIT] Game Maker's Toolkit's "Super Mario 3D World's 4 Step Level Design" (16 Mar 2015) frames Nintendo levels as introduction → development → twist → conclusion, and traces the approach from Super Mario Galaxy to Captain Toad. — [YouTube](https://youtu.be/dBmIkEvEBtA); [MCV summary](https://www.mcvuk.com/development/video-nintendos-level-design-secrets-in-four-steps); [Nintendo Life](https://www.nintendolife.com/news/2015/03/video_nintendos_four_step_stage_design_is_why_you_love_super_mario_games_so_much)
- [CRIT] In Super Mario 3D Land, "each level is a self contained collection of challenges focused around a particular game play mechanism which is mostly unique to that level". — [Game Developer](https://gamedeveloper.com/design/lessons-from-suzy-cube-level-design-breakdown)
- [DEV] Portal developer commentary (Valve):
  - "Portal is effectively an extended player training exercise" and "we very deliberately introduce and train each gameplay concept" (Robin Walker).
  - A gate creates "a mandatory pause in the action" to "ensure that players stop and notice the portal gun" (Jason Brashill).
  - "unnecessary objects scattered all over the place distracted players… it actually interfered with the portal training process" (Nick Maggiore).
  - "Playtesting revealed that this puzzle introduced too many new concepts at once", so two chambers were inserted to make the training "more gradual" (Chris Chin).
  - "Player training doesn't always stick, especially after the introduction of a big, new concept" (Chris Chin).
  - "Overwhelmed players tend not to digest new information" (Kim Swift).
  - "fatigue set in if we didn't break up the more complicated, deliberately paced puzzles" (Garret Rickey).
  - Source: [Portal developer commentary, wiki transcription](https://theportalwiki.com/wiki/Portal_developer_commentary)
- [DEV, secondhand] Portal was playtested practically every week (test on Friday, discuss on Monday, fix, test again on Friday), starting about one week into development. Swift and Wolpaw called playtesting the most important thing they did. — [Game Developer, "Best of GDC: The Secrets of Portal's Huge Success"](https://www.gamedeveloper.com/pc/best-of-gdc-the-secrets-of-i-portal-i-s-huge-success); [Engadget](https://www.engadget.com/2012-03-08-the-importance-of-playtesting-what-portal-2-could-have-been.html)
- [DEV] Half-Life 2 developer commentary:
  - The "Pick Up That Can" scene is about "Contextualizing tutorials – creating a story scenario in which they happen" (Charlie Brown).
  - "the game is always teaching, even when it's not by design" (Eric Smith).
  - Scripted teaching worked when "they felt natural, like the game wasn't pausing just to teach you a lesson" (Josh Weier).
  - "we aim to add enough flavor and context to training so it doesn't feel like training" (David Sawyer).
  - "players are often totally unaware of the designer's intent" (Dave Riller).
  - Source: [Combine OverWiki: HL2 developer commentary](https://combineoverwiki.net/wiki/Developer_commentary/Half-Life_2)
- [CRIT] Celeste's prologue: as Madeline falls towards the bottom edge of the screen, time stops, a bird flies down, pecks the ground and points out the dash, the game's signature one-button move. — [GDC 2023 Game Narrative Review, W. Farhat (PDF)](https://media.gdcvault.com/gdc2023/GNR/Will+Farhat+Game+Narrative+Review.pdf). A design essay argues that Celeste has no conventional tutorial: the environment makes you learn what you need to progress. — [Super Jump / Medium](https://medium.com/super-jump/making-tutorials-better-31116c02687b)
- [EMP] Andersen, O'Rourke et al., "The Impact of Tutorials on Games of Varying Complexity" (CHI 2012). Method: a multivariate experiment with 8 tutorial designs in 3 games (Refraction, Hello Worlds, Foldit) and more than 45,000 players.
  - Tutorials raised play time by up to 29% and progress by up to 75%, but only in Foldit, the most complex and least conventional game. They had a "surprisingly negligible effect" in the two simpler games.
  - Just-in-time (context-sensitive) instructions raised play time by 16% and progress by 40% in Foldit, with no effect elsewhere.
  - "We found no evidence to support the claim that restricting player freedom… improves learnability."
  - An on-demand help button reduced levels completed by 12% and play time by 15% in Refraction. Only 31% of the players who had it used it. It also reduced return rate by about 3% in Hello Worlds.
  - In one of the simpler games, 3.5% fewer players returned with context-sensitive tutorials than with no tutorial.
  - Conclusions: players "seem to learn more from experimentation than from reading text", and tutorials "may not be justified for games with mechanics that can be discovered through experimentation". Because "tutorials can harm player retention unexpectedly", tutorial implementations should be tested.
  - Limits: the tutorials tested used only pictures and text (no audio, animation or video), and the games were free web games.
  - Sources: [paper PDF](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf); [project page](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/)
- [PLAT] Apple HIG: "Ideally, people can understand your app or game simply by experiencing it". On teaching through interactivity: "People tend to grasp and retain information better when they can actually perform the task they're learning about instead of just viewing instructional material… provide an interactive onboarding experience where people can safely test an action, discover a feature, or try out a game mechanic." — [Apple HIG: Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)
- [EXPERT] NN/g notes that its research on deck-of-cards tutorials found "tutorials didn't improve task performance". Interactive walkthroughs let users "learn by doing" in a low-stakes practice round. — [NN/g, A. Kendrick, 21 Jun 2020](https://www.nngroup.com/articles/mobile-app-onboarding/)

### Inferences
- The shared mechanism across World 1-1, Portal, Half-Life 2 and Celeste has four parts:
  1. A safe space where one action is the obvious thing to try.
  2. The player acts and sees an immediate consequence.
  3. The same verb returns with a twist.
  4. Story context hides the lesson.
- Andersen's result suggests that a mainstream quiz tap is a "discoverable" mechanic. Explaining it before letting people do it is probably a poor investment: the real quiz can be the tutorial.
- Celeste's bird and Half-Life 2's can are the closest analogues to a mascot-led first moment. A character teaches one verb at the dramatic moment it is needed, then steps aside.
- These flows got good through weekly playtesting (Portal) and A/B testing (Andersen). First-run design is iterative and measured, not authored once.

### Gaps
- No primary developer source (Maddy Thorson or Noel Berry) found for the Celeste prologue's teaching intent; only secondary sources.
- The original Eurogamer article page wasn't retrieved, only the video link and secondary summaries. Miyamoto's exact wording about Mario's start position and the first Goomba is unverified.
- No GMTK transcript retrieved; the kishōtenketsu framing comes from MCV, Nintendo Life and Wikipedia summaries.
- Andersen et al. studied 2011–12 web and PC puzzle games. No comparable large experiment on mobile app onboarding was found.

---

## 2. FTUE and tutorial completion, drop-off and "time to fun" benchmarks (mobile games and apps)

### Takeaway
Public benchmarks are scarce and old. The available numbers are:
- About 65% average tutorial completion across 1.5M mobile-game users (Glispa, 2015), with only 2% of completers purchasing.
- A vendor-stated completion target of 70–80%.
- GameAnalytics' guidance that players must do something fun immediately and grasp the app's value within 2–3 minutes.

The most decision-relevant evidence comes from app A/B tests: Duolingo's lesson-before-sign-up gave about +20% DAU, and Headspace's quiz-based onboarding doubled course starts but did not increase actual meditation.

### Cited Findings
- [DATA] Glispa, 1.5M users (reported May 2015): "An average of 65 percent completed a game's tutorials, but a mere 2 percent of them went on to make a purchase." There is no comparison group and no skip-rate data. — [PocketGamer.biz](https://www.pocketgamer.biz/tutorial-completion-doesnt-drive-monetisation/)
- [DATA/opinion] devtodev (20 Dec 2016):
  - The "optimal value is 70-80%" tutorial completion. This is a stated target, not a measured average.
  - One free-to-play game had about 40% completion, which the article calls insufficient. A simple tutorial reached about 75%, with most players finishing in about 30 minutes.
  - The largest churn was at steps 1→2 and 15→16.
  - Invisible loading steps (characters, scenes, textures) caused the biggest drop-off, because the tutorial was too heavy and slow.
  - The article cites about 30% average D1 retention, without a source.
  - Source: [devtodev](https://www.devtodev.com/resources/articles/how-to-optimize-your-game-tutorial)
- [DEV/vendor guidance] GameAnalytics (T. McCalmont, updated 26 Feb 2025):
  - "Users should do something fun as soon as they open your mobile game."
  - "the user should understand why your app is great within two to three minutes."
  - Avoid paywalls, ads or forced account creation at launch.
  - "Track every single step in the tutorial and create a funnel to measure the points where users drop off."
  - The article gives no benchmarks for tutorial length, skipping or drop-off.
  - Source: [GameAnalytics](https://gameanalytics.com/blog/tips-for-a-great-first-time-user-experience-ftue-in-f2p-games)
- [EMP, company A/B] Duolingo (Gina Gotthilf, VP Growth, July 2017):
  - "Simply moving the sign-up screen back a few steps led to about a 20% increase in DAUs."
  - Years later, tuning three skippable "soft walls" plus one hard wall (shown after several lessons) "yielded an 8.2% increase in DAUs". Hard walls without soft walls "perform significantly worse".
  - Other tests: the notification copy "Hi, it's Duo" gave +5% DAU, and an in-app growth-mindset "coach" gave +7.2% D14 retention.
  - Source: [First Round Review](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- [EMP, field experiment] Headspace with Irrational Labs and Purchasely tested five onboarding variants for new free-trial users. The page is undated; its screenshots are from April 2026.
  - A short personalization quiz that still led to the default Basics course ("perceived fit") raised course starts from 31.25% to 62.97%. The quiz added 7.6 pp over defaulting without questions, which was significant.
  - Precommitment (planning how, when and where to meditate) raised app opens by 7.5% and unique open days by 4%.
  - There was "no statistically significant difference" in active meditation days for any variant, and the precommitment effect decayed after about 2–3 days.
  - Stated lesson: "real habit formation requires behavioral design across the full experience, not just during onboarding."
  - Hypotheses for the null result: users couldn't find their course again, and longer guided sessions didn't match the short breathing exercises they expected.
  - Source: [Irrational Labs case study](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)
- [CRIT, unverified search snippet] An earlier Headspace onboarding reportedly had "a 38% drop off rate between the start of the onboarding process and the end". Bundling session one into onboarding raised session-one views, but "nothing changed in regards to week two retention". — [Luma event listing (snippet only, not fetched)](https://luma.com/qioatv6c)
- [DEV/expert, anecdotal] RevenueCat (P. Meinertzhagen, 24 Aug 2023):
  - Some health apps lengthened onboarding. Me+ has about 45–50 screens and took about 7–8 minutes to reach app use.
  - Lose It! trial starts "went up double digits" as onboarding grew longer, "until we got diminishing returns". RISE's CTO said "fewer screens is not actually better" when the content is relevant.
  - Caveats: the article has no retention or LTV data, some questions don't feed personalization (a trust risk), and frictionless onboarding is "probably true for the majority of apps".
  - Source: [RevenueCat](https://www.revenuecat.com/blog/growth/why-your-onboarding-experience-might-be-too-short.md)
- [CRIT] Industry FTUE analyses argue that the FTUE must prove the game is immediately fun and that tutorials can be split into parts for self-exploration. They also suggest letting players skip parts they already know. — [Game Developer: Captain Tsubasa FTUE](https://www.gamedeveloper.com/design/ftue-analysis-in-captain-tsubasa-dream-team-); [Grasping Games: COD Mobile FTUE](https://graspinggames.substack.com/p/cod-mobile-first-time-user-experience)

### Inferences
- Onboarding completion is a proxy, not the goal. Glispa (65% completion, 2% purchase) and Headspace (starts doubled, practice unchanged) both show that onboarding "wins" may not carry into the behavior that matters. For Stway, the useful outcomes are "first real scene completed" and D1/D7 return.
- The only time anchors with a source are "do something fun as soon as they open" and "value within two to three minutes" (GameAnalytics). Every non-interactive beat spends that budget.
- Long, questionnaire-style onboarding has anecdotal support for trial-start conversion in paid health apps. It doesn't address immersive or game-like flows, and it conflicts with the user's "short and functional" brief.

### Gaps
- No Deconstructor of Fun, Unity or GDC FTUE benchmark with numbers was retrieved. Unity's FTUE tips page didn't render, and the GDC 2019 Deconstructor of Fun session listing had no content. Search budget ran out before more targeted queries.
- No published "time to fun" benchmark in seconds for mobile games found, beyond GameAnalytics' 2–3 minutes to grasp value.
- No onboarding completion benchmarks for faith/Bible or education apps, and no Brazil-specific data.

---

## 3. Mechanics that carry emotion (ludonarrative harmony) and how many mechanics to introduce

### Takeaway
Short emotional games make the action itself the message:
- Florence (about 30 minutes, wordless) conveys a relationship through tiny literal interactions.
- Journey removed power, names and lobbies, leaving jump and chirp.
- Gris starts without a jump to say "something is wrong".
- Sky aims to be "a nudge, rather than a leash".

On mechanic count, designers converge on one central mechanic per unit (Mario's levels, Monument Valley's levels). Valve found that several new concepts at once overwhelm players. Emotion tends to come from how one mechanic changes over time, not from adding mechanics.

### Cited Findings
- [DEV] Florence (Mountains; Ken Wong):
  - Puzzles serve as metaphors for emotional beats. "We depict an event in their relationship quite literally": choosing what goes on a shelf, shaking Polaroids. Removing objects from the shared shelf marks a sad turn.
  - Interactions make the player act out the scene instead of tapping through dialogue.
  - "The feeling or story has to come from the interactions, not from the images -- and there's no dialogue in Florence." Many prototype levels failed this test: "more than half of them didn't work."
  - The interactions are "so simple and naked and not about 'winning'" that players must "give them meaning in their own mind".
  - The naive art style leaves room for projection. Music works as voice: cello for Krish, piano for Florence.
  - Source: [Game Developer, J. Couture, 2 Mar 2018](https://gamedeveloper.com/audio/designing-i-florence-i-to-convey-the-ineffable-feeling-of-being-in-love)
- [CRIT] Florence takes about 30 minutes per playthrough and has 20 chapters in 6 acts, linear by design. As Florence grows comfortable with Krish, the puzzles get easier. It won the Apple Design Award 2018, a BAFTA (Mobile Game) and the 2019 Webby for Best Game Design. — [Wikipedia: Florence](https://en.wikipedia.org/wiki/Florence_(video_game)), citing [Sydney Morning Herald](https://www.smh.com.au/technology/florence-review-wordless-love-story-is-brief-and-breathtaking-20180314-p4z4b8.html)
- [CRIT] Florence's conversation mechanic, from critics rather than the developers:
  - Speech bubbles are puzzles with more pieces when the couple first meet, and fewer as the date goes on.
  - In arguments the bubbles turn sharp and the pieces turn red.
  - Later, the couple appear as puzzle pieces with no matching connectors.
  - Sources: [Game Developer, "Moments from Florence"](https://gamedeveloper.com/design/moments-from-florence); [Game Informer review](https://gameinformer.com/games/florence/b/ios/archive/2018/02/20/florence-game-informer-review)
- [DEV] Ken Wong's GDC 2019 postmortem, "Letting Go":
  - Wong called Florence "a perfect example of how you convey story and emotion through mechanics" (MCV).
  - The team tests ideas step by step, with blind playtests, and argues that making a short game is not a bad thing (80.lv).
  - Japanese press reported his conclusions: mechanics can evoke emotion, narrative techniques should be used as needed, and games can be short.
  - Sources: [GDC Vault](https://gdcvault.com/play/1025694/Letting-Go-A-Florence); [MCV/DEVELOP](https://mcvuk.com/?p=23751); [80.lv](https://80.lv/articles/gdc-a-florence-postmortem); [Game Watch (JP)](https://game.watch.impress.co.jp/docs/news/1175744.html)
- [DEV] Journey (Jenova Chen, DICE, Feb 2013):
  - "I want the interaction to be about exchange of emotions or feelings, rather than exchange of blows." Hence "Then we have to get rid of the power."
  - There is no lobby, and the partner's name is shown only in the credits ("most peoples names are very aggressive").
  - The only controls are jump and a chirp.
  - "we had to focus on the emotion we wanted to present."
  - Sources: [MCV/DEVELOP, 8 Feb 2013](https://mcvuk.com/development-news/jenova-chen-reveals-secrets-of-journey-design/); [GDC 2013 "Designing Journey" (emotional arc)](https://gdcvault.com/play/1017700/Designing)
- [DEV] Sky: Children of the Light (Chen, Apple "Behind the Design", 17 Jul 2020):
  - "At its core, Sky is a game about compassion and generosity."
  - "For design and for entertainment, it is all about that change of acceleration… That pulse is what touches us emotionally."
  - "The best design is a nudge, rather than a leash… We are not here to distract you. We are not here to force and bully you to do anything."
  - "Players without a console controller experience would never put two hands on the screen at the same time."
  - The team worked to make the game "perform well and preserve battery life on device".
  - Source: [Apple Developer](https://developer.apple.com/news/?id=zm47it7t)
- [CRIT/DEV] Gris (Nomada Studio):
  - There are no fail states, and puzzles can be finished "on the second or third try".
  - The team consulted a psychologist about grief.
  - The player can't jump at the start, which reinforces that "something is wrong with this girl".
  - Abilities are added over the game (heavy block, constellation paths, song).
  - Sources: [Wikipedia: Gris](https://en.wikipedia.org/wiki/Gris_(video_game)), citing [EGMNOW](https://egmnow.com/recovering-hearts-the-games-challenging-mental-health-stigmas/) and [Red Bull](https://www.redbull.com/ng-en/gris-preview-interview)
- [CRIT/DEV] Monument Valley (ustwo):
  - Wong aimed for "each frame of the gameplay worthy of public display".
  - The game was designed so most players could finish it. More than 1,000 beta testers averaged 90 minutes to complete it.
  - Each of the ten levels has a different central mechanic.
  - Colour signals where the player can interact, and players find the goal by exploring rather than through direct guidance.
  - Sources: [Wikipedia: Monument Valley](https://en.wikipedia.org/wiki/Monument_Valley_(video_game)), citing [Wired 2013](https://www.wired.com/2013/12/monument-valley-a-gorgeous-game-thats-like-an-m-c-escher-come-to-life/), [Polygon 2014](http://www.polygon.com/2014/3/18/5522874/monument-valley-everyone-finish) and [Edge 2013](http://www.edge-online.com/news/whale-trail-studio-ustwos-next-game-revealed-monument-valley/)
- [DEV] A Short Hike (Adam Robinson-Yu):
  - The goal was to "encourage exploring the road less travelled, and have your curiosity be rewarded" and to "design the game as a tiny open world".
  - Mini-games "break up the hiking" while the pacing still feels good.
  - Source: [PlayStation Blog, 5 Aug 2021](https://blog.playstation.com/2021/08/05/crafting-a-tiny-open-world-a-look-behind-the-scenes-at-the-creation-of-a-short-hike/)
- [CRIT] A Short Hike gates progress with natural walls and stamina feathers, and signs always point to the summit. It won the IGF 2020 Seumas McNally Grand Prize. — [Wikipedia: A Short Hike](https://en.wikipedia.org/wiki/A_Short_Hike). GDC 2020 postmortem: [YouTube](https://www.youtube.com/watch?v=ZW8gWgpptI8)
- [DEV] On mechanic count, Portal's commentary says "this puzzle introduced too many new concepts at once" and "Overwhelmed players tend not to digest new information". — [Portal commentary](https://theportalwiki.com/wiki/Portal_developer_commentary)
- [PLAT] Apple: "if you try to teach too much, people can feel overwhelmed and may be less likely to remember what they learned." A context-specific tip "lets them concentrate on a single action or task before encountering new information". — [Apple HIG: Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)
- [EMP] Andersen et al. name, as open work, how to "break down a complex game into smaller 'chunks' that can be learned through exploration". — [CHI 2012 PDF](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf)

### Inferences
- There are two kinds of "mechanic":
  - (a) Skills the player must learn and remember, such as Journey's jump and chirp or Portal's portals. Keep these to one or two.
  - (b) One-off literal gestures, such as Florence's tooth-brushing or Polaroid-shaking. These need no teaching because the gesture is obvious and used once for one emotional beat.

  The "too many mechanics" feedback most likely concerns gestures that each needed explaining.
- Emotion is carried by change within the same mechanic rather than by new mechanics: Florence's puzzle pieces getting fewer, then more; Sky's "change of acceleration"; Gris's restricted, then restored, abilities. This is the kishōtenketsu "twist" applied to feeling.
- Literalness works in Florence because the actions are mundane and relatable and the art leaves room to project. That differs from grand literal symbolism. This is an inference about the "literal/cliché" feedback.
- Restriction is expressive. Gris's missing jump and Journey's removal of power show that taking a verb away can say more than adding one.

### Gaps
- Florence's per-chapter mechanic count and the GDC talk's specifics (what was cut and why) not retrieved; GDC Vault requires login.
- Journey's GDC 2013 emotional-arc details not retrieved. Adventure Gamers says co-op mechanics were cut after playtests but doesn't name them. — [Adventure Gamers](https://adventuregamers.com/article/designing_journey)
- No primary source found on Sky's first-time-player flow or its wordless communication design, no Gris developer quotes on text-free design, and Polygon's Monument Valley article couldn't be fetched directly.
- No controlled study found on the optimal number of mechanics in a short interactive experience. The evidence is designer practice plus general cognitive-load guidance.

---

## 4. Mascot- and character-led onboarding, and pedagogical-agent research

### Takeaway
In products (Duolingo, Bears Gratitude, Finch), characters work mainly as motivation, welcome and reward: they react to what the user does more than they instruct. Research is consistent with this:
- An agent's presence improves learners' perceptions (the persona effect).
- Learning gains are small, and larger for younger learners.
- An agent reduces cognitive load only when it guides (cues, points) rather than explains.
- An agent can split attention and distract.

### Cited Findings
- [DEV] Duolingo (Apple "Behind the Design", 5 Jun 2023):
  - Duo is "the famously tenacious owl mascot".
  - The characters' "subtle animations when people get something right are a reward in themselves".
  - "A lot of that character interaction was informed by seeing how people connected with Duo."
  - Duolingo's Sims: "we're not an education company. We're a fun and motivation company."
  - Source: [Apple Developer](https://developer.apple.com/news/?id=jhkvppla)
- [DEV] Duolingo blog (Greg Hartman, 10 Nov 2020):
  - Characters exist to "make it easier for our learners to spend time within our product".
  - They appear in most exercises and "speak" the sentence being translated. Each has a unique animation for correct answers, and "mid-lesson animations" reward several correct answers in a row.
  - They share Duo's design language: simple geometric shapes, large expressive eyes, detached feet.
  - The post reports no metrics.
  - Source: [Duolingo Blog](https://blog.duolingo.com/building-character/)
- [EMP, company A/B] Duolingo's mascot-voiced notification "Hi, it's Duo" gave +5% DAU, and the lesson-before-sign-up change gave about +20% DAU. — [First Round Review](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- [CRIT] In Duolingo's onboarding, Duo is the central illustration, with a speech bubble saying "Just 7 quick questions before we start your first lesson!", and a transition screen shows Duo reading on a stack of books. — [ScreensDesign teardown](https://screensdesign.com/articles/duolingo-onboarding-design/)
- [CRIT, search-snippet level] Duolingo animates in-lesson characters with Rive state machines (idle breathing, blinking, emotion reactions, mouth visemes). It said manually animating lip movement for ten World Characters was "completely out of the question". — [Duolingo Blog: visemes](https://blog.duolingo.com/world-character-visemes); [Rive customer story](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life)
- [CRIT, award] Duolingo won the ADA 2023 Delight and Fun award: "As anyone who's crossed paths with Duolingo's endearingly tenacious mascot can attest, delight and fun have always been central to the app's success." — [Apple Design Awards 2023](https://developer.apple.com/design/awards/2023/)
- [CRIT, award] Bears Gratitude won the ADA 2024 Delight and Fun award: "the bears and other characters are super-huggable and turn up in delightfully unexpected places. But they also serve as a welcoming way into the content." — [ADA 2024](https://developer.apple.com/design/awards/2024/)
- [CRIT, award] Harvee, an ADA 2026 Social Impact finalist: its data is "all guided by a friendly little guy who sits at the center of the experience and serves as an avatar for a person's state." — [ADA 2026](https://developer.apple.com/design/awards/)
- [CRIT] Finch (self-care pet):
  - Onboarding flow: choose an egg colour to hatch ("the first of many customization options"), set pronouns, name the "birb", pick personality traits, then answer a series of questions with a progress bar.
  - A design critique says the early steps lack a progress bar, which creates a "gulf of evaluation", and that high-friction onboarding risks abandonment. — [IXD@Pratt, 17 Feb 2026](https://ixd.prattsi.org/2026/02/design-critique-finch-self-care-pet-ios-app/)
  - A teardown of 10 recorded screens shows the pet (Piper) asking for the user's name in a conversational screen, and a celebratory sunburst at hatching. — [ScreensDesign](https://screensdesign.com/articles/finch-app-onboarding-design/)
  - A 2026 review mentions an early free-vs-premium prompt (search snippet only). — [Slate](https://slate.com/technology/2026/09/finch-app-self-care-wellness-review.html)
- [DEV] Headspace starts users small: "Take 10" (10 minutes a day for 10 days), with a short breathing exercise early in the home playlist. It has roughly a 7–30-day window to show value. — [Kristen Berman, 12 Dec 2024](https://kristenberman.substack.com/p/what-design-teams-can-learn-from). Headspace won the ADA 2023 Social Impact award. — [ADA 2023](https://developer.apple.com/design/awards/2023/)
- [EMP] Lester et al., "The Persona Effect" (CHI 1997), tested 100 middle-school students with the agent "Herman the Bug". "the presence of a lifelike character in an interactive learning environment—even one that is not expressive—can have a strong positive effect on student's perception of their learning experience". Well-designed personae were rated helpful, credible and entertaining. The effect is on perception, not on learning as such. — [CHI 97 paper](https://chi1997.acm.org/proceedings/paper/jl.html); [PDF](https://www.inf.ed.ac.uk/teaching/courses/irm/reviews/old-papers/lester.pdf)
- [EMP, meta-analysis] Schroeder, Adesope & Gilbert (2013), *Journal of Educational Computing Research* 49(1):1–39:
  - 43 studies with 3,088 participants.
  - A small but statistically significant effect of pedagogical agents on learning.
  - More beneficial for K-12 than for post-secondary learners.
  - Agents communicating through on-screen text facilitated learning more than narrating agents.
  - Source: [WSU repository record](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/How-Effective-are-Pedagogical-Agents-for/99900601056901842)
- [EMP, meta-analysis] Li, Wang, Ding, Zhang & Wang (2025), *Frontiers in Psychology* 16:1635465, on cognitive load (24 papers, 37 contrasts):
  - Pooled effect g = −0.053, a negligible reduction.
  - Cartoon agents gave a small significant reduction (g = −0.122); human-like and real-human agents did not.
  - Guiding agents reduced load (g = −0.174); explaining agents did not (g = 0.011).
  - Self-paced learning reduced load; voice type was not a moderator.
  - The authors write that social cues "can be viewed as an additional working memory load" and "can lead to a distraction effect that inhibits learning". They cite eye-tracking evidence that "the presence of the instructional agent distracted students from other visual elements", and note that learners "must divide their attention between the instructional agent and the instructional message".
  - Caveat: the paper has internal inconsistencies (study counts, some table values).
  - Source: [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC12328452/)

### Inferences
- The persona effect concerns perception and motivation, while learning gains are small. That is the useful part for onboarding, whose job is motivation and a first action rather than instruction: Anan can make the first minute feel warm and guided without having to "teach".
- The research favours a guiding role (cueing where to act, reacting to outcomes) over an explaining role (talking at the user). Duolingo's pattern — the character voices the content and celebrates the correct answer — is a guiding/reacting role.
- To avoid split attention, Anan's reactions should come after the user's action and appear near it, not compete with the decision moment.
- Schroeder's text-over-narration finding, together with Duolingo's speech bubbles, supports short text bubbles over voice-over. Text also works with the sound off. The meta-analytic heterogeneity is high, so this is a lean, not a rule.
- Characters don't make a flow game-like by themselves. Finch's memorable moment is a single meaningful act (hatching your companion), followed by a long questionnaire that critics flag as friction.

### Gaps
- No Bible or faith app with mascot- or character-led onboarding was examined (YouVersion, Hallow, Bible App for Kids, Glorify etc.); the search budget ran out. Needs a follow-up.
- The exact overall effect size in Schroeder et al. (2013) wasn't verified because the full text was inaccessible. A newer Schroeder K-12 meta-analysis (reported g = 0.42 for learning and 0.48 for motivation, "under review") appeared only in a search summary and is unverified.
- Craig, Gholson & Driscoll (2002, *J. Educational Psychology* 94:428–434), the classic study on agent properties and redundancy, is confirmed to exist but its results weren't verified. Mayer's "image principle" research was not retrieved.
- No data found on how a mascot affects onboarding completion in apps, other than Duolingo's notification test.

---

## 5. Emotional design, microinteractions, haptics and motion (including reduced motion)

### Takeaway
Norman's model explains three ways the first minute has to land: visceral (beautiful at a glance), behavioral (works effortlessly), reflective (means something to me). Microinteractions (trigger → feedback) are where this happens. Haptics measurably raise perceived quality and positive affect in some studies, but Apple and Google both warn strongly against overuse, long vibrations, and "buzzy" low-end actuators. Motion should be purposeful, brief, cancellable and optional.

### Cited Findings
- [EXPERT] Norman's three levels of design:
  - Visceral: appearance and immediate, automatic feelings.
  - Behavioral: "the pleasure and effectiveness of use" (usability, errors, effort).
  - Reflective: conscious meaning and self-image ("Does it appeal to my self-image, to my pride?").
  - The levels interact: the reflective can outweigh behavioral shortcomings, and visceral appeal can be misused to push users against their interest.
  - Source: [IxDF, A. Komninos](https://ixdf.org/literature/article/norman-s-three-levels-of-design)
- [EXPERT] Microinteractions (Dan Saffer's book) are "trigger-feedback pairs". Feedback is "a narrowly targeted response to the trigger", placed near the trigger. Microinteractions "shouldn't be fluffy and should always serve a purpose", and "an aggressive animation would be too intrusive." — [NN/g, A. Kendrick, 21 Oct 2018](https://www.nngroup.com/articles/microinteractions/)
- [PLAT] Android haptics design principles:
  - "When it comes to haptic feedback on mobile devices, less is more. Too much vibration can be annoying and even numbing to the hands… which may lead the user to quickly turn off all haptics."
  - There are three classes of haptics: clear, rich and buzzy. "Rich haptics are supported by fewer devices, so it's important to have a fallback strategy."
  - "low-end mobile phones with low-performance haptic actuators or drivers tended to produce buzzy long vibrations." "Given the choice of buzzy haptics or no haptics for touch feedback, choose no haptics."
  - Prefer `HapticFeedbackConstants`, because "the platform can provide fallback behavior if a more complex effect isn't supported".
  - Match strength to importance, and "create effects that become stronger as the interaction reaches a target".
  - Design haptics together with visuals and audio. Out-of-sync haptics are unsettling, and users "may perceive the haptic actuator to be broken".
  - Avoid legacy one-shot vibrations. A good keyclick lasts 10–20 ms, but the actuator may keep ringing for another 20–50 ms.
  - Source: [Android Developers: Haptics design principles](https://developer.android.com/develop/ui/views/haptics/haptics-principles)
- [PLAT] Apple HIG, Playing haptics (change log May 2024):
  - Build "a clear, causal relationship between each haptic and the action that causes it". A haptic that doesn't reinforce cause and effect "can be confusing and seem gratuitous".
  - Match a haptic's intensity and sharpness to the animation it accompanies.
  - "Avoid overusing haptics": a haptic can "become tiresome when it plays frequently". "Often, the best haptic experience is one that people may not be conscious of, but miss when it's turned off."
  - "In most apps, prefer playing short haptics that complement discrete events… long-running haptics in an app can dilute the meaning of the feedback and distract people from their task."
  - "Make haptics optional."
  - Source: [Apple HIG: Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics)
- [EMP, sponsor-funded] IPG Media Lab, MAGNA and Immersion (2016), 1,137 Android users:
  - Haptic-enhanced video ads raised happiness from 37% to 44% and excitement from 30% to 38%, with +50% brand favorability.
  - Purchase intent or consideration among new customers rose from 15% to 25%, with no effect on existing customers. Early adopters were especially responsive.
  - The report's advice: "Don't overdo it. Less is often more."
  - The "connection" metric is reported inconsistently: 13% to 21% (WARC) versus a "62% increase" (Immersion).
  - Sources: [WARC](https://www.warc.com/NewsAndOpinion/News/Tapping_touch_for_mobile/38106); [Immersion](https://www.immersion.com/study-unveils-touchsense-ads-lead-to-brand-lift/); [Marketing Dive](https://www.marketingdive.com/news/study-video-ads-get-50-lift-with-tactile-add-ons/434820/)
- [EMP] Merchel et al. (2009), audio-tactile feedback for touch screens: a no-feedback condition was rated clearly lower in overall quality than tactile conditions, with no significant differences among five tactile waveforms. — [TU Dresden PDF](https://tu-dresden.de/ing/elektrotechnik/ias/aha/ressourcen/dateien/professur/publikationen/Merchel2009c_-_Audiotactile_feedback_for_touch_screens.pdf) (abstract-level reading)
- [EMP] Hoggan, Brewster & Johnston (CHI 2008, DOI 10.1145/1357054.1357300) studied tactile feedback for finger text entry on touchscreen phones. This line of work is reported to show that tactile feedback significantly improves touchscreen typing; the exact numbers were not verified. — [Glasgow record](https://eprints.gla.ac.uk/43811)
- [PLAT] Apple HIG, Motion (change log through 9 Sep 2025):
  - "Add motion purposefully… Don't add motion for the sake of adding motion. Gratuitous or excessive animation can distract people and may make them feel disconnected or physically uncomfortable."
  - "Make motion optional… avoid using it as the only way to communicate important information… supplement visual feedback by also using alternatives like haptics and audio."
  - "Aim for brevity and precision in feedback animations."
  - "Let people cancel motion… don't make people wait for an animation to complete… especially if they have to experience the animation more than once."
  - Games should hold a consistent 30–60 fps.
  - visionOS guidance warns against sustained oscillation around 0.2 Hz.
  - Source: [Apple HIG: Motion](https://developer.apple.com/design/human-interface-guidelines/motion)
- [PLAT] WCAG 2.3.3 Animation from Interactions (Level AAA): "Motion animation triggered by interaction can be disabled" unless it is essential. The criterion protects people with vestibular disorders, whose reactions can include distraction, dizziness, headaches and nausea (severe cases may need bed rest). Sufficient techniques include honoring `prefers-reduced-motion`. — [W3C Understanding 2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html)
- [PLAT] Flutter: `MediaQueryData.disableAnimations` "corresponds to Android's 'Remove animations' accessibility setting". It does not reflect iOS Reduce Motion, which is exposed separately as `AccessibilityFeatures.reduceMotion`. `AnimationController` adjusts to the flag, and custom explicit animations should check it and shorten or skip non-essential motion. — [Flutter API](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html)
- [PLAT, Google's claim without a linked study] "User research shows that perceived startup time is less when viewing an animation" (said of splash icon animations of up to 1 s). — [Android: Splash screens](https://developer.android.com/develop/ui/views/launch/splash-screen)

### Inferences
- The draft's prologue spends most of its time on the visceral level (darkness, heartbeat, light). The rejected concepts ("too much cinema") suggest the behavioral level — I act and it responds — should dominate. The reflective level (this is about my life with Scripture) can be carried by the pain and turn content rather than by spectacle.
- Haptics should mark cause→effect moments: the hold starting, ticks rising as the hold nears its threshold, a correct answer. They shouldn't be ambient atmosphere.
  - A free-running heartbeat on a black screen is the kind of "long-running haptic in an app" that Apple says dilutes meaning.
  - Android's "stronger as the interaction reaches a target" pattern fits press-and-hold directly.
- On low-end Android, the legacy one-shot or pattern vibration path is what tends to feel buzzy. If a device lacks amplitude control or primitives, the guideline-compliant choice is to drop the effect rather than approximate it.
- Every haptic or motion beat needs an equivalent that is neither motion nor haptic (a visual state change or text), for users with Remove animations or Reduce Motion on, or vibration off.

### Gaps
- Saffer's full four-part model (trigger, rules, feedback, loops & modes) was not retrieved from a primary page. microinteractions.com now redirects to an unrelated domain and should not be cited.
- No peer-reviewed study found on haptics and onboarding completion or retention specifically. The evidence covers perceived quality, affect and typing performance.
- No data found on the haptic actuator quality of specific low-end devices such as the Redmi Note 8.
- No data on what share of users enable Remove animations or Reduce Motion, in Brazil or globally.

---

## 6. Platform guidance (Apple HIG, Material Design / Android, NN/g)

### Takeaway
Platform sources agree. People should be able to understand the app by using it. If there is onboarding, it should be fast, fun, optional and interactive, shown once, and kept out of the launch sequence. Sign-in and non-essential setup should be deferred, permissions requested in context, and education never forced up front.

### Cited Findings
- [PLAT] Apple HIG, Onboarding (change log 10 Jun 2024):
  - "design a flow that's fast, fun, and optional. When available, onboarding occurs after launching is complete — it isn't part of the launch experience."
  - "Teach through interactivity", and prefer context-specific tips (TipKit) to a single flow.
  - For a required flow: "design a brief, enjoyable experience that doesn't require people to memorize a lot of information. When onboarding is quick and entertaining, people are more likely to complete it."
  - If people skip an optional tutorial, "don't present it again on subsequent launches", but keep it findable.
  - "Keep onboarding content focused on the experience you provide."
  - Splash screens: "Aim to display your splash screen just long enough for people to absorb the information at a glance without feeling that it's delaying their experience."
  - "Don't let large downloads hinder onboarding." Avoid licensing details. "Postpone nonessential setup flows or customization steps", using sensible defaults.
  - Permissions: request in onboarding only if the app can't function without them; otherwise "when people first access the specific function".
  - "Prefer letting people experience your app or game before prompting them for ratings or purchases."
  - Source: [Apple HIG: Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)
- [PLAT] Apple HIG, Managing accounts: "Delay sign-in for as long as possible. People often abandon apps when they're forced to sign in before they can do anything useful… give people a chance to get a sense of what your app or game does before asking them to make a commitment to it." — [Apple HIG: Managing accounts](https://developer.apple.com/design/human-interface-guidelines/managing-accounts)
- [PLAT] Material Design (M1, legacy), Onboarding:
  - "Show onboarding to first-time users. Don't show it to returning users." One stated goal is engagement in the first seven days.
  - Three models:
    - **Self-Select**: a short series of choices on one screen, fewer than ten. "Do offer choices with a noticeable effect"; "Don't ask for preferences that normal use would reveal".
    - **Quickstart**: start directly in the app. "Don't force education up front"; "Do prioritize the action most tied to seven-day engagement"; give users something to do instead of a blank screen.
    - **Top User Benefits**: an autoplay carousel of up to three benefits, rotating every 2–3 s and pausing on touch. "Don't show app UI before users have experienced it."
  - After onboarding, users should land where they can act on what they just learned.
  - Source: [Material Design (M1): Onboarding](https://m1.material.io/growth-communications/onboarding.html)
- [PLAT] Android splash screen: for the animated icon, "we recommend not exceeding 1,000 ms on phones", with any delayed start no longer than 166 ms. "make sure the motion can be comfortably skipped." Dismiss the splash only once the UI is visually stable; a branding image is discouraged. — [Android: Splash screens](https://developer.android.com/develop/ui/views/launch/splash-screen)
- [EXPERT] NN/g (A. Kendrick, 21 Jun 2020):
  - "avoid creating app onboarding whenever possible", and invest in usability instead.
  - Onboarding is justified when the app needs user information, depends on context, or has unfamiliar features. Test without onboarding first.
  - Deck-of-cards tutorials are not recommended: they make simple apps look complicated and strain memory. If used, show a visible skip, keep the cards few, and cover one concept per card.
  - Promotional content belongs on the store page, and visual customization such as colour schemes "doesn't belong in onboarding".
  - Interactive walkthroughs should feel like a practice round.
  - Instructional onboarding "should be brief, optional".
  - Source: [NN/g](https://www.nngroup.com/articles/mobile-app-onboarding/)

### Inferences
- Stway's flow maps onto Material's Self-Select (the pain cards) plus a Quickstart-like real demo. The guidance argues for keeping the self-select step to one screen, with choices that visibly change the experience.
- Since onboarding "isn't part of launch" and shouldn't be shown to returning users, the prologue must be first-run only and must not double as a splash. The system splash (up to 1 s) should hand off quickly.
- "Optional" and "let people cancel motion" imply that a hold gate is fine as the user's own action, but there should also be a way forward that doesn't require finishing the ritual (inference).

### Gaps
- No Material Design 3 onboarding page was retrieved: the M2 page didn't render and the M1 page is legacy. No current Android first-run UX guideline beyond splash, haptics and performance was found.
- Android's guidance on requesting permissions in context wasn't fetched; Apple's covers the same principle.

---

## 7. Failure modes: cinematic intros, unskippable or overlong tutorials, too many mechanics, jank on low-end Android

### Takeaway
The failure modes are well documented in guidance and practitioner data, but there is essentially no public skip-rate data for app intros. The main risks are:
- Non-interactive spectacle that delays the first action.
- Gates the user can't get past.
- Teaching too much at once.
- Heavy assets that cause loading and jank (the biggest drop-off in one documented tutorial funnel).
- Haptics that feel buzzy on cheap actuators.

### Cited Findings
- [PLAT] Apple says onboarding "isn't part of the launch experience", and a splash should show only "just long enough… without feeling that it's delaying their experience". It also says "Let people cancel motion", and that teaching too much overwhelms people and hurts recall. — [Apple HIG: Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding); [Apple HIG: Motion](https://developer.apple.com/design/human-interface-guidelines/motion)
- [PLAT] Android caps the splash animation at a recommended 1,000 ms and says it must be comfortably skippable. — [Android: Splash screens](https://developer.android.com/develop/ui/views/launch/splash-screen). Material: "Don't force education up front". — [Material M1](https://m1.material.io/growth-communications/onboarding.html)
- [EMP] Tutorials and help "can harm player retention unexpectedly". Restricting player freedom showed no benefit, and a help button cost 12% of progress and 15% of play time in Refraction. — [Andersen et al. 2012](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf)
- [DEV] Portal's commentary describes three related failures: too many concepts at once, fatigue from unbroken complex puzzles, and clutter distracting players from the training. — [Portal commentary](https://theportalwiki.com/wiki/Portal_developer_commentary)
- [DATA] In a devtodev case, heavy and slow tutorial steps (invisible loading of characters, scenes and textures) produced the biggest drop-off. — [devtodev](https://www.devtodev.com/resources/articles/how-to-optimize-your-game-tutorial)
- [CRIT, search-snippet level] Critique of Fabulous's long, commitment-heavy onboarding: it asks for a lot of information without first building trust, and its success may partly come from filtering out unmotivated users through a tedious process. A Product Hunt commenter called the commitment contract "creepy". — [The Behavioral Scientist](https://www.thebehavioralscientist.com/articles/fabulous-app-product-critique-onboarding); [Product Hunt](https://www.producthunt.com/p/fabulous/fabulous-for-ios-2?page=2)
- [EMP] At Headspace, doubling first-course starts did not increase meditation days, so an onboarding "win" may not transfer to real use. — [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)
- [PLAT] Android rendering thresholds:
  - Each frame must render in under 16 ms for 60 fps (11 ms at 90 fps, 8 ms at 120 fps). A missed deadline drops the whole frame, which users see as jank.
  - Frozen frames take more than 700 ms and are most common at app startup and screen transitions. "No frames in your app should ever take longer than 700ms to render."
  - "Run your app on a slower device to exacerbate the problem."
  - Animate drawing properties (translation, rotation, alpha) rather than layout. Avoid `clipPath`, editing large paths every frame, and oversized bitmap uploads.
  - Source: [Android: Slow rendering](https://developer.android.com/topic/performance/vitals/render)
- [PLAT] Flutter performance best practices:
  - `saveLayer()` "is particularly disruptive to rendering throughput" on mobile GPUs.
  - "Avoid using the Opacity widget, and particularly avoid it in an animation. Use AnimatedOpacity or FadeInImage instead." Also "Avoid clipping in an animation."
  - Pass static subtrees as the `child` of `AnimatedBuilder` so they aren't rebuilt every tick.
  - At 60 Hz the budget is 8 ms to build plus 8 ms to render. "consider performance for the lowest device you are targeting", and measure in profile mode.
  - Source: [Flutter: Performance best practices](https://docs.flutter.dev/perf/best-practices)
- [PLAT] Flutter's Impeller renderer has been the default on Android API 29+ since Flutter 3.27. "On devices running lower versions of Android or don't support Vulkan, Impeller falls back to the legacy OpenGL renderer." Impeller precompiles shaders at engine-build time, which avoids runtime shader compilation. The docs reflect Flutter 3.50 and were updated 21 Aug 2026. — [Flutter: Impeller](https://docs.flutter.dev/perf/impeller)
- [PLAT] Low-end actuators tend to produce buzzy haptics, and Android's guidance in that case is to "choose no haptics". — [Android haptics principles](https://developer.android.com/develop/ui/views/haptics/haptics-principles)

### Inferences
- "Too much cinema" matches the documented failure: time spent watching before the first meaningful action. The games' fix isn't to remove beauty but to make the beautiful moment the result of the user's action, and keep it short.
- Frozen frames cluster at transitions, which is exactly where onboarding beats change (darkness → light → path → mascot → cards). Each transition is a jank risk on a Redmi-Note-8-class device. Full-screen gradients, blurs, opacity layers and particles in the prologue are the likely costs.
- The rendering path differs by device (Impeller on Vulkan versus legacy OpenGL), so the prologue has to be profiled on the real low-end target, not only on an emulator or a flagship phone.

### Gaps
- No public skip-rate data found for app intro animations, splash videos or unskippable game intros. The search budget ran out before targeted queries, for example on Netflix "Skip Intro" usage or console cutscene-skip telemetry.
- No data found on onboarding drop-off caused by jank specifically.
- The Redmi Note 8's Android version, Vulkan support and haptic actuator type were not verified here. Check on the device which renderer is active, `Vibrator.hasAmplitudeControl()`, and which haptic primitives are supported.

---

## 8. Exemplars: praised immersive onboardings and what makes them work (with length where known)

### Takeaway
Award citations praise onboarding that:
- makes the core interaction "instantly clear" with "simple and fun" gestures (Rytmos);
- grounds players in the world quickly (Afterplace);
- uses characters as a welcoming way in (Bears Gratitude, Duolingo).

Published durations are rare. Where they are known, the praised flows reach the first real activity quickly: Duolingo asks "7 quick questions" and then runs a lesson, with sign-up deferred. Long quiz funnels (Me+, later Fabulous) sell well in health apps but draw criticism for friction.

### Cited Findings
- [CRIT, award] Rytmos won the ADA 2024 Interaction award: "The onboarding makes gameplay instantly clear, and the gestures are simple and fun." — [ADA 2024](https://developer.apple.com/design/awards/2024/)
- [CRIT, award] ADA 2023 citations:
  - Afterplace (Delight and Fun, game winner): "The game's clever onboarding grounds players in the world."
  - stitch. (Inclusivity winner): "with its fun onboarding", plus "soothing music, and a gentle vibe".
  - MARVEL SNAP (Innovation winner): "delightfully deployed haptics".
  - Railbound (Interaction winner): "adorable characters that pop up along the way".
  - Source: [ADA 2023](https://developer.apple.com/design/awards/2023/)
- [CRIT, award] Other app placings:
  - Duolingo: ADA 2023 Delight and Fun winner, and a Social Impact finalist.
  - Headspace: ADA 2023 Social Impact winner.
  - Gentler Streak: ADA 2023 Visuals & Graphics finalist, then ADA 2024 Social Impact winner ("powered not by insistent reminders but an optimistic and encouraging vibe").
  - Ahead: Emotions Coach: ADA 2024 Social Impact finalist.
  - Bears Gratitude: ADA 2024 Delight and Fun winner.
  - Sources: [ADA 2023](https://developer.apple.com/design/awards/2023/); [ADA 2024](https://developer.apple.com/design/awards/2024/)
- [CRIT, award] ADA 2026:
  - Moonlitt (Interaction winner) is praised for "easy onboarding".
  - (Not Boring) Camera (Visuals & Graphics finalist) for "giant buttons and haptic scroll wheels".
  - PowerWash Simulator for "specific haptic feedback for each hose nozzle".
  - Harvee for its "friendly little guy" avatar.
  - Source: [ADA 2026](https://developer.apple.com/design/awards/)
- [DEV] Fabulous won a 2016 Material Design Award ("Charming Engagement").
  - Its onboarding asked new users to commit right away by checking boxes for three morning-routine goals. The checkbox was used for its psychological effect, not for personalization.
  - Motion runs leftward to create momentum, with brisk pacing, and the team spent months refining the sequence.
  - Co-founder Taylor Ling: "asking the user to check boxes committing to their routine makes them think, 'Yeah. I can do that.'" and "The process makes you feel the weight of this decision, like you're about to embark on a journey."
  - Daily downloads rose from 300 to 5,000 after the Material redesign. This is an app-level number, not onboarding-specific.
  - Source: [Google Design](https://design.google/library/fabulous-motivating-app-engagement)
- [CRIT, search-snippet level] Later Fabulous versions place a "Sign to Commit" contract screen after a long personalization quiz, with the trial offer after signing. Commitment screens vary across apps: holding a thumb (attributed to Flo), signing, or answering a pledge question. In RevenueCat's words, "the design changes, but the psychology doesn't". — [ScreensDesign showcase](https://screensdesign.com/showcase/fabulous-daily-habit-tracker); [RevenueCat](https://www.revenuecat.com/blog/growth/fix-onboarding-funnels)
- [CRIT] Duolingo asks 7 questions, then runs the first lesson; Duo speaks in speech bubbles; sign-up comes after the first lesson through skippable soft walls ("Later"). — [ScreensDesign](https://screensdesign.com/articles/duolingo-onboarding-design/); [First Round Review](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
- [CRIT] Finch creates the companion by hatching an egg (about 10 screens in one teardown), then moves into a longer questionnaire. — [ScreensDesign](https://screensdesign.com/articles/finch-app-onboarding-design/); [IXD@Pratt](https://ixd.prattsi.org/2026/02/design-critique-finch-self-care-pet-ios-app/)
- [CRIT] Me+, a long-funnel counterexample, has about 45–50 screens and takes about 7–8 minutes to reach the app. — [RevenueCat](https://www.revenuecat.com/blog/growth/why-your-onboarding-experience-might-be-too-short.md)
- [CRIT] Whole-game length references: Florence takes about 30 minutes in total, and Monument Valley about 90 minutes on average in beta. — [Wikipedia: Florence](https://en.wikipedia.org/wiki/Florence_(video_game)); [Wikipedia: Monument Valley](https://en.wikipedia.org/wiki/Monument_Valley_(video_game))

### Inferences
- What the praised examples share: the first thing you do is the real thing (Rytmos's gestures, Duolingo's lesson, Fabulous's commitment), it takes one simple gesture, and the character or world responds warmly. Spectacle is garnish on an action.
- Commitment moments exist in successful products (Fabulous, Flo), but evidence of their effect is weak and short-lived (Headspace's precommitment decayed within 2–3 days), and heavy versions draw "creepy" or "tedious" criticism.

### Gaps
- Onboarding specifics (screens, seconds, techniques) for Opal and Ahead were not retrieved. Neither were those for (Not Boring) Weather or Habits. Gentler Streak's onboarding and its character are not described in Apple's citation.
- Screen counts and durations for the current Duolingo, Finch, Headspace and Fabulous flows were not verified; teardowns show screens but no timings.
- Webby and design-press roundups of app onboarding were not retrieved (Florence's 2019 Webby is noted above).

---

## Implications for Stway

### Takeaway
The evidence points to an onboarding that is short, built around one or two verbs, and lets the user's own action carry the emotion. Anan should guide and react rather than narrate. Haptics and motion should be sparse, causal, optional and profiled on a low-end Android device. Results should be measured by the first real scene and return rate, not by onboarding completion.

### Cited Findings (implications, each tied to its sources)
1. **Cap the verbs the user must learn at two: "hold" and "tap an answer".** Use hold as the one ritual verb: introduce it in the prologue and bring it back, twisted, at the commitment step. That is a kishōtenketsu arc on a single mechanic. Make the real quiz tap the core verb. Don't add new gestures for the pain choice or the turn. — [Portal commentary ("too many new concepts at once"; "Overwhelmed players tend not to digest new information")](https://theportalwiki.com/wiki/Portal_developer_commentary); [Apple HIG ("if you try to teach too much…")](https://developer.apple.com/design/human-interface-guidelines/onboarding); [Journey (jump + chirp only)](https://mcvuk.com/development-news/jenova-chen-reveals-secrets-of-journey-design/); [Monument Valley (one central mechanic per level)](https://en.wikipedia.org/wiki/Monument_Valley_(video_game)); [Hayashida/kishōtenketsu](https://www.nintendolife.com/news/2012/04/super_mario_3d_land_director_shares_level_design_inspirations)
2. **Treat everything before the real quiz as cost, and reach it fast.** The only time anchor with a source is GameAnalytics: do something fun immediately, and understand the value within 2–3 minutes. The whole flow, up to the first real scene, should fit inside that window (inference). The draft's own demo act should be the tutorial, not something explained beforehand. — [GameAnalytics](https://gameanalytics.com/blog/tips-for-a-great-first-time-user-experience-ftue-in-f2p-games); [Andersen et al. 2012 (experimentation beats reading)](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf); [Duolingo, lesson before sign-up, about +20% DAU](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker)
3. **Make the prologue one interactive beat, never a film, and never block on it.** The light should respond to the user's hold immediately. Non-interactive beats (light travelling the path, Anan's "birth") should be brief, tappable to advance, and shown on first run only. There is no evidence-based duration for an interactive prologue. The only published timing anchors are a splash of up to 1,000 ms and benefit cards of 2–3 s each. — [Apple HIG: Onboarding (not part of launch; "just long enough"; don't present it again)](https://developer.apple.com/design/human-interface-guidelines/onboarding); [Apple HIG: Motion ("Let people cancel motion")](https://developer.apple.com/design/human-interface-guidelines/motion); [Android splash (≤1,000 ms, skippable)](https://developer.android.com/develop/ui/views/launch/splash-screen); [Material M1 ("Don't force education up front"; "Don't show it to returning users")](https://m1.material.io/growth-communications/onboarding.html)
4. **Run the Florence test on each step: remove the text and image, and check whether the action alone carries the feeling.** Prefer change within the same mechanic (Florence's puzzle pieces, Sky's "change of acceleration") or restriction (Gris's missing jump) over adding mechanics. Wrap teaching in story so it "doesn't feel like training". — [Florence ("The feeling or story has to come from the interactions"; "more than half of them didn't work")](https://gamedeveloper.com/audio/designing-i-florence-i-to-convey-the-ineffable-feeling-of-being-in-love); [Sky (Apple)](https://developer.apple.com/news/?id=zm47it7t); [Gris](https://en.wikipedia.org/wiki/Gris_(video_game)); [Half-Life 2 commentary](https://combineoverwiki.net/wiki/Developer_commentary/Half-Life_2)
5. **Anan guides and reacts; it doesn't lecture.**
   - Use short on-screen speech bubbles placed near the point of action.
   - React after the user acts, for example a celebration on a correct answer, as Duolingo's characters do.
   - Avoid animating Anan during decision moments.
   - Teach at most one verb, at the moment it's needed, as Celeste's bird does.

   Expect gains in warmth and perception more than in learning. — [Lester 1997 (persona effect)](https://chi1997.acm.org/proceedings/paper/jl.html); [Schroeder et al. 2013 (small effect; on-screen text beat narration)](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/How-Effective-are-Pedagogical-Agents-for/99900601056901842); [Li et al. 2025 (guiding agents reduce load, explaining agents don't; distraction and split attention)](https://pmc.ncbi.nlm.nih.gov/articles/PMC12328452/); [Duolingo characters](https://blog.duolingo.com/building-character/); [Celeste (GDC narrative review)](https://media.gdcvault.com/gdc2023/GNR/Will+Farhat+Game+Narrative+Review.pdf)
6. **Haptics should be few, short, causal, gated on device capability, and optional.**
   - Prefer haptics tied to cause and effect (hold starts, ticks rising as the hold nears its threshold, one crisp confirmation) over a free-running heartbeat.
   - On devices without amplitude control or primitives, skip the effect rather than buzz.
   - Respect system vibration settings and offer an in-app toggle.
   - Keep haptics in sync with the visuals.

   Sources: [Android haptics principles (less is more; buzzy → none; stronger toward a target; 10–20 ms clicks; out-of-sync feels broken)](https://developer.android.com/develop/ui/views/haptics/haptics-principles); [Apple HIG: Playing haptics (avoid overuse; short, discrete; causal; optional)](https://developer.apple.com/design/human-interface-guidelines/playing-haptics); [IPG Media Lab/Immersion ("Don't overdo it")](https://www.warc.com/NewsAndOpinion/News/Tapping_touch_for_mobile/38106)
7. **Make reduced motion and accessibility first-class paths.**
   - Read `MediaQuery.disableAnimations` (Android "Remove animations") now, and `AccessibilityFeatures.reduceMotion` (iOS) later. When either is set, replace the light-growth and path-travel animation with a simple state change.
   - Never convey meaning through motion or haptics alone.
   - Offer an alternative to the press-and-hold, or a way past it. This is an inference: sustained-press gestures can be hard for some users, and no source on this was found.

   Sources: [Flutter API](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html); [Apple HIG: Motion ("Make motion optional")](https://developer.apple.com/design/human-interface-guidelines/motion); [WCAG 2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html)
8. **Set a performance budget for Redmi-Note-8-class devices.**
   - Profile the prologue in profile mode on the device itself.
   - Target zero frozen frames (over 700 ms) at step transitions, and 16 ms frames throughout.
   - Avoid Opacity, saveLayer, clip and blur effects in the light animation.
   - Preload all onboarding assets so nothing loads mid-flow.
   - Verify which renderer the device uses (Impeller on Vulkan, or the legacy OpenGL fallback).

   Sources: [Android slow rendering](https://developer.android.com/topic/performance/vitals/render); [Flutter best practices](https://docs.flutter.dev/perf/best-practices); [Flutter Impeller](https://docs.flutter.dev/perf/impeller); [devtodev (heavy loading caused the biggest drop-off)](https://www.devtodev.com/resources/articles/how-to-optimize-your-game-tutorial); [Apple ("Don't let large downloads hinder onboarding")](https://developer.apple.com/design/human-interface-guidelines/onboarding)
9. **Pain choice: one screen, few options, a visible consequence.** Four cards on one screen fits Material's Self-Select model (fewer than ten choices, one screen, "choices with a noticeable effect"). The choice should visibly change something: the first scene offered, or Anan's line. "Perceived fit" doubled Headspace's course starts (31% to 63%), but that alone didn't increase sustained use. — [Material M1](https://m1.material.io/growth-communications/onboarding.html); [Irrational Labs / Headspace](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/)
10. **Keep the commitment light, defer sign-in, and measure the right outcome.**
    - A hold-to-commit can work as a ritual: Fabulous says it makes people "feel the weight of this decision". But Headspace's precommitment effect was small (+7.5% app opens) and faded within 2–3 days, so the commitment should lead straight into the first real scene, with sign-in still deferred.
    - Instrument every step as a funnel, and A/B-test the prologue against a shorter version, because tutorials "can harm player retention unexpectedly".
    - Judge success by first scene completed and D1/D7 return, not onboarding completion (Glispa: 65% completed tutorials, 2% purchased).

    Sources: [Google Design: Fabulous](https://design.google/library/fabulous-motivating-app-engagement); [Irrational Labs](https://irrationallabs.com/case-studies/headspace-doubled-course-starts/); [Apple: Managing accounts ("Delay sign-in")](https://developer.apple.com/design/human-interface-guidelines/managing-accounts); [Duolingo soft walls](https://review.firstround.com/the-tenets-of-a-b-testing-from-duolingos-master-growth-hacker); [Andersen et al.](https://grail.cs.washington.edu/projects/game-abtesting/chi2012/chi2012.pdf); [GameAnalytics](https://gameanalytics.com/blog/tips-for-a-great-first-time-user-experience-ftue-in-f2p-games); [Glispa / PocketGamer.biz](https://www.pocketgamer.biz/tutorial-completion-doesnt-drive-monetisation/)

### Inferences
- The user's three rejections ("too much cinema", "literal/cliché", "too many mechanics") and their preference for a "game" feel all line up with the evidence above: agency first, one or two verbs, feeling carried by the action, and short.

### Gaps
- No Brazil-specific evidence found (on low-end device prevalence, reduced-motion use, faith-app onboarding norms). Faith and Bible-app exemplars still need research.
