-- The Meteor's newsroom. Every edition is drawn from these pools with a seed
-- taken from the date, so all players read the same paper on the same day.
-- Add, remove or rewrite anything here; keep the field names.
--
--   lead        front-page lead: kicker, headline, deck, body (paragraphs)
--   front       short front-page stories: headline, body
--   city        City page: kicker, headline, body
--   business    Business page: headline, body
--   blotter     one-line police reports with the neighbourhood
--   letters     letters to the editor with a signature
--   corrections the Meteor apologises
--   horoscopes  lines handed out to the twelve signs
--   spotted     the People page feature about the reader. {name}, {street},
--               {zone} and {time} are filled in on the reader's own copy.
--   houseAds    classifieds printed while players have not filled the page
--   quips       one line under today's weather, by GTA weather type
--   companies   the BAWSAQ table
--   climate     high and low in Fahrenheit by weather type
--   reporters   bylines for stories that do not name a writer

Stories = {}

Stories.lead = {
    {
        kicker = 'Vinewood Hills',
        headline = 'Second "O" Stolen From Vinewood Sign',
        deck = 'Police say the letter, which weighs nine tons, "cannot have gone far." It has been gone for four days.',
        body = {
            'Residents of the Vinewood Hills woke Tuesday to a sign reading VINEW OD, the second time this year the landmark has lost a vowel. The first "O" turned up in March at a Del Perro nightclub, where it had been fitted with neon and a cover charge.',
            '"Nine tons of sheet metal does not walk off by itself," said a spokesperson for the Los Santos Police Department, who asked the public to report any unusually large letters seen on flatbed trucks. A $500 reward has been offered, which the sign\'s maintenance contractor called "insulting to the letter."',
            'Tourism officials urged visitors not to be discouraged. "Honestly, VINEW OD photographs better," one said. "It feels exclusive."',
        },
    },
    {
        kicker = 'Traffic',
        headline = 'Del Perro Freeway Reopens, Closes, Reopens',
        deck = 'A single lane between Pillbox Hill and the coast changed status nine times before lunch.',
        body = {
            'Commuters on the Del Perro Freeway spent Monday morning in what the Department of Transportation called "a dynamic lane environment." Crews reopened the westbound lane at 7:10 a.m., closed it at 7:12 for a reason nobody could later recall, and reopened it at 7:40 after a driver in a Vapid Dominator moved the cones himself.',
            '"We appreciate the public\'s enthusiasm for infrastructure," a department engineer said. "We ask that they stop helping."',
            'The lane is expected to stay open until it doesn\'t. Drivers should allow extra time, or leave at the first exit and start a quieter life somewhere in Paleto Bay.',
        },
    },
    {
        kicker = 'Sandy Shores',
        headline = 'Alamo Sea Monster Sighted, Charges Admission',
        deck = 'A Sandy Shores man says the creature has agreed to appear on weekends for $20 a head, children half price.',
        body = {
            'For years, residents of Blaine County have reported a large shape moving beneath the surface of the Alamo Sea. This week one of them went into business with it.',
            '"We have an understanding," said the owner of Alamo Sea Monster Experiences LLC, standing beside a hand-painted sign and a cooler of Pisswasser. "He shows up, I sell tickets. Nobody asks what he eats."',
            'Visitors who paid on Saturday reported seeing "a wave," "a log," and "definitely something." The Blaine County Sheriff\'s Office said it was aware of the attraction and had no plans to step in, citing staffing levels and "a healthy respect for the unknown."',
        },
    },
    {
        kicker = 'City Hall',
        headline = 'Council Votes to Study Why Nothing Gets Done',
        deck = 'The $2 million review will report back in 2031. Its first meeting was cancelled.',
        body = {
            'The Los Santos City Council voted 7 to 6 on Wednesday to pay for an independent study into the city\'s inability to finish things, including the Mirror Park bike lane, the Vespucci boardwalk repairs, and the previous study.',
            '"This is about accountability," said the councilmember who proposed the measure, before leaving early for a golf tournament in Richman. The consultancy chosen for the work, which shares a mailing address with the councilmember\'s brother-in-law, said it was "excited to begin eventually."',
            'Critics called the study a waste of money. Supporters agreed, but said it was a well-organized waste of money, which is more than the city usually manages.',
        },
    },
    {
        kicker = 'Business',
        headline = 'Bean Machine Launches $14 Coffee, Sells Out',
        deck = 'The Rockford Hills "Single Origin Experience" comes with a certificate and no coffee.',
        body = {
            'Bean Machine\'s newest drink is an empty cup, a printed certificate describing where the beans would have come from, and a two-minute talk from a barista about patience. It costs $14.',
            '"People don\'t come to us for coffee anymore," said a regional manager. "They come to feel something. Mostly regret, but it\'s still a feeling." The location sold 900 by noon.',
            'Rival chain Bean Machine Express, which is the same company, announced a $16 version that includes a lid.',
        },
    },
    {
        kicker = 'Aviation',
        headline = 'Airport Opens Terminal for Delayed Flights',
        deck = 'Departures from Terminal D are guaranteed to leave late, which officials say "manages expectations."',
        body = {
            'Los Santos International Airport opened a terminal for delayed flights only on Thursday, ending years of passengers being disappointed at random gates.',
            '"Now everyone knows where they stand," said an airport spokesperson. "And they will be standing for a while." The terminal has a food court, a chapel, and a wall where travelers can write their original departure time and look at it.',
            'FlyUS said all of its flights would move to the new building. "It\'s where we\'ve been in spirit for years," the airline said in a statement.',
        },
    },
    {
        kicker = 'Air Quality',
        headline = 'Smog So Thick Residents Report Seeing It',
        deck = 'Officials say the city\'s haze reached "decorative" levels over the weekend.',
        body = {
            'For the first time on record, Los Santos residents could see the air on Sunday. Several described it as beige. A woman in Davis said she was able to lean on it.',
            'The San Andreas Air Resources Board urged people to stay indoors, avoid exertion, and not breathe "any more than strictly required." Joggers on Vespucci Beach were seen running with their mouths closed and their opinions open.',
            '"It\'s not that bad," said a Richman resident from inside a house with eleven air purifiers. "You just have to be up high."',
        },
    },
    {
        kicker = 'Crime',
        headline = 'Bank Robberies Fall to "Only Several"',
        deck = 'Fleeca reports a quieter month. Police credit new approaches, including standing outside.',
        body = {
            'Fleeca branches across Los Santos were robbed only several times last month, down from the usual "a lot," according to figures the bank shared reluctantly.',
            '"We\'re very pleased," said a Fleeca spokesperson, speaking from behind four inches of glass. "Several is a number we can work with." The bank has introduced a loyalty program for customers who have never robbed it.',
            'Police credited extra patrols. Insurers credited the robbers taking a holiday. The robbers could not be reached for comment, which police described as "the whole problem."',
        },
    },
    {
        kicker = 'Technology',
        headline = 'Lifeinvader Will Now Post Your Thoughts for You',
        deck = 'The company says the update is opt-out, and that opting out is "a feeling, not a button."',
        body = {
            'Lifeinvader announced on Monday that its app can now predict what users are thinking and post it for them, saving them "the effort of having opinions."',
            '"Our users told us typing was a barrier," said a company executive at a launch event in Rockford Hills. "Actually, they didn\'t tell us. We just knew."',
            'Early testers reported posts they did not write, about restaurants they did not visit, tagged in photos of people they have never met. "That\'s working as intended," the executive said. Shares rose 12 percent.',
        },
    },
    {
        kicker = 'Del Perro',
        headline = 'Pier Ferris Wheel Turns 25, Still Turning',
        deck = 'Regulars celebrate a quarter century of the wheel slowly showing them the same view.',
        body = {
            'The big wheel on Del Perro Pier marked its 25th birthday on Friday with cake, a brass band, and one rotation that took the usual eleven minutes.',
            '"I\'ve ridden it every Sunday since it opened," said a Vespucci man who asked to be identified only as Sunday Gary. "The view hasn\'t changed. That\'s why I trust it."',
            'The pier\'s operators said there are no plans to upgrade the ride. "People talk about thrill rides," one said. "This is a calm ride. In this city, that\'s the thrill."',
        },
    },
}

Stories.front = {
    { headline = 'Pillbox Hill Worker Finds Parking', body = { 'A man who works in Pillbox Hill found a legal, free parking space on Alta Street on Thursday morning. He has not moved his car since. "If I leave, it\'s gone," he said from the driver\'s seat, where he now takes meetings.' } },
    { headline = 'Chiliad Hikers Report Seeing Something', body = { 'Two hikers coming down Mount Chiliad on Saturday said they saw "a light, then a different light." Rangers said it was the 400th such report this year and that they no longer look up.' } },
    { headline = 'Paleto Bay Elects Dog to Neighborhood Watch', body = { 'The Paleto Bay Neighborhood Watch voted to make Biscuit, a nine-year-old retriever, its captain. "He\'s the only one who actually watches," a member said.' } },
    { headline = 'Burger Shot Denies New Burger Is Two Old Ones', body = { 'The Double Heart Stopper is not two Heart Stoppers stacked on top of each other, Burger Shot said, despite photographs. "It\'s a reimagining," a spokesperson said.' } },
    { headline = 'Vespucci Canals Briefly Contain Water', body = { 'Canal residents were surprised on Wednesday when the canals held water for nearly an hour after a main burst. Several people went kayaking. One fell in and called it "very moving."' } },
    { headline = 'Epsilon Program Denies Owning the Weather', body = { 'A spokesperson for the Epsilon Program denied that members control the weather, adding that if they did, "it would be much nicer than this." Kifflom.' } },
    { headline = 'Rancho Man Waves at Police Helicopter', body = { 'A Rancho resident waved at a passing police helicopter on Tuesday night. It followed him for two hours. "I was being friendly," he said. Police described the wave as suspicious.' } },
    { headline = 'Cluckin\' Bell Recalls Sauce for Honesty', body = { 'Cluckin\' Bell pulled its new "Regret" dipping sauce after customers complained the name was accurate. It returns next month as "Sunshine."' } },
    { headline = 'Pisswasser Brewery Celebrates Something', body = { 'Workers at the Pisswasser plant held a party on Friday to mark "an anniversary." Nobody could remember of what. "That\'s the brand," a supervisor said.' } },
    { headline = 'Lost Shopping Cart Reaches Paleto Forest', body = { 'A 24/7 shopping cart last seen in Strawberry in June turned up in Paleto Forest this week, 90 miles from home. Store staff said it had "always been restless."' } },
}

Stories.city = {
    { kicker = 'Mirror Park', headline = 'Coffee Shop Bans Laptops, Customers Stare at Wall', body = { 'A Mirror Park cafe banned laptops on Monday to "bring back conversation." By Tuesday its customers were sitting in silence, staring at the exposed brick, and leaving one-star reviews from their phones.', '"It\'s working," said the owner. "They\'re not on their laptops."' } },
    { kicker = 'Strawberry', headline = 'Strawberry Avenue Pothole Gets Own Zip Code', body = { 'The pothole outside the Strawberry Avenue laundromat is now large enough that GoPostal delivers to it. Two packages were left "inside" last week.', 'Residents have started a petition to have it filled. A second petition, to make it a historic site, has more signatures.' } },
    { kicker = 'Little Seoul', headline = 'Karaoke Bar Survives Ninth Noise Complaint', body = { 'A Little Seoul karaoke bar survived its ninth noise complaint of the year after a neighbor called police about "the same song, for six hours." The song was a power ballad from a Vinewood musical.', '"We\'ve asked him to learn another one," the manager said of the singer. "He says he isn\'t done with this one."' } },
    { kicker = 'Davis', headline = 'Community Garden Grows First Tomato', body = { 'Volunteers at the Davis community garden celebrated their first tomato on Saturday after three years of planting, weeding, and arguing over the hose. It was small, green, and declared perfect.', 'It was stolen on Sunday night. The volunteers say they are proud anyway and have planted forty more.' } },
    { kicker = 'Rockford Hills', headline = 'Leaf Blowers Banned Before Noon', body = { 'Rockford Hills residents will no longer hear leaf blowers before midday after a vote by the homeowners\' association. Gardeners say they will now start at 12:01.', '"The silence is beautiful," said one homeowner, who has never seen a leaf on his property and does not know who removes them.' } },
    { kicker = 'Elysian Island', headline = 'Port Workers Find Container Full of Containers', body = { 'Dock workers at the Port of South Los Santos opened a shipping container on Thursday and found it packed with slightly smaller containers. Each of those held a smaller one.', 'Customs officers are still opening them. "We\'re at a shoebox now," one said on Friday. "We feel close."' } },
    { kicker = 'Vespucci Beach', headline = 'Muscle Beach Regulars Protest New Mirror', body = { 'Bodybuilders at the outdoor gym staged a sit-in after the city installed a mirror one of them called "too honest." The mirror has been moved to City Hall.', 'Regulars say they will go back to their usual routine of looking at each other.' } },
    { kicker = 'Grapeseed', headline = 'Cow Wins County Beauty Contest, Eats Sash', body = { 'Dolores, a seven-year-old Holstein from Grapeseed, was named the fairest in Blaine County on Saturday. She ate the sash.', 'Her owner said fame had not changed her. "She was always like this," he said.' } },
    { kicker = 'La Mesa', headline = 'Bus Arrives on Time, Riders Suspicious', body = { 'The 7:15 bus on the La Mesa route arrived at 7:15 on Wednesday. Several passengers refused to board.', '"It\'s a trap," one rider said. Los Santos Transit called it an isolated incident and said service would return to normal.' } },
    { kicker = 'Chumash', headline = 'Surfers Report Wave', body = { 'Surfers at Chumash say they saw a decent wave on Tuesday morning, the first in weeks. By the time anyone paddled out, it was gone.', '"We\'ll talk about it for years," said a man who did not catch it.' } },
    { kicker = 'Burton', headline = 'Boutique Sells Jeans With Pockets Removed', body = { 'A Burton boutique has started selling jeans with no pockets, only the outlines of where pockets used to be. They cost $480.', 'The designer said the jeans "remember pockets" and are "about loss." A customer said they were about $480.' } },
    { kicker = 'East Vinewood', headline = 'Mural Painted Over, Repainted, Painted Over', body = { 'A mural on Mirror Park Boulevard has been painted over and repainted four times in a week as the artist and the building\'s owner settle their argument one coat at a time.', 'Neighbors say the wall is now three inches thicker and "honestly, quite sturdy."' } },
}

Stories.business = {
    { headline = 'Maze Bank Posts Record Profit From Fees on Fees', body = { 'Maze Bank reported record quarterly earnings, driven by a new charge customers pay when they are charged a fee. "We listened to our customers," the bank\'s finance chief said. "They kept asking why they were paying so much, and that question costs $4.99."', 'Shares rose 6 percent. The bank said it was considering a fee for reading its earnings report.' } },
    { headline = 'Sprunk and eCola Agree They Are Different Drinks', body = { 'The two soda makers ended a long legal fight this week by jointly confirming they sell different products. "One is green," a Sprunk lawyer said. "That\'s a lot of what we have."', 'Terms were not disclosed. Analysts expect both companies to raise prices to celebrate.' } },
    { headline = 'Vapid Recalls Cars for Working Too Well', body = { 'Vapid announced a voluntary recall of 12,000 sedans after owners reported no problems at all. "That is not who we are," a spokesperson said.', 'Owners can bring their cars to any dealer, where technicians will restore the usual rattle at no cost.' } },
    { headline = 'Ammu-Nation Launches Wedding Registry', body = { 'Couples can now register at Ammu-Nation, the store announced, calling it "a natural fit for Los Santos." The most requested item in the first week was a toaster, which the store does not sell.', 'Ammu-Nation said it would start stocking toasters "with appropriate safety features."' } },
    { headline = 'Up-n-Atom Opens Inside Another Up-n-Atom', body = { 'Up-n-Atom has opened a restaurant inside the food court of an existing Up-n-Atom in Vinewood. The two share a kitchen but not a menu.', '"It\'s about choice," a regional manager said. The choice is between two burgers that are the same burger.' } },
    { headline = 'Weazel Buys Rival, Fires Rival, Rehires Rival', body = { 'Weazel News completed its purchase of a smaller network on Monday, laid off its entire staff on Tuesday, and rehired them on Thursday at lower pay as "content partners."', '"Journalism is alive and well," a Weazel executive said. "It\'s just cheaper now."' } },
}

Stories.briefs = {
    { headline = 'Fleeca Extends Hours', text = 'Branches now close at 4:45 instead of 4:30. Customers who arrive at 4:46 will be told about it.' },
    { headline = 'Burger Shot Adds Salad', text = 'The salad comes with fries. A spokesperson said removing the fries "was discussed and rejected."' },
    { headline = 'LS Customs Raises Prices', text = 'Respray now costs $1,000, up from $500. The shop says paint is not getting cheaper and neither are you.' },
    { headline = 'Ponsonbys Reports Strong Quarter', text = 'Sales of $900 belts rose 14 percent. Sales of pants to wear them with stayed flat.' },
    { headline = 'Gas Prices Steady, Drivers Suspicious', text = 'Prices at Ron and Globe Oil did not move this week. Analysts called it "eerie."' },
    { headline = 'Bean Machine Closes Six Stores', text = 'All six reopened the same afternoon across the street, where the rent is cheaper and the coffee is the same.' },
    { headline = 'Taxi Fares Up a Dollar', text = 'Downtown Cab Co. blamed fuel, insurance and "the general situation." Tips are still not included.' },
    { headline = 'Vinewood Real Estate Cools', text = 'A three-bedroom in the Hills now sells for slightly less than an entire town in Blaine County.' },
    { headline = 'Pisswasser Unveils Lighter Can', text = 'The can is 4 percent lighter. The beer inside is the same, which the brewery calls "a feature."' },
    { headline = 'Ammu-Nation Opens Gift Cards', text = 'Cards come in $50, $100 and "surprise me." Store staff declined to explain the third option.' },
    { headline = 'Up-n-Atom Hiring', text = 'The chain needs 40 workers by Friday. Applicants must be able to say "would you like fries" with feeling.' },
    { headline = 'Maze Bank Updates App', text = 'The update adds a dark mode and a fee for using dark mode. Light mode remains free for now.' },
}

Stories.blotter = {
    { zone = 'Vespucci', text = 'A man reported his surfboard stolen. It was on his car, where he had left it.' },
    { zone = 'Mission Row', text = 'A caller reported a suspicious person outside the police station. It was an officer on break.' },
    { zone = 'Sandy Shores', text = 'A resident reported strange lights over the airfield. They were the airfield lights.' },
    { zone = 'Rockford Hills', text = 'A homeowner reported a man in a ski mask in his garden. The man was trimming the hedges and was cold.' },
    { zone = 'Del Perro', text = 'Officers were called to the pier after a seagull took a hot dog. The seagull was not located.' },
    { zone = 'Paleto Bay', text = 'A woman reported that her neighbor\'s rooster "has been mocking her." No action was taken.' },
    { zone = 'Strawberry', text = 'A man was cited for driving a lawn mower on the freeway. He said he was taking the long way.' },
    { zone = 'Vinewood', text = 'An actor reported that his star on the Walk of Fame had been moved slightly. Officers could not confirm.' },
    { zone = 'Grapeseed', text = 'A cow was found standing in the middle of Joad Lane. It was walked home and given a warning.' },
    { zone = 'La Mesa', text = 'Loud music turned out to be a man practicing the tuba for a funeral. He was asked to practice something quieter.' },
    { zone = 'Little Seoul', text = 'A vending machine was reported for "taking money and showing no remorse."' },
    { zone = 'Chumash', text = 'Two surfers fought over a wave. The wave was not injured.' },
    { zone = 'Mirror Park', text = 'A man reported his bicycle stolen, then remembered he had sold it.' },
    { zone = 'Davis', text = 'A shopping cart was found on a roof. Nobody has explained how.' },
    { zone = 'Pillbox Hill', text = 'An office worker called police because the elevator was "looking at him." Security switched off its screen.' },
    { zone = 'Harmony', text = 'A driver was waved down on Route 68 by a man asking for directions to Route 68.' },
    { zone = 'Vespucci Canals', text = 'A duck was reported for trespassing and escorted from the property.' },
    { zone = 'Burton', text = 'A woman reported a man photographing her dog. He was a fan.' },
    { zone = 'El Burro Heights', text = 'A stolen garden gnome was found three houses down, facing the other way.' },
    { zone = 'Banham Canyon', text = 'A hiker reported a mountain lion. It was a large orange cat named Pumpkin.' },
    { zone = 'Cypress Flats', text = 'A missing forklift was found parked neatly across two spaces.' },
    { zone = 'Richman', text = 'A neighbor complained that a fountain was too loud. The fountain was turned down.' },
    { zone = 'Rancho', text = 'A man reported a helicopter following him. Police confirmed that it was.' },
    { zone = 'Mount Chiliad', text = 'A hiker reported a man flying a jetpack. The report was filed with the others.' },
}

Stories.letters = {
    { text = 'In eleven years in Mirror Park I have watched the city repaint the crosswalk on Nikola Avenue six times without once fixing the light. I don\'t need the crosswalk to be pretty. I need it to let me cross.', signed = 'D. Ortega, Mirror Park' },
    { text = 'Your weather page said Sunday would be sunny. It was sunny. I just wanted to say thank you. Nobody writes in when things go right.', signed = 'Margaret H., Paleto Bay' },
    { text = 'Why does every new restaurant in Vinewood serve food on a plank? I am a grown man. I own plates.', signed = 'R. Kim, East Vinewood' },
    { text = 'To whoever keeps leaving one shoe at the bus stop on Vespucci Boulevard: we see you. We have questions.', signed = 'Commuters of Vespucci' },
    { text = 'My husband read your story about the Alamo Sea monster and has not slept since. Please print something calming about lakes.', signed = 'Linda P., Grapeseed' },
    { text = 'Last week\'s crossword was far too hard. I know the Meteor has no crossword. That is my point.', signed = 'T. Whitlock, Rockford Hills' },
    { text = 'I would like to complain about the price of a burger at the airport. I would also like to complain about my flight, but you only print one letter each.', signed = 'Jim B., LSIA, Gate 14' },
    { text = 'A helicopter hovers over my house every morning at six. I have done nothing wrong. I started waving. It started waving back. I think we are friends now.', signed = 'A. Mendez, Davis' },
    { text = 'Please stop calling it the city of dreams. Most of us are just trying to get to work.', signed = 'Name withheld, La Mesa' },
    { text = 'This morning I found a newspaper on my porch. I did not order a newspaper. Who keeps throwing these?', signed = 'Puzzled, Chamberlain Hills' },
}

Stories.corrections = {
    'A story yesterday said a band at the Vinewood Bowl "brought the house down." The Bowl is outdoors and has no roof to bring down.',
    'A caption on Tuesday identified a man as a city councilmember. He was a cardboard cutout of a city councilmember.',
    'We reported that a Sandy Shores man wrestled an alligator. It was a large lizard, and he lost.',
    'Our review called the soup at a Little Seoul diner cold. It was gazpacho. We apologize to the soup.',
    'Monday\'s horoscope for Leo was printed under Virgo. Leos who got good news should give it back.',
    'We said the Maze Bank Tower has 60 floors. It has 61. The 61st floor would like to be acknowledged.',
    'We misspelled the name of the Pisswasser head brewer as Hans. It is Hanz. He says it matters.',
    'A Friday headline said a new library had opened in Davis. It was a liquor store. The ribbon cutting was otherwise as described.',
    'Wednesday\'s weather page promised no rain. It rained. Our forecaster has been moved to sports.',
    'A story said the Del Perro Pier is 600 feet long. It is 600 feet long on a good day.',
}

Stories.signs = {
    'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo',
    'Libra', 'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces',
}

Stories.horoscopes = {
    'Someone at work is counting on you. They are counting the hours until you leave.',
    'A stranger will offer you a business opportunity in a parking lot. Say no in a friendly voice.',
    'Your lucky number is whatever is on your parking ticket.',
    'A good day to finally return that call. Also a good day to keep ignoring it.',
    'Avoid the freeway. Avoid the side streets. Consider not going.',
    'Love is in the air, along with most of the smog.',
    'You will find money in an old jacket. It will be your own money, but still.',
    'A tall figure enters your life. It is the Vinewood sign, which you will finally visit.',
    'Do not trust anyone who says "trust me" at a gas station.',
    'Your efforts will be rewarded with a coupon for Cluckin\' Bell.',
    'A planet is in retrograde. You don\'t need to know which one. Stay home.',
    'Someone close to you is hiding something. Probably a snack.',
    'Your phone battery will last exactly as long as you need, minus four minutes.',
    'Take a risk today. A small one. Order something new at Burger Shot.',
    'The stars say travel is favorable. The stars have not seen LSIA.',
    'An old friend gets in touch wanting a favor. You know the one.',
    'Keep your receipts. You will need them, emotionally.',
    'Romance blooms at the laundromat. Bring quarters.',
    'You are due a promotion. Your boss disagrees, but the stars are not your boss.',
    'The universe has a plan for you. It will share it later.',
    'Today you will be right about something nobody asked about.',
    'A dog will choose you. Accept it.',
    'Avoid big decisions until after lunch. Then avoid them until tomorrow.',
    'The answer is yes. You know which question.',
}

Stories.spotted = {
    { headline = 'Local Resident Seen Reading', caption = '{name} was spotted on {street} in {zone} at {time} today, holding a copy of the Meteor and appearing to read it. Witnesses called it a bold choice.' },
    { headline = 'Mystery Reader Identified', caption = 'After weeks of speculation, the person reading the Meteor on {street} has been named as {name}. Asked for comment, {name} kept reading.' },
    { headline = 'Reader Spotted, Looks Informed', caption = '{name}, photographed on {street} at {time}, now knows more about this city than most of its council. Let them explain it to you.' },
    { headline = 'Person Ignores Phone, Reads Paper', caption = 'Passersby on {street} stopped to stare at {name}, who was reading a newspaper while their phone buzzed. "Nobody does that," one said.' },
    { headline = 'The Meteor Has a Fan in {zone}', caption = '{name} picked up today\'s edition on {street} at {time}. We would like to thank them personally and ask them to tell a friend.' },
    { headline = 'Local Celebrity Sighting', caption = 'Is that {name}? It is. Seen in {zone} at {time}, reading this exact page. Say hello. They can\'t see you.' },
    { headline = 'Someone Bought a Paper', caption = 'Sales at our {zone} stand doubled today thanks to {name}, who took a copy at {time}. Circulation staff were given the afternoon off.' },
}

Stories.houseAds = {
    { category = 'forsale', text = 'Couch, lightly used, briefly on fire once. Best offer. Ask for Ron, Sandy Shores.' },
    { category = 'forsale', text = 'Jet ski, never been in the water. Long story. Vespucci.' },
    { category = 'wanted', text = 'Honest mechanic in Strawberry. Will settle for one who returns calls.' },
    { category = 'wanted', text = 'Roommate for a one-bed in Little Seoul. You get the couch. Quiet types only.' },
    { category = 'services', text = 'Dog walking, Rockford Hills. Will also walk cats who are ready.' },
    { category = 'services', text = 'Tow truck available 24/7. Mostly 24/7. Call and see.' },
    { category = 'personal', text = 'To the woman who laughed at my joke in the Bean Machine line: it was not a joke, but thank you.' },
    { category = 'personal', text = 'Seeking someone to watch sunsets with on Del Perro Pier. Must tolerate seagulls.' },
    { category = 'lost', text = 'Lost: one shoe, size 10, Vespucci bus stop. Finder may keep the other one too.' },
    { category = 'lost', text = 'Found: wedding ring in a Burger Shot milkshake. Describe the milkshake to claim.' },
    { category = 'forsale', text = 'Treadmill, used twice, both times as a coat rack. $80. Mirror Park.' },
    { category = 'forsale', text = 'Surfboard with one bite missing. The shark has not asked for it back. Chumash.' },
    { category = 'wanted', text = 'Getaway driver for a surprise party. Must be good at waiting. Pay in cake.' },
    { category = 'wanted', text = 'Someone to explain my phone bill. Will pay in snacks. Rancho.' },
    { category = 'services', text = 'Personal trainer. I yell, you run. First session free if you outrun me.' },
    { category = 'services', text = 'Piano lessons, all ages. Neighbors have already been warned. Vinewood Hills.' },
    { category = 'personal', text = 'To whoever keeps leaving one shopping cart in my driveway: I see you. Thank you.' },
    { category = 'lost', text = 'Lost: parrot, green, swears in two languages. Do not repeat what it says.' },
}

-- Display ads set in type, one brand per box.
Stories.display = {
    { brand = 'Ammu-Nation', line = 'Gifts for the whole family. Background checks for some of it.', small = 'Open late. Locations statewide.' },
    { brand = 'Cluckin\' Bell', line = 'Ten pieces. Nobody counts.', small = 'Drive-thru open until the chickens say so.' },
    { brand = 'Bean Machine', line = 'Coffee strong enough to answer your emails.', small = 'Now in every building on Alta Street.' },
    { brand = 'Los Santos Customs', line = 'Whatever happened to your car, we have seen worse.', small = 'No questions asked. Some answers given.' },
    { brand = 'Maze Bank', line = 'Your money, working hard. Mostly for us.', small = 'Branches downtown and online, when online works.' },
    { brand = 'Pisswasser', line = 'The beer that makes Monday possible.', small = 'Drink responsibly. Or at least nearby.' },
    { brand = 'Ponsonbys', line = 'Dress like the person you plan to sue.', small = 'Rockford Hills, Portola Drive.' },
    { brand = 'Binco', line = 'Clothes. That is the whole pitch.', small = 'Textile City, and wherever you need pants.' },
    { brand = 'Sprunk', line = 'Green, cold and legally a beverage.', small = 'At every gas station that still has power.' },
    { brand = 'Downtown Cab Co.', line = 'We will get you there. Eventually, and in one piece.', small = 'Call 555-0100. Someone may answer.' },
    { brand = 'Lifeinvader', line = 'Your friends are already here. So is everything you posted in 2009.', small = 'Sign up in seconds. Leave never.' },
    { brand = 'Pillbox Hill Medical', line = 'Walk-ins welcome. Carry-ins expected.', small = 'Emergency room open around the clock.' },
}

Stories.quips = {
    EXTRASUNNY = 'Sunscreen recommended. Shade recommended more.',
    CLEAR = 'A rare day when you can see the hills. Look now.',
    CLOUDS = 'Clouds overhead. Nothing personal.',
    OVERCAST = 'Grey all day. Good weather for staying in and reading this.',
    RAIN = 'Rain expected. Drivers expected to forget how to drive.',
    THUNDER = 'Storms tonight. Unplug the toaster.',
    CLEARING = 'Clearing later. Bring a jacket you will regret.',
    SMOG = 'Smog advisory. The air is visible again.',
    FOGGY = 'Fog on the coast. Lighthouses report high demand.',
    XMAS = 'Snow in Los Santos. Nobody knows what to do.',
    SNOW = 'Snow in Los Santos. Nobody knows what to do.',
    SNOWLIGHT = 'A light dusting. Expect panic buying of sunglasses.',
    BLIZZARD = 'Blizzard conditions. Stay home and pretend this is normal.',
    HALLOWEEN = 'Something feels off tonight. Lock the door.',
    NEUTRAL = 'Mild and quiet. Enjoy it while it lasts.',
}

Stories.companies = {
    { symbol = 'BEAN', name = 'Bean Machine', base = 42.10 },
    { symbol = 'CLKB', name = 'Cluckin\' Bell', base = 18.75 },
    { symbol = 'BSHT', name = 'Burger Shot', base = 12.40 },
    { symbol = 'UPNA', name = 'Up-n-Atom', base = 9.85 },
    { symbol = 'PISS', name = 'Pisswasser', base = 27.30 },
    { symbol = 'SPNK', name = 'Sprunk', base = 33.60 },
    { symbol = 'ECOL', name = 'eCola', base = 31.95 },
    { symbol = 'LFIN', name = 'Lifeinvader', base = 88.20 },
    { symbol = 'FLCA', name = 'Fleeca', base = 54.70 },
    { symbol = 'MAZE', name = 'Maze Bank', base = 121.40 },
    { symbol = 'AMMU', name = 'Ammu-Nation', base = 66.15 },
    { symbol = 'WZL', name = 'Weazel', base = 23.80 },
}

-- Forecast odds by GTA weather type (weights, not percentages).
Stories.forecastOdds = {
    { kind = 'EXTRASUNNY', weight = 30 },
    { kind = 'CLEAR', weight = 25 },
    { kind = 'CLOUDS', weight = 15 },
    { kind = 'OVERCAST', weight = 10 },
    { kind = 'RAIN', weight = 7 },
    { kind = 'SMOG', weight = 6 },
    { kind = 'FOGGY', weight = 4 },
    { kind = 'CLEARING', weight = 2 },
    { kind = 'THUNDER', weight = 1 },
}

Stories.climate = {
    EXTRASUNNY = { 88, 67 }, CLEAR = { 82, 64 }, CLOUDS = { 75, 61 }, OVERCAST = { 70, 58 },
    RAIN = { 64, 55 }, THUNDER = { 66, 57 }, CLEARING = { 71, 59 }, SMOG = { 84, 67 },
    FOGGY = { 63, 54 }, XMAS = { 36, 27 }, SNOW = { 34, 26 }, SNOWLIGHT = { 38, 29 },
    BLIZZARD = { 28, 18 }, HALLOWEEN = { 58, 49 }, NEUTRAL = { 72, 60 },
}

Stories.reporters = {
    'Dana Whitfield', 'Marcus Pell', 'Rosa Castañeda', 'Glen Okafor',
    'Priya Nair', 'Tom Albescu', 'Wendy Cho', 'Hector Ruiz',
}
